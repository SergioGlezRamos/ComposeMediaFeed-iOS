import SwiftData
import SwiftUI

struct InboxScreen: View {
    @Query(sort: \Creator.displayName) private var creators: [Creator]
    @State private var openedAt = Date.now

    var body: some View {
        let notices = InboxNotice.demo(from: creators, openedAt: openedAt)
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(notices) { NoticeRow(notice: $0) }
            }
        }
        .overlay {
            if notices.isEmpty {
                MessageState(
                    icon: "bell",
                    title: "No hay avisos",
                    message: "Aquí verás quién te sigue y comenta tus vídeos."
                )
            }
        }
        .background(Theme.background)
        .navigationTitle("Bandeja")
    }
}

private struct NoticeRow: View {
    let notice: InboxNotice
    @Environment(Router.self) private var router
    @Environment(MediaLibrary.self) private var library

    private var text: LocalizedStringKey {
        let name = notice.actor.displayName
        return switch notice.kind {
        case .like: "A \(name) le gusta tu vídeo."
        case .comment: "\(name) ha comentado tu vídeo."
        case .follow: "\(name) ha empezado a seguirte."
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            Button {
                router.open(.creator(notice.actor.id))
            } label: {
                HStack(spacing: 12) {
                    Avatar(name: notice.actor.displayName)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(text).font(.subheadline).multilineTextAlignment(.leading)
                        Text(Formatting.age(of: notice.createdAt))
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Theme.secondaryText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)

            if notice.kind == .follow && !notice.actor.isFollowed {
                Button("Seguir también") { library.setFollowed(notice.actor, true) }
                    .buttonStyle(PrimaryButtonStyle())
            }
        }
        .foregroundStyle(Theme.text)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
}
