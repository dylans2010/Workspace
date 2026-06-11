import Foundation
import SwiftData
import SwiftUI

@Observable
final class DocumentViewModel {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func createDocument(title: String) -> Document {
        let newDocument = Document(title: title)
        context.insert(newDocument)
        try? context.save()
        return newDocument
    }

    func deleteDocument(_ document: Document) {
        context.delete(document)
        try? context.save()
    }
}
