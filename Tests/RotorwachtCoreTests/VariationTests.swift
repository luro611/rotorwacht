import Testing
import Foundation
@testable import RotorwachtCore

/// Tageszeit und Wetter je Durchlauf (Planung 11, 1.1d, Punkt 11).
@Suite struct VariationTests {
    static let varied = ["hochwasser", "waldbrand", "altstadt", "staudamm", "wueste", "steinbruch"]

    @Test func onlyTheChosenEinsaetzeCarryTheField() throws {
        for id in MissionLibrary.all {
            let m = try MissionLibrary.load(id)
            #expect((m.variation != nil) == Self.varied.contains(id), "\(id)")
        }
    }

    @Test func seedZeroAndMissingFieldGiveTheEinsatzAsWritten() throws {
        for id in MissionLibrary.all {
            let m = try MissionLibrary.load(id)
            let (z, look) = m.drawn(seed: 0)
            #expect(z == m && look == .asWritten && look.label == "", "\(id)")
            if m.variation == nil {
                let (d, l) = m.drawn(seed: 12345)
                #expect(d == m && l.label == "", "\(id)")
            }
        }
    }

    @Test func sameSeedSameEinsatzAndTheSeedsDiffer() throws {
        let m = try MissionLibrary.load("hochwasser")
        var seen: Set<String> = []
        for seed in 1...60 as ClosedRange<UInt64> {
            let a = m.drawn(seed: seed), b = m.drawn(seed: seed)
            #expect(a.mission == b.mission && a.look == b.look)
            seen.insert(a.look.label)
        }
        #expect(seen.count >= 6, "\(seen)")
    }

