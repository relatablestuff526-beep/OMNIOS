import SwiftUI
import SwiftData

public struct CommandCenterView: View {
    @EnvironmentObject private var appState: OMNIOSAppState
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Query(sort: \DashboardWidgetRecord.sortOrder) private var widgets: [DashboardWidgetRecord]
    @Query private var tasks: [TaskRecord]
    @Query private var projects: [ProjectRecord]
    @Query private var notes: [NoteRecord]
    @Query private var habits: [HabitRecord]
    @Query private var transactions: [TransactionRecord]
    @Query private var flashcards: [FlashcardRecord]
    @Query(sort: \ActivityEventRecord.timestamp, order: .reverse) private var events: [ActivityEventRecord]
    @Query private var vaultItems: [VaultItemRecord]

    @State private var telemetry: DeviceTelemetrySnapshot? = nil
    @State private var now = Date()
    @State private var showQuickAdd = false
    @State private var quickTaskTitle = ""
    @State private var quickNoteTitle = ""
    @State private var quickNoteBody = ""
    @State private var quickMode = 0
    @State private var showTelemetryDetails = false

    private let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    public init() {}

    public var body: some View {
        OMNIOSScreen(accent: OMNIOSColors.accent) {
            ScrollView {
                VStack(alignment: .leading, spacing: OMNIOSSpacing.section) {
                    headerBlock
                    searchAndLauncherRow
                    layoutPresetStrip

                    ForEach(visibleWidgets) { widget in
                        renderWidget(widget)
                    }

                    quickActionsBar
                    Spacer(minLength: 92)
                }
                .padding(.horizontal, OMNIOSSpacing.screenHorizontal)
                .padding(.top, OMNIOSSpacing.sm)
            }
            .onReceive(timer) { date in
                now = date
            }
            .onAppear {
                telemetry = DiagnosticsService.snapshot()
                let dueCards = flashcards.filter { $0.nextReviewDate <= Date() }.count
                let openTasks = tasks.filter { !$0.isCompleted }.count
                appState.publishWidgetSummary(openTasks: openTasks, dueCards: dueCards, noteCount: notes.count)
            }
            .sheet(isPresented: $showQuickAdd) {
                quickAddSheet
            }
        }
    }

    private var visibleWidgets: [DashboardWidgetRecord] {
        let enabled = widgets.filter(\.isVisible)
        switch appState.dashboardLayout {
        case .minimal:
            return Array(enabled.filter { ["quickLaunch", "taskSummary"].contains($0.widgetType) })
        case .compact:
            return Array(enabled.prefix(4))
        case .balanced, .dense, .custom:
            return enabled
        }
    }

    // MARK: - Dynamic Header

