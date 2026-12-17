import SwiftUI

/// Corazón que aparece donde se ha tocado dos veces. `count` distingue toques en el mismo punto.
struct LikeBurst: Equatable {
    let position: CGPoint
    let count: Int
}

struct LikeBurstView: View {
    let burst: LikeBurst
    @State private var isFinished = false

    var body: some View {
        Image(systemName: "heart.fill")
            .font(.system(size: 88))
            .foregroundStyle(Theme.primary)
            .scaleEffect(isFinished ? 1.2 : 0.6)
            .rotationEffect(.degrees(burst.count.isMultiple(of: 2) ? 12 : -12))
            .offset(y: isFinished ? -60 : 0)
            .animation(.easeOut(duration: 0.7), value: isFinished)
            .opacity(isFinished ? 0 : 1)
            .animation(.easeIn(duration: 0.35).delay(0.35), value: isFinished)
            .position(burst.position)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onAppear { isFinished = true }
    }
}