    @Test(arguments: varied)
    func everyDrawStaysInsideTheLimits(id: String) throws {
        let base = try MissionLibrary.load(id)
        let v = try #require(base.variation)
        var nights = 0, days = 0, rains = 0, fogs = 0, gusts = 0
        for seed in 1...300 as ClosedRange<UInt64> {
            let (m, look) = base.drawn(seed: seed)
            try m.validate()
            #expect(m.isNight == look.night)
            look.night ? (nights += 1) : (days += 1)
            if look.night { #expect(v.skies.contains("night")) } else { #expect(v.skies.contains("day")) }
            #expect((m.atmosphere?.precipitation == "rain") == look.rain)
            if look.rain { #expect(v.precipitations?.contains("rain") == true || base.atmosphere?.precipitation == "rain") }
            if look.rain { rains += 1 }
            let extra = m.weatherList.count - base.weatherList.count
            #expect(extra == (look.fog ? 1 : 0) + (look.gust ? 1 : 0))
            for e in m.weatherList.dropFirst(base.weatherList.count) {
                #expect(e.start >= 0 && e.end <= base.timeLimit, "\(id) \(e.kind) \(e.start)-\(e.end)")
                if e.kind == "fog" { fogs += 1; #expect((e.density ?? 9) <= (v.fogMax ?? 0) + 1e-9) }
                if e.kind == "gust" { gusts += 1; #expect(abs(e.strength ?? 99) <= (v.gustMax ?? 0) + 1e-9) }
            }
            // Everything else is untouched.
            #expect(m.terrain == base.terrain && m.rescuePoints == base.rescuePoints && m.timeLimit == base.timeLimit && m.fuel == base.fuel)
        }
        #expect(nights > 60 && days > 60, "\(id): nights \(nights), days \(days)")
        if (v.fogMax ?? 0) > 0 { #expect(fogs > 40, "\(id)") } else { #expect(fogs == 0) }
        if (v.gustMax ?? 0) > 0 { #expect(gusts > 60, "\(id)") } else { #expect(gusts == 0) }
        if v.precipitations?.contains("rain") == true { #expect(rains > 60, "\(id)") }
    }

    @Test func labelsReadInGerman() {
        var l = RunLook(); l.varied = true
        #expect(l.label == "Tag")
        l.night = true; l.rain = true
        #expect(l.label == "Nacht, Regen")
        l.fog = true; l.gust = true
        #expect(l.label == "Nacht, Regen, Nebel, Böen")
        #expect(RunLook.asWritten.label == "")
    }

    @Test func nightMissionCanBecomeDay() throws {
        var m = try MissionLibrary.load("kueste")
        m.variation = VariationSpec(skies: ["day"])
        let (d, look) = m.drawn(seed: 5)
        #expect(!d.isNight && !look.night && d.atmosphere?.sky == "dusk" && d.atmosphere?.precipitation == "rain")
    }

    @Test func validateChecksTheLimits() throws {
        func rejects(_ v: VariationSpec, _ part: String) throws {
            var m = try MissionLibrary.load("hochwasser"); m.variation = v
            do { try m.validate(); Issue.record("accepted \(v)") } catch { #expect("\(error)".contains(part), "\(error)") }
        }
        try rejects(VariationSpec(skies: []), "skies")
        try rejects(VariationSpec(skies: ["dawn"]), "skies")
        try rejects(VariationSpec(skies: ["day"], precipitations: ["hail"]), "precipitations")
        try rejects(VariationSpec(skies: ["day"], fogMax: 0.9), "fogMax")
        try rejects(VariationSpec(skies: ["day"], gustMax: 90), "gustMax")
        try rejects(VariationSpec(skies: ["day"], gustMax: -1), "gustMax")
    }

    @Test func variationIsAppliedBeforeTheLevelScales() throws {
        let base = try MissionLibrary.load("hochwasser")
        let (m, _) = base.drawn(seed: 7)
        for level in Difficulty.allCases {
            let s = m.scaled(for: level)
            try s.validate()
            #expect(s.atmosphere == m.atmosphere && s.weatherList.count == m.weatherList.count)
        }
    }

    @Test func aRunIsRepeatable() throws {
        let base = try MissionLibrary.load("staudamm")
        func fly() -> MissionResult? {
            let m = base.drawn(seed: 99).mission.scaled(for: .medium)
            var sim = MissionSimulation(mission: m)
            let pilot = AutoPilot()
            var t = 0.0
            while !sim.isFinished && t < m.timeLimit + 10 { sim.step(input: pilot.input(for: sim), dt: 1.0 / 60); t += 1.0 / 60 }
            return sim.result
        }
        #expect(fly() == fly() && fly() != nil)
    }

    /// Solvability stays proven: the scripted pilot wins every drawn Einsatz on all five levels.
    @Test(arguments: varied)
    func autopilotSolvesDrawnEinsaetzeOnEveryLevel(id: String) throws {
        let base = try MissionLibrary.load(id)
        var bad: [String] = []
        for seed in [3, 11, 24, 58] as [UInt64] {
            let (drawn, look) = base.drawn(seed: seed)
            for level in Difficulty.allCases {
                let m = drawn.scaled(for: level)
                var sim = MissionSimulation(mission: m, feel: .refined)
                let pilot = AutoPilot(fireFirst: m.fire != nil)
                var t = 0.0
                while !sim.isFinished && t < m.timeLimit + 10 { sim.step(input: pilot.input(for: sim), dt: 1.0 / 60); t += 1.0 / 60 }
                guard let r = sim.result else { bad.append("\(seed)/\(level): no result"); continue }
                if r.outcome == .failed || r.stars < 1 { bad.append("seed \(seed) \(look.label) \(level): \(r.outcome) \(r.rescued)/\(r.total)") }
            }
        }
        #expect(bad.isEmpty, "\(id): \(bad)")
    }

    // MARK: Bestenliste

    @Test func listEntriesCarryTheLookAndOldFilesStillLoad() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString)-highscores.json")
        defer { try? FileManager.default.removeItem(at: url) }
        try #"{"lists":{"kueste|hard":[{"date":"2026-11-20T10:00:00Z","name":"Mira","score":1700,"stars":3}]}}"#.write(to: url, atomically: true, encoding: .utf8)
        var s = HighScores.load(from: url)
        #expect(s.list("kueste", .hard).first?.look == nil)
        let d = Date(timeIntervalSince1970: 1_800_000_000)
        s.add(ScoreEntry(name: "Kai", score: 900, stars: 2, date: d, look: "Nacht, Regen"), mission: "hochwasser", level: .medium)
        s.add(ScoreEntry(name: "Lia", score: 800, stars: 2, date: d, look: ""), mission: "hochwasser", level: .medium)
        s.save(to: url)
        let back = HighScores.load(from: url)
        #expect(back == s)
        #expect(back.list("hochwasser", .medium).map(\.look) == ["Nacht, Regen", nil], "an empty label is stored as nil")
        #expect(back.list("kueste", .hard).map(\.name) == ["Mira"])
    }
}
