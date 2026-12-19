import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
    var fillsWidth = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Theme.onPrimary)
            .padding(.horizontal, 20)
            .frame(maxWidth: fillsWidth ? .infinity : nil, minHeight: 48)
            .background(Theme.primary, in: .rect(cornerRadius: 12))
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.4)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    var fillsWidth = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Theme.primary)
            .padding(.horizontal, 20)
            .frame(maxWidth: fillsWidth ? .infinity : nil, minHeight: 48)
            .contentShape(.rect)
            .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.outline) }
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Alterna entre seguir y dejar de seguir a un creador.
struct FollowButton: View {
    let isFollowed: Bool
    let followedLabel: LocalizedStringKey
    let action: (Bool) -> Void

    var body: some View {
        if isFollowed {
            Button(followedLabel) { action(false) }.buttonStyle(SecondaryButtonStyle())
        } else {
            Button("Seguir") { action(true) }.buttonStyle(PrimaryButtonStyle())
        }
    }
}
