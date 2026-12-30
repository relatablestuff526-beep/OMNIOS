import SwiftUI
import SwiftData

public struct AutomationStudioView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \AutomationWorkflowRecord.createdAt, order: .reverse) private var workflows: [AutomationWorkflowRecord]
    @Query(sort: \AutomationRunRecord.executedAt, order: .reverse) private var runs: [AutomationRunRecord]

    @State private var newName = ""
    @State private var newSummary = ""
    @State private var newAction: WorkflowActionType = .createTask
    @State private var newStepTitle = ""
    @State private var lastLog: String? = nil

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Automation & Workflow Designer",
                    subtitle: "Visual cross-module workflow composer, templates, conditional steps & execution audit log.",
                    icon: "gearshape.2.fill",
                    personality: DivisionSector.intelligence.personality,
                    provenance: .offline,
                    divisionLabel: "DIV 20 · 52"
                )
                DisclaimerBanner(
                    icon: "info.circle.fill",
                    text: "iOS prohibits continuous unrestricted background scripts. OMNIOS runs workflows on user trigger or via local scheduled notification reminders only.",
                    accent: OMNIOSColors.cyan
                )

                OMNIOSCard(accent: OMNIOSColors.accent) {
                    VStack(alignment: .leading, spacing: 8) {
                        OMNIOSSectionHeader("Quick-Install Templates")
                        ForEach(AutomationEngine.templates) { tpl in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(tpl.name).font(OMNIOSTypography.subheadline.weight(.semibold))
                                    Text(tpl.summary).font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.textSecondary)
                                }
                                Spacer()
                                OMNIOSButton("Install", compact: true) {
                                    modelContext.insert(AutomationWorkflowRecord(
                                        name: tpl.name,
                                        summary: tpl.summary,
                                        triggerType: tpl.triggerType,
                                        stepsJSON: AutomationEngine.encodeSteps(tpl.steps)
                                    ))
                                    try? modelContext.save()
                                }
                            }
                            OMNIOSDivider()
                        }
                    }
                }

                OMNIOSCard {
                    VStack(spacing: 8) {
                        OMNIOSSectionHeader("Create Custom Workflow")
                        TextField("Workflow name", text: $newName).textFieldStyle(.roundedBorder)
                        TextField("Description", text: $newSummary).textFieldStyle(.roundedBorder)
                        Picker("Action", selection: $newAction) {
                            ForEach(WorkflowActionType.allCases) { Text($0.rawValue).tag($0) }
                        }
                        TextField("Step title", text: $newStepTitle).textFieldStyle(.roundedBorder)
                        OMNIOSButton("Save Workflow", icon: "plus.circle.fill") {
                            let step = WorkflowStep(action: newAction, title: newStepTitle)
                            let issues = AutomationEngine.validate(name: newName, steps: [step])
                            guard issues.isEmpty else { lastLog = issues.joined(separator: " "); return }
                            modelContext.insert(AutomationWorkflowRecord(name: newName, summary: newSummary, stepsJSON: AutomationEngine.encodeSteps([step])))
                            newName = ""; newSummary = ""; newStepTitle = ""
                            try? modelContext.save()
                        }
                    }
                }

                if let lastLog {
                    OMNIOSCard(accent: OMNIOSColors.cyan) {
                        Text(lastLog).font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.cyan)
                    }
                }

                ForEach(workflows) { wf in
                    OMNIOSCard(accent: OMNIOSColors.violet, padding: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(wf.name).font(OMNIOSTypography.headline)
                                Spacer()
                                OMNIOSStatusPill("Runs: \(wf.runCount)", color: OMNIOSColors.violet)
                            }
                            Text(wf.summary).font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textSecondary)
                            HStack {
                                OMNIOSButton("Run Now", icon: "play.fill", compact: true, accent: OMNIOSColors.accent) {
                                    let run = AutomationEngine.execute(workflow: wf, in: modelContext)
                                    lastLog = run.logText
                                }
                                Spacer()
                                Button("Delete", role: .destructive) { modelContext.delete(wf); try? modelContext.save() }.font(.caption)
                            }
                        }
                    }
                }

                if !runs.isEmpty {
                    OMNIOSCard {
                        OMNIOSSectionHeader("Execution History (\(runs.count))")
                        ForEach(runs.prefix(8)) { r in
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(r.succeeded ? "✓" : "✗") \(r.workflowName) · \(r.executedAt.formatted(date: .omitted, time: .shortened))")
                                    .font(OMNIOSTypography.caption.weight(.semibold))
                                Text(r.logText).font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.textSecondary).lineLimit(3)
                            }
                            OMNIOSDivider()
                        }
                    }
                }
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }
}
