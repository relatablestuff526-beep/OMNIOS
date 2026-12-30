import SwiftUI
import SwiftData

public struct CustomModuleBuilderView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CustomModuleSchemaRecord.createdAt, order: .reverse) private var schemas: [CustomModuleSchemaRecord]
    @Query(sort: \CustomModuleEntryRecord.createdAt, order: .reverse) private var entries: [CustomModuleEntryRecord]

    @State private var modName = ""
    @State private var modSummary = ""
    @State private var fieldCSV = "Status,Value,Notes"
    @State private var activeSchema: CustomModuleSchemaRecord? = nil
    @State private var entryTitle = ""
    @State private var fieldValues: [String: String] = [:]

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Custom Module Builder",
                    subtitle: "Define your own offline OMNIOS record types with dynamic fields, forms, lists & SwiftData persistence.",
                    icon: "plus.square.dashed",
                    personality: DivisionSector.intelligence.personality,
                    provenance: .userEntered,
                    divisionLabel: "DIV 60"
                )
                OMNIOSCard(accent: OMNIOSColors.accent) {
                    VStack(spacing: 8) {
                        OMNIOSSectionHeader("Design New Module Schema")
                        TextField("Module name (e.g. Watch Collection)", text: $modName).textFieldStyle(.roundedBorder)
                        TextField("Short description", text: $modSummary).textFieldStyle(.roundedBorder)
                        TextField("Fields (comma-separated)", text: $fieldCSV).textFieldStyle(.roundedBorder)
                        OMNIOSButton("Create Custom Module", icon: "plus.circle.fill") {
                            guard !modName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                            let fields = fieldCSV.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
                            let json = (try? JSONEncoder().encode(fields)).flatMap { String(data: $0, encoding: .utf8) } ?? "[]"
                            let rec = CustomModuleSchemaRecord(name: modName, summary: modSummary, fieldsJSON: json)
                            modelContext.insert(rec)
                            activeSchema = rec
                            modName = ""; modSummary = ""
                            try? modelContext.save()
                        }
                    }
                }
                ForEach(schemas) { schema in
                    let fields = (try? JSONDecoder().decode([String].self, from: Data(schema.fieldsJSON.utf8))) ?? []
                    let recs = entries.filter { $0.schemaId == schema.id }
                    OMNIOSCard(accent: OMNIOSColors.violet) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(schema.name).font(OMNIOSTypography.headline)
                                Spacer()
                                OMNIOSStatusPill("\(recs.count) records", color: OMNIOSColors.violet)
                            }
                            Text(fields.joined(separator: " · ")).font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.textSecondary)
                            TextField("New record title", text: $entryTitle).textFieldStyle(.roundedBorder)
                            ForEach(fields, id: \.self) { field in
                                TextField(field, text: Binding(
                                    get: { fieldValues[field] ?? "" },
                                    set: { fieldValues[field] = $0 }
                                )).textFieldStyle(.roundedBorder)
                            }
                            OMNIOSButton("Add Record to \(schema.name)", compact: true, accent: OMNIOSColors.violet) {
                                guard !entryTitle.isEmpty else { return }
                                let json = (try? JSONEncoder().encode(fieldValues)).flatMap { String(data: $0, encoding: .utf8) } ?? "{}"
                                modelContext.insert(CustomModuleEntryRecord(schemaId: schema.id, title: entryTitle, valuesJSON: json))
                                entryTitle = ""; fieldValues = [:]
                                try? modelContext.save()
                            }
                            ForEach(recs) { r in
                                Text("• \(r.title) — \(r.valuesJSON)").font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.textSecondary)
                            }
                        }
                    }
                }
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }
}
