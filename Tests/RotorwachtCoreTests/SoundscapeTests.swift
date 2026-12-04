import Testing
import Foundation
@testable import RotorwachtCore

/// 1.1c sound bed: the mix values follow load, speed, height and the Einsatz; offline rendering checks level,
/// silence, clipping and clean fade-outs. (What it sounds like can only be judged by ear.)
@Suite struct SoundscapeTests {
    static let sr = 22050.0

    static func render(_ s: Soundscape, seconds: Double) -> [Float] {
        (0..<Int(seconds * sr)).map { _ in s.next() }
    }
    static func rms(_ x: ArraySlice<Float>) -> Float { sqrt(x.reduce(0) { $0 + $1 * $1 } / Float(max(1, x.count))) }
    static func running() -> SoundscapeInputs { var i = SoundscapeInputs(); i.rotor = 1; i.thrust = 0.5; i.height = 200; return i }

    @Test func loadCombinesPeopleAndWater() {
        #expect(SoundscapeInputs.load(aboard: 0, capacity: 12, water: 0, tank: 100) == 0)
        #expect(SoundscapeInputs.load(aboard: 12, capacity: 12, water: 100, tank: 100) == 1)
        let people = SoundscapeInputs.load(aboard: 6, capacity: 12, water: 0, tank: 100)
        let water = SoundscapeInputs.load(aboard: 0, capacity: 12, water: 50, tank: 100)
        #expect(people > water && water > 0)
        #expect(SoundscapeInputs.load(aboard: 0, capacity: 0, water: 5, tank: 0) == 0)
    }

    @Test func heavierLoadSoundsDeeperAndStrained() {
        var a = Self.running(), b = Self.running()
        a.load = 0; b.load = 1
        let la = Soundscape.levels(a, bed: SoundBed()), lb = Soundscape.levels(b, bed: SoundBed())
        #expect(lb.chopHz < la.chopHz)
        #expect(lb.rumbleGain > la.rumbleGain)
        #expect(lb.whineGain > la.whineGain && lb.whineHz > la.whineHz)
        #expect(lb.rotorGain > la.rotorGain)
    }

    @Test func speedBrightensAndAddsWind() {
        var a = Self.running(), b = Self.running()
        a.speed = 0; b.speed = 1
        let la = Soundscape.levels(a, bed: SoundBed()), lb = Soundscape.levels(b, bed: SoundBed())
        #expect(lb.chopBright > la.chopBright)
        #expect(lb.wind > la.wind)
    }

    @Test func nearTheGroundIsLouderAndDeeper() {
        var low = Self.running(), high = Self.running()
        low.height = 5; high.height = 600
        let ll = Soundscape.levels(low, bed: SoundBed()), lh = Soundscape.levels(high, bed: SoundBed())
        #expect(ll.rotorGain > lh.rotorGain)
        #expect(ll.rumbleGain > lh.rumbleGain)
        #expect(ll.chopBright < lh.chopBright)
    }

    @Test func rotorOffIsQuietAndLevelsStayInRange() {
        let off = Soundscape.levels(SoundscapeInputs(), bed: SoundBed())
        #expect(off.rotorGain == 0 && off.rumbleGain == 0 && off.whineGain == 0)
        var extreme = Self.running(); extreme.load = 9; extreme.speed = 9; extreme.thrust = 9; extreme.wind = 9; extreme.waterNear = 9
        let l = Soundscape.levels(extreme, bed: SoundBed(rain: 9, surf: 9, wind: 9))
        #expect(l.wind <= 1 && l.rain <= 1 && l.surf <= 1)
        #expect(l.chopHz.isFinite && l.rotorGain < 2)
    }

    @Test func eachEinsatzHasItsOwnBed() throws {
        let beds = try MissionLibrary.all.map { try SoundBed.of(MissionLibrary.load($0)) }
        #expect(Set(beds.map { "\($0.rain)-\($0.surf)-\($0.wind)" }).count >= 4)
        let rig = try SoundBed.of(MissionLibrary.load("bohrinsel"))
        #expect(rig.rain > 0.5 && rig.surf > 0 && rig.wind >= 0.4)
        let pass = try SoundBed.of(MissionLibrary.load("pass"))
        #expect(pass.rain == 0 && pass.wind >= 0.3)
        let coast = try SoundBed.of(MissionLibrary.load("kueste"))
        #expect(coast.rain > 0 && coast.surf > 0)
    }

