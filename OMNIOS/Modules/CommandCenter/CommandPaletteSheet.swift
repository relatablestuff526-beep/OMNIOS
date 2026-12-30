import SwiftUI
import SwiftData

public struct CommandPaletteSheet: View {
    @EnvironmentObject private var appState: OMNIOSAppState
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \SearchHistoryRecord.timestamp, order: .reverse) private var history: [SearchHistoryRecord]

    @State private var query: String
    @State private var filter: SearchResultCategory = .all

    public init(initialQuery: String = "") {
        self._query = State(initialValue: initialQuery)
    }

    private var results: [UniversalSearchResult] {
        UniversalSearchEngine.search(query: query, in: modelContext, filter: filter, limit: 60)
    }

    public var body: some View {
        NavigationStack {
            OMNIOSScreen(accent: OMNIOSColors.accent) {
                VStack(spacing: OMNIOSSpacing.md) {
                    OMNIOSSearchBar(text: $query, placeholder: "Jump to division, action, record, formula...") {
                        saveHistory(query)
                    }
                    .padding(.horizontal, OMNIOSSpacing.screenHorizontal)

                    OMNIOSSegmentedControl(items: SearchResultCategory.allCases, selection: $filter) { $0.rawValue }
                        .padding(.horizontal, OMNIOSSpacing.screenHorizontal)

                    if query.isEmpty && !history.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                Text("RECENT:")
                                    .font(OMNIOSTypography.eyebrow)
                                    .foregroundStyle(OMNIOSColors.textTertiary)
                                ForEach(history.prefix(6)) { item in
                                    Button(item.query) { query = item.query }
                                        .font(OMNIOSTypography.caption2)
                                        .foregroundStyle(OMNIOSColors.accent)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(OMNIOSColors.accentSoft, in: Capsule())
                                }
                            }
                            .padding(.horizontal, OMNIOSSpacing.screenHorizontal)
                        }
                    }

                    ScrollView {
                        LazyVStack(spacing: 8) {
                            if results.isEmpty {
                                OMNIOSEmptyState(
                                    icon: "magnifyingglass",
                                    title: "No Local Matches",
                                    message: "Try searching 'dew point', 'AES', 'CIDR', 'periodic', 'STL', or a task title."
                                )
                            } else {
                                ForEach(results) { item in
                                    Button {
                                        saveHistory(query)
                                        dismiss()
                                        appState.navigate(to: item.route)
                                    } label: {
                                        HStack(spacing: OMNIOSSpacing.md) {
                                            Image(systemName: item.icon)
                                                .font(.system(size: 16, weight: .semibold))
                                                .foregroundStyle(OMNIOSColors.accent)
                                                .frame(width: 34, height: 34)
                                                .background(OMNIOSColors.accentSoft, in: RoundedRectangle(cornerRadius: OMNIOSRadii.sm))
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(item.title)
                                                    .font(OMNIOSTypography.subheadline.weight(.semibold))
                                                    .foregroundStyle(OMNIOSColors.textPrimary)
                                                    .lineLimit(1)
                                                Text(item.subtitle)
                                                    .font(OMNIOSTypography.caption2)
                                                    .foregroundStyle(OMNIOSColors.textSecondary)
                                                    .lineLimit(1)
                                            }
                                            Spacer()
                                            Text(item.category.rawValue)
                                                .font(OMNIOSTypography.eyebrow)
                                                .foregroundStyle(OMNIOSColors.textTertiary)
                                        }
                                        .padding(10)
                                        .background(OMNIOSColors.surface, in: RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous))
                                        .overlay(RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous).stroke(OMNIOSColors.borderSubtle, lineWidth: OMNIOSBorders.hairline))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.horizontal, OMNIOSSpacing.screenHorizontal)
                        .padding(.bottom, 24)
                    }
                }
                .padding(.top, OMNIOSSpacing.sm)
            }
            .navigationTitle("Command Palette")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                if !history.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Clear History") {
                            for h in history { modelContext.delete(h) }
                            try? modelContext.save()
                        }
                        .font(OMNIOSTypography.caption)
                    }
                }
            }
        }
    }

    private func saveHistory(_ q: String) {
        let trimmed = q.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else { return }
        if history.first?.query.lowercased() == trimmed.lowercased() { return }
        modelContext.insert(SearchHistoryRecord(query: trimmed))
        try? modelContext.save()
    }
}
