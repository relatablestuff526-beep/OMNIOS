import SwiftUI
import SwiftData

public enum OpsDomainKind: String {
    case travel = "Travel"
    case home = "Household"
    case automotive = "Automotive"
    case engineering = "Engineering"
    case legal = "Legal"
    case agriculture = "Agriculture"
    case assets = "Assets"
    case transport = "Transport"
    case events = "Events"
    case archive = "Archive"

    var icon: String {
        switch self {
        case .travel: "airplane.departure"
        case .home: "house.fill"
        case .automotive: "car.fill"
        case .engineering: "hammer.fill"
        case .legal: "scale.3d"
        case .agriculture: "leaf.fill"
        case .assets: "wrench.and.screwdriver.fill"
        case .transport: "tram.fill"
        case .events: "ticket.fill"
        case .archive: "archivebox.fill"
        }
    }

    var subtitle: String {
        switch self {
        case .travel: "Itineraries, packing lists, trip logs & budgets."
        case .home: "Appliances, maintenance logs, warranties & chores."
        case .automotive: "Fuel/MPG tracker, service records, tires & VIN notes."
        case .engineering: "Concrete volume, board-feet & AWG voltage drop."
        case .legal: "Case notes, contracts, deadlines & evidence logs (not legal advice)."
        case .agriculture: "Crop logs, rainfall, irrigation volume & fertilizer ratios."
        case .assets: "Serial register & straight-line depreciation schedules."
        case .transport: "Mileage, ETA/cost math & EV vs ICE comparison."
        case .events: "Event logs, guest budgets & scannable QR check-in codes."
        case .archive: "Long-term searchable archive with SHA-256 checksums."
        }
    }

    var divLabel: String {
        switch self {
        case .travel: "DIV 12"
        case .home: "DIV 13"
        case .automotive: "DIV 21"
        case .engineering: "DIV 23"
        case .legal: "DIV 26"
        case .agriculture: "DIV 27"
        case .assets: "DIV 30"
        case .transport: "DIV 47"
        case .events: "DIV 48"
        case .archive: "DIV 50"
        }
    }
}

