import Testing
import Foundation
@testable import RotorwachtCore

/// Block 1.1b: the effect level is a display setting only.
@Suite struct EffectSettingsTests {
    @Test func defaultIsHigh() {
        #expect(EffectSettings().level == .high)
        #expect(EffectSettings().budget == .high)
    }

    @Test func lowIsCheaperThanHigh() {
        let lo = EffectBudget.low, hi = EffectBudget.high
        #expect(lo.maxNodes < hi.maxNodes)
        #expect(lo.splashDroplets < hi.splashDroplets)
        #expect(lo.steamPuffs <= hi.steamPuffs)
        #expect(!lo.fireLight && !lo.sparks && !lo.softRotor && !lo.headlightBeam && !lo.pierWaves)
        #expect(hi.fireLight && hi.sparks && hi.softRotor && hi.headlightBeam && hi.pierWaves)
        // Bounded: a frame rate of 60 needs a hard cap on short-lived sprites.
        #expect(hi.maxNodes <= 200)
    }

    @Test func roundTripsThroughJSON() throws {
        var s = EffectSettings()
        s.level = .low
        let back = try JSONDecoder().decode(EffectSettings.self, from: JSONEncoder().encode(s))
        #expect(back == s)
        #expect(EffectBudget.of(back.level) == .low)
    }
}
