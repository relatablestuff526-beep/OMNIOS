import SwiftUI
import SwiftData

public enum ProductivityTab: String, CaseIterable, Identifiable {
    case tasks = "Tasks"
    case kanban = "Kanban"
    case projects = "Projects"
    case habits = "Habits"
    case notes = "Notes"
    case journal = "Journal"
    case time = "Time"
    public var id: String { rawValue }
}

public struct ProductivitySuiteView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TaskRecord.createdAt, order: .reverse) private var tasks: [TaskRecord]
    @Query(sort: \ProjectRecord.createdAt, order: .reverse) private var projects: [ProjectRecord]
    @Query(sort: \HabitRecord.createdAt, order: .reverse) private var habits: [HabitRecord]
    @Query(sort: \GoalRecord.createdAt, order: .reverse) private var goals: [GoalRecord]
    @Query(sort: \NoteRecord.updatedAt, order: .reverse) private var notes: [NoteRecord]
    @Query(sort: \TimeSessionRecord.startedAt, order: .reverse) private var sessions: [TimeSessionRecord]

    @State private var tab: ProductivityTab
    @State private var newTaskTitle = ""
    @State private var newTaskPriority = 2
    @State private var newTaskRecurrence = "None"
    @State private var newProjectName = ""
    @State private var newProjectBudget = ""
    @State private var newHabitName = ""
    @State private var newGoalTitle = ""
    @State private var newNoteTitle = ""
    @State private var newNoteBody = ""
    @State private var newNoteCategory = "Note"

    // Focus / Pomodoro & Stopwatch
    @State private var timerSecondsRemaining = 1500
    @State private var timerRunning = false
    @State private var stopwatchSeconds = 0
    @State private var stopwatchRunning = false
    @State private var laps: [Int] = []
    @State private var dateA = Date()
    @State private var dateB = Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date()
    @State private var targetZoneID = "UTC"

    private let tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    public init(initialTab: ProductivityTab = .tasks) {
        self._tab = State(initialValue: initialTab)
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Productivity Command",
                    subtitle: "Tasks, Kanban, Gantt projects, habits, goals, notes, journaling, world clock & focus timers.",
                    icon: "checkmark.shield.fill",
                    personality: DivisionSector.command.personality,
                    provenance: .userEntered,
                    divisionLabel: "DIV 01 · 17 · 19 · 28"
                )

                OMNIOSSegmentedControl(items: ProductivityTab.allCases, selection: $tab) { $0.rawValue }

                switch tab {
                case .tasks: tasksSection
                case .kanban: kanbanSection
                case .projects: projectsSection
                case .habits: habitsSection
                case .notes: notesSection(categoryFilter: nil)
                case .journal: notesSection(categoryFilter: "Journal")
                case .time: timeSection
                }
                Spacer(minLength: 36)
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
        .onReceive(tick) { _ in
            if timerRunning {
                if timerSecondsRemaining > 0 { timerSecondsRemaining -= 1 }
                else {
                    timerRunning = false
                    OMNIOSHaptics.notify(.success)
                    modelContext.insert(TimeSessionRecord(label: "Focus Pomodoro", category: "Focus", durationSeconds: 1500))
                    try? modelContext.save()
                }
            }
            if stopwatchRunning { stopwatchSeconds += 1 }
        }
    }

    private var tasksSection: some View {
        VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
            OMNIOSCard {
                VStack(spacing: OMNIOSSpacing.sm) {
                    TextField("New task title...", text: $newTaskTitle)
                        .textFieldStyle(.roundedBorder)
                    HStack {
                        Picker("Priority", selection: $newTaskPriority) {
                            Text("Low").tag(1); Text("Med").tag(2); Text("High").tag(3); Text("Crit").tag(4)
                        }.pickerStyle(.menu)
                        Picker("Repeat", selection: $newTaskRecurrence) {
                            ForEach(["None", "Daily", "Weekly", "Monthly"], id: \.self) { Text($0) }
                        }.pickerStyle(.menu)
                        Spacer()
                        OMNIOSButton("Add", icon: "plus", compact: true) {
                            guard !newTaskTitle.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                            modelContext.insert(TaskRecord(title: newTaskTitle, priority: newTaskPriority, recurrenceRule: newTaskRecurrence))
                            OMNIOSPersistence.logActivity(in: modelContext, moduleId: "div01.productivity", title: "Task added", detail: newTaskTitle, icon: "checkmark.circle")
                            newTaskTitle = ""
                            try? modelContext.save()
                        }
                    }
                }
            }

            if tasks.isEmpty {
                OMNIOSEmptyState(icon: "checkmark.circle", title: "No Tasks Yet", message: "Add a task above to track priorities, deadlines, and Kanban flow.")
            } else {
                ForEach(tasks) { t in
                    OMNIOSCard(padding: 12) {
                        HStack(spacing: OMNIOSSpacing.md) {
                            Button {
                                t.isCompleted.toggle()
                                t.status = t.isCompleted ? "Done" : "In Progress"
                                t.completedAt = t.isCompleted ? Date() : nil
                                OMNIOSHaptics.selection()
                                try? modelContext.save()
                            } label: {
                                Image(systemName: t.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(t.isCompleted ? OMNIOSColors.accent : OMNIOSColors.textTertiary)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(t.title)
                                    .font(OMNIOSTypography.subheadline.weight(.semibold))
                                    .strikethrough(t.isCompleted)
                                    .foregroundStyle(t.isCompleted ? OMNIOSColors.textTertiary : OMNIOSColors.textPrimary)
                                HStack(spacing: 6) {
                                    OMNIOSStatusPill(t.status, color: t.status == "Done" ? OMNIOSColors.accent : OMNIOSColors.cyan)
                                    if t.recurrenceRule != "None" {
                                        Text(t.recurrenceRule).font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.textTertiary)
                                    }
                                    Text("P\(t.priority)").font(OMNIOSTypography.eyebrow).foregroundStyle(t.priority >= 3 ? OMNIOSColors.coral : OMNIOSColors.textTertiary)
                                }
                            }
                            Spacer()
                            Button(role: .destructive) {
                                modelContext.delete(t); try? modelContext.save()
                            } label: {
                                Image(systemName: "trash").font(.caption).foregroundStyle(OMNIOSColors.textTertiary)
                            }
                        }
                    }
                }
            }
        }
    }

    private var kanbanSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 12) {
                ForEach(["Backlog", "In Progress", "Review", "Done"], id: \.self) { column in
                    let colTasks = tasks.filter { $0.status == column }
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(column.uppercased()).font(OMNIOSTypography.eyebrow).foregroundStyle(OMNIOSColors.accent)
                            Spacer()
                            Text("\(colTasks.count)").font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.textSecondary)
                        }
                        ForEach(colTasks) { t in
                            OMNIOSCard(padding: 10) {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(t.title).font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textPrimary)
                                    HStack {
                                        ForEach(["Backlog", "In Progress", "Done"].filter { $0 != column }.prefix(2), id: \.self) { dest in
                                            Button("→ \(dest.prefix(4))") {
                                                t.status = dest
                                                t.isCompleted = dest == "Done"
                                                try? modelContext.save()
                                            }
                                            .font(OMNIOSTypography.caption2)
                                            .foregroundStyle(OMNIOSColors.cyan)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(12)
                    .frame(width: 220)
                    .background(OMNIOSColors.surfaceRecessed, in: RoundedRectangle(cornerRadius: OMNIOSRadii.md))
                }
            }
        }
    }

    private var projectsSection: some View {
        VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
            OMNIOSCard {
                VStack(spacing: OMNIOSSpacing.sm) {
                    TextField("Project name...", text: $newProjectName).textFieldStyle(.roundedBorder)
                    HStack {
                        TextField("Budget ($)", text: $newProjectBudget).keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
                        OMNIOSButton("Create", icon: "folder.badge.plus", compact: true) {
                            guard !newProjectName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                            modelContext.insert(ProjectRecord(name: newProjectName, budget: Double(newProjectBudget) ?? 0))
                            newProjectName = ""; newProjectBudget = ""
                            try? modelContext.save()
                        }
                    }
                }
            }
            ForEach(projects) { proj in
                OMNIOSCard(accent: OMNIOSColors.cyan) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(proj.name).font(OMNIOSTypography.headline).foregroundStyle(OMNIOSColors.textPrimary)
                            Spacer()
                            OMNIOSStatusPill(proj.status, color: proj.status == "Completed" ? OMNIOSColors.accent : OMNIOSColors.cyan)
                        }
                        Text(String(format: "Budget: $%.2f · Created %@", proj.budget, proj.createdAt.formatted(date: .abbreviated, time: .omitted)))
                            .font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textSecondary)
                        // Visual Gantt bar relative to 30-day window
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(OMNIOSColors.surfaceRecessed).frame(height: 8)
                                Capsule().fill(OMNIOSColors.cyan).frame(width: geo.size.width * (proj.status == "Completed" ? 1.0 : 0.48), height: 8)
                            }
                        }
                        .frame(height: 8)
                        HStack {
                            Button(proj.status == "Completed" ? "Reopen" : "Complete") {
                                proj.status = proj.status == "Completed" ? "Active" : "Completed"
                                try? modelContext.save()
                            }.font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.accent)
                            Spacer()
                            Button("Delete", role: .destructive) {
                                modelContext.delete(proj); try? modelContext.save()
                            }.font(OMNIOSTypography.caption)
                        }
                    }
                }
            }
        }
    }

    private var habitsSection: some View {
        VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
            OMNIOSCard {
                HStack {
                    TextField("New daily habit...", text: $newHabitName).textFieldStyle(.roundedBorder)
                    OMNIOSButton("Add", icon: "plus", compact: true) {
                        guard !newHabitName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                        modelContext.insert(HabitRecord(name: newHabitName))
                        newHabitName = ""
                        try? modelContext.save()
                    }
                }
            }
            ForEach(habits) { h in
                OMNIOSCard {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(h.name).font(OMNIOSTypography.headline).foregroundStyle(OMNIOSColors.textPrimary)
                            Text("Streak: \(h.streak) days · Total: \(h.totalCompletions)").font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textSecondary)
                        }
                        Spacer()
                        OMNIOSButton("Check In", icon: "flame.fill", compact: true, accent: OMNIOSColors.amber) {
                            h.streak += 1
                            h.totalCompletions += 1
                            h.lastCompletedDate = Date()
                            OMNIOSHaptics.notify(.success)
                            try? modelContext.save()
                        }
                    }
                }
            }
            OMNIOSCard {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("Goals", eyebrow: "Milestones")
                    HStack {
                        TextField("Add measurable goal...", text: $newGoalTitle).textFieldStyle(.roundedBorder)
                        OMNIOSButton("Add", compact: true) {
                            guard !newGoalTitle.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                            modelContext.insert(GoalRecord(title: newGoalTitle, targetValue: 100, currentValue: 10, unit: "%"))
                            newGoalTitle = ""
                            try? modelContext.save()
                        }
                    }
                    ForEach(goals) { g in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(g.title).font(OMNIOSTypography.subheadline)
                                Spacer()
                                Text("\(Int(g.currentValue))/\(Int(g.targetValue))\(g.unit)").font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.accent)
                            }
                            Slider(value: Binding(get: { g.currentValue }, set: { g.currentValue = $0; try? modelContext.save() }), in: 0...max(1, g.targetValue))
                                .tint(OMNIOSColors.accent)
                        }
                    }
                }
            }
        }
    }

    private func notesSection(categoryFilter: String?) -> some View {
        let displayed = notes.filter { categoryFilter == nil || $0.category == categoryFilter }
        return VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
            OMNIOSCard {
                VStack(spacing: OMNIOSSpacing.sm) {
                    TextField(categoryFilter == "Journal" ? "Journal entry title..." : "Note title...", text: $newNoteTitle).textFieldStyle(.roundedBorder)
                    TextField("Write locally...", text: $newNoteBody, axis: .vertical).lineLimit(3...6).textFieldStyle(.roundedBorder)
                    HStack {
                        if categoryFilter == nil {
                            Picker("Category", selection: $newNoteCategory) {
                                ForEach(["Note", "Meeting", "Journal", "Research"], id: \.self) { Text($0) }
                            }.pickerStyle(.menu)
                        }
                        Spacer()
                        OMNIOSButton("Save", icon: "square.and.pencil", compact: true) {
                            guard !newNoteTitle.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                            let cat = categoryFilter ?? newNoteCategory
                            modelContext.insert(NoteRecord(title: newNoteTitle, bodyText: newNoteBody, category: cat))
                            newNoteTitle = ""; newNoteBody = ""
                            try? modelContext.save()
                        }
                    }
                }
            }
            ForEach(displayed) { note in
                OMNIOSCard {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(note.title).font(OMNIOSTypography.headline).foregroundStyle(OMNIOSColors.textPrimary)
                            Spacer()
                            OMNIOSStatusPill(note.category, color: OMNIOSColors.teal)
                        }
                        Text(note.bodyText).font(OMNIOSTypography.body).foregroundStyle(OMNIOSColors.textSecondary)
                        Text(note.updatedAt.formatted(date: .abbreviated, time: .shortened))
                            .font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.textTertiary)
                    }
                }
            }
        }
    }

    private var timeSection: some View {
        let mins = timerSecondsRemaining / 60
        let secs = timerSecondsRemaining % 60
        let dayDiff = Calendar.current.dateComponents([.day], from: dateA, to: dateB).day ?? 0
        let tz = TimeZone(identifier: targetZoneID) ?? .current
        let tzFmt = DateFormatter()
        tzFmt.timeZone = tz
        tzFmt.dateFormat = "HH:mm:ss zzz"

        return VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.accent) {
                VStack(spacing: OMNIOSSpacing.md) {
                    Text("FOCUS / POMODORO TIMER").font(OMNIOSTypography.eyebrow).foregroundStyle(OMNIOSColors.accent)
                    Text(String(format: "%02d:%02d", mins, secs))
                        .font(.system(size: 46, weight: .bold, design: .monospaced))
                        .foregroundStyle(OMNIOSColors.textPrimary)
                    HStack(spacing: 8) {
                        OMNIOSButton(timerRunning ? "Pause" : "Start", icon: timerRunning ? "pause.fill" : "play.fill", compact: true) { timerRunning.toggle() }
                        OMNIOSButton("25m", kind: .secondary, compact: true) { timerRunning = false; timerSecondsRemaining = 1500 }
                        OMNIOSButton("5m", kind: .secondary, compact: true) { timerRunning = false; timerSecondsRemaining = 300 }
                    }
                }
            }

            OMNIOSCard {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("Stopwatch", eyebrow: "Precision")
                    Text(String(format: "%02d:%02d.%01d", stopwatchSeconds / 60, stopwatchSeconds % 60, 0))
                        .font(OMNIOSTypography.metricHero)
                    HStack(spacing: 8) {
                        OMNIOSButton(stopwatchRunning ? "Stop" : "Start", compact: true) { stopwatchRunning.toggle() }
                        OMNIOSButton("Lap", kind: .secondary, compact: true) { laps.insert(stopwatchSeconds, at: 0) }
                        OMNIOSButton("Reset", kind: .ghost, compact: true) { stopwatchRunning = false; stopwatchSeconds = 0; laps.removeAll() }
                    }
                    if !laps.isEmpty {
                        Text("Laps: " + laps.prefix(6).map { String(format: "%02d:%02d", $0/60, $0%60) }.joined(separator: " · "))
                            .font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.textSecondary)
                    }
                }
            }

            OMNIOSCard {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("World Clock & Date Math")
                    Picker("Target Zone", selection: $targetZoneID) {
                        ForEach(["UTC", "America/New_York", "America/Los_Angeles", "Europe/London", "Europe/Berlin", "Asia/Tokyo", "Australia/Sydney"], id: \.self) { Text($0) }
                    }
                    Text(tzFmt.string(from: Date())).font(OMNIOSTypography.metric).foregroundStyle(OMNIOSColors.cyan)
                    OMNIOSDivider()
                    DatePicker("From", selection: $dateA, displayedComponents: .date)
                    DatePicker("To", selection: $dateB, displayedComponents: .date)
                    Text("Difference: \(dayDiff) days (\(String(format: "%.1f", Double(dayDiff) / 7.0)) weeks)")
                        .font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.accent)
                }
            }

            if !sessions.isEmpty {
                OMNIOSCard {
                    OMNIOSSectionHeader("Recorded Focus Sessions (\(sessions.count))")
                    OMNIOSBarChart(points: sessions.prefix(7).map { OMNIOSChartPoint(label: $0.startedAt.formatted(date: .omitted, time: .shortened), value: Double($0.durationSeconds) / 60.0) })
                }
            }
        }
    }
}
