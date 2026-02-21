import SwiftUI

struct MessageBubble: View {
    let message: Message
    let spaceColor: Color
    let isLastAssistantMessage: Bool
    var onCopy: () -> Void
    var onRegenerate: (() -> Void)?

    var body: some View {
        HStack(alignment: .top) {
            if message.isUser {
                Spacer(minLength: 48)
            }

            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
                bubbleContent

                Text(message.relativeTime)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            if !message.isUser {
                Spacer(minLength: 48)
            }
        }
        .padding(.horizontal)
        .contextMenu {
            Button {
                onCopy()
            } label: {
                Label("Copy", systemImage: "doc.on.doc")
            }

            if !message.isUser, isLastAssistantMessage, let onRegenerate = onRegenerate {
                Button {
                    onRegenerate()
                } label: {
                    Label("Regenerate", systemImage: "arrow.clockwise")
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(message.isUser ? "You" : "Assistant"): \(message.content)")
    }

    @ViewBuilder
    private var bubbleContent: some View {
        if message.isUser {
            Text(message.content)
                .font(.body)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(spaceColor)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 18))
        } else {
            MarkdownText(text: message.content)
                .font(.body)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color(.tertiarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 18))
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        MessageBubble(
            message: Message(content: "What is photosynthesis?", isUser: true),
            spaceColor: .blue,
            isLastAssistantMessage: false,
            onCopy: {}
        )

        MessageBubble(
            message: Message(content: "Photosynthesis is the process by which **plants** convert sunlight into energy.", isUser: false),
            spaceColor: .blue,
            isLastAssistantMessage: true,
            onCopy: {},
            onRegenerate: {}
        )
    }
}
