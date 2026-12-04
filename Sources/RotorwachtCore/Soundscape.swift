import Foundation

/// What the continuous sound bed needs to know, set from the main thread a few times per frame.
public struct SoundscapeInputs: Equatable, Sendable {
    /// Engine running (1) or off (about 0.1: the rotor winds down).
    public var rotor: Float = 0
    /// Collective, 0...1.
    public var thrust: Float = 0
    /// How heavily the helicopter is laden, 0...1 (people aboard and water in the tank).
    public var load: Float = 0
    /// Speed over the air relative to the top speed, 0...1.
    public var speed: Float = 0
    /// Height above the floor in scene units.
    public var height: Float = 1000
    /// Wind strength 0...1.
    public var wind: Float = 0
    /// Loudness of nearby fire 0...1.
    public var fire: Float = 0
    /// 1 while water is being released / the tank fills.
    public var spray: Float = 0
    public var fill: Float = 0
    /// Closeness to open water below, 0...1 (1 = skimming the surface).
    public var waterNear: Float = 0
    /// Sound on at all (false: fade to silence, for pause and scene change).
    public var active = true

    public init() {}

    /// Load of the helicopter from what it carries: people count a little more than water.
    public static func load(aboard: Int, capacity: Int, water: Double, tank: Double) -> Float {
        let p = capacity > 0 ? min(1, Double(aboard) / Double(capacity)) : 0
        let w = tank > 0 ? min(1, max(0, water / tank)) : 0
        return Float(min(1, 0.6 * p + 0.4 * w))
    }
}

/// What an Einsatz sounds like in the background, from its data (not from the running simulation).
public struct SoundBed: Equatable, Sendable {
    /// Rain 0...1.
    public var rain: Float = 0
    /// Surf and lapping water 0...1.
    public var surf: Float = 0
    /// Constant wind 0...1 (mountain passes, storms).
    public var wind: Float = 0.1

    public init() {}
    public init(rain: Float, surf: Float, wind: Float) { self.rain = rain; self.surf = surf; self.wind = wind }

    public static func of(_ m: Mission) -> SoundBed {
        var b = SoundBed()
        let sky = m.atmosphere?.sky
        switch m.atmosphere?.precipitation {
        case "rain": b.rain = sky == "storm" ? 0.85 : 0.5
        case "snow": b.wind = 0.3
        default: break
        }
        if m.stormList.isEmpty == false || (m.weather ?? []).contains(where: { $0.kind == "thunder" }) { b.rain = max(b.rain, 0.35) }
        switch m.look {
        case "coast"?, "offshore"?: b.surf = 0.5
        case "blizzard"?, "alpine"?: b.wind = max(b.wind, 0.3)
        case "desert"?, "canyon"?: b.wind = max(b.wind, 0.22)
        default: break
        }
        if m.flood.risePerSecond > 0 { b.surf = max(b.surf, 0.3) }
        if sky == "storm" { b.wind = max(b.wind, 0.4) }
        return b
    }
}

/// Gentle limiter against clipping: linear below the knee, then a smooth curve towards `ceiling`.
public enum SoftLimiter {
    public static let knee: Float = 0.7
    public static let ceiling: Float = 0.95

    @inline(__always)
    public static func process(_ x: Float) -> Float {
        let a = abs(x)
        if a <= knee { return x }
        let room = ceiling - knee
        let y = knee + room * tanhf((a - knee) / room)
        return x < 0 ? -y : y
    }
}

/// The continuous sound: rotor (depends on load, speed and height above ground), wind, rain, surf, fire and water.
/// Everything is synthesised; nothing is allocated while rendering. `setInputs` and `setBed` come from the main thread,
/// `next()` from the audio thread.
public final class Soundscape {
    private let lock = NSLock()
    private var inputs = SoundscapeInputs()
    private var pending = SoundscapeInputs()
    private var bed = SoundBed()
    private var pendingBed = SoundBed()
    private var dirty = false
    private let sampleRate: Float

    // Smoothed values (audio thread)
    private var sRotor: Float = 0, sChopHz: Float = 0, sRumble: Float = 0, sBright: Float = 0, sWhineHz: Float = 230
    private var sWind: Float = 0, sFire: Float = 0, sSpray: Float = 0, sFill: Float = 0, sWhine: Float = 0
    private var sRain: Float = 0, sSurf: Float = 0, master: Float = 0
    private var chopPhase: Float = 0, rumblePhase: Float = 0, whinePhase: Float = 0, swellPhase: Float = 0, swell2Phase: Float = 0
    private var lp1: Float = 0, lp2: Float = 0, windLP: Float = 0, rainLP: Float = 0, rainSlow: Float = 0
    private var surfLP: Float = 0, surfLP2: Float = 0, fireLP: Float = 0, sprayLP: Float = 0, crackle: Float = 0
    private var rng: UInt32 = 0x2468_ACE1

