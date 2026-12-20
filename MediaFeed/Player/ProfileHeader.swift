import SwiftUI

/// Cabecera común del perfil propio y el de otros creadores. La acción va debajo de la biografía.
struct ProfileHeader<Action: View>: View {
    let creator: Creator
    let following: Int
    let totalLikes: Int
    @ViewBuilder let action: Action

    var body: some View {
        VStack(spacing: 12) {
            Avatar(name: creator.displayName, size: 88)
            Text(creator.handle).font(.headline)
            HStack(spacing: 28) {
                stat(following, "Siguiendo")
                stat(creator.followers, "Seguidores")
                stat(totalLikes, "Me gusta")
            }
            if !creator.bio.isEmpty {
                Text(creator.bio).font(.subheadline).multilineTextAlignment(.center)
            }
            action
        }
        .foregroundStyle(Theme.text)
        .frame(maxWidth: .infinity)
        .padding(16)
    }

    private func stat(_ value: Int, _ label: LocalizedStringKey) -> some View {
        VStack(spacing: 2) {
            Text(Formatting.count(value)).font(.headline)
            Text(label).font(.caption.weight(.medium)).foregroundStyle(Theme.secondaryText)
        }
        .accessibilityElement(children: .combine)
    }
}
