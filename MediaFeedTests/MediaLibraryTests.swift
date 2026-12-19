import Foundation
import SwiftData
import Testing
@testable import MediaFeed

@MainActor
struct MediaLibraryTests {
    let container: ModelContainer
    let library: MediaLibrary

    init() throws {
        container = try MediaLibrary.makeContainer(inMemory: true)
        library = MediaLibrary(context: container.mainContext)
        library.seedIfNeeded()
    }

    private func video(_ id: String) throws -> Video {
        try #require(library.videos(from: .creator(id == "waves" ? "nora" : "maia")).first { $0.id == id })
    }

    @Test("El contenido de demostración se añade una sola vez")
    func seed() throws {
        library.seedIfNeeded()
        #expect(try container.mainContext.fetchCount(FetchDescriptor<Video>()) == 8)
        #expect(try container.mainContext.fetchCount(FetchDescriptor<Creator>()) == 6)
    }

    @Test("Todos los clips y pósteres están en la app")
    func bundledFiles() throws {
        for video in try container.mainContext.fetch(FetchDescriptor<Video>()) {
            #expect(video.clipURL != nil, "Falta el clip de \(video.id)")
            #expect(video.posterURL != nil, "Falta el póster de \(video.id)")
        }
    }

    @Test("Me gusta y guardar suman uno y aparecen en sus listas")
    func interactions() throws {
        let waves = try video("waves")
        let likes = waves.likes
        library.setLiked(waves, true)
        library.setSaved(waves, true)
        #expect(waves.likes == likes + 1)
        #expect(library.videos(from: .liked).map(\.id) == ["waves"])
        #expect(library.videos(from: .saved).map(\.id) == ["waves"])
    }

    @Test("Los comentarios propios van primero, se recortan y se pueden borrar")
    func comments() throws {
        let waves = try video("waves")
        library.addComment("   ", to: waves)
        #expect(waves.comments.count == 3)

        library.addComment("  " + String(repeating: "a", count: 200), to: waves)
        let own = try #require(waves.comments.sortedForDisplay.first)
        #expect(own.isMine)
        #expect(own.text.count == VideoComment.maxLength)

        library.deleteOwn(own)
        #expect(waves.comments.count == 3)
    }

    @Test("Solo se borran los comentarios propios")
    func foreignComments() throws {
        let waves = try video("waves")
        library.deleteOwn(try #require(waves.comments.first))
        #expect(waves.comments.count == 3)
    }

    @Test("Un vídeo publicado aparece en el perfil propio")
    func publish() throws {
        library.publish(clipFile: "clip.mov", posterFile: nil, caption: " Hola ")
        let published = try #require(library.videos(from: .creator(Creator.currentUserID)).first)
        #expect(published.caption == "Hola")
        #expect(!published.isBundled)
    }

    @Test("La búsqueda ignora tildes y mayúsculas", arguments: [("INES", true), ("robledo", true), ("@inescod", true), ("", true), ("teo", false)])
    func search(query: String, matches: Bool) throws {
        let creator = try #require(library.creator(id: "ines"))
        #expect(creator.matches(query) == matches)
    }

    @Test("La sesión se conserva y al cerrarla vuelve el perfil de invitado")
    func session() throws {
        let suite = "tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = SessionStore(library: library, defaults: defaults)
        store.signIn(Session(displayName: "Ana", handle: "@ana"))
        #expect(library.currentUser()?.displayName == "Ana")
        #expect(SessionStore(library: library, defaults: defaults).session?.handle == "@ana")

        store.signOut()
        #expect(store.session == nil)
        #expect(library.currentUser()?.handle == SeedData.guestHandle)
    }
}
