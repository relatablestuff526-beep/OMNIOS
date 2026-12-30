import SwiftUI
import SwiftData

public struct WorkspaceView: View {
    @EnvironmentObject private var appState: OMNIOSAppState
    @Query private var tasks: [TaskRecord]
    @Query private var projects: [ProjectRecord]
    @Query private var notes: [NoteRecord]
    @Query private var inventory: [InventoryItemRecord]
    @Query private var customSchemas: [CustomModuleSchemaRecord]
    @Query private var workflows: [AutomationWorkflowRecord]

    public init() {}

    public var body: some View {
        OMNIOSScreen(accent: OMNIOSColors.indigo) {
            ScrollView {
                VStack(alignment: .leading, spacing: OMNIOSSpacing.section) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("UNIFIED LOCAL STORAGE")
                            .font(OMNIOSTypography.eyebrow)
                            .foregroundStyle(OMNIOSColors.indigo)
                        Text("Workspace")
                            .font(OMNIOSTypography.title1)
                            .foregroundStyle(OMNIOSColors.textPrimary)
                    }

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        workspaceTile("Tasks", "\(tasks.filter { !$0.isCompleted }.count) open", "\(tasks.count) total", "checkmark.circle.fill", OMNIOSColors.accent) {
                            appState.navigate(to: .productivity)
                        }
                        workspaceTile("Projects", "\(projects.count) tracked", "Gantt & Budgets", "folder.fill", OMNIOSColors.cyan) {
                            appState.navigate(to: .projectMgmt)
                        }
                        workspaceTile("Notes & Docs", "\(notes.count) saved", "Meeting & Journal", "note.text", OMNIOSColors.teal) {
                            appState.navigate(to: .productivity)
                        }
                        workspaceTile("Inventory", "\(inventory.count) items", "Multi-domain", "shippingbox.fill", OMNIOSColors.amber) {
                            appState.navigate(to: .logistics)
                        }
                        workspaceTile("Workflows", "\(workflows.count) flows", "Automation Studio", "gearshape.2.fill", OMNIOSColors.violet) {
                            appState.navigate(to: .automation)
                        }
                        workspaceTile("Custom Modules", "\(customSchemas.count) schemas", "No-code Builder", "plus.square.dashed", OMNIOSColors.indigo) {
                            appState.navigate(to: .customModules)
                        }
                    }

                    OMNIOSCard(accent: OMNIOSColors.accent) {
                        VStack(alignment: .leading, spacing: OMNIOSSpacing.sm) {
                            OMNIOSSectionHeader("Cross-Module Tools", eyebrow: "Platform Core")
                            HStack(spacing: 8) {
                                OMNIOSButton("Files", icon: "folder.fill", kind: .secondary, compact: true) { appState.navigate(to: .files) }
                                OMNIOSButton("Reports", icon: "doc.richtext", kind: .secondary, compact: true) { appState.navigate(to: .reporting) }
                                OMNIOSButton("Timeline", icon: "clock", kind: .secondary, compact: true) { appState.navigate(to: .timeline) }
                            }
                        }
                    }

                    if !appState.recentRoutes.isEmpty {
                        OMNIOSCard {
                            VStack(alignment: .leading, spacing: OMNIOSSpacing.sm) {
                                OMNIOSSectionHeader("Recently Opened")
                                ForEach(appState.recentRoutes, id: \.self) { route in
                                    if let mod = DivisionCatalog.descriptor(for: route) {
                                        Button {
                                            appState.navigate(to: route)
                                        } label: {
                                            HStack {
                                                Image(systemName: mod.icon).foregroundStyle(mod.sector.personality.accent)
                                                Text(mod.name).font(OMNIOSTypography.subheadline).foregroundStyle(OMNIOSColors.textPrimary)
                                                Spacer()
                                                Image(systemName: "chevron.right").foregroundStyle(OMNIOSColors.textTertiary)
                                            }
                                            .padding(.vertical, 4)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                    }

                    Spacer(minLength: 92)
                }
                .padding(.horizontal, OMNIOSSpacing.screenHorizontal)
                .padding(.top, OMNIOSSpacing.sm)
            }
        }
    }

    private func workspaceTile(_ title: String, _ value: String, _ sub: String, _ icon: String, _ accent: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            OMNIOSCard(accent: accent) {
                VStack(alignment: .leading, spacing: 6) {
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(accent)
                    Text(title).font(OMNIOSTypography.headline).foregroundStyle(OMNIOSColors.textPrimary)
                    Text(value).font(OMNIOSTypography.metricSmall).foregroundStyle(accent)
                    Text(sub).font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.textTertiary)
                }
            }
        }
        .buttonStyle(OMNIOSPressScaleStyle())
    }
}
