import SwiftData
import SwiftUI

private enum FeedTab: CaseIterable {
    case following, forYou

    var label: LocalizedStringKey {
        switch self {
        case .following: "Siguiendo"
        case .forYou: "Para ti"
        }
    }
}

struct FeedScreen: View {
    @Environment(Router.self) private var router
    @Query(sort: \Video.publishedAt, order: .reverse) private var videos: [Video]
    @State private var tab = FeedTab.forYou
    @State private var forYouID: String?
    @State private var followingID: String?
    @State private var commentedVideo: Video?

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black.ignoresSafeArea())
            .overlay(alignment: .top) { tabs }
            .toolbarVisibility(.hidden, for: .navigationBar)
            .commentsSheet(for: $commentedVideo)
    }

    @ViewBuilder
    private var content: some View {
        let following = videos.filter(\.creator.isFollowed)
        switch tab {
        case .forYou where videos.isEmpty:
            MessageState(
                icon: "play.rectangle.on.rectangle",
                title: "No hay vídeos",
                message: "Graba el primero desde el botón Crear."
            )
        case .following where following.isEmpty:
            MessageState(
                icon: "person.2.badge.plus",
                title: "Aún no sigues a nadie",
                message: "Los vídeos de los creadores que sigas aparecerán aquí.",
                actionLabel: "Buscar creadores",
                action: { router.select(.friends) }
            )
        case .forYou: pager(videos, position: $forYouID).id(tab)
        case .following: pager(following, position: $followingID).id(tab)
        }
    }

    private func pager(_ videos: [Video], position: Binding<String?>) -> some View {
        VideoPager(
            videos: videos,
            currentID: position,
            onOpenCreator: { router.open(.creator($0)) },
            onOpenComments: { commentedVideo = $0 }
        )
    }

    private var tabs: some View {
        HStack(spacing: 0) {
            ForEach(FeedTab.allCases, id: \.self) { item in
                Button {
                    tab = item
                } label: {
                    Text(item.label)
                        .font(.headline)
                        .foregroundStyle(.white.opacity(item == tab ? 1 : 0.65))
                        .padding(.horizontal, 16)
                        .frame(minHeight: 44)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(item == tab ? [.isSelected] : [])
            }
        }
        .frame(maxWidth: .infinity)
        .background {
            LinearGradient(colors: [.black.opacity(0.45), .clear], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea(edges: .top)
                .allowsHitTesting(false)
        }
    }
}
