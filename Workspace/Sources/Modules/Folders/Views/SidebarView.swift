import SwiftUI
import SwiftData

struct SidebarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Folder> { $0.parent == nil }, sort: \Folder.name) private var rootFolders: [Folder]
    @State private var folderViewModel: FolderViewModel?
    @State private var showingNewFolderSheet = false
    @State private var newFolderName = ""
    @Binding var selectedFolder: Folder?
    @Binding var selectedNote: Note?

    var body: some View {
        List(selection: $selectedFolder) {
            Section("Folders") {
                ForEach(rootFolders) { folder in
                    if let vm = folderViewModel {
                        FolderRow(folder: folder, viewModel: vm)
                            .onDrag { NSItemProvider(object: folder.id.uuidString as NSString) }
                            .onDrop(of: [.text], delegate: FolderDropDelegate(target: folder, viewModel: vm))
                    }
                }
            }
        }
        .listStyle(.sidebar)
        .toolbar {
            ToolbarItem {
                Button(action: { showingNewFolderSheet = true }) {
                    Label("New Folder", systemImage: "folder.badge.plus")
                }
            }
        }
        .sheet(isPresented: $showingNewFolderSheet) {
            VStack(spacing: 20) {
                Text("New Folder").font(.headline)
                TextField("Folder Name", text: $newFolderName)
                    .textFieldStyle(.roundedBorder)
                HStack {
                    Button("Cancel") { showingNewFolderSheet = false }
                    Spacer()
                    Button("Create") {
                        folderViewModel?.createFolder(name: newFolderName)
                        newFolderName = ""
                        showingNewFolderSheet = false
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
            .frame(width: 300)
        }
        .onAppear {
            folderViewModel = FolderViewModel(context: modelContext)
        }
    }
}

struct FolderDropDelegate: DropDelegate {
    let target: Folder
    let viewModel: FolderViewModel

    func performDrop(info: DropInfo) -> Bool {
        guard let item = info.itemProviders(for: [.text]).first else { return false }
        item.loadObject(ofClass: NSString.self) { string, error in
            if let uuidString = string as? String, let uuid = UUID(uuidString: uuidString) {
                DispatchQueue.main.async {
                    viewModel.moveFolderByID(uuid, to: target)
                }
            }
        }
        return true
    }
}

struct FolderRow: View {
    let folder: Folder
    let viewModel: FolderViewModel

    var body: some View {
        DisclosureGroup(
            content: {
                if let children = folder.children?.sorted(by: { $0.name < $1.name }) {
                    ForEach(children) { child in
                        FolderRow(folder: child, viewModel: viewModel)
                    }
                }
            },
            label: {
                Label(folder.name, systemImage: "folder")
                    .contextMenu {
                        Button("Delete", role: .destructive) {
                            viewModel.deleteFolder(folder)
                        }
                    }
            }
        )
    }
}
