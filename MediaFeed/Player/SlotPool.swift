/// Reparte un número fijo de reproductores entre las páginas cercanas a la visible.
///
/// Con tres ranuras y el reparto `página % 3`, la página actual y sus dos vecinas usan siempre reproductores
/// distintos, y avanzar una página solo obliga a cargar un vídeo nuevo.
enum SlotPool {
    static let slots = 3

    static func slot(of page: Int) -> Int { page % slots }

    /// Páginas que deben estar cargadas. La actual va primero para que empiece a cargar antes.
    static func pagesToLoad(current: Int, pageCount: Int) -> [Int] {
        [current, current + 1, current - 1].filter { (0..<pageCount).contains($0) }
    }
}
