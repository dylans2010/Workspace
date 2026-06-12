import SwiftUI
import SwiftData

struct MainContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedFolder: Folder?
    @State private var selectedNote: Note?
    @State private var selectedDocument: Document?
    @State private var isDocumentsSelected = false
    @State private var showingCommandPalette = false
    @State private var showingAISuite = false
    @Query(sort: \Document.updatedAt, order: .reverse) private var documents: [Document]

    var body: some View {
        NavigationSplitView {
            SidebarView(selectedFolder: $selectedFolder, selectedNote: $selectedNote, isDocumentsSelected: $isDocumentsSelected)
        } content: {
            if isDocumentsSelected {
                List(documents, selection: $selectedDocument) { doc in
                    Text(doc.title)
                }
                .navigationTitle("Documents")
                .toolbar {
                    ToolbarItem {
                        Button(action: {
                            let newDoc = Document(title: "Untitled Document")
                            modelContext.insert(newDoc)
                            selectedDocument = newDoc
                        }) {
                            Label("New Document", systemImage: "plus")
                        }
                    }
                }
            } else {
                NoteListView(folder: selectedFolder, selectedNote: $selectedNote)
            }
        } detail: {
            if isDocumentsSelected {
                if let doc = selectedDocument {
                    DocumentDetailView(document: doc)
                } else {
                    ContentUnavailableView("Select a Document", systemImage: "doc.on.doc")
                }
            } else {
                if let note = selectedNote {
                    MarkdownEditorView(viewModel: EditorViewModel(note: note))
                } else {
                    ContentUnavailableView("Select a Note", systemImage: "doc.text")
                }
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
                },
                onAISuiteSelected: {
                    showingAISuite = true
                }
            )
        }
        .background {
            Button("") {
                showingCommandPalette = true
            }
            .keyboardShortcut("k", modifiers: .command)
            .opacity(0)
        }
    }
}
