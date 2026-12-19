import Foundation
import Testing
@testable import MediaFeed

struct FormattingTests {
    @Test("Abrevia los contadores sin redondear hacia arriba", arguments: [
        (0, "0"), (950, "950"), (1_000, "1 K"), (1_290, "1,2 K"), (34_999, "34 K"), (999_999, "999 K"), (5_600_000, "5,6 M"),
    ])
    func count(value: Int, expected: String) {
        #expect(Formatting.count(value) == expected)
    }

    @Test("Expresa la antigüedad en la unidad más grande posible", arguments: [
        (30.0, "ahora"), (300, "5 min"), (3 * 3_600, "3 h"), (2 * 86_400, "2 d"), (28 * 86_400, "4 sem"), (-600, "ahora"),
    ])
    func age(seconds: TimeInterval, expected: String) {
        let now = Date(timeIntervalSince1970: 1_000_000_000)
        #expect(Formatting.age(of: now.addingTimeInterval(-seconds), now: now) == expected)
    }

    @Test("Formatea la duración de un clip", arguments: [(0.0, "0:00"), (9.9, "0:09"), (60, "1:00")])
    func duration(seconds: TimeInterval, expected: String) {
        #expect(Formatting.duration(seconds) == expected)
    }
}
