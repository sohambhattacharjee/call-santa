import AVFoundation
import Speech

@MainActor
final class VoiceInput {
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var engine: AVAudioEngine?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var turn = UUID()

    func authorized() async -> Bool {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--tap-walkthrough") { return false }
        #endif
        guard recognizer?.supportsOnDeviceRecognition == true,
              recognizer?.isAvailable == true else { return false }
        let status = SFSpeechRecognizer.authorizationStatus()
        let allowed: Bool
        if status == .notDetermined {
            allowed = await withCheckedContinuation { continuation in
                SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0 == .authorized) }
            }
        } else { allowed = status == .authorized }
        guard allowed, !Task.isCancelled else { return false }
        return await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { continuation.resume(returning: $0) }
        }
    }

    func start(result: @escaping (String?) -> Void) throws {
        stop()
        guard let recognizer, recognizer.supportsOnDeviceRecognition, recognizer.isAvailable
        else { throw InputError.unavailable }
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try audioSession.setActive(true)
        let engine = AVAudioEngine()
        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else { throw InputError.unavailable }
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = false
        request.taskHint = .confirmation
        self.engine = engine
        self.request = request
        // The audio tap runs on a realtime thread. Only pass the buffer to Speech here.
        input.installTap(onBus: 0, bufferSize: 1024, format: format, block: Self.tap(for: request))
        engine.prepare()
        try engine.start()
        let id = turn
        task = recognizer.recognitionTask(with: request) { [weak self] response, error in
            guard response?.isFinal == true || error != nil else { return }
            let transcript = response?.bestTranscription.formattedString
            DispatchQueue.main.async {
                guard let self, self.turn == id else { return }
                self.stop()
                result(transcript)
            }
        }
    }

    nonisolated private static func tap(for request: SFSpeechAudioBufferRecognitionRequest) -> AVAudioNodeTapBlock {
        { buffer, _ in request.append(buffer) }
    }

    func stop() {
        turn = UUID()
        engine?.stop()
        engine?.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.cancel()
        engine = nil
        request = nil
        task = nil
    }

    enum InputError: Error { case unavailable }
}
