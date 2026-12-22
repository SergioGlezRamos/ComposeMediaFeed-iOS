import Foundation
import SwiftData
import Testing
@testable import MediaFeed

@MainActor
struct ClipReviewTests {
    let container: ModelContainer
    let library: MediaLibrary
    let review = ClipReview()

    init() throws {
        container = try MediaLibrary.makeContainer(inMemory: true)
        library = MediaLibrary(context: container.mainContext)
        library.seedIfNeeded()
    }

    private func recordedClip() throws -> URL {
        let clip = try #require(review.newClip())
        try Data("clip".utf8).write(to: clip)
        return clip
    }

    private func exists(_ url: URL) -> Bool {
        FileManager.default.fileExists(atPath: url.path(percentEncoded: false))
    }

    @Test("Descartar borra el archivo")
    func discard() throws {
        let clip = try recordedClip()
        review.finishRecording(clip, isUsable: true)
        review.discard()
        #expect(review.clip == nil)
        #expect(!exists(clip))
    }

    @Test("Un clip dañado no llega a la revisión")
    func unusable() throws {
        let clip = try recordedClip()
        review.finishRecording(clip, isUsable: false)
        #expect(review.clip == nil)
        #expect(!exists(clip))
    }

    @Test("Sin sesión conserva el clip y pide iniciarla")
    func needsSignIn() async throws {
        let clip = try recordedClip()
        defer { try? FileManager.default.removeItem(at: clip) }
        review.finishRecording(clip, isUsable: true)
        #expect(await review.publish(in: library, session: nil) == .needsSignIn)
        #expect(review.clip == clip)
    }

    @Test("Publica el clip en el perfil propio")
    func publish() async throws {
        let clip = try recordedClip()
        defer { try? FileManager.default.removeItem(at: clip) }
        review.finishRecording(clip, isUsable: true)
        review.caption = "Primer vídeo"
        #expect(await review.publish(in: library, session: Session(displayName: "Ana", handle: "@ana")) == .published)
        #expect(library.videos(from: .creator(Creator.currentUserID)).first?.caption == "Primer vídeo")
        #expect(review.clip == nil)
        #expect(exists(clip))
    }
}