    @Test func rendersAudibleFiniteAndBelowTheCeiling() {
        let s = Soundscape(sampleRate: Self.sr)
        var i = Self.running(); i.load = 1; i.speed = 1; i.wind = 1; i.fire = 1; i.spray = 1; i.fill = 1; i.waterNear = 1
        s.setInputs(i); s.setBed(SoundBed(rain: 1, surf: 1, wind: 1))
        let x = Self.render(s, seconds: 6)
        #expect(x.allSatisfy { $0.isFinite })
        #expect(Self.rms(x[Int(3 * Self.sr)...]) > 0.02)
        // Even with everything at maximum the bed stays near the limiter's range instead of being squashed by it.
        #expect(x.map { abs($0) }.max()! < 1.0)
        let limited = x.map(SoftLimiter.process)
        #expect(limited.map { abs($0) }.max()! <= SoftLimiter.ceiling)
    }

    @Test func rotorLevelFollowsLoadAndEngine() {
        func level(_ mod: (inout SoundscapeInputs) -> Void) -> Float {
            let s = Soundscape(sampleRate: Self.sr)
            var i = Self.running(); mod(&i)
            s.setInputs(i)
            return Self.rms(Self.render(s, seconds: 5)[Int(3 * Self.sr)...])
        }
        let empty = level { $0.load = 0 }, loaded = level { $0.load = 1 }
        #expect(loaded > empty)
        #expect(level { $0.rotor = 0.1 } < empty)
    }

    @Test func rainAndSurfAddSound() {
        func level(_ bed: SoundBed) -> Float {
            let s = Soundscape(sampleRate: Self.sr)
            s.setInputs({ var i = SoundscapeInputs(); i.height = 500; return i }())
            s.setBed(bed)
            return Self.rms(Self.render(s, seconds: 8)[Int(5 * Self.sr)...])
        }
        let dry = level(SoundBed(rain: 0, surf: 0, wind: 0))
        // Rain alone stays below the rotor (about 0.07) and never reaches the limiter.
        let rainOnly = Soundscape(sampleRate: Self.sr)
        rainOnly.setInputs({ var i = SoundscapeInputs(); i.height = 500; return i }())
        rainOnly.setBed(SoundBed(rain: 1, surf: 0, wind: 0))
        let r = Self.render(rainOnly, seconds: 8)[Int(5 * Self.sr)...]
        #expect(Self.rms(r) < 0.09)
        #expect(r.map { abs($0) }.max()! < 0.95)
        #expect(level(SoundBed(rain: 1, surf: 0, wind: 0)) > 0.03)
        #expect(level(SoundBed(rain: 0, surf: 1, wind: 0)) > 0.02)
        #expect(dry < 0.005)
    }

    @Test func pauseFadesToSilenceWithoutClicksAndResumes() {
        let s = Soundscape(sampleRate: Self.sr)
        var i = Self.running(); i.fire = 1; i.spray = 1
        s.setInputs(i); s.setBed(SoundBed(rain: 1, surf: 1, wind: 0.5))
        let before = Self.rms(Self.render(s, seconds: 3)[Int(2 * Self.sr)...])
        i.active = false
        s.setInputs(i)
        let x = Self.render(s, seconds: 3)
        // No jump: the level in tenth-of-a-second windows only goes down (a click would stick out as a rise).
        let w = Int(0.1 * Self.sr)
        let levels = stride(from: 0, to: x.count - w, by: w).map { Self.rms(x[$0..<($0 + w)]) }
        for (a, b) in zip(levels, levels.dropFirst()) { #expect(b <= a * 1.5 + 0.003) }
        #expect(levels.first! < before * 1.2)
        #expect(x.suffix(Int(Self.sr)).allSatisfy { $0 == 0 })
        #expect(s.isSilent)
        i.active = true; s.setInputs(i)
        #expect(Self.rms(Self.render(s, seconds: 3)[Int(2 * Self.sr)...]) > 0.02)
    }

    @Test func resetLeavesNoRemains() {
        let s = Soundscape(sampleRate: Self.sr)
        var i = Self.running(); i.fire = 1
        s.setInputs(i); s.setBed(SoundBed(rain: 1, surf: 1, wind: 1))
        let before = Self.rms(Self.render(s, seconds: 3)[Int(2 * Self.sr)...])
        s.reset()
        // Only the quiet default wind is left; fire, rain, surf and rotor are gone.
        #expect(Self.rms(Self.render(s, seconds: 1)[...]) < before * 0.25)
    }

    @Test func limiterIsTransparentBelowTheKneeAndBoundedAbove() {
        for x in stride(from: Float(-0.7), through: 0.7, by: 0.05) { #expect(SoftLimiter.process(x) == x) }
        for x in [Float(0.8), 1, 3, 100, -50] { #expect(abs(SoftLimiter.process(x)) <= SoftLimiter.ceiling) }
        var prev = SoftLimiter.process(0.7)
        for x in stride(from: Float(0.71), through: 5, by: 0.1) { let y = SoftLimiter.process(x); #expect(y >= prev); prev = y }
    }
}
