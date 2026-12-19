import Foundation
import SwiftData

@Model
final class Video {
    @Attribute(.unique) var id: String
    var creator: Creator
    var caption: String
    var soundTitle: String
    /// Nombre de archivo, no ruta: la carpeta de la app puede cambiar entre actualizaciones.
    var clipFile: String
    var posterFile: String?
    /// Los clips de demostración van dentro de la app; los grabados, en `ClipStorage`.
    var isBundled: Bool
    /// Contadores sin incluir la interacción propia, que se guarda en `isLiked` e `isSaved`.
    var baseLikes: Int
    var baseSaves: Int
    var publishedAt: Date
    var isLiked: Bool = false
    var isSaved: Bool = false
    @Relationship(deleteRule: .cascade, inverse: \VideoComment.video) var comments: [VideoComment] = []

    init(
        id: String = UUID().uuidString,
        creator: Creator,
        caption: String,
        soundTitle: String,
        clipFile: String,
        posterFile: String?,
        isBundled: Bool = false,
        baseLikes: Int = 0,
        baseSaves: Int = 0,
        publishedAt: Date = .now
    ) {
        self.id = id
        self.creator = creator
        self.caption = caption
        self.soundTitle = soundTitle
        self.clipFile = clipFile
        self.posterFile = posterFile
        self.isBundled = isBundled
        self.baseLikes = baseLikes
        self.baseSaves = baseSaves
        self.publishedAt = publishedAt
    }

    var likes: Int { baseLikes + (isLiked ? 1 : 0) }
    var saves: Int { baseSaves + (isSaved ? 1 : 0) }
    var clipURL: URL? { url(of: clipFile) }
    var posterURL: URL? { posterFile.flatMap(url(of:)) }

    private func url(of file: String) -> URL? {
        isBundled ? Bundle.main.url(forResource: file, withExtension: nil) : ClipStorage.directory.appending(path: file)
    }
}
