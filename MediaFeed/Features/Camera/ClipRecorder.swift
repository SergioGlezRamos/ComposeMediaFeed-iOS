import AVFoundation
import Observation

/// Estado de la cámara que observa la interfaz.
@MainActor
@Observable
final class ClipRecorder {
    private(set) var isUnavailable = false
    private(set) var isReady = false
    private(set) var canSwitchCamera = false
    /// Momento en que empezó la grabación, o `nil` si no se está grabando.
    private(set) var recordingStart: Date?

    @ObservationIgnored let capture = CaptureService()
    @ObservationIgnored private var position = AVCaptureDevice.Position.back

    var isRecording: Bool { recordingStart != nil }

    func start() async {
        do {
            try await capture.start(position: position)
            await capture.run()
            canSwitchCamera = CaptureService.canSwitchCamera
            isReady = true
        } catch {
            isUnavailable = true
        }
    }

    func stop() async {
        isReady = false
        await capture.stop()
    }

    func switchCamera() async {
        guard !isRecording, isReady else { return }
        position = position == .back ? .front : .back
        await start()
    }

    /// Devuelve `true` si el clip se ha grabado correctamente.
    func record(to url: URL) async -> Bool {
        guard !isRecording, isReady else { return false }
        recordingStart = .now
        defer { recordingStart = nil }
        return await capture.record(to: url)
    }

    func stopRecording() async {
        await capture.stopRecording()
    }
}
