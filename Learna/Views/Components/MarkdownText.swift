import SwiftUI

struct MarkdownText: View {
    let text: String

    var body: some View {
        if let attributed = try? AttributedString(markdown: text, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)) {
            Text(attributed)
                .textSelection(.enabled)
        } else {
            Text(text)
                .textSelection(.enabled)
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 16) {
        MarkdownText(text: "**Bold** and *italic* text")
        MarkdownText(text: "Here is `inline code` in a sentence")
        MarkdownText(text: "A list:\n- Item one\n- Item two\n- Item three")
    }
    .padding()
}
