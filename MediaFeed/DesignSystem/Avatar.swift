import SwiftUI

/// Avatar decorativo: iniciales sobre un degradado estable para cada nombre.
struct Avatar: View {
    let name: String
    var size: CGFloat = 48

    private static let palettes: [(UInt32, UInt32)] = [
        (0xFFB199, 0xFF6B4A),
        (0xFFE3A3, 0xF2A93B),
        (0xA9E8DF, 0x3FA99B),
        (0xC9D6FF, 0x7D95E8),
        (0xF3C6E5, 0xCF7DB5),
    ]

    var body: some View {
        let (start, end) = Self.palettes[Self.paletteIndex(for: name)]
        Circle()
            .fill(LinearGradient(colors: [Color(hex: start), Color(hex: end)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: size, height: size)
            .overlay {
                Text(Self.initials(of: name))
                    .font(.system(size: size * 0.38, weight: .bold))
                    .foregroundStyle(Color(hex: 0x1B1210))
            }
            .accessibilityHidden(true)
    }

    static func initials(of name: String) -> String {
        let initials = name.split(whereSeparator: \.isWhitespace).prefix(2).compactMap(\.first).map { $0.uppercased() }
        return initials.isEmpty ? "?" : initials.joined()
    }

    /// `hashValue` cambia en cada ejecución; este no, así que cada persona conserva su color.
    static func paletteIndex(for name: String) -> Int {
        let hash = name.utf16.reduce(Int32(0)) { $0 &* 31 &+ Int32($1) }
        let count = Int32(palettes.count)
        return Int(((hash % count) + count) % count)
    }
}

#Preview {
    Avatar(name: "Nora Vidal")
}
