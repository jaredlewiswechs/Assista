import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var spacesStore = SpacesStore()
    @State private var selectedSpace: Space?
    @State private var navigationPath = NavigationPath()

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    headerSection

                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(spacesStore.spaces, id: \.id) { space in
                            SpaceCard(space: space)
                                .onTapGesture {
                                    HapticManager.selection()
                                    selectedSpace = space
                                    navigationPath.append(space.id)
                                }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 32)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Learna")
            .navigationDestination(for: UUID.self) { spaceID in
                if let space = spacesStore.spaces.first(where: { $0.id == spaceID }) {
                    ChatView(space: space, spacesStore: spacesStore)
                }
            }
        }
        .task {
            spacesStore.seedDefaultSpacesIfNeeded(using: modelContext)
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your AI Spaces")
                .font(.title2)
                .fontWeight(.bold)

            Text("Choose a space to start a conversation with on-device AI.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }
}

struct SpaceCard: View {
    let space: Space

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: space.icon)
                .font(.title)
                .foregroundStyle(space.color)
                .frame(width: 44, height: 44)
                .background(space.color.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            Text(space.name)
                .font(.headline)
                .foregroundStyle(.primary)

            Text(space.samplePrompts.first ?? "")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(space.name) space")
        .accessibilityHint("Double tap to open \(space.name) chat")
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [Space.self, Conversation.self, Message.self], inMemory: true)
}