    private var headerBlock: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: OMNIOSSpacing.xs) {
                    Circle()
                        .fill(OMNIOSColors.accent)
                        .frame(width: 7, height: 7)
                    Text("OMNIOS // COMMAND CORE")
                        .font(OMNIOSTypography.eyebrow)
                        .foregroundStyle(OMNIOSColors.accent)
                        .tracking(1.3)
                }
                Text(greetingText)
                    .font(OMNIOSTypography.display)
                    .foregroundStyle(OMNIOSColors.textPrimary)
                HStack(spacing: OMNIOSSpacing.sm) {
                    Text(now.formatted(date: .abbreviated, time: .shortened))
                        .font(OMNIOSTypography.codeSmall)
                        .foregroundStyle(OMNIOSColors.textSecondary)
                    Text("·")
                        .foregroundStyle(OMNIOSColors.textTertiary)
                    Text("\(DivisionCatalog.totalDivisions) Divisions")
                        .font(OMNIOSTypography.codeSmall)
                        .foregroundStyle(OMNIOSColors.textSecondary)
                }
            }
            Spacer()
            Button {
                appState.navigate(to: .securityVault)
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: appState.vaultAuth.isUnlocked ? "lock.open.fill" : "lock.shield.fill")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(appState.vaultAuth.isUnlocked ? OMNIOSColors.amber : OMNIOSColors.accent)
                    Text(appState.vaultAuth.isUnlocked ? "OPEN" : "VAULT")
                        .font(OMNIOSTypography.eyebrow)
                        .foregroundStyle(OMNIOSColors.textTertiary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(OMNIOSColors.surfaceElevated, in: RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous).stroke(OMNIOSColors.borderSubtle, lineWidth: OMNIOSBorders.hairline))
            }
            .accessibilityLabel("Open VaultOS")
        }
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: now)
        if hour < 12 { return "Good Morning" }
        if hour < 18 { return "Good Afternoon" }
        return "Good Evening"
    }

    // MARK: - Search & Command Palette Launcher

    private var searchAndLauncherRow: some View {
        HStack(spacing: OMNIOSSpacing.sm) {
            Button {
                appState.openPalette()
            } label: {
                HStack(spacing: OMNIOSSpacing.sm) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(OMNIOSColors.accent)
                    Text("Search 68 divisions, tools, notes, tasks...")
                        .font(OMNIOSTypography.subheadline)
                        .foregroundStyle(OMNIOSColors.textTertiary)
                        .lineLimit(1)
                    Spacer()
                    Text("⌘K")
                        .font(OMNIOSTypography.codeSmall)
                        .foregroundStyle(OMNIOSColors.textTertiary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(OMNIOSColors.surface, in: RoundedRectangle(cornerRadius: 6))
                }
                .padding(.horizontal, OMNIOSSpacing.md)
                .frame(minHeight: OMNIOSDimensions.searchBarHeight)
                .background(OMNIOSColors.surfaceRecessed, in: RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous).stroke(OMNIOSColors.borderSubtle, lineWidth: OMNIOSBorders.hairline))
            }
            .buttonStyle(.plain)

            Button {
                OMNIOSHaptics.impact(.light)
                showQuickAdd = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(OMNIOSColors.textInverse)
                    .frame(width: OMNIOSDimensions.searchBarHeight, height: OMNIOSDimensions.searchBarHeight)
                    .background(OMNIOSGradients.accentAction, in: RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous))
            }
            .accessibilityLabel("Quick capture")
        }
    }

    private var layoutPresetStrip: some View {
        HStack(spacing: OMNIOSSpacing.xs) {
            ProvenanceBadge(.offline, compact: true)
            OMNIOSStatusPill("0 API Keys", color: OMNIOSColors.accent, icon: "checkmark.seal.fill")
            Spacer()
            Menu {
                ForEach(OMNIOSDashboardLayout.allCases) { layout in
                    Button {
                        withAnimation(OMNIOSMotion.spring(reduceMotion: reduceMotion)) {
                            appState.dashboardLayout = layout
                        }
                    } label: {
                        Label(layout.rawValue, systemImage: appState.dashboardLayout == layout ? "checkmark" : "square.grid.2x2")
                    }
                }
                Divider()
                Button {
                    appState.navigate(to: .dashboardBuilder)
                } label: {
                    Label("Customize Widgets...", systemImage: "slider.horizontal.3")
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "rectangle.grid.2x2")
                    Text(appState.dashboardLayout.rawValue)
                }
                .font(OMNIOSTypography.caption2)
                .foregroundStyle(OMNIOSColors.textSecondary)
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(OMNIOSColors.surfaceElevated, in: Capsule())
                .overlay(Capsule().stroke(OMNIOSColors.borderSubtle, lineWidth: OMNIOSBorders.hairline))
            }
        }
    }

    // MARK: - Dynamic Widget Renderer

    @ViewBuilder
    private func renderWidget(_ widget: DashboardWidgetRecord) -> some View {
        switch widget.widgetType {
        case "quickLaunch":
            quickLaunchWidget
        case "taskSummary":
            taskAndProjectWidget
        case "systemStatus":
            systemTelemetryWidget
        case "financeSummary":
            financeSnapshotWidget
        case "habitSummary":
            habitSnapshotWidget
        case "recentActivity":
            recentActivityWidget
        case "pinnedDivisions":
            pinnedDivisionsWidget
        default:
            EmptyView()
        }
    }

    private var quickLaunchWidget: some View {
        VStack(alignment: .leading, spacing: OMNIOSSpacing.sm) {
            OMNIOSSectionHeader("Command Deck", eyebrow: "Quick Launch", trailingTitle: "All 68", action: {
                appState.selectedTab = .explore
            })
            let pinned: [ModuleDescriptor] = appState.favoriteIDs.compactMap { DivisionCatalog.descriptor(for: $0) }
            let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(pinned.prefix(appState.dashboardLayout == .dense ? 8 : 6)) { mod in
                    Button {
                        OMNIOSHaptics.impact(.light)
                        appState.navigate(to: mod.route)
                    } label: {
                        HStack(spacing: OMNIOSSpacing.sm) {
                            ZStack {
                                RoundedRectangle(cornerRadius: OMNIOSRadii.sm, style: .continuous)
                                    .fill(mod.sector.personality.accent.opacity(0.16))
                                    .frame(width: 36, height: 36)
                                Image(systemName: mod.icon)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(mod.sector.personality.accent)
                            }
                            VStack(alignment: .leading, spacing: 1) {
                                Text(mod.shortName)
                                    .font(OMNIOSTypography.subheadline.weight(.semibold))
                                    .foregroundStyle(OMNIOSColors.textPrimary)
                                    .lineLimit(1)
                                Text("Div \(mod.divisionNumber)")
                                    .font(OMNIOSTypography.caption2)
                                    .foregroundStyle(OMNIOSColors.textTertiary)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(10)
                        .background(OMNIOSColors.surface, in: RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous).stroke(OMNIOSColors.borderSubtle, lineWidth: OMNIOSBorders.hairline))
                    }
                    .buttonStyle(OMNIOSPressScaleStyle())
                }
            }
        }
    }

    private var taskAndProjectWidget: some View {
        let openTasks = tasks.filter { !$0.isCompleted }
        let completedCount = tasks.filter(\.isCompleted).count
        let pct = tasks.isEmpty ? 0.0 : Double(completedCount) / Double(tasks.count)
        let activeProjects = projects.filter { $0.status == "Active" }.count

        return OMNIOSCard(accent: OMNIOSColors.accent, elevated: true) {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: OMNIOSSpacing.xs) {
                            Text("OPERATIONS")
                                .font(OMNIOSTypography.eyebrow)
                                .foregroundStyle(OMNIOSColors.accent)
                            ProvenanceBadge(.userEntered, compact: true)
                        }
                        Text("Tasks & Projects")
                            .font(OMNIOSTypography.headline)
                            .foregroundStyle(OMNIOSColors.textPrimary)
                    }
                    Spacer()
                    OMNIOSProgressRing(progress: pct, size: 52, lineWidth: 6, accent: OMNIOSColors.accent, centerText: "\(Int(pct * 100))%")
                }

                HStack(spacing: OMNIOSSpacing.sm) {
                    OMNIOSMetricTile(label: "Open", value: "\(openTasks.count)", icon: "circle.dashed", accent: OMNIOSColors.amber)
                    OMNIOSMetricTile(label: "Done", value: "\(completedCount)", icon: "checkmark.circle.fill", accent: OMNIOSColors.accent)
                    OMNIOSMetricTile(label: "Projects", value: "\(activeProjects)", icon: "folder.fill", accent: OMNIOSColors.cyan)
                }

                if let next = openTasks.sorted(by: { $0.priority > $1.priority }).first {
                    HStack {
                        Image(systemName: "arrow.right.circle.fill").foregroundStyle(OMNIOSColors.accent)
                        Text("Top priority: \(next.title)")
                            .font(OMNIOSTypography.caption)
                            .foregroundStyle(OMNIOSColors.textSecondary)
                            .lineLimit(1)
                        Spacer()
                        Button("Open") { appState.navigate(to: .productivity) }
                            .font(OMNIOSTypography.caption)
                            .foregroundStyle(OMNIOSColors.accent)
                    }
                }
            }
        }
    }

    private var systemTelemetryWidget: some View {
        let totalDisk = telemetry?.totalDiskGB ?? 0
        let freeDisk = telemetry?.freeDiskGB ?? 0
        let freePct = totalDisk > 0 ? (freeDisk / totalDisk) : 0
        return OMNIOSCard {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: OMNIOSSpacing.xs) {
                            Text("SYSTEM TELEMETRY")
                                .font(OMNIOSTypography.eyebrow)
                                .foregroundStyle(OMNIOSColors.cyan)
                            ProvenanceBadge(.live, compact: true)
                        }
                        Text("Device, Storage & Security")
                            .font(OMNIOSTypography.headline)
                            .foregroundStyle(OMNIOSColors.textPrimary)
                    }
                    Spacer()
                    Button {
                        withAnimation(OMNIOSMotion.spring(reduceMotion: reduceMotion)) {
                            showTelemetryDetails.toggle()
                        }
                    } label: {
                        Image(systemName: showTelemetryDetails ? "chevron.up" : "chevron.down")
                            .foregroundStyle(OMNIOSColors.textSecondary)
                    }
                    .accessibilityLabel("Toggle telemetry details")
                }

                HStack(spacing: OMNIOSSpacing.sm) {
                    OMNIOSMetricTile(
                        label: "Free Disk",
                        value: telemetry == nil ? "—" : String(format: "%.1f GB", freeDisk),
                        detail: telemetry == nil ? "Reading..." : "\(Int(freePct * 100))% avail",
                        icon: "internaldrive.fill",
                        accent: OMNIOSColors.cyan
                    )
                    OMNIOSMetricTile(
                        label: "Link",
                        value: appState.networkMonitor.interfaceSummary,
                        detail: appState.networkMonitor.isConnected ? "Optional" : "Strict Offline",
                        icon: appState.networkMonitor.isConnected ? "wifi" : "wifi.slash",
                        accent: appState.networkMonitor.isConnected ? OMNIOSColors.accent : OMNIOSColors.slate
                    )
                    OMNIOSMetricTile(
                        label: "Vault",
                        value: "\(vaultItems.count)",
                        detail: appState.vaultAuth.isUnlocked ? "Unlocked" : "Sealed",
                        icon: "lock.fill",
                        accent: OMNIOSColors.mint
                    )
                }

                if showTelemetryDetails, let telemetry {
                    OMNIOSDivider()
                    VStack(alignment: .leading, spacing: 6) {
                        telemetryRow("Model", telemetry.deviceModel)
                        telemetryRow("OS", "\(telemetry.systemName) \(telemetry.systemVersion)")
                        telemetryRow("CPU / RAM", "\(telemetry.processorCount) cores · \(String(format: "%.1f GB", telemetry.physicalMemoryGB))")
                        telemetryRow("Battery", telemetry.batteryLevelPercent.map { "\($0)% (\(telemetry.batteryStateLabel))" } ?? "N/A on simulator")
                        telemetryRow("Sandbox Docs", ByteCountFormatter.string(fromByteCount: FileManagerService.appSandboxUsageBytes(), countStyle: .file))
                    }
                }
            }
        }
    }

    private func telemetryRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(OMNIOSTypography.caption)
                .foregroundStyle(OMNIOSColors.textTertiary)
            Spacer()
            Text(value)
                .font(OMNIOSTypography.codeSmall)
                .foregroundStyle(OMNIOSColors.textPrimary)
        }
    }

    private var financeSnapshotWidget: some View {
        let income = transactions.filter { $0.amount > 0 }.reduce(0) { $0 + $1.amount }
        let expense = transactions.filter { $0.amount < 0 }.reduce(0) { $0 + abs($1.amount) }
        let net = income - expense

        return OMNIOSCard {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.sm) {
                HStack {
                    Text("Ledger Snapshot").font(OMNIOSTypography.headline).foregroundStyle(OMNIOSColors.textPrimary)
                    Spacer()
                    ProvenanceBadge(.userEntered, compact: true)
                }
                HStack(spacing: OMNIOSSpacing.sm) {
                    OMNIOSMetricTile(label: "Net Cash Flow", value: String(format: "$%.0f", net), icon: "dollarsign.circle.fill", accent: net >= 0 ? OMNIOSColors.accent : OMNIOSColors.coral)
                    OMNIOSMetricTile(label: "Entries", value: "\(transactions.count)", detail: "In $\(Int(income)) · Out $\(Int(expense))", icon: "list.bullet.rectangle", accent: OMNIOSColors.amber)
                }
                Button("Open Finance Command →") { appState.navigate(to: .finance) }
                    .font(OMNIOSTypography.caption)
                    .foregroundStyle(OMNIOSColors.accent)
            }
        }
    }

    private var habitSnapshotWidget: some View {
        let bestStreak = habits.map(\.streak).max() ?? 0
        let dueCards = flashcards.filter { $0.nextReviewDate <= Date() }.count
        return OMNIOSCard {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.sm) {
                Text("Habits & Study Queue").font(OMNIOSTypography.headline).foregroundStyle(OMNIOSColors.textPrimary)
                HStack(spacing: OMNIOSSpacing.sm) {
                    OMNIOSMetricTile(label: "Best Streak", value: "\(bestStreak)d", detail: "\(habits.count) tracked", icon: "flame.fill", accent: OMNIOSColors.amber)
                    OMNIOSMetricTile(label: "Due Cards", value: "\(dueCards)", detail: "\(flashcards.count) total", icon: "graduationcap.fill", accent: OMNIOSColors.violet)
                }
                Button("Review Flashcards →") { appState.navigate(to: .learning) }
                    .font(OMNIOSTypography.caption)
                    .foregroundStyle(OMNIOSColors.accent)
            }
        }
    }

    private var recentActivityWidget: some View {
        OMNIOSCard {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.sm) {
                HStack {
                    Text("Recent Activity").font(OMNIOSTypography.headline).foregroundStyle(OMNIOSColors.textPrimary)
                    Spacer()
                    Button("See All") { appState.selectedTab = .activity }
                        .font(OMNIOSTypography.caption)
                        .foregroundStyle(OMNIOSColors.accent)
                }
                if events.isEmpty {
                    Text("Actions you perform across OMNIOS appear here locally — never fabricated.")
                        .font(OMNIOSTypography.caption)
                        .foregroundStyle(OMNIOSColors.textTertiary)
                        .padding(.vertical, OMNIOSSpacing.sm)
                } else {
                    ForEach(Array(events.prefix(4).enumerated()), id: \.element.id) { idx, ev in
                        OMNIOSTimelineRow(
                            title: ev.title,
                            subtitle: ev.detail,
                            timestamp: ev.timestamp.formatted(date: .omitted, time: .shortened),
                            icon: ev.icon,
                            accent: OMNIOSColors.accent,
                            isLast: idx == min(3, events.count - 1)
                        )
                    }
                }
            }
        }
    }

    private var pinnedDivisionsWidget: some View {
        VStack(alignment: .leading, spacing: OMNIOSSpacing.sm) {
            OMNIOSSectionHeader("Spotlight Tools", eyebrow: "Specialized Labs", trailingTitle: "Intelligence", action: {
                appState.navigate(to: .omniIntelligence)
            })
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach([ModuleRoute.weather, .developer, .calculators, .chemistryBiology, .mapsGeo, .cadWorkshop, .automation, .reporting], id: \.self) { route in
                        if let mod = DivisionCatalog.descriptor(for: route) {
                            Button {
                                appState.navigate(to: route)
                            } label: {
                                VStack(alignment: .leading, spacing: 8) {
                                    Image(systemName: mod.icon)
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundStyle(mod.sector.personality.accent)
                                    Text(mod.shortName)
                                        .font(OMNIOSTypography.subheadline.weight(.semibold))
                                        .foregroundStyle(OMNIOSColors.textPrimary)
                                    Text(mod.subtitle)
                                        .font(OMNIOSTypography.caption2)
                                        .foregroundStyle(OMNIOSColors.textTertiary)
                                        .lineLimit(2)
                                }
                                .padding(OMNIOSDensity.balanced.cardPadding - 2)
                                .frame(width: 158, alignment: .leading)
                                .background(OMNIOSColors.surface, in: RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous).stroke(mod.sector.personality.accent.opacity(0.28), lineWidth: OMNIOSBorders.hairline))
                            }
                            .buttonStyle(OMNIOSPressScaleStyle())
                        }
                    }
                }
            }
        }
    }

    private var quickActionsBar: some View {
        VStack(alignment: .leading, spacing: OMNIOSSpacing.sm) {
            OMNIOSSectionHeader("Quick Actions", eyebrow: "One-Tap")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    OMNIOSActionChip("New Task", icon: "plus.circle") { quickMode = 0; showQuickAdd = true }
                    OMNIOSActionChip("New Note", icon: "note.text.badge.plus", accent: OMNIOSColors.cyan) { quickMode = 1; showQuickAdd = true }
                    OMNIOSActionChip("Password Gen", icon: "key.fill", accent: OMNIOSColors.mint) { appState.navigate(to: .securityVault) }
                    OMNIOSActionChip("Export Report", icon: "doc.richtext", accent: OMNIOSColors.indigo) { appState.navigate(to: .reporting) }
                    OMNIOSActionChip("Diagnostics", icon: "gauge.medium", accent: OMNIOSColors.amber) { appState.navigate(to: .diagnostics) }
                    OMNIOSActionChip("Build Module", icon: "plus.square.dashed", accent: OMNIOSColors.violet) { appState.navigate(to: .customModules) }
                }
            }
        }
    }

    private var quickAddSheet: some View {
        NavigationStack {
            Form {
                Picker("Capture", selection: $quickMode) {
                    Text("Task").tag(0)
                    Text("Note").tag(1)
                }
                .pickerStyle(.segmented)

                if quickMode == 0 {
                    TextField("Task title", text: $quickTaskTitle)
                } else {
                    TextField("Note title", text: $quickNoteTitle)
                    TextField("Body text", text: $quickNoteBody, axis: .vertical).lineLimit(4...8)
                }
            }
            .navigationTitle("Quick Capture")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showQuickAdd = false } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if quickMode == 0 && !quickTaskTitle.trimmingCharacters(in: .whitespaces).isEmpty {
                            modelContext.insert(TaskRecord(title: quickTaskTitle))
                            OMNIOSPersistence.logActivity(in: modelContext, moduleId: "div01.productivity", title: "Task created", detail: quickTaskTitle, icon: "checkmark.circle")
                            quickTaskTitle = ""
                        } else if quickMode == 1 && !quickNoteTitle.trimmingCharacters(in: .whitespaces).isEmpty {
                            modelContext.insert(NoteRecord(title: quickNoteTitle, bodyText: quickNoteBody))
                            OMNIOSPersistence.logActivity(in: modelContext, moduleId: "div01.productivity", title: "Note saved", detail: quickNoteTitle, icon: "note.text")
                            quickNoteTitle = ""; quickNoteBody = ""
                        }
                        try? modelContext.save()
                        showQuickAdd = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
