import SwiftUI
import SwiftData

struct MainContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedFolder: Folder?
    @State private var selectedNote: Note?
    @State private var selectedDocument: Document?
    @State private var showingCommandPalette = false
    @State private var showingAISuite = false

    var body: some View {
        NavigationSplitView {
            SidebarView(selectedFolder: $selectedFolder, selectedNote: $selectedNote)
        } content: {
            NoteListView(folder: selectedFolder, selectedNote: $selectedNote)
        } detail: {
            if let note = selectedNote {
                MarkdownEditorView(viewModel: EditorViewModel(note: note))
            } else {
                ContentUnavailableView("Select a Note", systemImage: "doc.text")
            }
        }
        .toolbar {
            ToolbarItem {
                Button(action: { showingAISuite = true }) {
                    Label("AI Writing Suite", systemImage: "sparkles")
                }
            }
        }
        .sheet(isPresented: $showingAISuite) {
            AIWritingSuiteView(contextText: selectedNote?.content ?? "")
                .frame(minWidth: 800, minHeight: 600)
        }
        .sheet(isPresented: $showingCommandPalette) {
            CommandPaletteView(
                viewModel: CommandPaletteViewModel(context: modelContext),
                onNoteSelected: { note in
                    selectedNote = note
                },
                onFolderSelected: { folder in
                    selectedFolder = folder
                }
            )
        }
        .keyboardShortcut("k", modifiers: .command) {
            showingCommandPalette = true
        }
    }
}
