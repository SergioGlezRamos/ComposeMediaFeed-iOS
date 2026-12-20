import SwiftUI

/// Cuadrícula de vídeos de un perfil.
struct VideoGrid: View {
    let videos: [Video]
    let onOpen: (Video) -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 112), spacing: 2)], spacing: 2) {
            ForEach(videos) { video in
                Button { onOpen(video) } label: { VideoCell(video: video) }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Abrir vídeo: \(video.caption)")
            }
        }
    }
}

private struct VideoCell: View {
    let video: Video

    var body: some View {
        PosterImage(url: video.posterURL)
            .background(Theme.surface)
            .aspectRatio(3 / 4, contentMode: .fit)
            .overlay(alignment: .bottom) {
                Label(Formatting.count(video.likes), systemImage: "heart.fill")
                    .labelIconToTitleSpacing(4)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 8)
                    .padding(.top, 16)
                    .padding(.bottom, 6)
                    .background(LinearGradient(colors: [.clear, .black.opacity(0.6)], startPoint: .top, endPoint: .bottom))
            }
            .contentShape(.rect)
    }
}
