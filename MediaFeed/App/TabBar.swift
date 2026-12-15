import SwiftUI

/// Barra inferior. El botón de crear va en el centro y destaca sobre las pestañas.
struct TabBar: View {
    @Environment(Router.self) private var router

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                let isSelected = router.selectedTab == tab
                Button {
                    router.select(tab)
                } label: {
                    VStack(spacing: 4) {
                        icon(for: tab, isSelected: isSelected).frame(height: 26)
                        Text(tab.label).font(.caption2.weight(.medium))
                    }
                    .foregroundStyle(isSelected ? Theme.text : Theme.secondaryText)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
            }
        }
        .padding(.top, 4)
        .background { Theme.background.ignoresSafeArea(edges: .bottom) }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
    }

    @ViewBuilder
    private func icon(for tab: AppTab, isSelected: Bool) -> some View {
        if tab == .create {
            Image(systemName: "plus")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.onPrimary)
                .frame(width: 44, height: 26)
                .background(Theme.primary, in: .rect(cornerRadius: 10))
        } else {
            Image(systemName: tab.icon)
                .symbolVariant(isSelected ? .fill : .none)
                .font(.system(size: 20))
                .foregroundStyle(isSelected ? Theme.primary : Theme.secondaryText)
        }
    }
}

private extension AppTab {
    var label: LocalizedStringKey {
        switch self {
        case .home: "Inicio"
        case .friends: "Amigos"
        case .create: "Crear"
        case .inbox: "Bandeja"
        case .profile: "Perfil"
        }
    }

    var icon: String {
        switch self {
        case .home: "house"
        case .friends: "person.2"
        case .create: "plus"
        case .inbox: "tray"
        case .profile: "person"
        }
    }
}
