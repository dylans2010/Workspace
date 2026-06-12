import SwiftUI

struct CommandPaletteView: View {
    @Bindable var viewModel: CommandPaletteViewModel
    @Environment(\.dismiss) private var dismiss
    var onNoteSelected: (Note) -> Void
    var onFolderSelected: (Folder) -> Void
    var onAISuiteSelected: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Type a command or search...", text: $viewModel.searchText)
                    .textFieldStyle(.plain)
                    .font(.title3)
            }
            .padding()

            Divider()

            List(viewModel.getActions(onNoteCreate: { note in
                onNoteSelected(note)
                dismiss()
            }, onFolderCreate: { folder in
                onFolderSelected(folder)
                dismiss()
            }, onAISuiteOpen: {
                onAISuiteSelected()
                dismiss()
            })) { action in
                Button(action: action.action) {
                    HStack {
                        Image(systemName: action.icon)
                            .frame(width: 24)
                        Text(action.title)
                        Spacer()
                        Text("↩").foregroundColor(.secondary)
                    }
                }
                .buttonStyle(.plain)
                .padding(.vertical, 4)
            }
            .listStyle(.plain)
            .frame(maxHeight: 300)
        }
        .frame(width: 500)
        .background(VisualEffectView(material: .hudWindow, blendingMode: .withinWindow))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.secondary.opacity(0.5), lineWidth: 1)
        )
    }
}

struct VisualEffectView: NSViewRepresentable {
    let material: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}
