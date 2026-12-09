import SwiftUI

struct MainTabView: View {
    let repository: VaultRepository
    @EnvironmentObject private var container: AppContainer
    @StateObject private var vaults: VaultsModel
    @StateObject private var settings: SettingsModel
    @StateObject private var sessions: SessionStore

    init(repository: VaultRepository) {
        self.repository = repository
        _vaults = StateObject(wrappedValue: VaultsModel(repository: repository))
        _settings = StateObject(wrappedValue: SettingsModel(repository: repository))
        _sessions = StateObject(wrappedValue: SessionStore(repository: repository))
    }

    var body: some View {
        TabView {
            VaultsView(model: vaults)
                .tabItem { Label("Vaults", systemImage: "lock.rectangle.stack") }
                .accessibilityIdentifier("tab.vaults")
            ConnectionsView(store: sessions)
                .tabItem { Label("Connections", systemImage: "bolt.horizontal") }
                .badge(sessions.liveCount)
                .accessibilityIdentifier("tab.connections")
            SettingsView(model: settings)
                .tabItem { Label("Profile", systemImage: "person.crop.circle") }
                .accessibilityIdentifier("tab.settings")
        }
        .tint(Theme.terminalKeyActive)
        .environmentObject(sessions)
        .preferredColorScheme(settings.colorScheme)
        .fullScreenCover(isPresented: $sessions.terminalPresented) {
            TerminalScreen(store: sessions, settings: settings, uiTestMode: container.uiTestMode)
        }
        .task {
            settings.load()
            vaults.reload()
        }
    }
}
