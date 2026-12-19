import AVFoundation
import Observation

/// Reproductores reutilizables de un pager: el visible y sus vecinos ya preparados.
@MainActor
@Observable
final class PagerPlayers {
    @ObservationIgnored private lazy var players = (0..<SlotPool.slots).map { _ in AVQueuePlayer() }
    @ObservationIgnored private var loopers: [Int: AVPlayerLooper] = [:]
    private var loadedIDs: [Int: String] = [:]

    /// Reproductor de una página, o `nil` mientras su ranura siga ocupada por otro vídeo.
    func player(for page: Int, videoID: String) -> AVPlayer? {
        let slot = SlotPool.slot(of: page)
        return loadedIDs[slot] == videoID ? players[slot] : nil
    }

    func load(_ videos: [Video], current: Int) {
        for page in SlotPool.pagesToLoad(current: current, pageCount: videos.count) {
            let slot = SlotPool.slot(of: page)
            let video = videos[page]
            guard loadedIDs[slot] != video.id else { continue }

            let player = players[slot]
            player.pause()
            loopers[slot]?.disableLooping()
            loopers[slot] = nil
            player.removeAllItems()
            if let url = video.clipURL {
                loopers[slot] = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
            }
            loadedIDs[slot] = video.id
        }
    }

    /// Reproduce la página actual si `isPlaying`. Las demás se paran y vuelven al principio.
    func update(current: Int, isPlaying: Bool, isMuted: Bool) {
        let currentSlot = SlotPool.slot(of: current)
        for (slot, player) in players.enumerated() {
            player.isMuted = isMuted
            if slot == currentSlot {
                if isPlaying { player.play() } else { player.pause() }
            } else {
                player.pause()
                if player.currentTime() > .zero { player.seek(to: .zero) }
            }
        }
    }
}

enum PlaybackAudio {
    /// Permite que los vídeos suenen aunque el iPhone esté en silencio.
    @MainActor
    static func activate() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .moviePlayback)
        try? session.setActive(true)
    }
}
