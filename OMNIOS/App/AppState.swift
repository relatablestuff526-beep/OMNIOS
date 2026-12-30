import SwiftUI
import SwiftData

public enum OMNIOSDashboardLayout: String, CaseIterable, Identifiable, Codable {
    case compact = "Compact"
    case balanced = "Balanced"
    case dense = "Information-Dense"
    case minimal = "Minimal"
    case custom = "Custom"
    public var id: String { rawValue }
}

public enum OMNIOSPrimaryTab: Int, CaseIterable, Identifiable {
    case command = 0
    case explore = 1
    case workspace = 2
    case activity = 3
    case settings = 4

    public var id: Int { rawValue }
    public var title: String {
        switch self {
        case .command: "Command"
        case .explore: "Divisions"
        case .workspace: "Workspace"
        case .activity: "Activity"
        case .settings: "Settings"
        }
    }

    public var icon: String {
        switch self {
        case .command: "command.square.fill"
        case .explore: "square.grid.3x3.fill"
        case .workspace: "tray.full.fill"
        case .activity: "waveform.path.ecg"
        case .settings: "slider.horizontal.3"
        }
    }
}

@MainActor
public final class OMNIOSAppState: ObservableObject {
    @Published public var selectedTab: OMNIOSPrimaryTab = .command
    @Published public var navPath: [ModuleRoute] = []
    @Published public var showCommandPalette: Bool = false
    @Published public var paletteInitialQuery: String = ""

    @AppStorage("omnios.appearance") public var appearanceRaw: String = OMNIOSAppearance.dark.rawValue
    @AppStorage("omnios.density") public var densityRaw: String = OMNIOSDensity.balanced.rawValue
    @AppStorage("omnios.dashboardLayout") public var dashboardLayoutRaw: String = OMNIOSDashboardLayout.balanced.rawValue
    @AppStorage("omnios.favoritesCSV") private var favoritesCSV: String = "div01.productivity,div03.security,div08.calculators,div10.developer,div02.weather,div04.finance"
    @AppStorage("omnios.recentRoutesCSV") private var recentRoutesCSV: String = ""
    @AppStorage("omnios.autoLockSeconds") public var autoLockSeconds: Int = 180
    @AppStorage("omnios.clipboardTTL") public var clipboardTTLSeconds: Int = 45

    public let vaultAuth = VaultAuthService()
    public let networkMonitor = NetworkStatusMonitor()

    public init() {}

    public var appearance: OMNIOSAppearance {
        get { OMNIOSAppearance(rawValue: appearanceRaw) ?? .dark }
        set { appearanceRaw = newValue.rawValue; objectWillChange.send() }
    }

    public var density: OMNIOSDensity {
        get { OMNIOSDensity(rawValue: densityRaw) ?? .balanced }
        set { densityRaw = newValue.rawValue; objectWillChange.send() }
    }

    public var dashboardLayout: OMNIOSDashboardLayout {
        get { OMNIOSDashboardLayout(rawValue: dashboardLayoutRaw) ?? .balanced }
        set { dashboardLayoutRaw = newValue.rawValue; objectWillChange.send() }
    }

    public var favoriteIDs: [String] {
        favoritesCSV.split(separator: ",").map(String.init).filter { !$0.isEmpty }
    }

    public func isFavorite(_ moduleId: String) -> Bool {
        favoriteIDs.contains(moduleId)
    }

    public func toggleFavorite(_ moduleId: String) {
        var list = favoriteIDs
        if let idx = list.firstIndex(of: moduleId) {
            list.remove(at: idx)
        } else {
            list.append(moduleId)
        }
        favoritesCSV = list.joined(separator: ",")
        objectWillChange.send()
    }

    public var recentRoutes: [ModuleRoute] {
        recentRoutesCSV.split(separator: ",").compactMap { ModuleRoute(rawValue: String($0)) }
    }

    public func navigate(to route: ModuleRoute) {
        selectedTab = .command
        if navPath.last != route {
            navPath.append(route)
        }
        var recents = recentRoutes.filter { $0 != route }
        recents.insert(route, at: 0)
        recentRoutesCSV = recents.prefix(8).map(\.rawValue).joined(separator: ",")
        objectWillChange.send()
    }

    public func openPalette(query: String = "") {
        paletteInitialQuery = query
        showCommandPalette = true
    }

    /// Syncs minimal non-sensitive counts into UserDefaults for optional WidgetKit display.
    public func publishWidgetSummary(openTasks: Int, dueCards: Int, noteCount: Int) {
        let defaults = UserDefaults.standard
        defaults.set(openTasks, forKey: "omnios.widget.openTasks")
        defaults.set(dueCards, forKey: "omnios.widget.dueCards")
        defaults.set(noteCount, forKey: "omnios.widget.noteCount")
        defaults.set(DivisionCatalog.totalDivisions, forKey: "omnios.widget.divisionCount")
    }
}
