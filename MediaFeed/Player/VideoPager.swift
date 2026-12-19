import AVFoundation
import SwiftUI

/// Pager vertical de vídeos a pantalla completa. Solo suena y se reproduce el vídeo visible.
struct VideoPager: View {
    let videos: [Video]
    @Binding var currentID: String?
    let onOpenCreator: (String) -> Void
    let onOpenComments: (Video) -> Void

    @Environment(AppSettings.self) private var settings
    @Environment(Router.self) private var router
    @Environment(\.scenePhase) private var scenePhase
    @State private var players = PagerPlayers()
    @State private var isPaused = false
    @State private var isOnScreen = false

    private var currentPage: Int { videos.firstIndex { $0.id == currentID } ?? 0 }

    private var playback: PlaybackState {
        PlaybackState(
            videoIDs: videos.map(\.id),
            page: currentPage,
            isPlaying: isOnScreen && !isPaused && scenePhase == .active && !router.isCameraPresented,
            isMuted: settings.startMuted
        )
    }

    var body: some View {
        GeometryReader { proxy in
            let insets = proxy.safeAreaInsets
            let height = proxy.size.height + insets.top + insets.bottom
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(videos.enumerated()), id: \.element.id) { page, video in
                        VideoPage(
                            video: video,
                            player: players.player(for: page, videoID: video.id),
                            isPaused: page == currentPage && isPaused,
                            bottomInset: insets.bottom,
                            onTogglePause: { if page == currentPage { isPaused.toggle() } },
                            onOpenCreator: onOpenCreator,
                            onOpenComments: onOpenComments
                        )
                        .frame(width: proxy.size.width, height: height)
                        .clipped()
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $currentID)
            .scrollIndicators(.hidden)
            .ignoresSafeArea()
        }
        .background(.black)
        .onAppear {
            PlaybackAudio.activate()
            isOnScreen = true
        }
        .onDisappear { isOnScreen = false }
        // La pausa pertenece al vídeo visible: se mantiene al salir de la app y se olvida al cambiar de página.
        .onChange(of: currentPage) { isPaused = !settings.autoplay }
        .onChange(of: settings.autoplay, initial: true) { isPaused = !settings.autoplay }
        .onChange(of: router.isCameraPresented) { _, isPresented in
            // La cámara cambia la sesión de audio.
            if !isPresented && isOnScreen { PlaybackAudio.activate() }
        }
        .onChange(of: playback, initial: true) { _, state in
            players.load(videos, current: state.page)
            players.update(current: state.page, isPlaying: state.isPlaying, isMuted: state.isMuted)
        }
    }
}

private struct PlaybackState: Equatable {
    let videoIDs: [String]
    let page: Int
    let isPlaying: Bool
    let isMuted: Bool
}

private struct VideoPage: View {
    let video: Video
    let player: AVPlayer?
    let isPaused: Bool
    let bottomInset: CGFloat
    let onTogglePause: () -> Void
    let onOpenCreator: (String) -> Void
    let onOpenComments: (Video) -> Void

    @Environment(MediaLibrary.self) private var library
    @State private var burst: LikeBurst?

    var body: some View {
        ZStack {
            VideoSurface(player: player, posterURL: video.posterURL)
                .contentShape(.rect)
                .onTapGesture(count: 2, coordinateSpace: .local) { location in
                    burst = LikeBurst(position: location, count: (burst?.count ?? 0) + 1)
                    if !video.isLiked { library.setLiked(video, true) }
                }
                .onTapGesture(perform: onTogglePause)
                .accessibilityElement()
                .accessibilityLabel("Vídeo de \(video.creator.displayName)")
                .accessibilityAction(named: isPaused ? "Reproducir" : "Pausar", onTogglePause)

            if let burst {
                LikeBurstView(burst: burst).id(burst.count)
            }
            if isPaused {
                Image(systemName: "play.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.white.opacity(0.75))
                    .transition(.scale(scale: 1.3).combined(with: .opacity))
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .animation(.easeOut(duration: 0.2), value: isPaused)
        .overlay(alignment: .bottom) {
            VideoOverlay(video: video, onOpenCreator: onOpenCreator, onOpenComments: onOpenComments)
                .padding(.bottom, bottomInset)
                .background {
                    LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .top, endPoint: .bottom)
                        .allowsHitTesting(false)
                }
        }
    }
}
