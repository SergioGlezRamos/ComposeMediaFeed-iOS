import Foundation
import Observation

struct Session: Equatable {
    let displayName: String
    let handle: String
}

/// Sesión simulada: solo guarda el nombre y el usuario, nunca la contraseña.
@MainActor
@Observable
final class SessionStore {
    /// `nil` cuando no hay ninguna sesión iniciada.
    private(set) var session: Session?

    @ObservationIgnored private let library: MediaLibrary
    @ObservationIgnored private let defaults: UserDefaults

    init(library: MediaLibrary, defaults: UserDefaults = .standard) {
        self.library = library
        self.defaults = defaults
        if let name = defaults.string(forKey: Keys.name), let handle = defaults.string(forKey: Keys.handle) {
            session = Session(displayName: name, handle: handle)
        }
    }

    func signIn(_ session: Session) {
        library.updateCurrentUser(displayName: session.displayName, handle: session.handle)
        defaults.set(session.displayName, forKey: Keys.name)
        defaults.set(session.handle, forKey: Keys.handle)
        self.session = session
    }

    func signOut() {
        defaults.removeObject(forKey: Keys.name)
        defaults.removeObject(forKey: Keys.handle)
        library.updateCurrentUser(displayName: SeedData.guestName, handle: SeedData.guestHandle)
        session = nil
    }

    private enum Keys {
        static let name = "session_name"
        static let handle = "session_handle"
    }
}