    public init(sampleRate: Double) { self.sampleRate = Float(sampleRate > 0 ? sampleRate : 44100) }

    public func setInputs(_ i: SoundscapeInputs) { lock.lock(); pending = i; dirty = true; lock.unlock() }
    public func setBed(_ b: SoundBed) { lock.lock(); pendingBed = b; dirty = true; lock.unlock() }

    /// True when everything has faded out (after `active = false`).
    public var isSilent: Bool { lock.lock(); defer { lock.unlock() }; return master < 0.0005 && !pending.active }

    /// Test aid only (the game makes a new engine for each Einsatz): not to be called while the audio thread renders.
    /// Test aid only (the game makes a new engine for each Einsatz): not to be called while the audio thread renders.
    /// Clears all filter state and levels: a new Einsatz starts without remains of the last one.
    public func reset() {
        lock.lock()
        inputs = SoundscapeInputs(); pending = inputs; bed = SoundBed(); pendingBed = bed; dirty = false
        lock.unlock()
        sRotor = 0; sChopHz = 0; sRumble = 0; sBright = 0; sWhineHz = 230; sWind = 0; sFire = 0; sSpray = 0; sFill = 0; sWhine = 0
        sRain = 0; sSurf = 0; master = 0
        lp1 = 0; lp2 = 0; windLP = 0; rainLP = 0; rainSlow = 0; surfLP = 0; surfLP2 = 0; fireLP = 0; sprayLP = 0; crackle = 0
    }

    @inline(__always)
    private func noise() -> Float {
        rng ^= rng << 13; rng ^= rng >> 17; rng ^= rng << 5
        return Float(Int32(bitPattern: rng)) / Float(Int32.max)
    }

    /// Target levels, derived from the inputs. Public so the mix can be tested without rendering.
    public struct Levels: Equatable, Sendable {
        /// Blade-pass frequency in Hz.
        public var chopHz: Float
        /// Loudness of the rotor chop.
        public var rotorGain: Float
        /// Brightness of the chop (filter coefficient, higher = brighter).
        public var chopBright: Float
        /// Low rumble gain (ground effect and load make it deeper).
        public var rumbleGain: Float
        /// Turbine whine gain and frequency.
        public var whineGain: Float
        public var whineHz: Float
        public var wind: Float
        public var rain: Float
        public var surf: Float
    }

    public static func levels(_ i: SoundscapeInputs, bed: SoundBed) -> Levels {
        let ground = 1 - min(1, max(0, i.height / 320)) // 1 on the floor, 0 high above it
        let rotor = min(1, max(0, i.rotor)), thrust = min(1, max(0, i.thrust))
        let load = min(1, max(0, i.load)), speed = min(1, max(0, i.speed))
        let chopHz = (10 + 7 * thrust) * (1 - 0.1 * load)
        let rotorGain = rotor * (0.45 + 0.35 * thrust + 0.12 * load) * (1 + 0.25 * ground)
        let bright = 0.05 + 0.04 * thrust + 0.03 * speed - 0.012 * ground
        let rumble = rotor * (0.07 + 0.05 * load + 0.04 * ground)
        let whine = rotor * (0.004 + 0.012 * load + 0.006 * thrust)
        let wind = min(1, max(bed.wind, i.wind) + 0.25 * speed)
        let water = min(1, max(0, i.waterNear))
        return Levels(chopHz: chopHz, rotorGain: rotorGain, chopBright: bright, rumbleGain: rumble,
                      whineGain: whine, whineHz: 230 + 70 * thrust + 60 * load,
                      wind: wind, rain: min(1, bed.rain), surf: min(1, bed.surf * 0.6 + water * 0.5 * (0.4 + 0.6 * i.rotor)))
    }

