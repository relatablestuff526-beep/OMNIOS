import SwiftUI
import SwiftData
import AVFoundation

public enum ExpansionKind: String {
    case maritime = "Maritime & Boating"
    case outdoor = "Outdoor, Camping & Fishing"
    case pets = "Pet Management"
    case career = "Career & Resume Builder"
    case energy = "Energy & Solar Engineering"
    case mechanical = "Mechanical & Civil Utilities"
    case dbNetAdmin = "DB & Network Admin"
    case accessibility = "Accessibility & Assistive Lab"

    var divLabel: String {
        switch self {
        case .maritime: "EXPANSION · DIV 61"
        case .outdoor: "EXPANSION · DIV 62"
        case .pets: "EXPANSION · DIV 63"
        case .career: "EXPANSION · DIV 64"
        case .energy: "EXPANSION · DIV 65"
        case .mechanical: "EXPANSION · DIV 66"
        case .dbNetAdmin: "EXPANSION · DIV 67"
        case .accessibility: "EXPANSION · DIV 68"
        }
    }

    var icon: String {
        switch self {
        case .maritime: "ferry.fill"
        case .outdoor: "tent.fill"
        case .pets: "pawprint.fill"
        case .career: "person.badge.shield.checkmark.fill"
        case .energy: "sun.max.trianglebadge.exclamationmark.fill"
        case .mechanical: "gearshape.fill"
        case .dbNetAdmin: "server.rack"
        case .accessibility: "accessibility"
        }
    }
}

