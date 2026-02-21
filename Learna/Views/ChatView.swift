import SwiftUI
import SwiftData
import UIKit

struct ChatView: View {
    @Environment(\.modelContext) private var modelContext
    let space: Space
    let spacesStore: SpacesStore

    @State private var chatEngine = ChatEngine()
    @State private var speechRecognizer = SpeechRecognizer()
    @State private var conversation: Conversation?
    @State private var inputText: String = ""
    @State private var scrollTarget: UUID?

    private var messages: [Message] {
        conversation?.sortedMessages ?? []
    }

    private var canSend: Bool {
        !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !chatEngine.isStreaming
    }

    var body: some View {
        VStack(spacing: 0) {
            messageList
            inputBar
        }
        .navigationTitle(space.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                toolbarMenu
            }

            ToolbarItem(placement: .topBarTrailing) {
                if let conversation = conversation {
                    Text("\(conversation.wordCount) words")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .task {
            chatEngine.checkAvailability()
            chatEngine.configureForSpace(space)
            conversation = spacesStore.activeConversation(for: space, using: modelContext)
        }
    }

    // MARK: - Message List

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    if messages.isEmpty {
                        WelcomeCard(space: space) { prompt in
                            inputText = prompt
                            sendMessage()
                        }
                    }

                    ForEach(messages, id: \.id) { message in
                        MessageBubble(
                            message: message,
                            spaceColor: space.color,
                            isLastAssistantMessage: isLastAssistantMessage(message),
                            onCopy: {
                                copyMessage(message)
                            },
                            onRegenerate: isLastAssistantMessage(message) ? {
                                regenerate()
                            } : nil
                        )
                        .id(message.id)
                    }

                    if chatEngine.isStreaming {
                        streamingIndicator
                    }

                    if case .unavailable(let reason) = chatEngine.modelAvailability {
                        unavailableBanner(reason: reason)
                    }
                }
                .padding(.vertical, 16)
            }
            .onChange(of: messages.count) { _, _ in
                scrollToBottom(proxy: proxy)
            }
            .onChange(of: chatEngine.streamingText) { _, _ in
                scrollToBottom(proxy: proxy)
            }
        }
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        VStack(spacing: 0) {
            Divider()

            HStack(alignment: .bottom, spacing: 8) {
                VoiceInputButton(speechRecognizer: speechRecognizer) { transcription in
                    inputText = transcription
                }

                TextField("Message \(space.name)...", text: $inputText, axis: .vertical)
                    .textFieldStyle(.plain)
                    .lineLimit(1...6)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(.tertiarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .accessibilityLabel("Message input")
                    .onSubmit {
                        sendMessage()
                    }

                Button {
                    sendMessage()
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title2)
                        .foregroundStyle(canSend ? space.color : .secondary)
                        .frame(width: 44, height: 44)
                }
                .disabled(!canSend)
                .accessibilityLabel("Send message")
                .accessibilityHint(canSend ? "Tap to send your message" : "Type a message first")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.bar)
        }
        .keyboardShortcut(.return, modifiers: .command)
    }

    // MARK: - Toolbar

    private var toolbarMenu: some View {
        Menu {
            Button {
                startNewChat()
            } label: {
                Label("New Chat", systemImage: "plus.message")
            }
            .keyboardShortcut("n", modifiers: .command)

            if let conversation = conversation, !conversation.messages.isEmpty {
                ShareLink(
                    item: exportConversation(),
                    subject: Text("\(space.name) Conversation"),
                    message: Text("Conversation from Learna")
                )

                Button(role: .destructive) {
                    clearConversation()
                } label: {
                    Label("Clear Chat", systemImage: "trash")
                }
            }
        } label: {
            Image(systemName: "ellipsis.circle")
                .accessibilityLabel("Chat options")
        }
    }

    // MARK: - Streaming Indicator

    private var streamingIndicator: some View {
        HStack {
            ProgressView()
                .controlSize(.small)
            Text("Thinking...")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(.horizontal)
        .id("streaming-indicator")
    }

    // MARK: - Unavailable Banner

    private func unavailableBanner(reason: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.title2)
                .foregroundStyle(.orange)

            Text("AI Unavailable")
                .font(.headline)

            Text(reason)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
    }

    // MARK: - Actions

    private func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        guard !chatEngine.isStreaming else { return }

        HapticManager.messageSent()
        inputText = ""

        guard let conversation = conversation else { return }

        Task {
            await chatEngine.sendMessage(text, in: conversation, using: modelContext)
        }
    }

    private func startNewChat() {
        HapticManager.conversationReset()
        chatEngine.resetSession()
        conversation = spacesStore.startNewConversation(for: space, using: modelContext)
    }

    private func clearConversation() {
        guard let conversation = conversation else { return }
        HapticManager.conversationReset()
        chatEngine.resetSession()

        for message in conversation.messages {
            modelContext.delete(message)
        }
        conversation.messages.removeAll()

        do {
            try modelContext.save()
        } catch {
            print("Failed to clear conversation: \(error)")
        }
    }

    private func copyMessage(_ message: Message) {
        UIPasteboard.general.string = message.content
        HapticManager.messageCopied()
    }

    private func regenerate() {
        guard let conversation = conversation else { return }
        Task {
            await chatEngine.regenerateLastResponse(in: conversation, using: modelContext)
        }
    }

    private func exportConversation() -> String {
        guard let conversation = conversation else { return "" }
        return conversation.sortedMessages.map { message in
            let role = message.isUser ? "You" : space.name
            return "\(role): \(message.content)"
        }.joined(separator: "\n\n")
    }

    private func isLastAssistantMessage(_ message: Message) -> Bool {
        guard !message.isUser else { return false }
        let assistantMessages = messages.filter { !$0.isUser }
        return assistantMessages.last?.id == message.id
    }

    private func scrollToBottom(proxy: ScrollViewProxy) {
        if let lastMessage = messages.last {
            withAnimation(.easeOut(duration: 0.2)) {
                proxy.scrollTo(lastMessage.id, anchor: .bottom)
            }
        }
    }
}