    /// One sample of the sound bed, already scaled for the master fade.
    public func next() -> Float {
        if dirty, lock.try() {
            inputs = pending; bed = pendingBed; dirty = false
            lock.unlock()
        }
        let on = inputs.active
        let L = Self.levels(inputs, bed: bed)
        let dt = 1 / sampleRate
        let k = 44100 / sampleRate // keeps the time constants the same at other sample rates
        master += ((on ? 1 : 0) - master) * (on ? 0.0008 : 0.0015) * k
        if master < 0.00005 && !on { return 0 }

        sRotor += (L.rotorGain - sRotor) * 0.0004 * k
        sChopHz += (L.chopHz - sChopHz) * 0.0006 * k
        sRumble += (L.rumbleGain - sRumble) * 0.0006 * k
        sBright += (L.chopBright - sBright) * 0.0006 * k
        sWind += (L.wind - sWind) * 0.0004 * k
        sRain += (L.rain - sRain) * 0.0002 * k
        sSurf += (L.surf - sSurf) * 0.0003 * k
        sFire += ((on ? inputs.fire : 0) - sFire) * 0.0003 * k
        sSpray += (inputs.spray - sSpray) * 0.002 * k
        sFill += (inputs.fill - sFill) * 0.002 * k
        sWhine += (L.whineGain - sWhine) * 0.0006 * k
        sWhineHz += (L.whineHz - sWhineHz) * 0.0006 * k

        let n = noise()
        // Rotor: blade-pass chop (noise shaped by a pulse) plus a low engine tone and a thin whine.
        chopPhase += sChopHz * dt; if chopPhase > 1 { chopPhase -= 1 }
        let pulse = powf(max(0, sinf(2 * .pi * chopPhase)), 2)
        lp1 += (n - lp1) * sBright
        lp2 += (lp1 - lp2) * 0.2
        var s = lp2 * (0.15 + 0.85 * pulse) * 1.6 * sRotor
        rumblePhase += (48 + 1.5 * sChopHz) * dt; if rumblePhase > 1 { rumblePhase -= 1 }
        s += sinf(2 * .pi * rumblePhase) * sRumble
        s += sinf(2 * .pi * rumblePhase * 3.01) * sRumble * 0.3
        whinePhase += sWhineHz * dt; if whinePhase > 1 { whinePhase -= 1 }
        s += sinf(2 * .pi * whinePhase) * sWhine

        // Wind, rain, surf, fire and water share one bus: the more of them at once, the more each is held back.
        let rotorPart = s
        s = 0
        // Wind
        windLP += (n - windLP) * (0.02 + 0.02 * min(1, sWind))
        s += windLP * sWind * 0.6

        // Rain: bright hiss with a slow flutter, so it patters instead of hissing evenly.
        if sRain > 0.001 {
            rainLP += (n - rainLP) * 0.35
            rainSlow += (n - rainSlow) * 0.002
            let hiss = n - rainLP
            s += hiss * sRain * (0.10 + 25 * abs(rainSlow)) * 0.75
        }

        // Surf: slow swell of low noise.
        if sSurf > 0.001 {
            swellPhase += 0.11 * dt; if swellPhase > 1 { swellPhase -= 1 }
            swell2Phase += 0.071 * dt; if swell2Phase > 1 { swell2Phase -= 1 }
            surfLP += (n - surfLP) * 0.012
            surfLP2 += (surfLP - surfLP2) * 0.05
            let swell = 0.55 + 0.3 * sinf(2 * .pi * swellPhase) + 0.15 * sinf(2 * .pi * swell2Phase + 1)
            s += (surfLP2 * 2.4 + (n - surfLP) * 0.05 * swell) * swell * sSurf * 1.8
        }

        // Fire: low roar plus sharp crackles at random moments.
        if sFire > 0.001 {
            fireLP += (n - fireLP) * 0.012
            if abs(noise()) > 0.9985 - 0.004 * sFire { crackle = 1 }
            crackle *= 0.9985
            s += fireLP * sFire * 1.1 + n * crackle * crackle * sFire * 0.35
        }
        // Water: bright hiss while dropping, softer gurgle while filling.
        if sSpray > 0.001 || sFill > 0.001 {
            sprayLP += (n - sprayLP) * 0.25
            let hiss = n - sprayLP
            s += hiss * sSpray * 0.22 + (sprayLP * 0.5 + hiss * 0.2) * sFill * 0.14
        }
        let crowd = sWind + sRain + sSurf + sFire + 0.5 * (sSpray + sFill)
        if crowd > 1 { s /= crowd.squareRoot() }
        // The whole mix gives way a little when much is going on, so the limiter has little to do.
        return (rotorPart + s) * master / (1 + 0.15 * crowd)
    }
}
