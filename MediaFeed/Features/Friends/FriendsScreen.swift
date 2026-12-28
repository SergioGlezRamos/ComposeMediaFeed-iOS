import SwiftData
import SwiftUI

struct FriendsScreen: View {
    @Query(sort: \Creator.displayName) private var creators: [Creator]
    @State private var query = ""

    var body: some View {
        let results = creators.filter { !$0.isCurrentUser && $0.matches(query) }
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(results) { CreatorRow(creator: $0) }
            }
            .animation(.default, value: results.map(\.id))
        }
        .overlay {
            if results.isEmpty {
                MessageState(
                    icon: "magnifyingglass",
                    title: "Sin resultados",
                    message: "Prueba con otro nombre o usuario."
                )
            }
        }
        .background(Theme.background)
        .scrollDismissesKeyboard(.immediately)
        .navigationTitle("Amigos")
        .searchable(
            text: $query,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Buscar por nombre o usuario"
        )
        .autocorrectionDisabled()
    }
}

private struct CreatorRow: View {
    let creator: Creator
    @Environment(Router.self) private var router
    @Environment(MediaLibrary.self) private var library

    var body: some View {
        HStack(spacing: 12) {
            Button {
                router.open(.creator(creator.id))
            } label: {
                HStack(spacing: 12) {
                    Avatar(name: creator.displayName)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(creator.displayName).font(.headline)
                        Text("\(creator.handle) · \(Formatting.count(creator.followers)) seguidores")
                            .font(.footnote)
                            .foregroundStyle(Theme.secondaryText)
                    }
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)

            FollowButton(isFollowed: creator.isFollowed, followedLabel: "Siguiendo") {
                library.setFollowed(creator, $0)
            }
        }
        .foregroundStyle(Theme.text)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
}
