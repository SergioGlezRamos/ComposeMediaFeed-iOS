import Foundation
import SwiftData

@Model
final class VideoComment {
    static let maxLength = 150

    var video: Video
    var authorName: String
    var text: String
    var baseLikes: Int
    var createdAt: Date
    var isLiked: Bool = false
    var isMine: Bool

    init(video: Video, authorName: String, text: String, baseLikes: Int = 0, createdAt: Date = .now, isMine: Bool = false) {
        self.video = video
        self.authorName = authorName
        self.text = text
        self.baseLikes = baseLikes
        self.createdAt = createdAt
        self.isMine = isMine
    }

    var likes: Int { baseLikes + (isLiked ? 1 : 0) }
}

extension Sequence where Element == VideoComment {
    /// Primero los propios y, dentro de cada grupo, los más recientes.
    var sortedForDisplay: [VideoComment] {
        sorted { ($0.isMine ? 1 : 0, $0.createdAt) > ($1.isMine ? 1 : 0, $1.createdAt) }
    }
}
