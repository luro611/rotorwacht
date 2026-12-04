import Testing
import Foundation
@testable import RotorwachtCore

/// The scripted pilot must win everything with the refined flight as well (Planung 11, Test 7).
///
/// Measured with the pilot of 1.1a (classic -> refined, medium and others): the refined flight needs about as long as the
/// classic one (sum over all Einsätze and levels 10.83 ks against 10.71 ks) and loses at most one star in three cases
/// (hochwasser/pro, bohrinsel/easy, waldbrand/medium) where the classic pilot itself has only a thin margin. The rule below
/// is therefore: never failed, at least one star, at most one star less than classic, not much slower.
@Suite struct AutopilotFeelTests {
    struct Run { var result: MissionResult?; var bridge: Int }

    static func fly(_ m: Mission, feel: FlightFeel, underBridges: Bool = false, fireFirst: Bool = false) -> Run {
        var sim = MissionSimulation(mission: m, feel: feel)
        let pilot = AutoPilot(fireFirst: fireFirst, underBridges: underBridges)
        var t = 0.0
        while !sim.isFinished && t < m.timeLimit + 10 { sim.step(input: pilot.input(for: sim), dt: 1.0 / 60); t += 1.0 / 60 }
        return Run(result: sim.result, bridge: sim.result?.bridgeBonus ?? 0)
    }

    @Test(arguments: MissionLibrary.all)
    func autopilotSolvesTheEinsatzRefined(id: String) throws {
        let base = try MissionLibrary.load(id)
        var bad: [String] = []
        for level in Difficulty.allCases {
            let m = base.scaled(for: level)
            let fire = m.fire != nil
            let c = Self.fly(m, feel: .classic, fireFirst: fire), r = Self.fly(m, feel: .refined, fireFirst: fire)
            guard let cr = c.result, let rr = r.result else { bad.append("\(id)/\(level): no result"); continue }
            if rr.outcome == .failed || rr.stars < 1 || rr.stars < cr.stars - 1 || rr.timeUsed > cr.timeUsed * 1.15 + 3 {
                bad.append("\(id)/\(level): classic \(cr.stars)* t\(Int(cr.timeUsed)) -> refined \(rr.stars)* t\(Int(rr.timeUsed)) \(rr.outcome) \(rr.rescued)/\(rr.total)")
            }
        }
        #expect(bad.isEmpty, "\(bad.joined(separator: "; "))")
    }

