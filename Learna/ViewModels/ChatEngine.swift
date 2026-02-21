import Foundation
import SwiftData
import SwiftUI
import FoundationModels

@Observable
final class ChatEngine {
    var streamingText: String = ""
    var isStreaming: Bool = false
    var errorMessage: String?
    var modelAvailability: ModelAvailability = .unknown

    enum ModelAvailability: Equatable {
        case unknown
        case available
        case unavailable(String)
    }

    private var session: LanguageModelSession?
    private var currentSpace: Space?

    func checkAvailability() {
        let availability = SystemLanguageModel.default.availability
        switch availability {
        case .available:
            modelAvailability = .available
        case .unavailable(let reason):
            switch reason {
            case .deviceNotEligible:
                modelAvailability = .unavailable("This device doesn't support Apple Intelligence. iPhone 15 Pro or later is required.")
            case .appleIntelligenceNotEnabled:
                modelAvailability = .unavailable("Apple Intelligence is not enabled. Please enable it in Settings > Apple Intelligence & Siri.")
            case .modelNotReady:
                modelAvailability = .unavailable("The AI model is still downloading. Please wait and try again later.")
            @unknown default:
                modelAvailability = .unavailable("Apple Intelligence is not available on this device.")
            }
        @unknown default:
            modelAvailability = .unavailable("Unable to determine AI availability.")
        }
    }

    func configureForSpace(_ space: Space) {
        currentSpace = space
        resetSession()
    }

    func resetSession() {
        session = nil
        streamingText = ""
        isStreaming = false
        errorMessage = nil
    }

    func sendMessage(
        _ text: String,
        in conversation: Conversation,
        using modelContext: ModelContext
    ) async {
        guard modelAvailability == .available else {
            errorMessage = "Apple Intelligence is not available."
            return
        }

        guard let space = currentSpace else {
            errorMessage = "No space selected."
            return
        }

        let userMessage = Message(content: text, isUser: true)
        userMessage.conversation = conversation
        conversation.messages.append(userMessage)
        modelContext.insert(userMessage)
        trySave(modelContext)

        let assistantMessage = Message(content: "", isUser: false)
        assistantMessage.conversation = conversation
        conversation.messages.append(assistantMessage)
        modelContext.insert(assistantMessage)

        isStreaming = true
        streamingText = ""
        errorMessage = nil

        do {
            if session == nil {
                let instructions = Instructions(systemPrompt: space.systemPrompt)
                session = LanguageModelSession(instructions: instructions)
            }

            guard let session = session else { return }

            let stream = session.streamResponse(to: text)
            for try await partial in stream {
                let currentText = partial.content
                streamingText = currentText
                assistantMessage.content = currentText
            }

            trySave(modelContext)
        } catch {
            let errorText = "I'm sorry, I encountered an error: \(error.localizedDescription)"
            assistantMessage.content = errorText
            streamingText = errorText
            self.errorMessage = error.localizedDescription
            trySave(modelContext)
        }

        isStreaming = false
    }

    func regenerateLastResponse(
        in conversation: Conversation,
        using modelContext: ModelContext
    ) async {
        let sorted = conversation.sortedMessages
        guard let lastAssistant = sorted.last(where: { !$0.isUser }),
              let lastUser = sorted.last(where: { $0.isUser }) else {
            return
        }

        conversation.messages.removeAll { $0.id == lastAssistant.id }
        modelContext.delete(lastAssistant)
        trySave(modelContext)

        await sendMessage(lastUser.content, in: conversation, using: modelContext)
    }

    private func trySave(_ context: ModelContext) {
        do {
            try context.save()
        } catch {
            print("SwiftData save error: \(error)")
        }
    }
}
