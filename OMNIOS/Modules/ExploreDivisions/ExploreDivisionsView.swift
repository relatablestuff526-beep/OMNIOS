import SwiftUI

public struct ExploreDivisionsView: View {
    @EnvironmentObject private var appState: OMNIOSAppState
    @State private var query: String = ""
    @State private var selectedSector: DivisionSector? = nil
    @State private var favoritesOnly = false

    public init() {}

    private var filtered: [ModuleDescriptor] {
        DivisionCatalog.all.filter { mod in
            if favoritesOnly && !appState.isFavorite(mod.id) { return false }
            if let s = selectedSector, mod.sector != s { return false }
            if query.trimmingCharacters(in: .whitespaces).isEmpty { return true }
            return UniversalSearchEngine.score(query: query, title: mod.name, body: mod.description, keywords: mod.keywords + ["div \(mod.divisionNumber)"]) > 0
        }
    }

    public var body: some View {
        OMNIOSScreen(accent: OMNIOSColors.cyan) {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("REGISTRY // 60 CORE + 8 EXPANSION")
                        .font(OMNIOSTypography.eyebrow)
                        .foregroundStyle(OMNIOSColors.cyan)
                    Text("Explore Divisions")
                        .font(OMNIOSTypography.title1)
                        .foregroundStyle(OMNIOSColors.textPrimary)
                }
                .padding(.horizontal, OMNIOSSpacing.screenHorizontal)

                OMNIOSSearchBar(text: $query, placeholder: "Filter 68 divisions by name or capability...")
                    .padding(.horizontal, OMNIOSSpacing.screenHorizontal)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        OMNIOSActionChip("All (\(DivisionCatalog.totalDivisions))", icon: "square.grid.2x2", isSelected: selectedSector == nil && !favoritesOnly) {
                            selectedSector = nil; favoritesOnly = false
                        }
                        OMNIOSActionChip("Pinned", icon: "star.fill", accent: OMNIOSColors.amber, isSelected: favoritesOnly) {
                            favoritesOnly.toggle()
                        }
                        ForEach(DivisionSector.allCases) { sector in
                            OMNIOSActionChip(sector.shortTitle, icon: "circle.grid.2x1.fill", accent: sector.personality.accent, isSelected: selectedSector == sector) {
                                selectedSector = (selectedSector == sector) ? nil : sector
                                favoritesOnly = false
                            }
                        }
                    }
                    .padding(.horizontal, OMNIOSSpacing.screenHorizontal)
                }

                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(filtered) { mod in
                            divisionRow(mod)
                        }
                        Spacer(minLength: 92)
                    }
                    .padding(.horizontal, OMNIOSSpacing.screenHorizontal)
                }
            }
            .padding(.top, OMNIOSSpacing.sm)
        }
    }

    private func divisionRow(_ mod: ModuleDescriptor) -> some View {
        let p = mod.sector.personality
        let pinned = appState.isFavorite(mod.id)
        return Button {
            OMNIOSHaptics.impact(.light)
            appState.navigate(to: mod.route)
        } label: {
            OMNIOSCard(accent: p.accent, padding: 14) {
                HStack(alignment: .top, spacing: OMNIOSSpacing.md) {
                    ZStack {
                        RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous)
                            .fill(p.accent.opacity(0.16))
                            .frame(width: 44, height: 44)
                        Image(systemName: mod.icon)
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(p.accent)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text("DIV \(String(format: "%02d", mod.divisionNumber))")
                                .font(OMNIOSTypography.eyebrow)
                                .foregroundStyle(p.accent)
                            ProvenanceBadge(mod.provenance, compact: true)
                            Spacer()
                            Button {
                                appState.toggleFavorite(mod.id)
                            } label: {
                                Image(systemName: pinned ? "star.fill" : "star")
                                    .foregroundStyle(pinned ? OMNIOSColors.amber : OMNIOSColors.textTertiary)
                            }
                            .buttonStyle(.plain)
                        }
                        Text(mod.name)
                            .font(OMNIOSTypography.headline)
                            .foregroundStyle(OMNIOSColors.textPrimary)
                        Text(mod.subtitle)
                            .font(OMNIOSTypography.caption)
                            .foregroundStyle(OMNIOSColors.textSecondary)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 5) {
                                ForEach(mod.capabilities.prefix(4), id: \.self) { cap in
                                    Text(cap)
                                        .font(OMNIOSTypography.caption2)
                                        .foregroundStyle(OMNIOSColors.textSecondary)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 3)
                                        .background(OMNIOSColors.surfaceRecessed, in: Capsule())
                                }
                            }
                        }
                    }
                }
            }
        }
        .buttonStyle(OMNIOSPressScaleStyle())
    }
}
