@preconcurrency import AVFoundation

/// Sesión de captura. Al ser un actor, configurarla y arrancarla nunca bloquea la interfaz.
actor CaptureService {
    static let maxDuration: TimeInterval = 60

    enum CaptureError: Error {
        case noCamera
    }

    /// La vista previa solo la conecta a su capa; todos los cambios se hacen dentro del actor.
    nonisolated(unsafe) let session = AVCaptureSession()

    private let output = AVCaptureMovieFileOutput()
    private var videoInput: AVCaptureDeviceInput?
    private var recordingDelegate: RecordingDelegate?

    static var canSwitchCamera: Bool { camera(at: .front) != nil && camera(at: .back) != nil }

    func start(position: AVCaptureDevice.Position) throws {
        guard let camera = Self.camera(at: position) ?? Self.camera(at: .back) ?? Self.camera(at: .front) else {
            throw CaptureError.noCamera
        }
        let input = try AVCaptureDeviceInput(device: camera)

        session.beginConfiguration()
        defer { session.commitConfiguration() }

        if session.canSetSessionPreset(.hd1280x720) { session.sessionPreset = .hd1280x720 }
        if let videoInput { session.removeInput(videoInput) }
        guard session.canAddInput(input) else { throw CaptureError.noCamera }
        session.addInput(input)
        videoInput = input
        addMicrophoneIfAllowed()

        if !session.outputs.contains(output), session.canAddOutput(output) {
            output.maxRecordedDuration = CMTime(seconds: Self.maxDuration, preferredTimescale: 600)
            session.addOutput(output)
        }
        if let connection = output.connection(with: .video), connection.isVideoRotationAngleSupported(90) {
            connection.videoRotationAngle = 90
        }
    }

    func run() {
        if !session.isRunning { session.startRunning() }
    }

    func stop() {
        stopRecording()
        if session.isRunning { session.stopRunning() }
    }

    /// Graba hasta que se llame a `stopRecording` o se llegue al límite. Devuelve si el archivo se puede usar.
    func record(to url: URL) async -> Bool {
        guard !output.isRecording, output.connection(with: .video)?.isActive == true else { return false }
        let isUsable = await withCheckedContinuation { continuation in
            let delegate = RecordingDelegate(continuation: continuation)
            recordingDelegate = delegate
            output.startRecording(to: url, recordingDelegate: delegate)
        }
        recordingDelegate = nil
        return isUsable
    }

    func stopRecording() {
        if output.isRecording { output.stopRecording() }
    }

    /// El micrófono es opcional: sin permiso, el vídeo se graba sin sonido.
    private func addMicrophoneIfAllowed() {
        let hasMicrophone = session.inputs.contains { ($0 as? AVCaptureDeviceInput)?.device.hasMediaType(.audio) == true }
        guard !hasMicrophone,
              AVCaptureDevice.authorizationStatus(for: .audio) == .authorized,
              let microphone = AVCaptureDevice.default(for: .audio),
              let input = try? AVCaptureDeviceInput(device: microphone),
              session.canAddInput(input)
        else { return }
        session.addInput(input)
    }

    private static func camera(at position: AVCaptureDevice.Position) -> AVCaptureDevice? {
        AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position)
    }
}

private final class RecordingDelegate: NSObject, AVCaptureFileOutputRecordingDelegate, Sendable {
    private let continuation: CheckedContinuation<Bool, Never>

    init(continuation: CheckedContinuation<Bool, Never>) {
        self.continuation = continuation
    }

    func fileOutput(
        _ output: AVCaptureFileOutput,
        didFinishRecordingTo outputFileURL: URL,
        from connections: [AVCaptureConnection],
        error: (any Error)?
    ) {
        // Llegar a la duración máxima también se notifica como error, pero el archivo es válido.
        let finished = (error as NSError?)?.userInfo[AVErrorRecordingSuccessfullyFinishedKey] as? Bool
        continuation.resume(returning: error == nil || finished == true)
    }
}
