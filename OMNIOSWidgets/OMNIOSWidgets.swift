import WidgetKit
import SwiftUI

struct OMNIOSWidgetEntry: TimelineEntry {
    let date: Date
    let openTasks: Int
    let dueCards: Int
    let noteCount: Int
    let divisionCount: Int
}

struct OMNIOSWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> OMNIOSWidgetEntry {
        OMNIOSWidgetEntry(date: Date(), openTasks: 0, dueCards: 0, noteCount: 0, divisionCount: 68)
    }

    func getSnapshot(in context: Context, completion: @escaping (OMNIOSWidgetEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<OMNIOSWidgetEntry>) -> Void) {
        let entry = loadEntry()
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func loadEntry() -> OMNIOSWidgetEntry {
        let defaults = UserDefaults.standard
        return OMNIOSWidgetEntry(
            date: Date(),
            openTasks: defaults.integer(forKey: "omnios.widget.openTasks"),
            dueCards: defaults.integer(forKey: "omnios.widget.dueCards"),
            noteCount: defaults.integer(forKey: "omnios.widget.noteCount"),
            divisionCount: max(68, defaults.integer(forKey: "omnios.widget.divisionCount"))
        )
    }
}

struct OMNIOSWidgetView: View {
    var entry: OMNIOSWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("OMNIOS")
                    .font(.system(.caption2, design: .monospaced).weight(.bold))
                    .foregroundStyle(Color(red: 0.086, green: 0.851, blue: 0.592))
                Spacer()
                Image(systemName: "command.square.fill")
                    .foregroundStyle(Color(red: 0.086, green: 0.851, blue: 0.592))
            }
            Text("\(entry.divisionCount) Divisions")
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundStyle(.white)
            HStack(spacing: 10) {
                stat("TASKS", "\(entry.openTasks)")
                stat("CARDS", "\(entry.dueCards)")
                stat("NOTES", "\(entry.noteCount)")
            }
            Text("Offline-First · 0 API Keys")
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(Color(red: 0.04, green: 0.05, blue: 0.065), for: .widget)
    }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(value).font(.system(.subheadline, design: .rounded).weight(.bold)).foregroundStyle(.white)
            Text(label).font(.system(size: 8, design: .monospaced)).foregroundStyle(.secondary)
        }
    }
}

@main
struct OMNIOSWidgetsBundle: WidgetBundle {
    var body: some Widget {
        OMNIOSStatusWidget()
    }
}

struct OMNIOSStatusWidget: Widget {
    let kind: String = "OMNIOSStatusWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: OMNIOSWidgetProvider()) { entry in
            OMNIOSWidgetView(entry: entry)
        }
        .configurationDisplayName("OMNIOS Command Summary")
        .description("Offline platform status summary without exposing sensitive VaultOS data.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
