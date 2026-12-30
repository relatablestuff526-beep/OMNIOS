import SwiftUI
import SwiftData

public struct ReportingStudioView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var tasks: [TaskRecord]
    @Query private var txs: [TransactionRecord]
    @Query private var inventory: [InventoryItemRecord]
    @Query private var obs: [WeatherObservationRecord]

    @State private var dataset = "Tasks"
    @State private var statusNote: String? = nil

    public init() {}

    private var tableData: (headers: [String], rows: [[String]]) {
        switch dataset {
        case "Finance":
            return (["Date", "Title", "Category", "Amount"], txs.map { [$0.date.formatted(date: .numeric, time: .omitted), $0.title, $0.category, String(format: "%.2f", $0.amount)] })
        case "Inventory":
            return (["Domain", "Name", "SKU", "Qty", "Cost"], inventory.map { [$0.domain, $0.name, $0.skuOrSerial, "\($0.quantity)", String(format: "%.2f", $0.unitCost)] })
        case "Weather":
            return (["Time", "Station", "TempC", "RH%", "hPa"], obs.map { [$0.observedAt.ISO8601Format(), $0.stationName, String(format: "%.1f", $0.temperatureC), String(format: "%.0f", $0.humidityPercent), String(format: "%.1f", $0.pressureHPa)] })
        default:
            return (["Title", "Status", "Priority", "Recurrence"], tasks.map { [$0.title, $0.status, "P\($0.priority)", $0.recurrenceRule] })
        }
    }

    public var body: some View {
        let data = tableData
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Universal Reporting Engine",
                    subtitle: "Export real local datasets as styled PDF, CSV, JSON, or native OpenXML XLSX spreadsheets.",
                    icon: "doc.richtext.fill",
                    personality: DivisionSector.intelligence.personality,
                    provenance: .calculated,
                    divisionLabel: "DIV 57"
                )
                Picker("Dataset", selection: $dataset) {
                    ForEach(["Tasks", "Finance", "Inventory", "Weather"], id: \.self) { Text($0) }
                }.pickerStyle(.segmented)

                OMNIOSCard {
                    OMNIOSSectionHeader("Preview (\(data.rows.count) rows)")
                    if data.rows.isEmpty {
                        Text("No records in \(dataset) yet. Reports use real data only — zero fabricated rows.").font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textTertiary)
                    } else {
                        OMNIOSDataTable(headers: data.headers, rows: Array(data.rows.prefix(15)), accent: OMNIOSColors.accent)
                    }
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    OMNIOSButton("Export PDF", icon: "doc.richtext") {
                        let pdf = ReportingEngine.makePDF(title: "OMNIOS \(dataset) Report", subtitle: "Generated offline · \(data.rows.count) rows", headers: data.headers, rows: data.rows)
                        save(pdf, name: "omnios-\(dataset.lowercased()).pdf")
                    }
                    OMNIOSButton("Export XLSX", icon: "tablecells.fill", accent: OMNIOSColors.cyan) {
                        let xlsx = ReportingEngine.makeXLSX(sheetName: dataset, headers: data.headers, rows: data.rows)
                        save(xlsx, name: "omnios-\(dataset.lowercased()).xlsx")
                    }
                    OMNIOSButton("Export CSV", icon: "list.bullet", kind: .secondary) {
                        let csv = ReportingEngine.makeCSV(headers: data.headers, rows: data.rows)
                        save(Data(csv.utf8), name: "omnios-\(dataset.lowercased()).csv")
                    }
                    OMNIOSButton("Export JSON", icon: "curlybraces", kind: .secondary) {
                        let json = ReportingEngine.makeJSON(headers: data.headers, rows: data.rows)
                        save(Data(json.utf8), name: "omnios-\(dataset.lowercased()).json")
                    }
                }
                if let statusNote {
                    OMNIOSStatusPill(statusNote, color: OMNIOSColors.accent, icon: "checkmark.circle.fill")
                }
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }

    private func save(_ data: Data, name: String) {
        if let url = try? FileManagerService.writeData(data, named: name) {
            statusNote = "Saved to Files/OMNIOSExports/\(url.lastPathComponent)"
            OMNIOSPersistence.logActivity(in: modelContext, moduleId: "div57.reporting", title: "Report exported", detail: url.lastPathComponent, icon: "doc.richtext")
        }
    }
}
