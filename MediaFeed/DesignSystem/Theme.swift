import SwiftUI

enum Theme {
    static let background = dynamic(light: 0xFBF8F4, dark: 0x0E0F13)
    static let surface = dynamic(light: 0xF1ECE5, dark: 0x191B21)
    static let outline = dynamic(light: 0xCFC7BC, dark: 0x3A3D47)
    static let text = dynamic(light: 0x0E0F13, dark: 0xE9E7E3)
    static let secondaryText = dynamic(light: 0x5E5A55, dark: 0xA9ABB3)
    static let primary = dynamic(light: 0xB93A1D, dark: 0xFF6B4A)
    static let onPrimary = dynamic(light: 0xFBF8F4, dark: 0x0E0F13)
    static let secondary = dynamic(light: 0x7A5600, dark: 0xFFC857)

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(uiColor: UIColor(hex: hex))
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
