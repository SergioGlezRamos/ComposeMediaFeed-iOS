import SwiftUI

enum ThemeMode: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: Self { self }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

@MainActor
@Observable
final class AppSettings {
    var themeMode: ThemeMode {
        didSet { defaults.set(themeMode.rawValue, forKey: Keys.theme) }
    }
    var autoplay: Bool {
        didSet { defaults.set(autoplay, forKey: Keys.autoplay) }
    }
    var startMuted: Bool {
        didSet { defaults.set(startMuted, forKey: Keys.muted) }
    }

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        themeMode = defaults.string(forKey: Keys.theme).flatMap(ThemeMode.init) ?? .system
        autoplay = defaults.object(forKey: Keys.autoplay) as? Bool ?? true
        startMuted = defaults.bool(forKey: Keys.muted)
    }

    private enum Keys {
        static let theme = "theme_mode"
        static let autoplay = "autoplay"
        static let muted = "start_muted"
    }
}
