import SwiftUI

struct MarkdownEditorView: View {
    @Bindable var viewModel: EditorViewModel
    @State private var isPreviewMode = false
    private let engine = MarkdownEngine()

    var body: some View {
        VStack(spacing: 0) {
            Group {
                Button("Bold") { viewModel.content += "**bold**" }.keyboardShortcut("b", modifiers: .command)
                Button("Italic") { viewModel.content += "*italic*" }.keyboardShortcut("i", modifiers: .command)
            }
            .opacity(0).frame(width: 0, height: 0)

            HStack {
                TextField("Title", text: $viewModel.title)
                    .textFieldStyle(.plain)
                    .font(.title)
                    .bold()

                Spacer()

                Picker("View", selection: $isPreviewMode) {
                    Text("Edit").tag(false)
                    Text("Preview").tag(true)
                }
                .pickerStyle(.segmented)
                .frame(width: 150)
            }
            .padding()

            Divider()

            if isPreviewMode {
                ScrollView {
                    Text(engine.parse(markdown: viewModel.content))
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .background(Color(NSColor.textBackgroundColor))
            } else {
                MarkdownTextView(text: $viewModel.content, onCommand: { _ in })
                    .padding(5)
            }
        }
    }
}
