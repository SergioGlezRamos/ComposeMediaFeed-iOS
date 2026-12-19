import Testing
@testable import MediaFeed

@MainActor
struct RouterTests {
    let router = Router()

    @Test("Cada pestaña conserva su pila")
    func stacks() {
        router.open(.creator("nora"))
        router.select(.profile)
        router.open(.settings)
        router.select(.home)
        #expect(router.path(for: .home) == [.creator("nora")])
        #expect(router.path(for: .profile) == [.settings])
    }

    @Test("Pulsar la pestaña activa vuelve a su raíz")
    func popToRoot() {
        router.open(.creator("nora"))
        router.select(.home)
        #expect(router.path(for: .home).isEmpty)
    }

    @Test("No apila dos veces el mismo destino")
    func noDuplicates() {
        router.open(.creator("nora"))
        router.open(.creator("nora"))
        #expect(router.path(for: .home).count == 1)
    }

    @Test("Crear abre la cámara sin cambiar de pestaña")
    func camera() {
        router.select(.friends)
        router.select(.create)
        #expect(router.isCameraPresented)
        #expect(router.selectedTab == .friends)
        router.showPublishedVideo()
        #expect(!router.isCameraPresented)
        #expect(router.selectedTab == .profile)
    }

    @Test("Solo las pantallas de vídeo son oscuras")
    func immersive() {
        #expect(router.isImmersive)
        router.open(.creator("nora"))
        #expect(!router.isImmersive)
        router.open(.videos(.creator("nora"), startID: "waves"))
        #expect(router.isImmersive)
        router.select(.inbox)
        #expect(!router.isImmersive)
    }
}
