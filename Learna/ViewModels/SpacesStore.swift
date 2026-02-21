import Foundation
import SwiftData

@Observable
final class SpacesStore {
    var spaces: [Space] = []

    func loadSpaces(using modelContext: ModelContext) {
        let descriptor = FetchDescriptor<Space>(
            sortBy: [SortDescriptor(\.sortOrder)]
        )
        do {
            spaces = try modelContext.fetch(descriptor)
        } catch {
            print("Failed to fetch spaces: \(error)")
            spaces = []
        }
    }

    func seedDefaultSpacesIfNeeded(using modelContext: ModelContext) {
        let descriptor = FetchDescriptor<Space>()
        let count = (try? modelContext.fetchCount(descriptor)) ?? 0

        guard count == 0 else {
            loadSpaces(using: modelContext)
            return
        }

        for (index, config) in SpaceConfig.defaults.enumerated() {
            let space = Space(
                name: config.name,
                icon: config.icon,
                colorName: config.colorName,
                systemPrompt: config.systemPrompt,
                samplePrompts: config.samplePrompts,
                sortOrder: index
            )
            modelContext.insert(space)
        }

        do {
            try modelContext.save()
        } catch {
            print("Failed to seed default spaces: \(error)")
        }

        loadSpaces(using: modelContext)
    }

    func activeConversation(for space: Space, using modelContext: ModelContext) -> Conversation {
        if let existing = space.conversations.sorted(by: { $0.createdAt > $1.createdAt }).first {
            return existing
        }

        let conversation = Conversation(space: space)
        modelContext.insert(conversation)
        space.conversations.append(conversation)

        do {
            try modelContext.save()
        } catch {
            print("Failed to create conversation: \(error)")
        }

        return conversation
    }

    func startNewConversation(for space: Space, using modelContext: ModelContext) -> Conversation {
        let conversation = Conversation(space: space)
        modelContext.insert(conversation)
        space.conversations.append(conversation)

        do {
            try modelContext.save()
        } catch {
            print("Failed to create new conversation: \(error)")
        }

        return conversation
    }
}
