import SwiftUI

struct VideoOverlay: View {
    let video: Video
    let onOpenCreator: (String) -> Void
    let onOpenComments: (Video) -> Void

    var body: some View {
        HStack(alignment: .bottom, spacing: 16) {
            VideoInfo(video: video, onOpenCreator: onOpenCreator)
                .frame(maxWidth: .infinity, alignment: .leading)
            VideoActions(video: video, onOpenCreator: onOpenCreator, onOpenComments: onOpenComments)
        }
        .foregroundStyle(.white)
        .padding(.leading, 16)
        .padding(.trailing, 8)
        .padding(.top, 56)
        .padding(.bottom, 16)
    }
}

private struct VideoInfo: View {
    let video: Video
    let onOpenCreator: (String) -> Void
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                onOpenCreator(video.creator.id)
            } label: {
                Text(video.creator.handle)
                    .font(.headline)
                    .frame(minHeight: 44)
                    .contentShape(.rect)
            }
            if !video.caption.isEmpty {
                Button {
                    withAnimation(.snappy) { isExpanded.toggle() }
                } label: {
                    Text(video.caption)
                        .font(.subheadline)
                        .multilineTextAlignment(.leading)
                        .lineLimit(isExpanded ? nil : 2)
                        .frame(minHeight: 44)
                        .contentShape(.rect)
                }
            }
            Label(video.soundTitle, systemImage: "music.note")
                .font(.caption.weight(.medium))
                .lineLimit(1)
        }
        .buttonStyle(.plain)
    }
}

private struct VideoActions: View {
    let video: Video
    let onOpenCreator: (String) -> Void
    let onOpenComments: (Video) -> Void
    @Environment(MediaLibrary.self) private var library

    var body: some View {
        VStack(spacing: 8) {
            Button {
                onOpenCreator(video.creator.id)
            } label: {
                Avatar(name: video.creator.displayName)
            }
            .accessibilityLabel("Ver el perfil de \(video.creator.displayName)")

            ToggleAction(
                icon: "heart.fill", label: "Me gusta", count: video.likes, isOn: video.isLiked, color: Theme.primary
            ) {
                library.setLiked(video, !video.isLiked)
            }
            Button {
                onOpenComments(video)
            } label: {
                ActionLabel(icon: "ellipsis.bubble.fill", count: video.comments.count)
            }
            .accessibilityLabel("Comentarios")
            .accessibilityValue(Formatting.count(video.comments.count))

            ToggleAction(
                icon: "bookmark.fill", label: "Guardar", count: video.saves, isOn: video.isSaved, color: Theme.secondary
            ) {
                library.setSaved(video, !video.isSaved)
            }
            ShareLink(item: shareText) {
                ActionLabel(icon: "square.and.arrow.up", count: nil)
            }
            .accessibilityLabel("Compartir")
        }
        .buttonStyle(.plain)
    }

    private var shareText: String {
        "\(video.caption)\n\(video.creator.handle)".trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

private struct ToggleAction: View {
    let icon: String
    let label: LocalizedStringKey
    let count: Int
    let isOn: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ActionLabel(icon: icon, count: count, tint: isOn ? color : .white, scale: isOn ? 1.12 : 1)
                .animation(.bouncy, value: isOn)
        }
        .sensoryFeedback(.impact(weight: .light), trigger: isOn)
        .accessibilityLabel(label)
        .accessibilityValue(Formatting.count(count))
        .accessibilityAddTraits(isOn ? [.isToggle, .isSelected] : .isToggle)
    }
}

private struct ActionLabel: View {
    let icon: String
    let count: Int?
    var tint = Color.white
    var scale: CGFloat = 1

    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: icon)
                .font(.system(size: 27))
                .foregroundStyle(tint)
                .scaleEffect(scale)
                .frame(height: 32)
            if let count {
                Text(Formatting.count(count)).font(.caption.weight(.medium)).foregroundStyle(.white)
            }
        }
        .frame(minWidth: 56, minHeight: 52)
        .contentShape(.rect)
    }
}
