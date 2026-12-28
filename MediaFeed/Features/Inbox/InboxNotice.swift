import Foundation

/// Aviso de demostración: no hay servidor que genere actividad real.
struct InboxNotice: Identifiable {
    enum Kind: CaseIterable {
        case like, comment, follow
    }

    let kind: Kind
    let actor: Creator
    let createdAt: Date

    var id: String { actor.id }

    /// Un aviso por creador, del más reciente al más antiguo.
    static func demo(from creators: [Creator], openedAt: Date) -> [InboxNotice] {
        creators.filter { !$0.isCurrentUser }.enumerated().map { index, creator in
            InboxNotice(
                kind: Kind.allCases[index % Kind.allCases.count],
                actor: creator,
                createdAt: openedAt.addingTimeInterval(-Double(index * 5 + 1) * 3_600)
            )
        }
    }
}