public struct OperationsDomainView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DomainLogRecord.timestamp, order: .reverse) private var allLogs: [DomainLogRecord]

    public let kind: OpsDomainKind
    @State private var entryTitle = ""
    @State private var entryDetail = ""
    @State private var entryValue = ""

    // Domain calculator states
    @State private var paramA: Double = 10
    @State private var paramB: Double = 12
    @State private var paramC: Double = 4
    @State private var qrPayload = "OMNIOS-EVENT-PASS-001"

    public init(kind: OpsDomainKind) {
        self.kind = kind
    }

    private var logs: [DomainLogRecord] { allLogs.filter { $0.domain == kind.rawValue } }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: kind.rawValue + " Command",
                    subtitle: kind.subtitle,
                    icon: kind.icon,
                    personality: DivisionSector.operations.personality,
                    provenance: .userEntered,
                    divisionLabel: kind.divLabel
                )
                if kind == .legal {
                    DisclaimerBanner(text: "Document & deadline organizer only — OMNIOS does NOT provide legal advice.", accent: OMNIOSColors.amber)
                }

                calculatorPanel

                OMNIOSCard {
                    VStack(spacing: 8) {
                        OMNIOSSectionHeader("Log \(kind.rawValue) Record")
                        TextField("Title / label", text: $entryTitle).textFieldStyle(.roundedBorder)
                        TextField("Details / notes", text: $entryDetail).textFieldStyle(.roundedBorder)
                        TextField("Numeric value (cost, miles, inches, qty...)", text: $entryValue).keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
                        OMNIOSButton("Save Record", icon: "plus.circle.fill") {
                            guard !entryTitle.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                            let hashNote = kind == .archive || kind == .legal
                                ? "SHA256:\(CryptoEngine.hashHex(Data((entryTitle + entryDetail).utf8)).prefix(16))"
                                : ""
                            let sub = [entryDetail, hashNote].filter { !$0.isEmpty }.joined(separator: " · ")
                            modelContext.insert(DomainLogRecord(domain: kind.rawValue, title: entryTitle, subtitle: sub, numericValue: Double(entryValue) ?? 0))
                            entryTitle = ""; entryDetail = ""; entryValue = ""
                            try? modelContext.save()
                        }
                    }
                }

                if logs.isEmpty {
                    OMNIOSEmptyState(icon: kind.icon, title: "No \(kind.rawValue) Entries", message: "Records added above persist locally on your device.")
                } else {
                    ForEach(logs) { item in
                        OMNIOSCard(padding: 12) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.title).font(OMNIOSTypography.headline)
                                    if !item.subtitle.isEmpty {
                                        Text(item.subtitle).font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textSecondary)
                                    }
                                    Text(item.timestamp.formatted(date: .abbreviated, time: .shortened)).font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.textTertiary)
                                }
                                Spacer()
                                if item.numericValue != 0 {
                                    Text(String(format: "%.2f", item.numericValue)).font(OMNIOSTypography.metricSmall).foregroundStyle(OMNIOSColors.accent)
                                }
                                Button("Del", role: .destructive) { modelContext.delete(item); try? modelContext.save() }.font(.caption)
                            }
                        }
                    }
                }
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }

    @ViewBuilder
    private var calculatorPanel: some View {
        switch kind {
        case .engineering:
            let cuFt = paramA * paramB * (paramC / 12.0)
            let cuYd = cuFt / 27.0
            let bags80 = ceil(cuFt / 0.6)
            OMNIOSCard(accent: OMNIOSColors.cyan) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Concrete Slab Calculator")
                    OMNIOSSliderRow("Length", value: $paramA, in: 1...100, format: "%.0f", unit: " ft", accent: OMNIOSColors.cyan)
                    OMNIOSSliderRow("Width", value: $paramB, in: 1...100, format: "%.0f", unit: " ft", accent: OMNIOSColors.cyan)
                    OMNIOSSliderRow("Thickness", value: $paramC, in: 2...24, format: "%.0f", unit: " in", accent: OMNIOSColors.cyan)
                    HStack(spacing: 8) {
                        OMNIOSMetricTile(label: "Cubic Yards", value: String(format: "%.2f yd³", cuYd), accent: OMNIOSColors.cyan)
                        OMNIOSMetricTile(label: "80lb Bags", value: "\(Int(bags80))", accent: OMNIOSColors.accent)
                    }
                    OMNIOSDataTable(headers: ["AWG", "Ω/1000ft", "Typical"], rows: ReferenceLibrary.awgTable.map { [$0.awg, String(format: "%.3f", $0.ohmsPer1000Ft), $0.ampacityNote] }, accent: OMNIOSColors.amber)
                }
            }
        case .assets:
            let schedule = FinanceMath.straightLineDepreciation(cost: paramA * 1000, salvage: paramB * 100, lifeYears: max(1, Int(paramC)))
            OMNIOSCard(accent: OMNIOSColors.amber) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Straight-Line Depreciation")
                    OMNIOSSliderRow("Cost (×$1000)", value: $paramA, in: 1...100, step: 1, format: "%.0f", unit: "k $", accent: OMNIOSColors.amber)
                    OMNIOSSliderRow("Salvage (×$100)", value: $paramB, in: 0...50, step: 1, format: "%.0f", unit: "00 $", accent: OMNIOSColors.amber)
                    OMNIOSSliderRow("Life (years)", value: $paramC, in: 2...15, step: 1, format: "%.0f", unit: " yr", accent: OMNIOSColors.amber)
                    OMNIOSDataTable(headers: ["Year", "Expense", "Book Value"], rows: schedule.map { ["Yr \($0.year)", String(format: "$%.0f", $0.expense), String(format: "$%.0f", $0.bookValue)] }, accent: OMNIOSColors.amber)
                }
            }
        case .automotive, .transport:
            let mpg = paramB > 0 ? (paramA * 25.0) / paramB : 0
            let tripCost = mpg > 0 ? ((paramA * 10.0) / mpg) * paramC : 0
            OMNIOSCard(accent: OMNIOSColors.accent) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Fuel Economy & Trip Cost Estimator")
                    OMNIOSSliderRow("Miles (×25)", value: $paramA, in: 1...40, step: 1, format: "%.0f", unit: "", accent: OMNIOSColors.accent)
                    OMNIOSSliderRow("Gallons Used", value: $paramB, in: 1...40, step: 0.5, format: "%.1f", unit: " gal", accent: OMNIOSColors.accent)
                    OMNIOSSliderRow("Fuel Price", value: $paramC, in: 1.5...8.0, step: 0.1, format: "%.2f", unit: " $/gal", accent: OMNIOSColors.accent)
                    HStack(spacing: 8) {
                        OMNIOSMetricTile(label: "Computed MPG", value: String(format: "%.1f", mpg), accent: OMNIOSColors.accent)
                        OMNIOSMetricTile(label: "Per 100mi Cost", value: String(format: "$%.2f", mpg > 0 ? (100 / mpg) * paramC : 0), detail: "Base trip $\(Int(tripCost))", accent: OMNIOSColors.cyan)
                    }
                }
            }
        case .agriculture:
            let galNeeded = paramA * paramB * 0.623 * (paramC / 10.0)
            OMNIOSCard(accent: OMNIOSColors.accent) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Irrigation Water Volume")
                    OMNIOSSliderRow("Bed Length", value: $paramA, in: 2...100, format: "%.0f", unit: " ft")
                    OMNIOSSliderRow("Bed Width", value: $paramB, in: 2...50, format: "%.0f", unit: " ft")
                    OMNIOSSliderRow("Depth (×0.1 in)", value: $paramC, in: 1...20, format: "%.0f", unit: "")
                    OMNIOSMetricTile(label: "Volume Required", value: String(format: "%.1f gal", galNeeded), accent: OMNIOSColors.cyan)
                }
            }
        case .events:
            OMNIOSCard(accent: OMNIOSColors.indigo) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("QR Check-In Pass Generator")
                    TextField("Pass / Guest ID", text: $qrPayload).textFieldStyle(.roundedBorder)
                    if let img = BarcodeEngine.generateQR(from: qrPayload, scale: 6) {
                        Image(uiImage: img).interpolation(.none).resizable().scaledToFit().frame(width: 150, height: 150)
                            .padding(8).background(Color.white, in: RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        default:
            EmptyView()
        }
    }
}
