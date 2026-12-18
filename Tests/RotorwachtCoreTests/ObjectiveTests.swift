import Testing
import Foundation
@testable import RotorwachtCore

/// Zwischenziele und Wellen (Planung 11, 1.1d, Punkt 10).
@Suite struct ObjectiveTests {
    /// The flat test world with a second rescue point "b" at x = 900 (held back by a wave) and a spot at x = 1100.
    static func world(objectives: [Objective]? = nil, waves: [Wave]? = nil, timeLimit: Double = 600) -> Mission {
        var m = makeMission(people: 2, timeLimit: timeLimit)
        m.rescuePoints.append(RescuePointSpec(id: "b", name: "B", kind: "roof", x: 900, width: 160, top: 100, people: 2))
        m.objectives = objectives
        m.waves = waves
        return m
    }

    static let mast = Objective(id: "mast", kind: "land", title: "Funkmast", x: 1100, width: 120, seconds: 3)

    private func landed(_ m: Mission, x: Double, y: Double = 0) -> MissionSimulation {
        var sim = MissionSimulation(mission: m)
        sim.debugPlaceHelicopter(HelicopterState(x: x, y: y, fuel: 100))
        return sim
    }

    // MARK: Existing files

    @Test func untouchedFilesHaveNoGoals() throws {
        for id in MissionLibrary.all where id != "wueste" && id != "pass" && id != "steinbruch" {
            let m = try MissionLibrary.load(id)
            #expect(m.objectiveList.isEmpty && m.waveList.isEmpty, "\(id)")
            #expect(MissionSimulation(mission: m).people.allSatisfy { $0.state == .waiting }, "\(id)")
        }
    }

    @Test func theTwoEinsaetzeCarryTheirSteps() throws {
        let w = try MissionLibrary.load("wueste")
        #expect(w.objectiveList.map(\.id) == ["funk"] && w.waveList.first?.after == "funk")
        let p = try MissionLibrary.load("pass")
        #expect(p.objectiveList.isEmpty && p.waveList.first?.time == 150)
        let q = try MissionLibrary.load("steinbruch")
        #expect(q.objectiveList.map(\.id) == ["sprengung"] && q.waveList.first?.after == "sprengung")
    }

    // MARK: Validation

