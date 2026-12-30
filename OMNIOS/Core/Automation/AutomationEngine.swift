import Foundation
import SwiftData

public enum WorkflowActionType: String, CaseIterable, Codable, Identifiable {
    case createTask = "Create Task"
    case createNote = "Create Note"
    case logActivity = "Log Activity"
    case scheduleReminder = "Schedule Local Notification"
    case auditStats = "Compute Workspace Snapshot"

    public var id: String { rawValue }
    public var icon: String {
        switch self {
        case .createTask: "checkmark.circle"
        case .createNote: "note.text"
        case .logActivity: "bolt.fill"
        case .scheduleReminder: "bell.badge"
        case .auditStats: "chart.bar.fill"
        }
    }
}

public struct WorkflowStep: Codable, Identifiable, Hashable {
    public var id: UUID = UUID()
    public var action: WorkflowActionType
    public var title: String
    public var payload: String
    public var condition: String // Always, IfOpenTasksGT0, IfLowStock

    public init(action: WorkflowActionType, title: String, payload: String = "", condition: String = "Always") {
        self.action = action
        self.title = title
        self.payload = payload
        self.condition = condition
    }
}

public struct WorkflowTemplate: Identifiable {
    public let id: String
    public let name: String
    public let summary: String
    public let triggerType: String
    public let steps: [WorkflowStep]
}

public enum AutomationEngine {
    public static let templates: [WorkflowTemplate] = [
        WorkflowTemplate(
            id: "morning-brief",
            name: "Daily Command Brief",
            summary: "Logs a workspace stats snapshot and opens a prioritized review note.",
            triggerType: "Manual",
            steps: [
                WorkflowStep(action: .auditStats, title: "Workspace Snapshot", payload: "Summarize tasks, habits, and low stock"),
                WorkflowStep(action: .createNote, title: "Daily Command Check-In", payload: "Review top 3 priorities and overdue items."),
                WorkflowStep(action: .logActivity, title: "Brief Executed", payload: "Daily Command Brief completed offline.")
            ]
        ),
        WorkflowTemplate(
            id: "emergency-drill",
            name: "Preparedness Audit",
            summary: "Checks supply stock levels and creates a follow-up restock task if needed.",
            triggerType: "Manual",
            steps: [
                WorkflowStep(action: .auditStats, title: "Check Supply Thresholds", payload: "Emergency inventory audit"),
                WorkflowStep(action: .createTask, title: "Restock Emergency Kit Items", payload: "Verify expiring water, batteries, and first-aid items.", condition: "IfLowStock"),
                WorkflowStep(action: .logActivity, title: "Preparedness Audit Logged", payload: "Checked emergency inventory thresholds.")
            ]
        ),
        WorkflowTemplate(
            id: "focus-sprint",
            name: "Focus Sprint Setup",
            summary: "Creates a sprint task and schedules an optional local 25-minute reminder.",
            triggerType: "ScheduledLocal",
            steps: [
                WorkflowStep(action: .createTask, title: "Deep Focus Sprint (25m)", payload: "Complete one high-priority milestone without distractions."),
                WorkflowStep(action: .scheduleReminder, title: "Focus Sprint Complete", payload: "1500"),
                WorkflowStep(action: .logActivity, title: "Sprint Initiated", payload: "25-minute deep focus workflow started.")
            ]
        )
    ]

    public static func decodeSteps(_ json: String) -> [WorkflowStep] {
        guard let data = json.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([WorkflowStep].self, from: data) else {
            return []
        }
        return decoded
    }

    public static func encodeSteps(_ steps: [WorkflowStep]) -> String {
        guard let data = try? JSONEncoder().encode(steps),
              let str = String(data: data, encoding: .utf8) else {
            return "[]"
        }
        return str
    }

    public static func validate(name: String, steps: [WorkflowStep]) -> [String] {
        var issues: [String] = []
        if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            issues.append("Workflow name cannot be empty.")
        }
        if steps.isEmpty {
            issues.append("Add at least one action step.")
        }
        for (i, step) in steps.enumerated() where step.title.trimmingCharacters(in: .whitespaces).isEmpty {
            issues.append("Step \(i + 1) requires a title.")
        }
        return issues
    }

    @MainActor
    public static func execute(workflow: AutomationWorkflowRecord, in context: ModelContext) -> AutomationRunRecord {
        let steps = decodeSteps(workflow.stepsJSON)
        guard !steps.isEmpty else {
            let fail = AutomationRunRecord(workflowId: workflow.id, workflowName: workflow.name, succeeded: false, logText: "Aborted: workflow contains zero executable steps.")
            context.insert(fail)
            try? context.save()
            return fail
        }

        let openTasks = ((try? context.fetch(FetchDescriptor<TaskRecord>())) ?? []).filter { !$0.isCompleted }.count
        let lowStock = ((try? context.fetch(FetchDescriptor<InventoryItemRecord>())) ?? []).filter { $0.quantity <= $0.minThreshold && $0.minThreshold > 0 }.count
        let notesCount = (try? context.fetchCount(FetchDescriptor<NoteRecord>())) ?? 0

        var logs: [String] = ["Started '\(workflow.name)' (\(steps.count) steps) at \(ISO8601DateFormatter().string(from: Date()))"]
        for (idx, step) in steps.enumerated() {
            // Evaluate condition
            if step.condition == "IfOpenTasksGT0" && openTasks == 0 {
                logs.append("[\(idx + 1)] SKIP \(step.title) (open tasks = 0)")
                continue
            }
            if step.condition == "IfLowStock" && lowStock == 0 {
                logs.append("[\(idx + 1)] SKIP \(step.title) (no low-stock items)")
                continue
            }

            switch step.action {
            case .createTask:
                context.insert(TaskRecord(title: step.title, notes: step.payload, status: "Backlog", priority: 2))
                logs.append("[\(idx + 1)] OK Task created: \(step.title)")
            case .createNote:
                let body = step.payload.isEmpty ? "Generated by workflow '\(workflow.name)'." : step.payload
                context.insert(NoteRecord(title: step.title, bodyText: body, category: "Note", tagsCSV: "automation"))
                logs.append("[\(idx + 1)] OK Note saved: \(step.title)")
            case .logActivity:
                OMNIOSPersistence.logActivity(in: context, moduleId: "div20.automation", title: step.title, detail: step.payload, icon: "gearshape.2.fill", provenance: .offline)
                logs.append("[\(idx + 1)] OK Activity logged: \(step.title)")
            case .scheduleReminder:
                let seconds = Double(step.payload) ?? 60
                NotificationService.scheduleLocal(title: step.title, body: "Scheduled by OMNIOS workflow '\(workflow.name)'.", afterSeconds: max(5, seconds))
                logs.append("[\(idx + 1)] OK Notification queued (+\(Int(max(5, seconds)))s if permitted)")
            case .auditStats:
                logs.append("[\(idx + 1)] OK Snapshot: \(openTasks) open tasks, \(notesCount) notes, \(lowStock) low-stock items")
            }
        }

        workflow.lastRunAt = Date()
        workflow.runCount += 1
        let run = AutomationRunRecord(workflowId: workflow.id, workflowName: workflow.name, succeeded: true, logText: logs.joined(separator: "\n"))
        context.insert(run)
        try? context.save()
        return run
    }
}
