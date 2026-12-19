import Foundation
import SwiftData

/// Contenido de demostración. Los creadores son ficticios y los clips se generaron para este proyecto.
enum SeedData {
    static let guestName = "Invitado"
    static let guestHandle = "@invitado"

    @MainActor
    static func insert(into context: ModelContext, now: Date) {
        context.insert(Creator(id: Creator.currentUserID, handle: guestHandle, displayName: guestName))

        for creator in creators {
            let model = Creator(
                id: creator.id,
                handle: creator.handle,
                displayName: creator.name,
                bio: creator.bio,
                baseFollowers: creator.followers,
                following: creator.following
            )
            context.insert(model)
            for video in videos where video.creator == creator.id {
                insert(video, by: model, into: context, now: now)
            }
        }
    }

    @MainActor
    private static func insert(_ seed: VideoSeed, by creator: Creator, into context: ModelContext, now: Date) {
        let video = Video(
            id: seed.clip,
            creator: creator,
            caption: seed.caption,
            soundTitle: seed.sound,
            clipFile: "\(seed.clip).mp4",
            posterFile: "\(seed.clip).webp",
            isBundled: true,
            baseLikes: seed.likes,
            baseSaves: seed.saves,
            publishedAt: now.addingTimeInterval(-seed.hoursAgo * 3_600)
        )
        context.insert(video)
        for comment in comments where comment.clip == seed.clip {
            context.insert(
                VideoComment(
                    video: video,
                    authorName: comment.author,
                    text: comment.text,
                    baseLikes: comment.likes,
                    createdAt: now.addingTimeInterval(-comment.hoursAgo * 3_600)
                )
            )
        }
    }

    private struct CreatorSeed {
        let id, handle, name, bio: String
        let followers, following: Int
    }

    private struct VideoSeed {
        let clip, creator, caption, sound: String
        let likes, saves: Int
        let hoursAgo: TimeInterval
    }

    private struct CommentSeed {
        let clip, author, text: String
        let likes: Int
        let hoursAgo: TimeInterval
    }

    private static let creators = [
        CreatorSeed(id: "nora", handle: "@noravidal", name: "Nora Vidal", bio: "Animación con ondas y ruido.", followers: 48_200, following: 212),
        CreatorSeed(id: "teo", handle: "@teo.mueve", name: "Teo Arranz", bio: "Un bucle corto cada semana.", followers: 9_340, following: 87),
        CreatorSeed(id: "ines", handle: "@inescodifica", name: "Inés Robledo", bio: "Dibujo con código y papel.", followers: 125_900, following: 340),
        CreatorSeed(id: "bruno", handle: "@brunonocturno", name: "Bruno Salas", bio: "Ciudades que no existen.", followers: 1_870, following: 95),
        CreatorSeed(id: "maia", handle: "@maia.color", name: "Maia Etxeberria", bio: "Paletas, luz y paciencia.", followers: 67_450, following: 151),
    ]

    private static let videos = [
        VideoSeed(
            clip: "waves", creator: "nora",
            caption: "Cinco ondas desfasadas. Nada más. #bucle #ondas", sound: "Marea baja",
            likes: 12_480, saves: 930, hoursAgo: 3
        ),
        VideoSeed(
            clip: "orbits", creator: "teo",
            caption: "¿Cuánto tardan en volver a alinearse? #orbitas", sound: "Giro lento",
            likes: 2_310, saves: 188, hoursAgo: 7
        ),
        VideoSeed(
            clip: "sunset", creator: "maia",
            caption: "El mismo atardecer con otra paleta. #color #luz", sound: "Última hora",
            likes: 41_700, saves: 5_120, hoursAgo: 12
        ),
        VideoSeed(
            clip: "city", creator: "bruno",
            caption: "Alguien sigue despierto en el cuarto piso. #ciudad", sound: "Turno de noche",
            likes: 864, saves: 73, hoursAgo: 20
        ),
        VideoSeed(
            clip: "grid", creator: "ines",
            caption: "Una cuadrícula y un solo seno. #codigocreativo", sound: "Pulso",
            likes: 98_300, saves: 14_600, hoursAgo: 28
        ),
        VideoSeed(
            clip: "bubbles", creator: "maia",
            caption: "Para mirar sin pensar en nada. #calma", sound: "Burbujas",
            likes: 7_905, saves: 640, hoursAgo: 49
        ),
        VideoSeed(
            clip: "rain", creator: "bruno",
            caption: "Lluvia en ángulo, versión tres. #noche", sound: "Tejado de chapa",
            likes: 3_120, saves: 255, hoursAgo: 75
        ),
        VideoSeed(
            clip: "spiral", creator: "ines",
            caption: "137,5 grados y un poco de paciencia. #espiral", sound: "Ángulo áureo",
            likes: 56_040, saves: 8_210, hoursAgo: 120
        ),
    ]

    private static let comments = [
        CommentSeed(clip: "waves", author: "Teo Arranz", text: "La tercera onda es la que lo cambia todo.", likes: 41, hoursAgo: 1),
        CommentSeed(clip: "waves", author: "Lucía Peña", text: "Lo tengo de fondo mientras trabajo.", likes: 18, hoursAgo: 2),
        CommentSeed(clip: "waves", author: "Iker Soto", text: "¿Usas la misma frecuencia en todas?", likes: 6, hoursAgo: 2),
        CommentSeed(clip: "orbits", author: "Inés Robledo", text: "He contado 42 segundos.", likes: 29, hoursAgo: 4),
        CommentSeed(clip: "orbits", author: "Maia Etxeberria", text: "El amarillo queda perfecto ahí.", likes: 12, hoursAgo: 5),
        CommentSeed(clip: "sunset", author: "Nora Vidal", text: "Me quedo con esta paleta.", likes: 87, hoursAgo: 9),
        CommentSeed(clip: "sunset", author: "Pau Ferrer", text: "Parece el camino a casa de mis abuelos.", likes: 133, hoursAgo: 10),
        CommentSeed(clip: "city", author: "Lucía Peña", text: "El del cuarto piso soy yo.", likes: 54, hoursAgo: 15),
        CommentSeed(clip: "grid", author: "Teo Arranz", text: "Un solo seno y mira lo que sale.", likes: 210, hoursAgo: 22),
        CommentSeed(clip: "grid", author: "Iker Soto", text: "¿Compartes el código?", likes: 95, hoursAgo: 25),
        CommentSeed(clip: "bubbles", author: "Pau Ferrer", text: "Funciona. No he pensado en nada.", likes: 33, hoursAgo: 40),
        CommentSeed(clip: "rain", author: "Nora Vidal", text: "La versión dos tenía más viento.", likes: 9, hoursAgo: 60),
        CommentSeed(clip: "spiral", author: "Bruno Salas", text: "Esto está en todos los girasoles.", likes: 71, hoursAgo: 100),
    ]
}
