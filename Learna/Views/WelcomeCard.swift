import SwiftUI

struct WelcomeCard: View {
    let space: Space
    var onPromptTapped: (String) -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: space.icon)
                .font(.system(size: 48))
                .foregroundStyle(space.color)
                .frame(width: 80, height: 80)
                .background(space.color.opacity(0.12))
                .clipShape(Circle())

            VStack(spacing: 8) {
                Text(space.name)
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Start a conversation by typing below or try one of these:")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            VStack(spacing: 10) {
                ForEach(space.samplePrompts, id: \.self) { prompt in
                    Button {
                        HapticManager.selection()
                        onPromptTapped(prompt)
                    } label: {
                        HStack {
                            Text(prompt)
                                .font(.subheadline)
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.leading)

                            Spacer()

                            Image(systemName: "arrow.up.circle.fill")
                                .foregroundStyle(space.color)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color(.tertiarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .accessibilityLabel("Try prompt: \(prompt)")
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    WelcomeCard(
        space: {
            let s = Space(
                name: "Study",
                icon: "book.fill",
                colorName: "blue",
                systemPrompt: "",
                samplePrompts: ["Explain photosynthesis", "Quiz me", "Help me study"]
            )
            return s
        }(),
        onPromptTapped: { _ in }
    )
}
