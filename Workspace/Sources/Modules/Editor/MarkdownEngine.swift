import Foundation
import SwiftUI
import AppKit

struct MarkdownEngine {
    func parse(markdown: String) -> AttributedString {
        do {
            let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
            var attributedString = try AttributedString(markdown: markdown, options: options)

            // Basic custom highlighting logic for code blocks and headers in the preview
            return attributedString
        } catch {
            return AttributedString(markdown)
        }
    }

    func highlight(text: String) -> NSAttributedString {
        let attributedString = NSMutableAttributedString(string: text)
        let range = NSRange(location: 0, length: text.utf16.count)

        attributedString.addAttribute(.foregroundColor, value: NSColor.labelColor, range: range)
        attributedString.addAttribute(.font, value: NSFont.monospacedSystemFont(ofSize: 13, weight: .regular), range: range)

        // Headers
        highlightRegex(pattern: "^#+ .*", in: attributedString, color: .systemBlue, bold: true)
        // Bold
        highlightRegex(pattern: "\\*\\*.*?\\*\\*", in: attributedString, color: .labelColor, bold: true)
        // Italic
        highlightRegex(pattern: "\\*.*?\\*", in: attributedString, color: .labelColor, italic: true)
        // Links
        highlightRegex(pattern: "\\[.*?\\]\\(.*?\\)", in: attributedString, color: .systemLinkColor)
        // Code blocks
        highlightRegex(pattern: "```[\\s\\S]*?```", in: attributedString, color: .systemGray)

        return attributedString
    }

    private func highlightRegex(pattern: String, in attributedString: NSMutableAttributedString, color: NSColor, bold: Bool = false, italic: Bool = false) {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.anchorsMatchLines]) else { return }
        let matches = regex.matches(in: attributedString.string, options: [], range: NSRange(location: 0, length: attributedString.string.utf16.count))

        for match in matches {
            attributedString.addAttribute(.foregroundColor, value: color, range: match.range)
            if bold {
                let currentFont = attributedString.attribute(.font, at: match.range.location, effectiveRange: nil) as? NSFont ?? NSFont.systemFont(ofSize: 13)
                if let boldFont = NSFontManager.shared.convert(currentFont, toHaveTrait: .boldFontMask) {
                    attributedString.addAttribute(.font, value: boldFont, range: match.range)
                }
            }
        }
    }
}
