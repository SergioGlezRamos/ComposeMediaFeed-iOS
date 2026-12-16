import Testing
@testable import MediaFeed

struct SlotPoolTests {
    @Test("Carga la página actual antes que sus vecinas")
    func order() {
        #expect(SlotPool.pagesToLoad(current: 4, pageCount: 10) == [4, 5, 3])
    }

    @Test("No se sale de la lista")
    func bounds() {
        #expect(SlotPool.pagesToLoad(current: 0, pageCount: 1) == [0])
        #expect(SlotPool.pagesToLoad(current: 0, pageCount: 0).isEmpty)
        #expect(SlotPool.pagesToLoad(current: 2, pageCount: 3) == [2, 1])
    }

    @Test("Las páginas cargadas nunca comparten reproductor", arguments: 0..<10)
    func distinctSlots(current: Int) {
        let pages = SlotPool.pagesToLoad(current: current, pageCount: 10)
        #expect(Set(pages.map(SlotPool.slot(of:))).count == pages.count)
    }
}
