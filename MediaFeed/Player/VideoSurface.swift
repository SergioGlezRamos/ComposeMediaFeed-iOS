import AVFoundation
import SwiftUI

/// Vídeo recortado a todo el espacio. El póster queda debajo y se ve hasta que llega el primer fotograma.
struct VideoSurface: View {
    let player: AVPlayer?
    var posterURL: URL?

    var body: some View {
        ZStack {
            Color.black
            PosterImage(url: posterURL)
            if let player {
                PlayerLayerView(player: player)
            }
        }
    }
}

/// Reproduce un único vídeo en bucle mientras la vista está en pantalla.
struct LoopingVideo: View {
    let url: URL
    @State private var player = AVQueuePlayer()
    @State private var looper: AVPlayerLooper?

    var body: some View {
        VideoSurface(player: player)
            .onAppear {
                PlaybackAudio.activate()
                if looper == nil {
                    looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
                }
                player.play()
            }
            .onDisappear { player.pause() }
    }
}

private struct PlayerLayerView: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> PlayerUIView {
        let view = PlayerUIView()
        view.isUserInteractionEnabled = false
        view.playerLayer?.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ view: PlayerUIView, context: Context) {
        if view.playerLayer?.player !== player { view.playerLayer?.player = player }
    }

    static func dismantleUIView(_ view: PlayerUIView, coordinator: ()) {
        view.playerLayer?.player = nil
    }
}

private final class PlayerUIView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }
    var playerLayer: AVPlayerLayer? { layer as? AVPlayerLayer }
}
