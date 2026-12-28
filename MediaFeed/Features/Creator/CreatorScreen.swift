import SwiftData
import SwiftUI

struct CreatorScreen: View {
    @Environment(Router.self) private var router
    @Environment(MediaLibrary.self) private var library
    @Query private var results: [Creator]

    init(creatorID: String) {
        _results = Query(filter: #Predicate<Creator> { $0.id == creatorID })
    }

    var body: some View {
        if let creator = results.first {
            let videos = creator.videos.sorted { $0.publishedAt > $1.publishedAt }
            ScrollView {
                ProfileHeader(
                    creator: creator,
                    following: creator.following,
                    totalLikes: videos.reduce(0) { $0 + $1.likes }
                ) {
                    if !creator.isCurrentUser {
                        FollowButton(isFollowed: creator.isFollowed, followedLabel: "Dejar de seguir") {
                            library.setFollowed(creator, $0)
                        }
                    }
                }
                VideoGrid(videos: videos) { router.open(.videos(.creator(creator.id), startID: $0.id)) }
            }
            .navigationTitle(creator.displayName)
            .navigationBarTitleDisplayMode(.inline)
        } else {
            MessageState(
                icon: "person.slash",
                title: "Este perfil no existe",
                message: "Puede que se haya eliminado."
            )
        }
    }
}
