import SwiftUI

struct SettingsScreen: View {
    @Environment(AppSettings.self) private var settings
    @Environment(SessionStore.self) private var session
    @State private var isConfirmingSignOut = false

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("Tema") {
                Picker("Tema", selection: $settings.themeMode) {
                    ForEach(ThemeMode.allCases) { Text($0.label) }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }
            Section("Reproducción") {
                Toggle("Reproducir automáticamente", isOn: $settings.autoplay)
                Toggle("Empezar sin sonido", isOn: $settings.startMuted)
            }
            if let current = session.session {
                Section("Cuenta") {
                    Text(current.handle)
                    Button("Cerrar sesión", role: .destructive) { isConfirmingSignOut = true }
                }
            }
            Section {
            } footer: {
                Text("Versión \(Bundle.main.appVersion)")
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Ajustes")
        .navigationBarTitleDisplayMode(.inline)
        .alert("¿Cerrar sesión?", isPresented: $isConfirmingSignOut) {
            Button("Cerrar sesión", role: .destructive) { session.signOut() }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Tus vídeos se quedan en este dispositivo y volverán a aparecer cuando entres de nuevo.")
        }
    }
}

private extension ThemeMode {
    var label: LocalizedStringKey {
        switch self {
        case .system: "Como el sistema"
        case .light: "Claro"
        case .dark: "Oscuro"
        }
    }
}

private extension Bundle {
    var appVersion: String { infoDictionary?["CFBundleShortVersionString"] as? String ?? "" }
}
