import Foundation
import SwiftData
import SwiftUI

@Observable
final class FolderViewModel {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func createFolder(name: String, parent: Folder? = nil) {
        let newFolder = Folder(name: name, parent: parent)
        context.insert(newFolder)
        if let parent = parent {
            if parent.children == nil {
                parent.children = []
            }
            parent.children?.append(newFolder)
        }
        try? context.save()
    }

    func deleteFolder(_ folder: Folder) {
        context.delete(folder)
        try? context.save()
    }

    func moveFolder(_ folder: Folder, to newParent: Folder?) {
        if folder.id == newParent?.id { return }

        // Remove from old parent if exists
        if let oldParent = folder.parent {
            oldParent.children?.removeAll(where: { $0.id == folder.id })
        }

        folder.parent = newParent
        if let newParent = newParent {
            if newParent.children == nil {
                newParent.children = []
            }
            newParent.children?.append(folder)
        }

        folder.updatedAt = Date()
        try? context.save()
    }

    func moveFolderByID(_ id: UUID, to newParent: Folder?) {
        let descriptor = FetchDescriptor<Folder>(predicate: #Predicate<Folder> { $0.id == id })
        if let folders = try? context.fetch(descriptor), let folder = folders.first {
            moveFolder(folder, to: newParent)
        }
    }
}
