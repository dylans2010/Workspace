import Foundation
import SwiftUI
import SwiftData

@Observable
final class EditorViewModel {
    var note: Note?
    var document: Document?

    var title: String {
        get { note?.title ?? document?.title ?? "" }
        set {
            if let note = note { note.title = newValue }
            else if let document = document { document.title = newValue }
        }
    }

    var content: String {
        get { note?.content ?? document?.content ?? "" }
        set {
            if let note = note { note.content = newValue }
            else if let document = document { document.content = newValue }
        }
    }

    init(note: Note? = nil, document: Document? = nil) {
        self.note = note
        self.document = document
    }
}
