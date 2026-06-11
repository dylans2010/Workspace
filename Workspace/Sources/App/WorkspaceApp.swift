import SwiftUI
import SwiftData

@main
struct WorkspaceApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            MainContentView()
                .modelContainer(persistenceController.container)
        }

        Settings {
            SettingsView()
        }
    }
}
