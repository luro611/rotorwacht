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

    @Test func pierFoamHasItsOwnLimit() {
        #expect(EffectBudget.high.maxPierNodes > 0)
        #expect(EffectBudget.low.maxPierNodes == 0)
    }

    @Test func unknownLevelDoesNotDecode() {
        // AppModel falls back to the default (high) when decoding fails.
        let bad = Data(#"{"level":"ultra"}"#.utf8)
        #expect((try? JSONDecoder().decode(EffectSettings.self, from: bad)) == nil)
    }

    @Test func roundTripsThroughJSON() throws {
        var s = EffectSettings()
        s.level = .low
        let back = try JSONDecoder().decode(EffectSettings.self, from: JSONEncoder().encode(s))
        #expect(back == s)
        #expect(EffectBudget.of(back.level) == .low)
    }
}
