import SwiftUI
import SwiftData

@main
struct OMNIOSApp: App {
    @StateObject private var appState = OMNIOSAppState()
    @Environment(\.scenePhase) private var scenePhase
    private let modelContainer: ModelContainer

    init() {
        self.modelContainer = OMNIOSPersistence.makeContainer()
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(appState)
                .environment(\.omniosDensity, appState.density)
                .preferredColorScheme(appState.appearance.colorScheme)
                .tint(OMNIOSColors.accent)
                .onAppear {
                    appState.vaultAuth.autoLockSeconds = appState.autoLockSeconds
                    appState.vaultAuth.clipboardTTLSeconds = appState.clipboardTTLSeconds
                    OMNIOSPersistence.seedDefaultLayoutIfNeeded(in: modelContainer.mainContext)
                }
                .onChange(of: scenePhase) { _, phase in
                    if phase == .background || phase == .inactive {
                        appState.vaultAuth.enforceAutoLockIfExpired()
                    }
                }
        }
        .modelContainer(modelContainer)
    }
}
