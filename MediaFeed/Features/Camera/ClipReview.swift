import Foundation
import Observation

/// Guarda el clip recién grabado hasta que se publica o se descarta.
@MainActor
@Observable
final class ClipReview {
    static let maxCaptionLength = 150

    enum Outcome {
        case published, needsSignIn
    }

    private(set) var clip: URL?
    private(set) var isPublishing = false
    var caption = ""

    @ObservationIgnored private let storage: ClipStorage

    init(storage: ClipStorage = ClipStorage()) {
        self.storage = storage
    }

    func newClip() -> URL? { try? storage.newClip() }

    func finishRecording(_ clip: URL, isUsable: Bool) {
        guard isUsable else {
            storage.delete(clip)
            return
        }
        caption = ""
        self.clip = clip
    }

    /// Descarta el clip. También se llama al cerrar la cámara: si sigue aquí, nadie más lo va a usar.
    func discard() {
        guard let clip, !isPublishing else { return }
        self.clip = nil
        caption = ""
        storage.delete(clip)
    }

    func publish(in library: MediaLibrary, session: Session?) async -> Outcome? {
        guard let clip, !isPublishing else { return nil }
        guard session != nil else { return .needsSignIn }
        isPublishing = true
        defer { isPublishing = false }
        let poster = await storage.createPoster(for: clip)
        library.publish(clipFile: clip.lastPathComponent, posterFile: poster, caption: caption)
        self.clip = nil
        caption = ""
        return .published
    }
}
