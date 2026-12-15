import Observation

enum AppTab: Hashable, CaseIterable {
    case home, friends, create, inbox, profile
}

enum Route: Hashable {
    case creator(String)
    /// Lista de vídeos a pantalla completa, abierta desde una cuadrícula.
    case videos(VideoListSource, startID: String)
    case settings
    case signIn
}

/// Navegación con una pila por pestaña: al cambiar de pestaña, cada una conserva su contenido.
@MainActor
@Observable
final class Router {
    private(set) var selectedTab = AppTab.home
    private(set) var paths: [AppTab: [Route]] = [:]
    var isCameraPresented = false

    /// Las pantallas de vídeo son siempre oscuras, sea cual sea el tema elegido.
    var isImmersive: Bool {
        if isCameraPresented { return true }
        switch path(for: selectedTab).last {
        case .videos: return true
        case nil: return selectedTab == .home
        default: return false
        }
    }

    func path(for tab: AppTab) -> [Route] { paths[tab] ?? [] }

    func setPath(_ path: [Route], for tab: AppTab) { paths[tab] = path }

    /// Selecciona una pestaña. Si ya estaba seleccionada, vuelve a su raíz. Crear abre la cámara sin ser una pestaña.
    func select(_ tab: AppTab) {
        if tab == .create {
            isCameraPresented = true
        } else if tab == selectedTab {
            paths[tab] = []
        } else {
            selectedTab = tab
        }
    }

    func open(_ route: Route) {
        guard path(for: selectedTab).last != route else { return }
        paths[selectedTab, default: []].append(route)
    }

    /// Cierra la cámara y enseña el vídeo recién publicado en el perfil propio.
    func showPublishedVideo() {
        isCameraPresented = false
        selectedTab = .profile
        paths[.profile] = []
    }
}
