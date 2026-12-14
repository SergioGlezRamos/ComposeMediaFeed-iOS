import Foundation
import SwiftData

@Model
final class Creator {
    /// Identificador del creador que representa a la persona que usa la app.
    static let currentUserID = "me"

    @Attribute(.unique) var id: String
    var handle: String
    var displayName: String
    var bio: String
    /// Seguidores sin contar el seguimiento propio, que se guarda en `isFollowed`.
    var baseFollowers: Int
    var following: Int
    var isFollowed: Bool = false
    @Relationship(deleteRule: .cascade, inverse: \Video.creator) var videos: [Video] = []

    init(id: String, handle: String, displayName: String, bio: String = "", baseFollowers: Int = 0, following: Int = 0) {
        self.id = id
        self.handle = handle
        self.displayName = displayName
        self.bio = bio
        self.baseFollowers = baseFollowers
        self.following = following
    }

    var followers: Int { baseFollowers + (isFollowed ? 1 : 0) }
    var isCurrentUser: Bool { id == Self.currentUserID }

    /// Busca en el nombre y el usuario sin distinguir mayúsculas ni tildes.
    func matches(_ query: String) -> Bool {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines).normalizedForSearch
        guard !text.isEmpty else { return true }
        return displayName.normalizedForSearch.contains(text) || handle.normalizedForSearch.contains(text)
    }
}

private extension String {
    var normalizedForSearch: String {
        folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }
}