    private func rejects(_ m: Mission, _ part: String) {
        do { try m.validate(); Issue.record("accepted: \(part)") }
        catch { #expect("\(error)".contains(part), "\(error)") }
    }

    @Test func validateChecksEveryRule() throws {
        try Self.world(objectives: [Self.mast], waves: [Wave(id: "w", points: ["b"], after: "mast", delay: 2)]).validate()
        rejects(Self.world(objectives: [Self.mast, Self.mast]), "doppelt")
        var o = Self.mast; o.kind = "fly"
        rejects(Self.world(objectives: [o]), "unbekannt")
        o = Self.mast; o.after = "nirgends"
        rejects(Self.world(objectives: [o]), "after")
        var a = Self.mast; a.id = "a"; a.after = "b2"
        var b = Self.mast; b.id = "b2"; b.after = "a"
        rejects(Self.world(objectives: [a, b]), "Kreis")
        o = Self.mast; o.x = 5000
        rejects(Self.world(objectives: [o]), "Ort")
        o = Self.mast; o.seconds = 0
        rejects(Self.world(objectives: [o]), "seconds")
        var m = Self.world(objectives: [Self.mast]); m.terrain = [TerrainPoint(x: 0, y: 0), TerrainPoint(x: 1000, y: 0), TerrainPoint(x: 1200, y: 80), TerrainPoint(x: 2000, y: 80)]
        rejects(m, "eben")
        o = Self.mast; o.kind = "evacuate"; o.point = "zz"
        rejects(Self.world(objectives: [o]), "Rettungspunkt")
        rejects(Self.world(waves: [Wave(id: "w", points: [], time: 5)]), "keine Punkte")
        rejects(Self.world(waves: [Wave(id: "w", points: ["zz"], time: 5)]), "unbekannt")
        rejects(Self.world(waves: [Wave(id: "w", points: ["b"], time: 5), Wave(id: "v", points: ["b"], time: 9)]), "mehreren")
        rejects(Self.world(waves: [Wave(id: "w", points: ["b"])]), "genau eines")
        rejects(Self.world(waves: [Wave(id: "w", points: ["b"], time: 5, after: "mast")], timeLimit: 600), "genau eines")
        rejects(Self.world(waves: [Wave(id: "w", points: ["b"], time: 400)]), "45")
        rejects(Self.world(waves: [Wave(id: "w", points: ["b"], after: "nirgends")]), "after")
        // Dead end: the objective waits for point b, which only the wave after this objective calls.
        var dead = Objective(id: "raeumen", kind: "evacuate", title: "B räumen"); dead.point = "b"
        rejects(Self.world(objectives: [dead], waves: [Wave(id: "w", points: ["b"], after: "raeumen")]), "Sackgasse")
        var later = Self.mast; later.id = "spaeter"; later.after = "raeumen"
        rejects(Self.world(objectives: [dead, later], waves: [Wave(id: "w", points: ["b"], after: "spaeter")]), "Sackgasse")
    }

    // MARK: Waves

    @Test func peopleOfAWaveAreNotThereUntilItCalls() {
        let m = Self.world(waves: [Wave(id: "w", points: ["b"], time: 10, text: "Neue Meldung.")])
        var sim = MissionSimulation(mission: m)
        #expect(sim.people.filter { $0.state == .pending }.count == 2)
        #expect(sim.people.count == 4, "they count in the total")
        #expect(sim.pendingCount == 2)
        steps(&sim, seconds: 9)
        #expect(sim.pendingCount == 2)
        var events: [SimEvent] = []
        for _ in 0..<120 { events += sim.step(input: PilotInput(), dt: 1.0 / 60) }
        #expect(sim.pendingCount == 0)
        #expect(sim.people.filter { $0.pointIndex == 1 }.allSatisfy { $0.state == .waiting })
        #expect(events.contains(.waveCalled(index: 0, text: "Neue Meldung.")))
    }

    @Test func pendingPeopleCannotBeBoardedAndKeepTheEinsatzOpen() {
        let m = Self.world(waves: [Wave(id: "w", points: ["b"], time: 200)])
        var sim = landed(m, x: 900, y: 100)
        steps(&sim, seconds: 5)
        #expect(sim.aboardCount == 0)
        // Rescue everybody of "a" at once: the Einsatz must not end while the wave is still to come.
        for i in sim.people.indices where sim.people[i].pointIndex == 0 { sim.debugSetState(i, .rescued) }
        steps(&sim, seconds: 10)
        #expect(!sim.isFinished)
        steps(&sim, seconds: 195)
        #expect(sim.pendingCount == 0 && !sim.isFinished)
    }

    @Test func notCalledPeopleCountAsNotRescuedAtTheHorn() {
        var sim = MissionSimulation(mission: Self.world(waves: [Wave(id: "w", points: ["b"], time: 100)], timeLimit: 300))
        steps(&sim, seconds: 305)
        #expect(sim.result?.outcome == .timeUp)
        #expect(sim.result?.total == 4 && sim.result?.rescued == 0)
    }

    @Test func aWaveCanFollowAnObjectiveAfterADelay() {
        let m = Self.world(objectives: [Self.mast], waves: [Wave(id: "w", points: ["b"], after: "mast", delay: 3, text: "Zwei Notrufe.")])
        var sim = landed(m, x: 1100)
        var events: [SimEvent] = []
        for _ in 0..<(60 * 3 + 20) { events += sim.step(input: PilotInput(), dt: 1.0 / 60) }
        #expect(events.contains { if case .objectiveDone = $0 { return true } else { return false } })
        #expect(sim.pendingCount == 2, "the delay has not passed")
        for _ in 0..<(60 * 3) { events += sim.step(input: PilotInput(), dt: 1.0 / 60) }
        #expect(sim.pendingCount == 0)
        #expect(events.contains(.waveCalled(index: 0, text: "Zwei Notrufe.")))
    }

    // MARK: Objectives

    @Test func landObjectiveNeedsStandingOnTheSpot() {
        let m = Self.world(objectives: [Self.mast])
        var sim = landed(m, x: 1100)
        var events: [SimEvent] = []
        for _ in 0..<30 { events += sim.step(input: PilotInput(), dt: 1.0 / 60) }
        #expect(events.contains(.objectiveStarted(index: 0, text: "Ziel: Funkmast.")))
        #expect(sim.goals.status == [.active])
        steps(&sim, seconds: 1.5)
        #expect(sim.goals.progress[0] > 1.5 && sim.goals.status == [.active])
        steps(&sim, seconds: 2)
        #expect(sim.goals.status == [.done])
        #expect(sim.tally.objectiveBonus == Scoring.objectiveBonus)
    }

    @Test func hoveringOrStandingBesideTheSpotDoesNotCount() {
        var sim = landed(Self.world(objectives: [Self.mast]), x: 1300)
        steps(&sim, seconds: 6)
        #expect(sim.goals.status == [.active] && sim.goals.progress[0] == 0)
        var h = HelicopterState(x: 1100, y: 60, fuel: 100); h.onGround = false
        sim.debugPlaceHelicopter(h)
        steps(&sim, seconds: 1)
        #expect(sim.goals.progress[0] == 0)
    }

    @Test func progressFallsBackWhenLeavingAndTheBonusIsPaidOnce() {
        var sim = landed(Self.world(objectives: [Self.mast]), x: 1100)
        steps(&sim, seconds: 2)
        let p = sim.goals.progress[0]
        sim.debugPlaceHelicopter(HelicopterState(x: 1500, y: 0, fuel: 100))
        steps(&sim, seconds: 1)
        #expect(sim.goals.progress[0] < p)
        sim.debugPlaceHelicopter(HelicopterState(x: 1100, y: 0, fuel: 100))
        steps(&sim, seconds: 6)
        steps(&sim, seconds: 6)
        #expect(sim.tally.objectiveBonus == Scoring.objectiveBonus, "paid once")
    }

    @Test func objectivesFormAChain() {
        var second = Self.mast; second.id = "zwei"; second.x = 300; second.after = "mast"
        var sim = landed(Self.world(objectives: [Self.mast, second]), x: 1100)
        steps(&sim, seconds: 0.5)
        #expect(sim.goals.status == [.active, .locked])
        steps(&sim, seconds: 3)
        #expect(sim.goals.status == [.done, .active])
    }

    @Test func evacuateObjectivePaysOnlyWhenEverybodyIsSaved() {
        var o = Objective(id: "raeumen", kind: "evacuate", title: "Punkt A räumen")
        o.point = "a"
        var sim = MissionSimulation(mission: Self.world(objectives: [o]))
        steps(&sim, seconds: 0.2)
        #expect(sim.goals.status == [.active])
        for i in sim.people.indices where sim.people[i].pointIndex == 0 { sim.debugSetState(i, .rescued) }
        steps(&sim, seconds: 0.2)
        #expect(sim.goals.status == [.done] && sim.tally.objectiveBonus == Scoring.objectiveBonus)
        // One lost: done (nobody waits for the objective for ever), but no bonus.
        var s2 = MissionSimulation(mission: Self.world(objectives: [o]))
        steps(&s2, seconds: 0.2)
        s2.debugSetState(0, .lost)
        for i in s2.people.indices where s2.people[i].pointIndex == 0 && i != 0 { s2.debugSetState(i, .rescued) }
        steps(&s2, seconds: 0.2)
        #expect(s2.goals.status == [.done] && s2.tally.objectiveBonus == 0)
    }

    @Test func bonusShowsInTheScoreAndTheResult() {
        var sim = landed(Self.world(objectives: [Self.mast]), x: 1100)
        steps(&sim, seconds: 4)
        #expect(sim.livePoints == Scoring.objectiveBonus)
        var done = MissionSimulation(mission: Self.world(objectives: [Self.mast], timeLimit: 30))
        done.debugPlaceHelicopter(HelicopterState(x: 1100, y: 0, fuel: 100))
        steps(&done, seconds: 35)
        #expect(done.result?.objectiveBonus == Scoring.objectiveBonus)
        #expect((done.result?.score ?? 0) >= Scoring.objectiveBonus)
    }

    // MARK: Radio

    @Test func radioSaysObjectivesAndWaves() {
        var radio = RadioDirector()
        let st = RadioStatus()
        let msgs = radio.messages(for: [.objectiveStarted(index: 0, text: "Start."), .objectiveDone(index: 0, text: "Fertig.", points: 150),
                                        .waveCalled(index: 0, text: "Neue Meldung.")], status: st)
        #expect(msgs.map(\.text) == ["Start.", "Fertig.", "Neue Meldung."])
        #expect(msgs[2].priority == .urgent && msgs[0].priority == .notice)
    }

    // MARK: Levels, endless, practice

    @Test func levelsScaleTheTimeOfAWave() {
        let m = Self.world(waves: [Wave(id: "w", points: ["b"], time: 100), Wave(id: "x", points: ["a"], after: "mast", delay: 10)], timeLimit: 600)
        for level in Difficulty.allCases {
            let s = m.scaled(for: level)
            #expect(abs((s.waves?[0].time ?? 0) - 100 * (level == .medium ? 1 : s.timeLimit / 600)) < 1e-9, "\(level)")
            #expect(abs((s.waves?[1].delay ?? 0) - 10 * s.timeLimit / 600) < 1e-9, "\(level)")
        }
        #expect(m.scaled(for: .medium) == m)
    }

    @Test func endlessAndPracticeKeepEverybodyThereFromTheStart() throws {
        for seed in [1, 2, 3, 4, 5, 6] as [UInt64] {
            for stage in 1...3 {
                let m = try EndlessGenerator.mission(seed: seed, stage: stage, helicopters: 3, base: "wueste", level: .medium)
                #expect(m.objectiveList.isEmpty && m.waveList.isEmpty)
                #expect(MissionSimulation(mission: m).pendingCount == 0)
            }
        }
        let base = try MissionLibrary.load("pass")
        let course = try #require(Practice.course("eis"))
        let p = base.practiced(course: course, level: .medium, slow: false)
        #expect(p.waveList.isEmpty && MissionSimulation(mission: p).pendingCount == 0)
    }

    // MARK: The pilot

    @Test(arguments: ["wueste", "pass"])
    func autopilotSolvesTheEinsatzWithStepsOnEveryLevel(id: String) throws {
        let base = try MissionLibrary.load(id)
        for feel in [FlightFeel.classic, FlightFeel.refined] {
            for level in Difficulty.allCases {
                let m = base.scaled(for: level)
                try m.validate()
                var sim = MissionSimulation(mission: m, feel: feel)
                let pilot = AutoPilot()
                var t = 0.0
                var called = 0, done = 0
                while !sim.isFinished && t < m.timeLimit + 10 {
                    for e in sim.step(input: pilot.input(for: sim), dt: 1.0 / 60) {
                        if case .waveCalled = e { called += 1 }
                        if case .objectiveDone = e { done += 1 }
                    }
                    t += 1.0 / 60
                }
                let r = try #require(sim.result, "\(id)/\(level): no result")
                #expect(r.outcome != .failed && r.stars >= 1, "\(id)/\(level)/\(feel == .classic ? "classic" : "refined"): \(r.outcome) \(r.rescued)/\(r.total)")
                #expect(called == m.waveList.count && done == m.objectiveList.count, "\(id)/\(level): calls \(called), done \(done)")
                #expect(r.objectiveBonus == m.objectiveList.count * Scoring.objectiveBonus, "\(id)/\(level)")
            }
        }
    }
}
