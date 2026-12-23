import SwiftUI

/// Revisión del clip grabado: se publica con una descripción o se descarta.
struct ReviewView: View {
    @Bindable var review: ClipReview
    let clip: URL

    @Environment(Router.self) private var router
    @Environment(MediaLibrary.self) private var library
    @Environment(SessionStore.self) private var session
    @State private var isSigningIn = false

    var body: some View {
        LoopingVideo(url: clip)
            .ignoresSafeArea()
            .overlay(alignment: .bottom) { form }
            .sheet(isPresented: $isSigningIn) {
                NavigationStack {
                    SignInScreen()
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Cancelar") { isSigningIn = false }
                            }
                        }
                }
            }
    }

    private var form: some View {
        VStack(spacing: 12) {
            TextField("Descripción", text: $review.caption, axis: .vertical)
                .lineLimit(1...3)
                .padding(14)
                .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.outline) }
                .onChange(of: review.caption) { _, text in
                    if text.count > ClipReview.maxCaptionLength {
                        review.caption = String(text.prefix(ClipReview.maxCaptionLength))
                    }
                }
            HStack(spacing: 12) {
                Button("Descartar") { review.discard() }
                    .buttonStyle(SecondaryButtonStyle(fillsWidth: true))
                Button(action: publish) {
                    if review.isPublishing {
                        ProgressView().tint(Theme.onPrimary)
                    } else {
                        Text("Publicar")
                    }
                }
                .buttonStyle(PrimaryButtonStyle(fillsWidth: true))
            }
            .disabled(review.isPublishing)
        }
        .foregroundStyle(Theme.text)
        .padding(16)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 20, topTrailingRadius: 20)
                .fill(Theme.background)
                .ignoresSafeArea(edges: .bottom)
        }
    }

    private func publish() {
        Task {
            switch await review.publish(in: library, session: session.session) {
            case .published: router.showPublishedVideo()
            case .needsSignIn: isSigningIn = true
            case nil: break
            }
        }
    }
}
