import SwiftData
import SwiftUI

@main
struct MediaFeedApp: App {
    @State private var environment = AppEnvironment()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(environment.router)
                .environment(environment.library)
                .environment(environment.session)
                .environment(environment.settings)
        }
        .modelContainer(environment.container)
    }
}

/// Dependencias que comparten todas las pantallas.
@MainActor
private final class AppEnvironment {
    let container: ModelContainer
    let library: MediaLibrary
    let session: SessionStore
    let settings = AppSettings()
    let router = Router()

    init() {
        do {
            container = try MediaLibrary.makeContainer()
        } catch {
            fatalError("No se puede abrir la base de datos: \(error)")
        }
        library = MediaLibrary(context: container.mainContext)
        library.seedIfNeeded()
        session = SessionStore(library: library)
    }
}
