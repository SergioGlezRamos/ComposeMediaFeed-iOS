import SwiftUI

struct RootView: View {
    @Environment(Router.self) private var router
    @Environment(AppSettings.self) private var settings

    var body: some View {
        @Bindable var bindableRouter = router
        // La barra propia sustituye a la del sistema; TabView conserva el estado de cada pestaña.
        TabView(selection: Binding(get: { router.selectedTab }, set: { router.select($0) })) {
            Tab(value: AppTab.home) { stack(for: .home) { FeedScreen() } }
            Tab(value: AppTab.friends) { stack(for: .friends) { FriendsScreen() } }
            Tab(value: AppTab.inbox) { stack(for: .inbox) { InboxScreen() } }
            Tab(value: AppTab.profile) { stack(for: .profile) { ProfileScreen() } }
        }
        .tint(Theme.primary)
        .preferredColorScheme(router.isImmersive ? .dark : settings.themeMode.colorScheme)
        .fullScreenCover(isPresented: $bindableRouter.isCameraPresented) { CameraScreen() }
    }

    private func stack(for tab: AppTab, @ViewBuilder root: () -> some View) -> some View {
        NavigationStack(path: Binding(get: { router.path(for: tab) }, set: { router.setPath($0, for: tab) })) {
            root()
                .safeAreaInset(edge: .bottom, spacing: 0) { TabBar() }
                .toolbarVisibility(.hidden, for: .tabBar)
                .navigationDestination(for: Route.self) { route in
                    RouteDestination(route: route)
                        .background(Theme.background)
                        .toolbarVisibility(.hidden, for: .tabBar)
                }
        }
    }
}

private struct RouteDestination: View {
    let route: Route

    var body: some View {
        switch route {
        case .creator(let id): CreatorScreen(creatorID: id)
        case .videos(let source, let startID): VideoListScreen(source: source, startID: startID)
        case .settings: SettingsScreen()
        case .signIn: SignInScreen()
        }
    }
}
