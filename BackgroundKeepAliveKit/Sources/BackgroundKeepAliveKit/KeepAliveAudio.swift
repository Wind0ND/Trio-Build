#if os(iOS)
import AVFoundation

final class KeepAliveAudio: @unchecked Sendable {
    private let queue = DispatchQueue(label: "hiro.keepAlive.audio", qos: .userInitiated)
    private let stateLock = NSLock()
    private var engine = AVAudioEngine()
    private var node: AVAudioSourceNode?
    private var sessionActive = false
    private var _isRunning = false
    private var _engineIdentifier: ObjectIdentifier
    private var configObserver: NSObjectProtocol?

    init() {
        _engineIdentifier = ObjectIdentifier(engine)
        configObserver = NotificationCenter.default.addObserver(
            forName: .AVAudioEngineConfigurationChange,
            object: nil,
            queue: nil
        ) { [weak self] note in
            guard let self, let changed = note.object as? AVAudioEngine else { return }
            if ObjectIdentifier(changed) == self.engineIdentifier {
                self.setRunning(false)
            }
        }
    }

    deinit {
        if let configObserver {
            NotificationCenter.default.removeObserver(configObserver)
        }
    }

    var isRunning: Bool {
        stateLock.lock()
        defer { stateLock.unlock() }
        return _isRunning
    }

    var engineIdentifier: ObjectIdentifier {
        stateLock.lock()
        defer { stateLock.unlock() }
        return _engineIdentifier
    }

    func reset() {
        setRunning(false)
        queue.async { [self] in
            stopOnQueue(notifyOthers: false)
            let newEngine = AVAudioEngine()
            engine = newEngine
            stateLock.lock()
            _engineIdentifier = ObjectIdentifier(newEngine)
            stateLock.unlock()
        }
    }

    func start() async -> Bool {
        await withCheckedContinuation { continuation in
            queue.async { [self] in
                continuation.resume(returning: startOnQueue())
            }
        }
    }

    func stop(notifyOthers: Bool = true) {
        setRunning(false)
        queue.async { [self] in
            stopOnQueue(notifyOthers: notifyOthers)
        }
    }

    private func setRunning(_ running: Bool) {
        stateLock.lock()
        _isRunning = running
        stateLock.unlock()
    }

    private func startOnQueue() -> Bool {
        guard !engine.isRunning else {
            setRunning(true)
            return true
        }
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            if !session.isOtherAudioPlaying {
                try? session.setPreferredIOBufferDuration(0.093)
            }
            try session.setActive(true)
            sessionActive = true
            let hardwareRate = session.sampleRate
            let sampleRate = (hardwareRate.isFinite && hardwareRate >= 8_000) ? hardwareRate : 44_100
            guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else {
                stopOnQueue(notifyOthers: false)
                return false
            }
            let source = AVAudioSourceNode(format: format) { _, _, _, audioBuffers in
                for buffer in UnsafeMutableAudioBufferListPointer(audioBuffers) {
                    memset(buffer.mData, 0, Int(buffer.mDataByteSize))
                }
                return noErr
            }
            engine.attach(source)
            node = source
            engine.connect(source, to: engine.mainMixerNode, format: format)
            engine.mainMixerNode.outputVolume = 0
            try engine.start()
            setRunning(true)
            return true
        } catch {
            stopOnQueue(notifyOthers: false)
            return false
        }
    }

    private func stopOnQueue(notifyOthers: Bool) {
        if let node {
            engine.stop()
            engine.detach(node)
            self.node = nil
        }
        if sessionActive {
            let options: AVAudioSession.SetActiveOptions = notifyOthers ? [.notifyOthersOnDeactivation] : []
            try? AVAudioSession.sharedInstance().setActive(false, options: options)
            sessionActive = false
        }
        setRunning(false)
    }
}
#endif
