import Foundation
import SwiftData
import SwiftUI

struct CommandAction: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let action: () -> Void
}

@Observable
final class CommandPaletteViewModel {
    var searchText = ""
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func getActions(onNoteCreate: @escaping (Note) -> Void, onFolderCreate: @escaping (Folder) -> Void, onAISuiteOpen: @escaping () -> Void) -> [CommandAction] {
        var actions: [CommandAction] = [
            CommandAction(title: "New Note", icon: "plus.circle") {
                let note = Note(title: "New Note")
                self.context.insert(note)
                onNoteCreate(note)
            },
            CommandAction(title: "New Folder", icon: "folder.badge.plus") {
                let folder = Folder(name: "New Folder")
                self.context.insert(folder)
                onFolderCreate(folder)
            },
            CommandAction(title: "New Document", icon: "doc.badge.plus") {
                let doc = Document(title: "New Document")
                self.context.insert(doc)
            },
            CommandAction(title: "Open AI Writing Suite", icon: "sparkles") {
                onAISuiteOpen()
            }
        ]

        // Search notes
        let noteDescriptor = FetchDescriptor<Note>(predicate: #Predicate<Note> {
            $0.title.contains(searchText) || searchText.isEmpty
        })
        if let notes = try? context.fetch(noteDescriptor) {
            actions.append(contentsOf: notes.prefix(5).map { note in
                CommandAction(title: "Open Note: \(note.title)", icon: "doc.text") {
                    onNoteCreate(note)
                }
            })
        }

        return actions.filter { $0.title.lowercased().contains(searchText.lowercased()) || searchText.isEmpty }
    }
}
