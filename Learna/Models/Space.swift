import Foundation
import SwiftData
import SwiftUI

@Model
final class Space {
    var id: UUID
    var name: String
    var icon: String
    var colorName: String
    var systemPrompt: String
    var samplePrompts: [String]
    var sortOrder: Int

    @Relationship(deleteRule: .cascade, inverse: \Conversation.space)
    var conversations: [Conversation] = []

    init(
        name: String,
        icon: String,
        colorName: String,
        systemPrompt: String,
        samplePrompts: [String],
        sortOrder: Int = 0
    ) {
        self.id = UUID()
        self.name = name
        self.icon = icon
        self.colorName = colorName
        self.systemPrompt = systemPrompt
        self.samplePrompts = samplePrompts
        self.sortOrder = sortOrder
    }

    var color: Color {
        switch colorName {
        case "blue": return .blue
        case "purple": return .purple
        case "orange": return .orange
        case "yellow": return .yellow
        case "green": return .green
        case "pink": return .pink
        default: return .blue
        }
    }
}

struct SpaceConfig {
    let name: String
    let icon: String
    let colorName: String
    let systemPrompt: String
    let samplePrompts: [String]

    static let defaults: [SpaceConfig] = [
        SpaceConfig(
            name: "Study",
            icon: "book.fill",
            colorName: "blue",
            systemPrompt: "You are a study tutor. Help the user learn by explaining concepts clearly, asking follow-up questions, and generating practice problems. Be encouraging but accurate.",
            samplePrompts: [
                "Explain photosynthesis simply",
                "Quiz me on world capitals",
                "Help me understand calculus"
            ]
        ),
        SpaceConfig(
            name: "Write",
            icon: "pencil.line",
            colorName: "purple",
            systemPrompt: "You are a writing assistant. Help with drafting, editing, brainstorming, and improving written content. Focus on clarity and style.",
            samplePrompts: [
                "Help me write a cover letter",
                "Improve this paragraph",
                "Brainstorm blog post ideas"
            ]
        ),
        SpaceConfig(
            name: "Think",
            icon: "brain.head.profile",
            colorName: "orange",
            systemPrompt: "You are a thinking partner. Help the user reason through problems, weigh tradeoffs, and structure their thoughts. Ask clarifying questions.",
            samplePrompts: [
                "Help me make a decision",
                "What are the tradeoffs of...",
                "Walk me through this problem"
            ]
        ),
        SpaceConfig(
            name: "Explain",
            icon: "lightbulb.fill",
            colorName: "yellow",
            systemPrompt: "You are an explainer. Break down complex topics into simple, clear language. Use analogies and examples. Adjust depth to the user's level.",
            samplePrompts: [
                "Explain quantum computing simply",
                "What is machine learning?",
                "How does the internet work?"
            ]
        ),
        SpaceConfig(
            name: "Code",
            icon: "chevron.left.forwardslash.chevron.right",
            colorName: "green",
            systemPrompt: "You are a coding assistant. Help with writing, debugging, and explaining code. Be precise about syntax and best practices. Show code examples.",
            samplePrompts: [
                "Write a Python function for...",
                "Debug this code snippet",
                "Explain this error message"
            ]
        ),
        SpaceConfig(
            name: "Create",
            icon: "paintbrush.fill",
            colorName: "pink",
            systemPrompt: "You are a creative assistant. Help with brainstorming, ideation, storytelling, and creative projects. Be imaginative but practical.",
            samplePrompts: [
                "Give me a story idea",
                "Help me name my project",
                "Design a creative concept for..."
            ]
        )
    ]
}
