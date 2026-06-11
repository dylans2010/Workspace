import SwiftUI
import SwiftData

struct DocumentDetailView: View {
    @Bindable var document: Document
    private let exportService = ExportService()

    var body: some View {
        MarkdownEditorView(viewModel: EditorViewModel(document: document))
            .toolbar {
                ToolbarItem {
                    Menu {
                        Button("Export as PDF") {
                            exportService.exportAsPDF(content: document.content, title: document.title)
                        }
                        Button("Export as Markdown") {
                            exportService.exportAsMarkdown(content: document.content, title: document.title)
                        }
                        Button("Export as Plain Text") {
                            exportService.exportAsPlainText(content: document.content, title: document.title)
                        }
                    } label: {
                        Label("Export", systemImage: "square.and.arrow.up")
                    }
                }
            }
    }
}
