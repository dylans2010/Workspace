import Foundation
import SwiftData

@MainActor
final class PersistenceController {
    static let shared = PersistenceController()

    let container: ModelContainer

    private init() {
        let schema = Schema([
            Folder.self,
            Note.self,
            Document.self
        ])

        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }

    var context: ModelContext {
        container.mainContext
    }

    func save() {
        do {
            try context.save()
        } catch {
            print("Error saving context: \(error)")
        }
    }
}
