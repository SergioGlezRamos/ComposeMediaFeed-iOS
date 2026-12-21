import Foundation

enum SignInMethod: CaseIterable {
    case email, phone
}

/// Datos del inicio de sesión simulado. La contraseña solo se valida: no sale de aquí ni se guarda.
struct SignInForm {
    static let minPasswordLength = 8

    var method = SignInMethod.email {
        didSet { showsErrors = false }
    }
    var email = ""
    var password = ""
    var phone = ""
    /// Los errores no aparecen hasta el primer intento, para no regañar mientras se escribe.
    private(set) var showsErrors = false

    var emailError: Bool { showsErrors && !Self.isValidEmail(email) }
    var passwordError: Bool { showsErrors && !Self.isValidPassword(password) }
    var phoneError: Bool { showsErrors && !Self.isValidPhone(phone) }

    /// Devuelve la sesión si los datos son válidos. Si no, activa los errores.
    mutating func submit() -> Session? {
        switch method {
        case .email where Self.isValidEmail(email) && Self.isValidPassword(password):
            password = ""
            return Self.session(fromEmail: email)
        case .phone where Self.isValidPhone(phone):
            return Self.session(fromPhone: phone)
        default:
            showsErrors = true
            return nil
        }
    }

    static func isValidEmail(_ email: String) -> Bool {
        let pattern = /[A-Za-z0-9._%+\-]+@[A-Za-z0-9\-]+(\.[A-Za-z0-9\-]+)*\.[A-Za-z]{2,}/
        return email.trimmingCharacters(in: .whitespacesAndNewlines).wholeMatch(of: pattern) != nil
    }

    static func isValidPassword(_ password: String) -> Bool {
        password.count >= minPasswordLength && password.contains(where: \.isLetter) && password.contains(where: \.isNumber)
    }

    /// Acepta el formato internacional, con espacios o guiones y un prefijo + opcional.
    static func isValidPhone(_ phone: String) -> Bool {
        var digits = phone.filter { $0 != " " && $0 != "-" }
        if digits.hasPrefix("+") { digits.removeFirst() }
        return (9...15).contains(digits.count) && digits.allSatisfy { ("0"..."9").contains($0) }
    }

    /// ana.lopez@correo.es → «Ana Lopez», @ana.lopez
    static func session(fromEmail email: String) -> Session {
        let user = email.trimmingCharacters(in: .whitespacesAndNewlines)
            .prefix { $0 != "@" }
            .prefix { $0 != "+" }
            .lowercased()
        let name = user.split { "._-".contains($0) }
            .map { word in word.prefix(1).uppercased() + String(word.dropFirst()) }
            .joined(separator: " ")
        return Session(displayName: name.isEmpty ? user : name, handle: "@\(user)")
    }

    static func session(fromPhone phone: String) -> Session {
        let suffix = phone.filter { $0.isNumber }.suffix(4)
        return Session(displayName: "Usuario \(suffix)", handle: "@usuario\(suffix)")
    }
}
