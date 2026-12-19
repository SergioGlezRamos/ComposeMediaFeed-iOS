import Foundation

enum Formatting {
    /// Abrevia un contador: 950, 1,2 K, 34 K, 5,6 M. Trunca para no anunciar más de lo que hay.
    static func count(_ value: Int) -> String {
        switch value {
        case ..<1_000: "\(value)"
        case ..<1_000_000: abbreviate(value, unit: 1_000, suffix: "K")
        default: abbreviate(value, unit: 1_000_000, suffix: "M")
        }
    }

    /// Antigüedad compacta de un instante: ahora, 5 min, 3 h, 2 d, 4 sem.
    static func age(of date: Date, now: Date = .now) -> String {
        let minutes = Int(max(0, now.timeIntervalSince(date)) / 60)
        let hours = minutes / 60
        let days = hours / 24
        return switch minutes {
        case ..<1: "ahora"
        case ..<60: "\(minutes) min"
        case ..<(60 * 24): "\(hours) h"
        case ..<(60 * 24 * 7): "\(days) d"
        default: "\(days / 7) sem"
        }
    }

    /// Duración de un clip: 0:09, 1:00.
    static func duration(_ seconds: TimeInterval) -> String {
        let total = Int(max(0, seconds))
        let rest = total % 60
        return "\(total / 60):\(rest < 10 ? "0" : "")\(rest)"
    }

    private static func abbreviate(_ value: Int, unit: Int, suffix: String) -> String {
        let tenths = value * 10 / unit
        let isWhole = tenths >= 100 || tenths % 10 == 0
        return isWhole ? "\(tenths / 10) \(suffix)" : "\(tenths / 10),\(tenths % 10) \(suffix)"
    }
}
