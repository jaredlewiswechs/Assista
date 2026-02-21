import SwiftUI
import SwiftData

@main
struct LearnaApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
        }
        .modelContainer(for: [Space.self, Conversation.self, Message.self])
    }
}
