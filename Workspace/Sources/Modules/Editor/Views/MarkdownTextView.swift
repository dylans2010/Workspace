import SwiftUI
import AppKit

struct MarkdownTextView: NSViewRepresentable {
    @Binding var text: String
    var onCommand: (String) -> Void
    private let engine = MarkdownEngine()

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true

        let textView = NSTextView()
        textView.isRichText = false
        textView.allowsUndo = true
        textView.autoresizingMask = [.width, .height]
        textView.delegate = context.coordinator
        textView.font = .monospacedSystemFont(ofSize: 13, weight: .regular)

        scrollView.documentView = textView
        return scrollView
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        guard let textView = nsView.documentView as? NSTextView else { return }

        if textView.string != text {
            let selectedRange = textView.selectedRange()
            textView.string = text
            // Apply syntax highlighting
            let highlighted = engine.highlight(text: text)
            textView.textStorage?.setAttributedString(highlighted)
            textView.setSelectedRange(selectedRange)
        } else {
            // Even if text is same, ensure highlighting is applied if needed (e.g., initial load)
            if textView.textStorage?.length == text.utf16.count {
                 // Potentially skip if already highlighted, but for simplicity we re-apply if it looks like plain text
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, NSTextViewDelegate {
        var parent: MarkdownTextView

        init(_ parent: MarkdownTextView) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            let newText = textView.string
            if parent.text != newText {
                parent.text = newText

                // Live highlighting while typing
                let highlighted = parent.engine.highlight(text: newText)
                let selectedRange = textView.selectedRange()
                textView.textStorage?.setAttributedString(highlighted)
                textView.setSelectedRange(selectedRange)
            }
        }
    }
}
