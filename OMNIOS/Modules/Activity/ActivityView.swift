import SwiftUI
import SwiftData

public struct ActivityView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ActivityEventRecord.timestamp, order: .reverse) private var events: [ActivityEventRecord]
    @State private var query = ""
    @State private var confirmClear = false
    @State private var exportedPath: String? = nil

    public init() {}

    private var filtered: [ActivityEventRecord] {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return events }
        let q = query.lowercased()
        return events.filter { $0.title.lowercased().contains(q) || $0.detail.lowercased().contains(q) || $0.moduleId.lowercased().contains(q) }
    }

    public var body: some View {
        OMNIOSScreen(accent: OMNIOSColors.teal) {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("LOCAL AUDIT STREAM")
                            .font(OMNIOSTypography.eyebrow)
                            .foregroundStyle(OMNIOSColors.teal)
                        Text("Activity")
                            .font(OMNIOSTypography.title1)
                            .foregroundStyle(OMNIOSColors.textPrimary)
                    }
                    Spacer()
                    if !events.isEmpty {
                        Button("Export CSV") { exportCSV() }
                            .font(OMNIOSTypography.caption)
                            .foregroundStyle(OMNIOSColors.accent)
                        Button("Clear") { confirmClear = true }
                            .font(OMNIOSTypography.caption)
                            .foregroundStyle(OMNIOSColors.coral)
                    }
                }
                .padding(.horizontal, OMNIOSSpacing.screenHorizontal)

                OMNIOSSearchBar(text: $query, placeholder: "Filter activity log...")
                    .padding(.horizontal, OMNIOSSpacing.screenHorizontal)

                if let exportedPath {
                    OMNIOSStatusPill("Saved: \(exportedPath)", color: OMNIOSColors.accent, icon: "checkmark.circle.fill")
                        .padding(.horizontal, OMNIOSSpacing.screenHorizontal)
                }

                ScrollView {
                    if filtered.isEmpty {
                        OMNIOSEmptyState(
                            icon: "waveform.path.ecg",
                            title: "No Recorded Activity Yet",
                            message: "Every task, note, workflow run, observation, or export you perform is logged locally here."
                        )
                    } else {
                        OMNIOSCard {
                            ForEach(Array(filtered.enumerated()), id: \.element.id) { idx, ev in
                                OMNIOSTimelineRow(
                                    title: ev.title,
                                    subtitle: "\(ev.detail) [\(ev.moduleId)]",
                                    timestamp: ev.timestamp.formatted(date: .abbreviated, time: .shortened),
                                    icon: ev.icon,
                                    accent: OMNIOSColors.teal,
                                    isLast: idx == filtered.count - 1
                                )
                            }
                        }
                        .padding(.horizontal, OMNIOSSpacing.screenHorizontal)
                    }
                    Spacer(minLength: 92)
                }
            }
            .padding(.top, OMNIOSSpacing.sm)
            .confirmationDialog("Clear local activity log?", isPresented: $confirmClear, titleVisibility: .visible) {
                Button("Delete All Entries", role: .destructive) {
                    for ev in events { modelContext.delete(ev) }
                    try? modelContext.save()
                }
            }
        }
    }

    private func exportCSV() {
        let rows = events.map { [$0.timestamp.ISO8601Format(), $0.moduleId, $0.title, $0.detail, $0.provenanceRaw] }
        let csv = ReportingEngine.makeCSV(headers: ["Timestamp", "Module", "Title", "Detail", "Provenance"], rows: rows)
        if let url = try? FileManagerService.writeData(Data(csv.utf8), named: "omnios-activity.csv") {
            exportedPath = url.lastPathComponent
        }
    }
}
