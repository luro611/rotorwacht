import AVFoundation
import RotorwachtCore

enum SFX { case ding, rescued, thump(Float), alarm, splash, warn, crash, ignite, hiss, thunder(Float), rumble, pop, radio }

/// Synthesised sound: rotor, wind and short signal tones. No sound files, nothing to license.
final class AudioEngine {
    private struct Voice { var kind: SFX; var t: Float = 0; var amp: Float = 1 }

    private let engine = AVAudioEngine()
    private var source: AVAudioSourceNode!
    private let lock = NSLock()
    // Fixed storage: nothing is allocated on the audio thread.
    private static let maxVoices = 16
    private var pending = [Voice](repeating: Voice(kind: .ding), count: maxVoices)
    private var pendingCount = 0
    private var active = [Voice](repeating: Voice(kind: .ding), count: maxVoices)
    private var activeCount = 0
    private var sampleRate: Float = 44100

    /// The continuous sound bed (rotor, wind, rain, surf, fire, water), see `Soundscape` in RotorwachtCore.
    private(set) var scape = Soundscape(sampleRate: 44100)
    /// Set from the main thread; `push()` hands it over.
    var inputs = SoundscapeInputs()
    var enabled = true {
        didSet {
            if !enabled { lock.lock(); pendingCount = 0; lock.unlock() }
            voiceTarget = enabled ? 1 : 0
            push()
        }
    }
    /// Radio on/off and volume (the static and clicks of a message), 0...1.
    var radioOn = true
    var radioVolume: Float = 0.7
    /// Effect volume from the settings, 0...1.
    var volume: Float = 1 { didSet { engine.mainMixerNode.outputVolume = 0.6 * min(1, max(0, volume)) } }

    // Audio-thread state
    private var voiceTarget: Float = 1
    private var voiceGain: Float = 1
    private var rng: UInt32 = 0x1234_5678

    func push() { var i = inputs; i.active = enabled; scape.setInputs(i) }
    func setBed(_ b: SoundBed) { scape.setBed(b) }

    /// A message on the radio: click, static, click. Quiet when the radio is off.
    func playRadio() {
        guard enabled, radioOn, radioVolume > 0 else { return }
        lock.lock(); defer { lock.unlock() }
        if pendingCount < Self.maxVoices { pending[pendingCount] = Voice(kind: .radio, amp: radioVolume); pendingCount += 1 }
    }

    init() {
        let out = engine.outputNode.outputFormat(forBus: 0)
        sampleRate = out.sampleRate > 0 ? Float(out.sampleRate) : 44100
        scape = Soundscape(sampleRate: Double(sampleRate))
        guard let fmt = AVAudioFormat(standardFormatWithSampleRate: Double(sampleRate), channels: 1) else { return }
        source = AVAudioSourceNode(format: fmt) { [unowned self] _, _, frames, abl in
            self.render(Int(frames), abl)
            return noErr
        }
        engine.attach(source)
        engine.connect(source, to: engine.mainMixerNode, format: fmt)
        engine.mainMixerNode.outputVolume = 0.6
    }

    func start() {
        guard !engine.isRunning else { return }
        try? engine.start() // No audio device? The game stays silent.
    }

    func stop() {
        engine.stop()
        if source != nil { engine.detach(source); source = nil }
    }

    deinit { stop() }

    func play(_ kind: SFX) {
        guard enabled else { return }
        lock.lock(); defer { lock.unlock() }
        if pendingCount < Self.maxVoices { pending[pendingCount] = Voice(kind: kind); pendingCount += 1 }
    }

    private func noise() -> Float {
        rng ^= rng << 13; rng ^= rng >> 17; rng ^= rng << 5
        return Float(Int32(bitPattern: rng)) / Float(Int32.max)
    }

    private func render(_ frames: Int, _ abl: UnsafeMutablePointer<AudioBufferList>) {
        let buffers = UnsafeMutableAudioBufferListPointer(abl)
        guard let buf = buffers.first, let data = buf.mData?.assumingMemoryBound(to: Float.self) else { return }
        let dt = 1 / sampleRate

        if lock.try() {
            for i in 0..<pendingCount where activeCount < Self.maxVoices { active[activeCount] = pending[i]; activeCount += 1 }
            pendingCount = 0
            lock.unlock()
        }

        for i in 0..<frames {
            var s = scape.next()
            voiceGain += (voiceTarget - voiceGain) * 0.002
            let n = noise()

            // One-shot voices
            for v in 0..<activeCount {
                s += sample(&active[v], dt: dt, noise: n) * voiceGain
            }
            data[i] = SoftLimiter.process(s)
        }
        // Paused or left: the one-shot voices are gone with the fade, nothing rings on afterwards.
        if voiceTarget == 0 && voiceGain < 0.0005 { activeCount = 0 }
        var kept = 0
        for i in 0..<activeCount where !done(active[i]) {
            if kept != i { active[kept] = active[i] }
            kept += 1
        }
        activeCount = kept
    }