    /// Under the bridges for the bonus: the refined pilot must still earn it where the classic one does.
    @Test(arguments: MissionLibrary.all)
    func refinedPilotStillFliesUnderBridges(id: String) throws {
        let base = try MissionLibrary.load(id)
        guard base.passageList.contains(where: \.isBridge) else { return }
        for level in Difficulty.allCases {
            let m = base.scaled(for: level)
            let c = Self.fly(m, feel: .classic, underBridges: true, fireFirst: m.fire != nil)
            let r = Self.fly(m, feel: .refined, underBridges: true, fireFirst: m.fire != nil)
            #expect(r.result?.outcome != .failed, "\(id)/\(level)")
            if c.bridge > 0 { #expect(r.bridge > 0, "\(id)/\(level): classic \(c.bridge) refined \(r.bridge)") }
        }
    }

    /// The refined flight does not hurt the generated Einsätze of the endless mode either (same sweep as `EndlessTests`).
    @Test(arguments: EndlessKit.bases, Difficulty.allCases)
    func autopilotSolvesGeneratedEinsaetzeRefined(base: String, level: Difficulty) throws {
        var failures: [String] = []
        for stage in [1, 4, 8, 13, 20] {
            for seed in UInt64(1)...6 {
                let m = try EndlessGenerator.mission(seed: seed &* 977 &+ UInt64(stage), stage: stage, helicopters: 3, base: base, level: level, feel: .refined)
                var sim = MissionSimulation(mission: m, feel: .refined)
                let pilot = AutoPilot(fireFirst: base == "waldbrand")
                var t = 0.0
                while !sim.isFinished && t < m.timeLimit + 10 { sim.step(input: pilot.input(for: sim), dt: 1.0 / 60); t += 1.0 / 60 }
                guard let r = sim.result else { failures.append("stage \(stage) seed \(seed): no result"); continue }
                if r.outcome == .failed || Double(r.rescued) < Double(r.total) * 0.5 {
                    failures.append("stage \(stage) seed \(seed): \(r.outcome) \(r.rescued)/\(r.total) heliLost \(r.helicoptersLost)")
                }
            }
        }
        #expect(failures.isEmpty, "\(base) \(level): \(failures.joined(separator: "; "))")
    }

    /// The generator proves the Einsatz with the flight behaviour of the run: the seeds that the refined pilot could not
    /// manage (found by the review) now come out eased, and classic runs keep the Einsätze of 1.0.0.
    @Test func generatorProvesWithTheFlightOfTheRun() throws {
        for (stage, seed) in [(13, UInt64(4)), (20, 1)] {
            for base in ["gebirge", "kueste"] {
                let m = try EndlessGenerator.mission(seed: seed &* 977 &+ UInt64(stage), stage: stage, helicopters: 3, base: base, level: .hard, feel: .refined)
                #expect(EndlessGenerator.isSolvable(m, base: base, feel: .refined), "\(base) stage \(stage)")
            }
        }
        let a = try EndlessGenerator.mission(seed: 5, stage: 3, helicopters: 3, base: "hochwasser", level: .medium)
        let b = try EndlessGenerator.mission(seed: 5, stage: 3, helicopters: 3, base: "hochwasser", level: .medium, feel: .classic)
        #expect(a == b)
        #expect(EndlessRun(seed: 1, feel: .refined).feel == .refined && EndlessRun(seed: 1).feel == .classic)
    }

    /// Hovering over a winch point works with the delay: while the cable works the helicopter stays near the point.
    @Test func refinedPilotHoversStillOverTheWinch() throws {
        let base = try MissionLibrary.load("gebirge")
        for level in Difficulty.allCases {
            let m = base.scaled(for: level)
            var sim = MissionSimulation(mission: m, feel: .refined)
            let pilot = AutoPilot()
            var worst = 0.0, holdingSteps = 0
            var t = 0.0
            while !sim.isFinished && t < m.timeLimit + 10 {
                sim.step(input: pilot.input(for: sim), dt: 1.0 / 60); t += 1.0 / 60
                if let w = sim.hz.winch, w.progress > 0 {
                    holdingSteps += 1
                    worst = max(worst, abs(sim.heli.x - m.rescuePoints[w.pointIndex].x))
                }
            }
            #expect(holdingSteps > 0, "gebirge/\(level): the cable never worked")
            #expect(worst <= SimTolerance.winchSway, "gebirge/\(level): swayed \(Int(worst)) units")
            let r = sim.result
            #expect(r != nil && r!.outcome != .failed && r!.rescued >= r!.total / 2, "gebirge/\(level)")
        }
    }

    /// The scripted pilot does not hurt itself in the landings of the refined flight (no damaging touchdown).
    @Test func refinedLandingsOfThePilotDoNoDamage() throws {
        for id in MissionLibrary.all {
            let m = try MissionLibrary.load(id).scaled(for: .medium)
            var sim = MissionSimulation(mission: m, feel: .refined)
            let pilot = AutoPilot(fireFirst: m.fire != nil)
            var hard = 0
            var t = 0.0
            while !sim.isFinished && t < m.timeLimit + 10 {
                for e in sim.step(input: pilot.input(for: sim), dt: 1.0 / 60) {
                    if case .physics(.touchdown(_, let d)) = e, d > 0 { hard += 1 }
                }
                t += 1.0 / 60
            }
            #expect(hard <= 1, "\(id): \(hard) hard landings")
        }
    }

    /// The old autopilot behaviour is unchanged in the classic flight: only `thrustLag > 0` switches the new logic on.
    @Test func classicPilotIsUnchanged() throws {
        // Reference taken from the 1.0.0 behaviour (measured before the change): classic result of hochwasser/medium.
        let m = try MissionLibrary.load("hochwasser").scaled(for: .medium)
        let r = Self.fly(m, feel: .classic).result
        #expect(r?.outcome == .completed && r?.stars == 2 && r?.rescued == 24 && Int(r?.timeUsed ?? 0) == 211)
    }
}

enum SimTolerance {
    /// The cable holds up to `winchTolerance` (38); the pilot must stay inside it.
    static let winchSway = MissionSimulation.winchTolerance
}
