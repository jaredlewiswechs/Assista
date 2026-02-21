import Foundation
import SwiftData

@Model
final class Conversation {
    var id: UUID
    var createdAt: Date

    var space: Space?

    @Relationship(deleteRule: .cascade, inverse: \Message.conversation)
    var messages: [Message] = []

    init(space: Space? = nil, createdAt: Date = .now) {
        self.id = UUID()
        self.space = space
        self.createdAt = createdAt
    }

    var sortedMessages: [Message] {
        messages.sorted { $0.timestamp < $1.timestamp }
    }

    var wordCount: Int {
        messages.reduce(0) { count, message in
            count + message.content.split(separator: " ").count
        }
    }
}
