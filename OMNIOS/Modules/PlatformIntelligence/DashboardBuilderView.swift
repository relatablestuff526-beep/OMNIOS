import SwiftUI
import SwiftData

public struct DashboardBuilderView: View {
    @EnvironmentObject private var appState: OMNIOSAppState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DashboardWidgetRecord.sortOrder) private var widgets: [DashboardWidgetRecord]

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Universal Dashboard Builder",
                    subtitle: "Choose layout presets, toggle Command Center widgets, reorder cards & resize spans.",
                    icon: "rectangle.grid.2x2.fill",
                    personality: DivisionSector.intelligence.personality,
                    provenance: .offline,
                    divisionLabel: "DIV 51"
                )
                OMNIOSCard {
                    VStack(alignment: .leading, spacing: 8) {
                        OMNIOSSectionHeader("Layout Preset")
                        Picker("Preset", selection: Binding(
                            get: { appState.dashboardLayout },
                            set: { appState.dashboardLayout = $0 }
                        )) {
                            ForEach(OMNIOSDashboardLayout.allCases) { Text($0.rawValue).tag($0) }
                        }
                    }
                }
                ForEach(widgets) { w in
                    OMNIOSCard(padding: 12) {
                        HStack {
                            Toggle(isOn: Binding(get: { w.isVisible }, set: { w.isVisible = $0; try? modelContext.save() })) {
                                VStack(alignment: .leading) {
                                    Text(w.title).font(OMNIOSTypography.subheadline.weight(.semibold))
                                    Text("Order \(w.sortOrder + 1) · \(w.span == 2 ? "Full Width" : "Compact")").font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.textTertiary)
                                }
                            }.tint(OMNIOSColors.accent)
                            Button {
                                w.span = w.span == 2 ? 1 : 2
                                try? modelContext.save()
                            } label: {
                                Image(systemName: w.span == 2 ? "rectangle.split.2x1" : "rectangle")
                                    .foregroundStyle(OMNIOSColors.cyan)
                            }
                            Button {
                                moveUp(w)
                            } label: {
                                Image(systemName: "arrow.up.circle").foregroundStyle(OMNIOSColors.textSecondary)
                            }
                        }
                    }
                }
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }

    private func moveUp(_ target: DashboardWidgetRecord) {
        guard let idx = widgets.firstIndex(where: { $0.id == target.id }), idx > 0 else { return }
        let prev = widgets[idx - 1]
        let tmp = prev.sortOrder
        prev.sortOrder = target.sortOrder
        target.sortOrder = tmp
        try? modelContext.save()
    }
}
