import SwiftUI

/// Póster de un vídeo, recortado para llenar el espacio disponible.
struct PosterImage: View {
    let url: URL?

    var body: some View {
        Color.clear
            .overlay {
                if let image = PosterCache.image(at: url) {
                    Image(uiImage: image).resizable().scaledToFill()
                }
            }
            .clipped()
            .accessibilityHidden(true)
    }
}

@MainActor
private enum PosterCache {
    private static let cache = NSCache<NSURL, UIImage>()

    static func image(at url: URL?) -> UIImage? {
        guard let url else { return nil }
        if let cached = cache.object(forKey: url as NSURL) { return cached }
        guard let image = UIImage(contentsOfFile: url.path(percentEncoded: false)) else { return nil }
        cache.setObject(image, forKey: url as NSURL)
        return image
    }
}
