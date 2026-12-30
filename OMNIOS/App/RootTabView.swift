import SwiftUI

public struct RootTabView: View {
    @EnvironmentObject private var appState: OMNIOSAppState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init() {}

    public var body: some View {
        NavigationStack(path: $appState.navPath) {
            VStack(spacing: 0) {
                Group {
                    switch appState.selectedTab {
                    case .command: CommandCenterView()
                    case .explore: ExploreDivisionsView()
                    case .workspace: WorkspaceView()
                    case .activity: ActivityView()
                    case .settings: SettingsView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                OMNIOSTabBar(selected: $appState.selectedTab)
            }
            .ignoresSafeArea(edges: .bottom)
            .navigationDestination(for: ModuleRoute.self) { route in
                ModuleRouterView(route: route)
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $appState.showCommandPalette) {
            CommandPaletteSheet(initialQuery: appState.paletteInitialQuery)
                .environmentObject(appState)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }
}

private struct OMNIOSTabBar: View {
    @Binding var selected: OMNIOSPrimaryTab
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var tabNS

    var body: some View {
        HStack(spacing: 4) {
            ForEach(OMNIOSPrimaryTab.allCases) { tab in
                let active = selected == tab
                Button {
                    OMNIOSHaptics.selection()
                    withAnimation(OMNIOSMotion.snappy(reduceMotion: reduceMotion)) {
                        selected = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        ZStack {
                            if active {
                                Capsule()
                                    .fill(OMNIOSColors.accentSoft)
                                    .frame(width: 48, height: 28)
                                    .matchedGeometryEffect(id: "tab-bg", in: tabNS)
                            }
                            Image(systemName: tab.icon)
                                .font(.system(size: 16, weight: active ? .bold : .medium))
                                .foregroundStyle(active ? OMNIOSColors.accent : OMNIOSColors.textTertiary)
                        }
                        Text(tab.title)
                            .font(OMNIOSTypography.caption2)
                            .foregroundStyle(active ? OMNIOSColors.accent : OMNIOSColors.textTertiary)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: OMNIOSDimensions.minTouchTarget)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(active ? [.isSelected] : [])
            }
        }
        .padding(.horizontal, OMNIOSSpacing.sm)
        .padding(.top, 8)
        .padding(.bottom, 22)
        .background(
            OMNIOSColors.surface
                .overlay(alignment: .top) { OMNIOSDivider() }
        )
    }
}
