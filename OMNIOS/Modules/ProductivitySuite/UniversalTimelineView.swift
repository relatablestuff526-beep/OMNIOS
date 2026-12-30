import SwiftUI
import SwiftData

public struct UniversalTimelineView: View {
    @Query private var tasks: [TaskRecord]
    @Query private var notes: [NoteRecord]
    @Query private var weather: [WeatherObservationRecord]
    @Query private var events: [ActivityEventRecord]
    @Query private var logs: [DomainLogRecord]

    @State private var query = ""

    public init() {}

    private struct TimelineEntry: Identifiable {
        let id: String
        let date: Date
        let title: String
        let detail: String
        let source: String
        let icon: String
    }

    private var entries: [TimelineEntry] {
        var all: [TimelineEntry] = []
        all += tasks.map { TimelineEntry(id: "t\($0.id)", date: $0.createdAt, title: $0.title, detail: "Task · \($0.status)", source: "Productivity", icon: "checkmark.circle") }
        all += notes.map { TimelineEntry(id: "n\($0.id)", date: $0.updatedAt, title: $0.title, detail: $0.category, source: "Notes", icon: "note.text") }
        all += weather.map { TimelineEntry(id: "w\($0.id)", date: $0.observedAt, title: $0.stationName, detail: String(format: "%.1f°C · %.0f%% RH", $0.temperatureC, $0.humidityPercent), source: "Weather", icon: "cloud.fill") }
        all += logs.map { TimelineEntry(id: "l\($0.id)", date: $0.timestamp, title: $0.title, detail: $0.domain, source: $0.domain, icon: "doc.text") }
        all += events.map { TimelineEntry(id: "e\($0.id)", date: $0.timestamp, title: $0.title, detail: $0.detail, source: "Activity", icon: $0.icon) }
        let sorted = all.sorted { $0.date > $1.date }
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return sorted }
        let q = query.lowercased()
        return sorted.filter { $0.title.lowercased().contains(q) || $0.detail.lowercased().contains(q) }
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(title: "Universal Timeline", subtitle: "Unified chronological feed across all local modules.", icon: "clock.arrow.2.circlepath", personality: DivisionSector.command.personality, provenance: .historical, divisionLabel: "DIV 55")
                OMNIOSSearchBar(text: $query, placeholder: "Filter timeline events...")
                if entries.isEmpty {
                    OMNIOSEmptyState(icon: "clock", title: "Timeline Empty", message: "Records from tasks, notes, weather logs, and activity appear chronologically here.")
                } else {
                    OMNIOSCard {
                        ForEach(Array(entries.prefix(80).enumerated()), id: \.element.id) { idx, item in
                            OMNIOSTimelineRow(
                                title: item.title,
                                subtitle: "\(item.source) · \(item.detail)",
                                timestamp: item.date.formatted(date: .abbreviated, time: .shortened),
                                icon: item.icon,
                                accent: OMNIOSColors.accent,
                                isLast: idx == min(79, entries.count - 1)
                            )
                        }
                    }
                }
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }
}
