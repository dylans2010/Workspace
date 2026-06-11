import SwiftUI
import SwiftData

struct NoteListView: View {
    let folder: Folder?
    @Binding var selectedNote: Note?
    @Environment(\.modelContext) private var modelContext
    @Query private var allNotes: [Note]
    @State private var noteViewModel: NoteViewModel?

    private var filteredNotes: [Note] {
        if let folder = folder {
            return allNotes.filter { $0.folder?.id == folder.id }.sorted(by: { $0.updatedAt > $1.updatedAt })
        } else {
            return allNotes.filter { $0.folder == nil }.sorted(by: { $0.updatedAt > $1.updatedAt })
        }
    }

    var body: some View {
        List(filteredNotes, selection: $selectedNote) { note in
            VStack(alignment: .leading) {
                Text(note.title)
                    .font(.headline)
                Text(note.updatedAt, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .contextMenu {
                Button("Delete", role: .destructive) {
                    noteViewModel?.deleteNote(note)
                }
            }
        }
        .navigationTitle(folder?.name ?? "All Notes")
        .toolbar {
            ToolbarItem {
                Button(action: {
                    let newNote = noteViewModel?.createNote(title: "Untitled Note", folder: folder)
                    selectedNote = newNote
                }) {
                    Label("New Note", systemImage: "plus")
                }
            }
        }
        .onAppear {
            noteViewModel = NoteViewModel(context: modelContext)
        }
    }
}
