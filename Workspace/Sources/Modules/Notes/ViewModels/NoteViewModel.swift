import Foundation
import SwiftData
import SwiftUI

@Observable
final class NoteViewModel {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func createNote(title: String, folder: Folder?) -> Note {
        let newNote = Note(title: title, folder: folder)
        context.insert(newNote)
        if let folder = folder {
            if folder.notes == nil {
                folder.notes = []
            }
            folder.notes?.append(newNote)
        }
        try? context.save()
        return newNote
    }

    func updateNote(_ note: Note, title: String, content: String) {
        note.title = title
        note.content = content
        note.updatedAt = Date()
        try? context.save()
    }

    func deleteNote(_ note: Note) {
        context.delete(note)
        try? context.save()
    }

    func moveNote(_ note: Note, to folder: Folder?) {
        note.folder = folder
        note.updatedAt = Date()
        try? context.save()
    }
}
