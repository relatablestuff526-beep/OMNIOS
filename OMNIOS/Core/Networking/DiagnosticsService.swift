import Foundation
import Combine
import Network
import UIKit

public struct DeviceTelemetrySnapshot {
    public let deviceModel: String
    public let systemName: String
    public let systemVersion: String
    public let processorCount: Int
    public let physicalMemoryGB: Double
    public let totalDiskGB: Double
    public let freeDiskGB: Double
    public let batteryLevelPercent: Int? // nil when unavailable (e.g. simulator)
    public let batteryStateLabel: String
    public let lowPowerMode: Bool
    public let uptimeHours: Double
    public let localInterfaces: [NetworkInterfaceInfo]
}

public struct NetworkInterfaceInfo: Identifiable {
    public let id = UUID()
    public let name: String
    public let address: String
    public let family: String
}

public final class NetworkStatusMonitor: ObservableObject {
    @Published public private(set) var isConnected: Bool = false
    @Published public private(set) var interfaceSummary: String = "Checking..."
    @Published public private(set) var isExpensive: Bool = false
    @Published public private(set) var isConstrained: Bool = false

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.omnios.netmonitor")

    public init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let connected = path.status == .satisfied
            let iface: String
            if path.usesInterfaceType(.wifi) { iface = "Wi-Fi" }
            else if path.usesInterfaceType(.cellular) { iface = "Cellular" }
            else if path.usesInterfaceType(.wiredEthernet) { iface = "Ethernet" }
            else if connected { iface = "Other" }
            else { iface = "Offline" }

            DispatchQueue.main.async {
                self?.isConnected = connected
                self?.interfaceSummary = iface
                self?.isExpensive = path.isExpensive
                self?.isConstrained = path.isConstrained
            }
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }
}

public enum DiagnosticsService {
    @MainActor
    public static func snapshot() -> DeviceTelemetrySnapshot {
        let device = UIDevice.current
        device.isBatteryMonitoringEnabled = true
        let rawBattery = device.batteryLevel
        let batteryPct: Int? = rawBattery >= 0 ? Int((rawBattery * 100).rounded()) : nil

        let stateLabel: String
        switch device.batteryState {
        case .charging: stateLabel = "Charging"
        case .full: stateLabel = "Full"
        case .unplugged: stateLabel = "On Battery"
        default: stateLabel = "Unknown"
        }

        let proc = ProcessInfo.processInfo
        let ramGB = Double(proc.physicalMemory) / (1024.0 * 1024.0 * 1024.0)
        let (totalGB, freeGB) = diskSpaceGB()

        return DeviceTelemetrySnapshot(
            deviceModel: hardwareIdentifier(),
            systemName: device.systemName,
            systemVersion: device.systemVersion,
            processorCount: proc.processorCount,
            physicalMemoryGB: ramGB,
            totalDiskGB: totalGB,
            freeDiskGB: freeGB,
            batteryLevelPercent: batteryPct,
            batteryStateLabel: stateLabel,
            lowPowerMode: proc.isLowPowerModeEnabled,
            uptimeHours: proc.systemUptime / 3600.0,
            localInterfaces: listLocalInterfaces()
        )
    }

    public static func diskSpaceGB() -> (total: Double, free: Double) {
        let url = URL(fileURLWithPath: NSHomeDirectory())
        do {
            let values = try url.resourceValues(forKeys: [.volumeTotalCapacityKey, .volumeAvailableCapacityForImportantUsageKey, .volumeAvailableCapacityKey])
            let total = Double(values.volumeTotalCapacity ?? 0) / 1_000_000_000.0
            let freeBytes = values.volumeAvailableCapacityForImportantUsage ?? Int64(values.volumeAvailableCapacity ?? 0)
            let free = Double(freeBytes) / 1_000_000_000.0
            return (total, free)
        } catch {
            return (0, 0)
        }
    }

    public static func hardwareIdentifier() -> String {
        var sysinfo = utsname()
        uname(&sysinfo)
        return withUnsafePointer(to: &sysinfo.machine) {
            $0.withMemoryRebound(to: CChar.self, capacity: 1) {
                String(cString: $0)
            }
        }
    }

    public static func listLocalInterfaces() -> [NetworkInterfaceInfo] {
        var infos: [NetworkInterfaceInfo] = []
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let first = ifaddr else { return infos }
        defer { freeifaddrs(ifaddr) }

        var ptr: UnsafeMutablePointer<ifaddrs>? = first
        while let current = ptr {
            let addr = current.pointee.ifa_addr
            if let addr, addr.pointee.sa_family == UInt8(AF_INET) || addr.pointee.sa_family == UInt8(AF_INET6) {
                let name = String(cString: current.pointee.ifa_name)
                if name != "lo0" {
                    var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                    let len = socklen_t(addr.pointee.sa_len)
                    if getnameinfo(addr, len, &hostname, socklen_t(hostname.count), nil, 0, NI_NUMERICHOST) == 0 {
                        let ip = String(cString: hostname)
                        let fam = addr.pointee.sa_family == UInt8(AF_INET) ? "IPv4" : "IPv6"
                        infos.append(NetworkInterfaceInfo(name: name, address: ip, family: fam))
                    }
                }
            }
            ptr = current.pointee.ifa_next
        }
        return infos
    }

    /// Optional manual DNS lookup (clearly labeled network-required when invoked by user).
    public static func resolveDNS(host: String) async -> (addresses: [String], elapsedMS: Double, error: String?) {
        let start = CFAbsoluteTimeGetCurrent()
        let trimmed = host.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return ([], 0, "Enter a hostname.") }

        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                var hints = addrinfo()
                hints.ai_family = AF_UNSPEC
                hints.ai_socktype = SOCK_STREAM
                var res: UnsafeMutablePointer<addrinfo>?
                let rc = getaddrinfo(trimmed, nil, &hints, &res)
                let elapsed = (CFAbsoluteTimeGetCurrent() - start) * 1000.0
                if rc != 0 {
                    continuation.resume(returning: ([], elapsed, String(cString: gai_strerror(rc))))
                    return
                }
                defer { freeaddrinfo(res) }
                var results: [String] = []
                var ptr = res
                while let info = ptr {
                    var buf = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                    if getnameinfo(info.pointee.ai_addr, info.pointee.ai_addrlen, &buf, socklen_t(buf.count), nil, 0, NI_NUMERICHOST) == 0 {
                        let ip = String(cString: buf)
                        if !results.contains(ip) { results.append(ip) }
                    }
                    ptr = info.pointee.ai_next
                }
                continuation.resume(returning: (results, elapsed, nil))
            }
        }
    }
}