public struct ExpansionDivisionView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DomainLogRecord.timestamp, order: .reverse) private var allLogs: [DomainLogRecord]

    public let kind: ExpansionKind
    @State private var p1: Double = 12
    @State private var p2: Double = 8
    @State private var p3: Double = 4
    @State private var logTitle = ""
    @State private var logNote = ""
    @State private var cidrInput = "192.168.10.42/24"
    @State private var chmodOwner = 7
    @State private var chmodGroup = 5
    @State private var chmodOther = 5
    @State private var morseInput = "OMNIOS"
    @State private var resumeName = "Your Name"
    @State private var resumeRole = "Senior Systems Engineer"
    @State private var resumeBody = "Summary:\nBuilt offline-first systems.\n\nExperience:\n- Lead Architect..."
    @State private var exportStatus: String? = nil
    @State private var magText = "Emergency Contact / High Contrast Card"

    public init(kind: ExpansionKind) {
        self.kind = kind
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: kind.rawValue,
                    subtitle: "OMNIOS unlimited-expansion native division built on shared Core engines.",
                    icon: kind.icon,
                    personality: DivisionSector.expansion.personality,
                    provenance: .calculated,
                    divisionLabel: kind.divLabel
                )
                content
                if let exportStatus {
                    OMNIOSStatusPill(exportStatus, color: OMNIOSColors.accent, icon: "checkmark.circle.fill")
                }
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch kind {
        case .maritime:
            let etaHr = p2 > 0 ? p1 / p2 : 0
            let tideRange = p3
            OMNIOSCard(accent: OMNIOSColors.cyan) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Nautical ETA & Rule-of-Twelfths Tide")
                    OMNIOSSliderRow("Distance", value: $p1, in: 1...300, format: "%.0f", unit: " NM", accent: OMNIOSColors.cyan)
                    OMNIOSSliderRow("Speed", value: $p2, in: 1...40, step: 0.5, format: "%.1f", unit: " kt", accent: OMNIOSColors.cyan)
                    OMNIOSSliderRow("Tide Range", value: $p3, in: 0.5...20, step: 0.5, format: "%.1f", unit: " ft", accent: OMNIOSColors.teal)
                    HStack(spacing: 8) {
                        OMNIOSMetricTile(label: "ETA", value: String(format: "%.2f hr", etaHr), accent: OMNIOSColors.cyan)
                        OMNIOSMetricTile(label: "Hr 3 Flow", value: String(format: "%.2f ft", tideRange * 3.0 / 12.0), detail: "1-2-3-3-2-1 rule", accent: OMNIOSColors.teal)
                    }
                    if let ref = ReferenceLibrary.articles.first(where: { $0.id == "kb.colreg" }) {
                        Text(ref.content).font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.textSecondary)
                    }
                }
            }
        case .outdoor:
            // Naismith's rule: 5 km/h + 1 hr per 600m ascent
            let hikeHours = (p1 / 5.0) + ((p2 * 100.0) / 600.0)
            let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 172
            let sun = GeodesicMath.approxSunriseSunsetUTC(dayOfYear: dayOfYear, lat: 42.33, lon: -83.05)
            OMNIOSCard(accent: OMNIOSColors.accent) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Naismith Hike Time & Solar Approx")
                    OMNIOSSliderRow("Trail Distance", value: $p1, in: 1...50, format: "%.0f", unit: " km")
                    OMNIOSSliderRow("Elevation Gain (×100m)", value: $p2, in: 0...30, step: 1, format: "%.0f", unit: "")
                    OMNIOSMetricTile(label: "Est. Hike Time", value: String(format: "%.1f hr", hikeHours), accent: OMNIOSColors.accent)
                    if let s = sun {
                        Text(String(format: "Approx 42.3°N UTC Rise %.2fh / Set %.2fh (today)", s.sunriseHourUTC, s.sunsetHourUTC))
                            .font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.amber)
                    }
                }
            }
        case .pets:
            let logs = allLogs.filter { $0.domain == "Pet" }
            OMNIOSCard(accent: OMNIOSColors.amber) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Pet Care & Vet Logbook")
                    TextField("Pet / Event title", text: $logTitle).textFieldStyle(.roundedBorder)
                    TextField("Vaccine, feeding, or weight notes", text: $logNote).textFieldStyle(.roundedBorder)
                    OMNIOSButton("Log Entry", compact: true, accent: OMNIOSColors.amber) {
                        guard !logTitle.isEmpty else { return }
                        modelContext.insert(DomainLogRecord(domain: "Pet", title: logTitle, subtitle: logNote))
                        logTitle = ""; logNote = ""
                        try? modelContext.save()
                    }
                    ForEach(logs) { l in Text("• \(l.title): \(l.subtitle)").font(OMNIOSTypography.caption) }
                }
            }
        case .career:
            OMNIOSCard(accent: OMNIOSColors.indigo) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Offline PDF Resume Builder")
                    TextField("Full Name", text: $resumeName).textFieldStyle(.roundedBorder)
                    TextField("Target Title", text: $resumeRole).textFieldStyle(.roundedBorder)
                    TextField("Resume Sections", text: $resumeBody, axis: .vertical).lineLimit(5...10).textFieldStyle(.roundedBorder)
                    OMNIOSButton("Export Resume PDF", icon: "doc.richtext.fill", accent: OMNIOSColors.indigo) {
                        let pdf = PDFEngine.createTextPDF(title: resumeName, subtitle: resumeRole, body: resumeBody, footer: "OMNIOS Offline Resume Builder")
                        if let url = try? FileManagerService.writeData(pdf, named: "resume.pdf") {
                            exportStatus = "Saved \(url.lastPathComponent)"
                        }
                    }
                }
            }
        case .energy:
            let dailyWh = p1 * 1000.0
            let panelW = (dailyWh / max(1.0, p2)) / 0.78
            let bankAh48 = (dailyWh * p3) / (48.0 * 0.80)
            OMNIOSCard(accent: OMNIOSColors.amber) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Solar Array & 48V LiFePO4 Bank Sizing")
                    OMNIOSSliderRow("Daily Load", value: $p1, in: 1...40, step: 0.5, format: "%.1f", unit: " kWh", accent: OMNIOSColors.amber)
                    OMNIOSSliderRow("Peak Sun Hours", value: $p2, in: 1...8, step: 0.5, format: "%.1f", unit: " hr", accent: OMNIOSColors.amber)
                    OMNIOSSliderRow("Autonomy Days", value: $p3, in: 1...7, step: 1, format: "%.0f", unit: " d", accent: OMNIOSColors.amber)
                    HStack(spacing: 8) {
                        OMNIOSMetricTile(label: "Solar Array", value: String(format: "%.0f W", panelW), detail: "78% derated", accent: OMNIOSColors.amber)
                        OMNIOSMetricTile(label: "48V Bank", value: String(format: "%.0f Ah", bankAh48), detail: "80% DoD", accent: OMNIOSColors.accent)
                    }
                }
            }
        case .mechanical:
            let maxMoment = (p1 * p2) / 4.0 // point load centered PL/4
            let gearRatio = p2 / max(1, p1)
            let gradePct = (p3 / max(1, p2)) * 100
            OMNIOSCard(accent: OMNIOSColors.cyan) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Beam Moment, Gear Ratio & Slope/Grade")
                    OMNIOSSliderRow("Force / Teeth A (×100)", value: $p1, in: 1...100, format: "%.0f", unit: "")
                    OMNIOSSliderRow("Span / Teeth B", value: $p2, in: 1...100, format: "%.0f", unit: "")
                    OMNIOSSliderRow("Rise", value: $p3, in: 0...40, step: 0.5, format: "%.1f", unit: " ft")
                    OMNIOSDataTable(headers: ["Metric", "Result"], rows: [
                        ["Max Beam Moment (PL/4)", String(format: "%.1f N·m (at 100x force)", maxMoment * 100)],
                        ["Gear Ratio (B/A)", String(format: "%.2f : 1", gearRatio)],
                        ["Slope / Grade", String(format: "%.1f%% (%.1f°)", gradePct, atan(p3 / max(1, p2)) * 180 / .pi)]
                    ], accent: OMNIOSColors.cyan)
                }
            }
        case .dbNetAdmin:
            let info = NetworkAdminMath.calculateCIDR(cidrInput)
            OMNIOSCard(accent: OMNIOSColors.cyan) {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("IPv4 CIDR Subnet Calculator")
                    TextField("e.g. 10.0.0.0/16", text: $cidrInput).font(OMNIOSTypography.code).textFieldStyle(.roundedBorder)
                    if let i = info {
                        OMNIOSDataTable(headers: ["Field", "Value"], rows: [
                            ["CIDR", i.cidr], ["Network", i.networkAddress], ["Broadcast", i.broadcastAddress],
                            ["Netmask", i.netmask], ["Wildcard", i.wildcard],
                            ["Hosts Range", "\(i.firstHost) – \(i.lastHost)"], ["Usable Hosts", "\(i.usableHosts)"]
                        ], accent: OMNIOSColors.cyan)
                    } else { OMNIOSErrorBanner("Invalid IPv4 CIDR notation.") }
                    OMNIOSDivider()
                    OMNIOSSectionHeader("Unix chmod Builder")
                    Stepper("Owner: \(chmodOwner) (\(rwx(chmodOwner)))", value: $chmodOwner, in: 0...7)
                    Stepper("Group: \(chmodGroup) (\(rwx(chmodGroup)))", value: $chmodGroup, in: 0...7)
                    Stepper("Other: \(chmodOther) (\(rwx(chmodOther)))", value: $chmodOther, in: 0...7)
                    Text("chmod \(chmodOwner)\(chmodGroup)\(chmodOther)  →  \(rwx(chmodOwner))\(rwx(chmodGroup))\(rwx(chmodOther))")
                        .font(OMNIOSTypography.metricSmall).foregroundStyle(OMNIOSColors.accent)
                }
            }
            OMNIOSCard {
                OMNIOSSectionHeader("Common TCP/UDP Ports")
                OMNIOSDataTable(headers: ["Port", "Proto", "Service"], rows: ReferenceLibrary.commonPorts.map { [$0.port, $0.proto, $0.service] }, accent: OMNIOSColors.violet)
            }
        case .accessibility:
            let morse = morseInput.uppercased().compactMap { ReferenceLibrary.morseCode[$0] }.joined(separator: " ")
            OMNIOSCard(accent: OMNIOSColors.accent) {
                VStack(alignment: .leading, spacing: 10) {
                    OMNIOSSectionHeader("Morse Code Encoder & Large-Print Card")
                    TextField("Text to encode", text: $morseInput).textFieldStyle(.roundedBorder)
                    Text(morse).font(.system(size: 24, weight: .bold, design: .monospaced)).foregroundStyle(OMNIOSColors.accent)
                    OMNIOSDivider()
                    TextField("High-contrast display text", text: $magText).textFieldStyle(.roundedBorder)
                    Text(magText)
                        .font(.system(size: 32, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color.black)
                        .padding(16)
                        .frame(maxWidth: .infinity)
                        .background(Color.yellow, in: RoundedRectangle(cornerRadius: 12))
                    HStack(spacing: 8) {
                        OMNIOSButton("Light Haptic", compact: true) { OMNIOSHaptics.impact(.light) }
                        OMNIOSButton("Heavy Haptic", kind: .secondary, compact: true) { OMNIOSHaptics.impact(.heavy) }
                    }
                }
            }
        }
    }

    private func rwx(_ n: Int) -> String {
        "\((n & 4) != 0 ? "r" : "-")\((n & 2) != 0 ? "w" : "-")\((n & 1) != 0 ? "x" : "-")"
    }
}
