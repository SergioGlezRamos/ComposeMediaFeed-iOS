import SwiftUI

/// Vídeos de una cuadrícula a pantalla completa.
struct VideoListScreen: View {
    let source: VideoListSource
    @Environment(Router.self) private var router
    @Environment(MediaLibrary.self) private var library
    /// La lista se fija al abrir la pantalla: quitar un vídeo de Guardados o de Me gusta no debe hacer que
    /// desaparezca mientras se está viendo.
    @State private var videos: [Video] = []
    @State private var currentID: String?
    @State private var commentedVideo: Video?

    init(source: VideoListSource, startID: String) {
        self.source = source
        _currentID = State(initialValue: startID)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if !videos.isEmpty {
                VideoPager(
                    videos: videos,
                    currentID: $currentID,
                    onOpenCreator: { router.open(.creator($0)) },
                    onOpenComments: { commentedVideo = $0 }
                )
            }
        }
        .onAppear {
            if videos.isEmpty { videos = library.videos(from: source) }
        }
        .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
        .commentsSheet(for: $commentedVideo)
    }
}
