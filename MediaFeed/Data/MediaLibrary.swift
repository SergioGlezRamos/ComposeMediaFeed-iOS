import Foundation
import OSLog
import SwiftData

enum VideoListSource: Hashable {
    case creator(String)
    case saved
    case liked
}

/// Cambios sobre el contenido guardado. Las pantallas leen los modelos directamente y se actualizan solas.
@MainActor
@Observable
final class MediaLibrary {
    @ObservationIgnored let context: ModelContext
    @ObservationIgnored private let logger = Logger(subsystem: "com.composemediafeed", category: "MediaLibrary")

    init(context: ModelContext) {
        self.context = context
    }

    static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        try ModelContainer(
            for: Creator.self, Video.self, VideoComment.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: inMemory)
        )
    }

    /// Añade el contenido de demostración la primera vez que se abre la app.
    func seedIfNeeded(now: Date = .now) {
        guard currentUser() == nil else { return }
        SeedData.insert(into: context, now: now)
        save()
    }

    func currentUser() -> Creator? { creator(id: Creator.currentUserID) }

    func creator(id: String) -> Creator? {
        (try? context.fetch(FetchDescriptor<Creator>(predicate: #Predicate { $0.id == id })))?.first
    }

    func videos(from source: VideoListSource) -> [Video] {
        let newestFirst = [SortDescriptor(\Video.publishedAt, order: .reverse)]
        let all = (try? context.fetch(FetchDescriptor<Video>(sortBy: newestFirst))) ?? []
        return switch source {
        case .creator(let id): all.filter { $0.creator.id == id }
        case .saved: all.filter(\.isSaved)
        case .liked: all.filter(\.isLiked)
        }
    }

    func setLiked(_ video: Video, _ liked: Bool) {
        video.isLiked = liked
        save()
    }

    func setSaved(_ video: Video, _ saved: Bool) {
        video.isSaved = saved
        save()
    }

    func setFollowed(_ creator: Creator, _ followed: Bool) {
        creator.isFollowed = followed
        save()
    }

    /// Añade al perfil propio un vídeo que ya está guardado en el dispositivo.
    func publish(clipFile: String, posterFile: String?, caption: String) {
        guard let creator = currentUser() else { return }
        context.insert(
            Video(
                creator: creator,
                caption: caption.trimmingCharacters(in: .whitespacesAndNewlines),
                soundTitle: "Sonido original",
                clipFile: clipFile,
                posterFile: posterFile
            )
        )
        save()
    }

    func addComment(_ text: String, to video: Video) {
        let trimmed = String(text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(VideoComment.maxLength))
        guard !trimmed.isEmpty else { return }
        context.insert(
            VideoComment(video: video, authorName: currentUser()?.displayName ?? "", text: trimmed, isMine: true)
        )
        save()
    }

    func setLiked(_ comment: VideoComment, _ liked: Bool) {
        comment.isLiked = liked
        save()
    }

    func deleteOwn(_ comment: VideoComment) {
        guard comment.isMine else { return }
        context.delete(comment)
        save()
    }

    func updateCurrentUser(displayName: String, handle: String) {
        guard let user = currentUser() else { return }
        user.displayName = displayName
        user.handle = handle
        save()
    }

    private func save() {
        do {
            try context.save()
        } catch {
            logger.error("No se han podido guardar los cambios: \(error.localizedDescription)")
        }
    }
}