    private func duration(_ k: SFX) -> Float {
        switch k {
        case .ding: return 0.5
        case .rescued: return 0.9
        case .thump: return 0.6
        case .alarm: return 0.6
        case .splash: return 0.5
        case .warn: return 0.55
        case .crash: return 1.4
        case .ignite: return 0.7
        case .hiss: return 0.5
        case .thunder: return 2.6
        case .rumble: return 1.8
        case .pop: return 0.3
        case .radio: return 0.62
        }
    }
    private func done(_ v: Voice) -> Bool { v.t > duration(v.kind) }

    private func tone(_ f: Float, _ t: Float, decay: Float) -> Float {
        sinf(2 * .pi * f * t) * expf(-t * decay)
    }

    private func sample(_ v: inout Voice, dt: Float, noise n: Float) -> Float {
        let t = v.t
        v.t += dt
        switch v.kind {
        case .ding:
            return (tone(880, t, decay: 9) + 0.5 * tone(1320, t, decay: 12)) * 0.22
        case .rescued:
            var s: Float = 0
            let notes: [Float] = [523.25, 659.25, 783.99]
            for (k, f) in notes.enumerated() {
                let tt = t - Float(k) * 0.12
                if tt >= 0 { s += tone(f, tt, decay: 7) }
            }
            return s * 0.2
        case .thump(let a):
            return (sinf(2 * .pi * 58 * t) * expf(-t * 9) + n * 0.25 * expf(-t * 22)) * 0.6 * a
        case .alarm:
            let on = (t < 0.2) || (t > 0.28 && t < 0.48)
            return on ? sinf(2 * .pi * 740 * t) * 0.18 : 0
        case .splash:
            return n * expf(-t * 8) * 0.25
        case .warn:
            let f: Float = t < 0.25 ? 520 : 430
            let on = t < 0.22 || (t > 0.28 && t < 0.5)
            return on ? sinf(2 * .pi * f * t) * 0.15 : 0
        case .ignite:
            // Whoosh of a fire catching: noise swelling up, then fading.
            let env = min(1, t / 0.15) * expf(-t * 4)
            return n * env * 0.3 + sinf(2 * .pi * 70 * t) * env * 0.12
        case .hiss:
            return n * expf(-t * 7) * 0.12
        case .thunder(let a):
            // A crack, then a long low rumble.
            let crack = n * expf(-t * 30) * 0.5
            let rumble = (sinf(2 * .pi * 34 * t) * 0.5 + sinf(2 * .pi * 51 * t + 1) * 0.3 + n * 0.25) * min(1, t / 0.08) * expf(-t * 1.6)
            return (crack + rumble * 0.6) * a
        case .rumble:
            let env = min(1, t / 0.3) * expf(-t * 1.2)
            return (sinf(2 * .pi * 29 * t) * 0.35 + sinf(2 * .pi * 43 * t) * 0.2 + n * 0.12) * env * 0.6
        case .pop:
            return (sinf(2 * .pi * 150 * t * expf(-t * 6)) * expf(-t * 14) * 0.4 + n * expf(-t * 30) * 0.15)
        case .radio:
            // Click as the key opens, a short burst of band-limited static, click as it closes.
            let open = n * expf(-t * 180) * 0.9
            let flicker = 0.65 + 0.35 * sinf(2 * .pi * 27 * t)
            let burst: Float = (t > 0.015 && t < 0.5) ? n * sinf(2 * .pi * 1700 * t) * flicker * 0.22 * min(1, (0.5 - t) * 20) : 0
            let tc = t - 0.5
            let close: Float = tc > 0 ? n * expf(-tc * 220) * 0.7 : 0
            return (open + burst + close) * 0.5 * v.amp
        case .crash:
            return (sinf(2 * .pi * 42 * t) * expf(-t * 3) * 0.7 + n * expf(-t * 4) * 0.35)
        }
    }
}
