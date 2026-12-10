import Testing
@testable import MediaFeed

@MainActor
struct AvatarTests {
    @Test(arguments: [("nora vidal ruiz", "NV"), ("  Leo ", "L"), (" ", "?")])
    func initials(name: String, expected: String) {
        #expect(Avatar.initials(of: name) == expected)
    }

    @Test("El color de un nombre siempre existe")
    func palette() {
        for name in ["", "Nora Vidal", "Maia Etxeberria", String(repeating: "ñ", count: 200)] {
            #expect((0..<5).contains(Avatar.paletteIndex(for: name)))
        }
    }
}
