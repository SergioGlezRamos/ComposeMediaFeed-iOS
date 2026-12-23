import AVFoundation
import SwiftUI

struct CameraScreen: View {
    @Environment(\.dismiss) private var dismiss
    @State private var review = ClipReview()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if let clip = review.clip {
                ReviewView(review: review, clip: clip)
            } else {
                CameraPermissionGate {
                    RecorderView(review: review)
                } onClose: {
                    dismiss()
                }
            }
        }
        .onDisappear { review.discard() }
    }
}

/// Pide permiso para usar la cámara antes de enseñar el contenido.
private struct CameraPermissionGate<Content: View>: View {
    @ViewBuilder let content: () -> Content
    let onClose: () -> Void

    @Environment(\.openURL) private var openURL
    @State private var status = AVCaptureDevice.authorizationStatus(for: .video)

    var body: some View {
        switch status {
        case .authorized:
            content()
        case .notDetermined:
            MessageState(
                icon: "camera",
                title: "Permite usar la cámara",
                message: "Hace falta para grabar. El micrófono es opcional: sin él, el vídeo se graba sin sonido.",
                actionLabel: "Permitir",
                action: { Task { await requestAccess() } }
            )
            .overlay(alignment: .topLeading) { CloseButton(action: onClose) }
        default:
            // Al cambiar el permiso en Ajustes, el sistema reinicia la app.
            MessageState(
                icon: "camera",
                title: "Permite usar la cámara",
                message: "El permiso está denegado. Puedes activarlo en los ajustes de la app.",
                actionLabel: "Abrir ajustes",
                action: {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
            )
            .overlay(alignment: .topLeading) { CloseButton(action: onClose) }
        }
    }

    private func requestAccess() async {
        if await AVCaptureDevice.requestAccess(for: .video) {
            _ = await AVCaptureDevice.requestAccess(for: .audio)
        }
        status = AVCaptureDevice.authorizationStatus(for: .video)
    }
}

private struct RecorderView: View {
    let review: ClipReview
    @Environment(\.dismiss) private var dismiss
    @State private var recorder = ClipRecorder()

    var body: some View {
        ZStack {
            if recorder.isUnavailable {
                MessageState(
                    icon: "video.slash",
                    title: "No se puede abrir la cámara",
                    message: "Este dispositivo no tiene una cámara compatible."
                )
            } else {
                CameraPreview(session: recorder.capture.session).ignoresSafeArea()
            }
        }
        .overlay(alignment: .top) { topBar }
        .overlay(alignment: .bottom) {
            if !recorder.isUnavailable {
                RecordButton(isRecording: recorder.isRecording, action: toggleRecording)
                    .disabled(!recorder.isReady)
                    .padding(.bottom, 32)
            }
        }
        .task { await recorder.start() }
        .onDisappear { Task { await recorder.stop() } }
    }

    @ViewBuilder
    private var topBar: some View {
        if let start = recorder.recordingStart {
            TimelineView(.periodic(from: start, by: 0.5)) { context in
                Text(Formatting.duration(context.date.timeIntervalSince(start)))
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color(hex: 0xC62828), in: .rect(cornerRadius: 6))
            }
            .padding(.top, 12)
        } else {
            HStack {
                CloseButton { dismiss() }
                Spacer()
                if recorder.canSwitchCamera {
                    Button("Cambiar de cámara", systemImage: "arrow.triangle.2.circlepath.camera") {
                        Task { await recorder.switchCamera() }
                    }
                    .labelStyle(.iconOnly)
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .padding(8)
                }
            }
        }
    }

    private func toggleRecording() {
        Task {
            if recorder.isRecording {
                await recorder.stopRecording()
            } else if let clip = review.newClip() {
                let isUsable = await recorder.record(to: clip)
                review.finishRecording(clip, isUsable: isUsable)
            }
        }
    }
}

private struct RecordButton: View {
    let isRecording: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            RoundedRectangle(cornerRadius: isRecording ? 8 : 32)
                .fill(Theme.primary)
                .frame(width: isRecording ? 32 : 64, height: isRecording ? 32 : 64)
                .frame(width: 84, height: 84)
                .overlay { Circle().strokeBorder(.white, lineWidth: 4) }
                .contentShape(.circle)
                .animation(.snappy, value: isRecording)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isRecording ? "Detener grabación" : "Grabar")
    }
}

private struct CloseButton: View {
    let action: () -> Void

    var body: some View {
        Button("Cerrar cámara", systemImage: "xmark", action: action)
            .labelStyle(.iconOnly)
            .font(.title3)
            .foregroundStyle(.white)
            .frame(width: 44, height: 44)
            .padding(8)
    }
}

private struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.previewLayer?.videoGravity = .resizeAspectFill
        view.previewLayer?.session = session
        return view
    }

    func updateUIView(_ view: PreviewView, context: Context) {}

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var previewLayer: AVCaptureVideoPreviewLayer? { layer as? AVCaptureVideoPreviewLayer }
    }
}
