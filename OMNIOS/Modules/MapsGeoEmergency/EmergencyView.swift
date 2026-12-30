import SwiftUI
import SwiftData

public struct EmergencyView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \InventoryItemRecord.updatedAt, order: .reverse) private var inventory: [InventoryItemRecord]
    @Query(sort: \DomainLogRecord.timestamp, order: .reverse) private var logs: [DomainLogRecord]

    @State private var supplyName = ""
    @State private var supplyQty = "1"
    @State private var incidentTitle = ""
    @State private var incidentNote = ""

    public init() {}

    private var supplies: [InventoryItemRecord] { inventory.filter { $0.domain == "Emergency" } }
    private var incidents: [DomainLogRecord] { logs.filter { $0.domain == "Incident" } }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Emergency & Preparedness",
                    subtitle: "Supply kits, expiration tracking, incident timelines, evacuation checklists & safety refs.",
                    icon: "cross.case.fill",
                    personality: DivisionSector.field.personality,
                    provenance: .reference,
                    divisionLabel: "DIV 09"
                )
                DisclaimerBanner(
                    text: "Educational & personal planning tool ONLY. Always call 911 or official local emergency services during life-safety events.",
                    accent: OMNIOSColors.coral
                )

                OMNIOSCard(accent: OMNIOSColors.coral) {
                    VStack(spacing: 8) {
                        OMNIOSSectionHeader("Emergency Supply Inventory")
                        HStack {
                            TextField("Item (Water, Batteries, Medkit...)", text: $supplyName).textFieldStyle(.roundedBorder)
                            TextField("Qty", text: $supplyQty).keyboardType(.numberPad).frame(width: 58).textFieldStyle(.roundedBorder)
                            OMNIOSButton("Add", compact: true, accent: OMNIOSColors.coral) {
                                guard !supplyName.isEmpty else { return }
                                modelContext.insert(InventoryItemRecord(domain: "Emergency", name: supplyName, quantity: Int(supplyQty) ?? 1, minThreshold: 1))
                                supplyName = ""; supplyQty = "1"
                                try? modelContext.save()
                            }
                        }
                        ForEach(supplies) { item in
                            HStack {
                                Text(item.name).font(OMNIOSTypography.subheadline)
                                Spacer()
                                Text("Qty \(item.quantity)").font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.amber)
                                Button("Del", role: .destructive) { modelContext.delete(item); try? modelContext.save() }.font(.caption)
                            }
                        }
                    }
                }

                OMNIOSCard {
                    VStack(spacing: 8) {
                        OMNIOSSectionHeader("Incident Log & Timeline")
                        TextField("Incident title", text: $incidentTitle).textFieldStyle(.roundedBorder)
                        TextField("Observations / actions taken", text: $incidentNote).textFieldStyle(.roundedBorder)
                        OMNIOSButton("Log Incident Event", icon: "exclamationmark.bubble.fill", accent: OMNIOSColors.amber) {
                            guard !incidentTitle.isEmpty else { return }
                            modelContext.insert(DomainLogRecord(domain: "Incident", title: incidentTitle, subtitle: incidentNote))
                            incidentTitle = ""; incidentNote = ""
                            try? modelContext.save()
                        }
                        ForEach(incidents) { inc in
                            OMNIOSTimelineRow(title: inc.title, subtitle: inc.subtitle, timestamp: inc.timestamp.formatted(date: .abbreviated, time: .shortened), icon: "exclamationmark.triangle.fill", accent: OMNIOSColors.amber)
                        }
                    }
                }

                ForEach(ReferenceLibrary.articles.filter { $0.category == "Emergency" }) { art in
                    OMNIOSExpandableSection(art.title, subtitle: "Offline Safety Education", icon: "cross.circle.fill", accent: OMNIOSColors.coral) {
                        Text(art.content).font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textSecondary)
                    }
                }
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }
}
