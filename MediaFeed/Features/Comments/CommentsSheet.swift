import SwiftUI

extension View {
    /// Añade los comentarios a una pantalla de vídeo.
    func commentsSheet(for video: Binding<Video?>) -> some View {
        sheet(item: video) { CommentsSheet(video: $0) }
    }
}

private struct CommentsSheet: View {
    let video: Video
    @Environment(MediaLibrary.self) private var library

    var body: some View {
        let comments = video.comments.sortedForDisplay
        VStack(alignment: .leading, spacing: 0) {
            Text("\(comments.count) comentarios")
                .font(.headline)
                .padding(.horizontal, 16)
                .padding(.top, 24)
                .padding(.bottom, 8)

            if comments.isEmpty {
                MessageState(icon: "bubble.left", title: "Todavía no hay comentarios", message: "Escribe el primero.")
            } else {
                list(of: comments)
            }
            CommentInput { library.addComment($0, to: video) }
        }
        .foregroundStyle(Theme.text)
        .presentationDetents([.fraction(0.7), .large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.surface)
    }

    private func list(of comments: [VideoComment]) -> some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(comments) { comment in
                        CommentRow(comment: comment)
                            .id(comment.persistentModelID)
                    }
                }
                .animation(.default, value: comments.map(\.persistentModelID))
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: comments.count) { old, new in
                if new > old, let first = comments.first {
                    withAnimation { proxy.scrollTo(first.persistentModelID, anchor: .top) }
                }
            }
        }
    }
}

private struct CommentRow: View {
    let comment: VideoComment
    @Environment(MediaLibrary.self) private var library

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Avatar(name: comment.authorName, size: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: "\(comment.authorName) · \(Formatting.age(of: comment.createdAt))")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Theme.secondaryText)
                Text(comment.text).font(.subheadline)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if comment.isMine {
                Button("Borrar comentario", systemImage: "trash") { library.deleteOwn(comment) }
                    .labelStyle(.iconOnly)
                    .foregroundStyle(Theme.secondaryText)
                    .frame(width: 44, height: 44)
            }
            VStack(spacing: 0) {
                Button("Me gusta el comentario", systemImage: comment.isLiked ? "heart.fill" : "heart") {
                    library.setLiked(comment, !comment.isLiked)
                }
                .labelStyle(.iconOnly)
                .foregroundStyle(comment.isLiked ? Theme.primary : Theme.secondaryText)
                .frame(width: 44, height: 44)
                .accessibilityAddTraits(comment.isLiked ? [.isToggle, .isSelected] : .isToggle)
                if comment.likes > 0 {
                    Text(Formatting.count(comment.likes)).font(.caption.weight(.medium))
                }
            }
        }
        .buttonStyle(.plain)
        .padding(.leading, 16)
        .padding(.trailing, 4)
        .padding(.vertical, 8)
    }
}

private struct CommentInput: View {
    let onSend: (String) -> Void
    @State private var draft = ""

    private var canSend: Bool { !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            TextField("Añade un comentario", text: $draft, axis: .vertical)
                .lineLimit(1...3)
                .submitLabel(.send)
                .padding(.vertical, 12)
            Button("Enviar comentario", systemImage: "paperplane.fill", action: send)
                .labelStyle(.iconOnly)
                .foregroundStyle(canSend ? Theme.primary : Theme.secondaryText)
                .frame(width: 44, height: 44)
                .disabled(!canSend)
        }
        .padding(.leading, 16)
        .padding(.trailing, 4)
        .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.outline) }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .onChange(of: draft) { _, text in
            // En un campo de varias líneas, Intro añade un salto en lugar de enviar.
            if text.contains(where: \.isNewline) {
                draft = text.filter { !$0.isNewline }
                send()
            } else if text.count > VideoComment.maxLength {
                draft = String(text.prefix(VideoComment.maxLength))
            }
        }
    }

    private func send() {
        guard canSend else { return }
        onSend(draft)
        draft = ""
    }
}
