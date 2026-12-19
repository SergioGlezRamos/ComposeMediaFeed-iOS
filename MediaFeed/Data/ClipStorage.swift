import AVFoundation
import UIKit

/// Archivos de los vídeos grabados, en el almacenamiento privado de la app.
struct ClipStorage: Sendable {
    static let directory = URL.applicationSupportDirectory.appending(path: "clips", directoryHint: .isDirectory)

    func newClip() throws -> URL {
        try FileManager.default.createDirectory(at: Self.directory, withIntermediateDirectories: true)
        return Self.directory.appending(path: "\(UUID().uuidString).mov")
    }

    /// Guarda el primer fotograma como póster. Devuelve `nil` si no se puede leer el vídeo.
    func createPoster(for clip: URL) async -> String? {
        let generator = AVAssetImageGenerator(asset: AVURLAsset(url: clip))
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 720, height: 1280)
        do {
            let frame = try await generator.image(at: .zero).image
            guard let data = UIImage(cgImage: frame).jpegData(compressionQuality: 0.85) else { return nil }
            let poster = clip.deletingPathExtension().appendingPathExtension("jpg")
            try data.write(to: poster, options: .atomic)
            return poster.lastPathComponent
        } catch {
            return nil
        }
    }

    func delete(_ clip: URL) {
        try? FileManager.default.removeItem(at: clip)
    }
}
