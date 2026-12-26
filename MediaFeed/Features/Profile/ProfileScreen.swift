import SwiftData
import SwiftUI

private enum ProfileTab: CaseIterable {
    case published, saved, liked

    var label: LocalizedStringKey {
        switch self {
        case .published: "Vídeos"
        case .saved: "Guardados"
        case .liked: "Me gusta"
        }
    }

    var emptyMessage: LocalizedStringKey {
        switch self {
        case .published: "Pulsa Crear para grabar tu primer vídeo."
        case .saved: "Los vídeos que guardes aparecerán aquí."
        case .liked: "Los vídeos que te gusten aparecerán aquí."
        }
    }

    var source: VideoListSource {
        switch self {
        case .published: .creator(Creator.currentUserID)
        case .saved: .saved
        case .liked: .liked
        }
    }

    func includes(_ video: Video) -> Bool {
        switch self {
        case .published: video.creator.isCurrentUser
        case .saved: video.isSaved
        case .liked: video.isLiked
        }
    }
}

/// Perfil propio. Sin sesión, invita a iniciarla.
struct ProfileScreen: View {
    @Environment(Router.self) private var router
    @Environment(SessionStore.self) private var session
    @Query private var creators: [Creator]
    @Query(sort: \Video.publishedAt, order: .reverse) private var videos: [Video]
    @State private var tab = ProfileTab.published

    private var me: Creator? {
        session.session == nil ? nil : creators.first(where: \.isCurrentUser)
    }

    var body: some View {
        Group {
            if let me {
                grid(for: me)
            } else {
                SignInPrompt { router.open(.signIn) }
            }
        }
        .background(Theme.background)
        .navigationTitle(me?.displayName ?? "Perfil")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Ajustes", systemImage: "gearshape") { router.open(.settings) }
            }
        }
    }

    private func grid(for me: Creator) -> some View {
        let shown = videos.filter(tab.includes)
        let receivedLikes = videos.filter(ProfileTab.published.includes).reduce(0) { $0 + $1.likes }
        return ScrollView {
            ProfileHeader(
                creator: me,
                following: creators.count(where: \.isFollowed),
                totalLikes: receivedLikes
            ) {
                EmptyView()
            }
            Picker("Perfil", selection: $tab) {
                ForEach(ProfileTab.allCases, id: \.self) { Text($0.label) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.bottom, 12)

            if shown.isEmpty {
                Text(tab.emptyMessage)
                    .font(.subheadline)
                    .foregroundStyle(Theme.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 48)
            } else {
                VideoGrid(videos: shown) { router.open(.videos(tab.source, startID: $0.id)) }
            }
        }
    }
}
