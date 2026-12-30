import SwiftUI
import SwiftData

public enum DiagRadioTab: String, CaseIterable, Identifiable {
    case diagnostics = "Diagnostics"
    case radio = "Radio Lab"
    public var id: String { rawValue }
}

public struct DiagnosticsRadioView: View {
    @EnvironmentObject private var appState: OMNIOSAppState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DomainLogRecord.timestamp, order: .reverse) private var logs: [DomainLogRecord]

    @State private var tab: DiagRadioTab
    @State private var snapshot: DeviceTelemetrySnapshot? = nil
    @State private var dnsHost = "example.com"
    @State private var dnsResult = ""

    // Radio
    @State private var freqMHz: Double = 146.52
    @State private var linkDistKM: Double = 10
    @State private var vswr: Double = 1.5
    @State private var qsoCall = ""
    @State private var qsoNotes = ""

    public init(initialTab: DiagRadioTab = .diagnostics) {
        self._tab = State(initialValue: initialTab)
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Diagnostics & Radio Lab",
                    subtitle: "Live device/storage/network telemetry, optional DNS probe, RF antenna/FSPL/VSWR calculators & QSO logs.",
                    icon: "antenna.radiowaves.left.and.right",
                    personality: DivisionSector.developer.personality,
                    provenance: tab == .diagnostics ? .live : .calculated,
                    divisionLabel: "DIV 15 · 16"
                )
                OMNIOSSegmentedControl(items: DiagRadioTab.allCases, selection: $tab, accent: OMNIOSColors.cyan) { $0.rawValue }
                if tab == .diagnostics { diagnosticsSection } else { radioSection }
                Spacer(minLength: 36)
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
        .onAppear { snapshot = DiagnosticsService.snapshot() }
    }

    private var diagnosticsSection: some View {
        VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.cyan) {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("Device & OS Telemetry", eyebrow: "Live OS APIs")
                    if let snapshot {
                        OMNIOSDataTable(
                            headers: ["Metric", "Value"],
                            rows: [
                                ["Model ID", snapshot.deviceModel],
                                ["System", "\(snapshot.systemName) \(snapshot.systemVersion)"],
                                ["CPU Cores", "\(snapshot.processorCount)"],
                                ["RAM", String(format: "%.2f GB", snapshot.physicalMemoryGB)],
                                ["Storage Free", String(format: "%.2f / %.2f GB", snapshot.freeDiskGB, snapshot.totalDiskGB)],
                                ["Battery", snapshot.batteryLevelPercent.map { "\($0)% (\(snapshot.batteryStateLabel))" } ?? "Unavailable (Simulator)"],
                                ["Low Power", snapshot.lowPowerMode ? "Enabled" : "Off"],
                                ["Uptime", String(format: "%.1f hrs", snapshot.uptimeHours)],
                                ["Link Status", appState.networkMonitor.interfaceSummary]
                            ],
                            accent: OMNIOSColors.cyan
                        )
                    } else {
                        OMNIOSLoadingView("Reading device telemetry...")
                    }
                    OMNIOSButton("Refresh Telemetry", icon: "arrow.clockwise", compact: true) {
                        snapshot = DiagnosticsService.snapshot()
                    }
                }
            }
            if let snapshot, !snapshot.localInterfaces.isEmpty {
                OMNIOSCard {
                    OMNIOSSectionHeader("Local Network Interfaces")
                    OMNIOSDataTable(
                        headers: ["IF", "Family", "Address"],
                        rows: snapshot.localInterfaces.map { [$0.name, $0.family, $0.address] },
                        accent: OMNIOSColors.accent
                    )
                }
            }
            OMNIOSCard {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("Optional Manual DNS Lookup", eyebrow: "Requires Network")
                    HStack {
                        TextField("Hostname", text: $dnsHost).autocorrectionDisabled().textInputAutocapitalization(.never).textFieldStyle(.roundedBorder)
                        OMNIOSButton("Resolve", compact: true) {
                            Task {
                                let res = await DiagnosticsService.resolveDNS(host: dnsHost)
                                if let err = res.error { dnsResult = "Error: \(err)" }
                                else { dnsResult = String(format: "%.1f ms → %@", res.elapsedMS, res.addresses.joined(separator: ", ")) }
                            }
                        }
                    }
                    if !dnsResult.isEmpty { Text(dnsResult).font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.cyan) }
                }
            }
        }
    }

    private var radioSection: some View {
        let wl = RFMath.wavelengthMeters(freqMHz: freqMHz)
        let dipole = RFMath.halfWaveDipoleFeet(freqMHz: freqMHz)
        let fspl = RFMath.freeSpacePathLossDB(distanceKM: linkDistKM, freqMHz: freqMHz)
        let rl = RFMath.vswrToReturnLossDB(vswr)
        let fresnel = RFMath.fresnelRadiusMeters(distanceKM: linkDistKM, freqGHz: max(0.001, freqMHz / 1000.0))

        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.amber) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("RF & Antenna Calculator", eyebrow: "No TX Capability")
                    OMNIOSSliderRow("Frequency", value: $freqMHz, in: 1.8...2400, step: 0.5, format: "%.2f", unit: " MHz", accent: OMNIOSColors.amber)
                    OMNIOSSliderRow("Path Distance", value: $linkDistKM, in: 0.5...200, step: 0.5, format: "%.1f", unit: " km", accent: OMNIOSColors.amber)
                    OMNIOSSliderRow("VSWR", value: $vswr, in: 1.0...10.0, step: 0.1, format: "%.1f", unit: ":1", accent: OMNIOSColors.amber)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        OMNIOSMetricTile(label: "Wavelength", value: String(format: "%.3f m", wl), accent: OMNIOSColors.amber)
                        OMNIOSMetricTile(label: "½-Wave Dipole", value: String(format: "%.2f ft", dipole), detail: String(format: "Each leg %.2f ft", dipole / 2), accent: OMNIOSColors.cyan)
                        OMNIOSMetricTile(label: "FSPL", value: String(format: "%.1f dB", fspl), detail: String(format: "Fresnel %.1fm", fresnel), accent: OMNIOSColors.violet)
                        OMNIOSMetricTile(label: "Return Loss", value: rl.isFinite ? String(format: "%.1f dB", rl) : "∞", accent: OMNIOSColors.accent)
                    }
                }
            }
            OMNIOSCard {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("QSO Logbook")
                    HStack {
                        TextField("Callsign", text: $qsoCall).textFieldStyle(.roundedBorder)
                        TextField("Signal / notes", text: $qsoNotes).textFieldStyle(.roundedBorder)
                        OMNIOSButton("Log", compact: true) {
                            guard !qsoCall.isEmpty else { return }
                            modelContext.insert(DomainLogRecord(domain: "RadioQSO", title: qsoCall.uppercased(), subtitle: qsoNotes, numericValue: freqMHz, unit: "MHz"))
                            qsoCall = ""; qsoNotes = ""
                            try? modelContext.save()
                        }
                    }
                    ForEach(logs.filter { $0.domain == "RadioQSO" }) { l in
                        Text("\(l.title) · \(String(format: "%.2f MHz", l.numericValue)) · \(l.subtitle)").font(OMNIOSTypography.codeSmall)
                    }
                }
            }
            OMNIOSCard {
                OMNIOSSectionHeader("NOAA Weather Radio & Ham Bands")
                OMNIOSDataTable(headers: ["Ch", "MHz"], rows: ReferenceLibrary.noaaWeatherRadioChannels.map { [$0.channel, $0.freqMHz] }, accent: OMNIOSColors.cyan)
                OMNIOSDataTable(headers: ["Band", "Range", "Notes"], rows: ReferenceLibrary.amateurBands.map { [$0.band, $0.freq, $0.modeNote] }, accent: OMNIOSColors.amber)
            }
        }
    }
}
