import Testing
import Foundation
@testable import RotorwachtCore

/// Block 1.1a (Planung 11): refined flight feel. Classic must stay exactly as in 1.0.0.
@Suite struct FlightFeelTests {
    let dt = 1.0 / 60
    let mission = makeMission()

    private func airborne(x: Double = 1000, y: Double = 300) -> HelicopterState {
        var s = HelicopterState(x: x, y: y, fuel: 100)
        s.onGround = false
        return s
    }

    private func fly(_ s: inout HelicopterState, _ input: PilotInput, seconds: Double, wind: Double = 0,
                     feel: FlightFeel) -> [PhysicsEvent] {
        var all: [PhysicsEvent] = []
        var t = 0.0
        while t < seconds {
            all += HelicopterPhysics.step(&s, input: input, dt: dt, wind: wind, waterLevel: -100,
                                          mission: mission, fuelBurnPerSecond: 0.5, feel: feel)
            t += dt
        }
        return all
    }

    // MARK: Test 1: classic is the old behaviour

    /// Small deterministic generator for the input sequences.
    struct Lcg { var s: UInt64
        mutating func next() -> Double { s = s &* 6364136223846793005 &+ 1442695040888963407; return Double(s >> 33) / Double(1 << 31) } }

    @Test func classicMatchesLegacyOverRandomInputs() {
        var rng = Lcg(s: 42)
        for run in 0..<12 {
            var a = airborne(x: 300 + Double(run) * 100, y: Double(run % 3) * 120 + 20)
            var b = a
            var input = PilotInput()
            for stepIndex in 0..<3000 {
                if stepIndex % 40 == 0 {
                    input = PilotInput(left: rng.next() < 0.3, right: rng.next() < 0.4, up: rng.next() < 0.4, down: rng.next() < 0.3)
                    if run % 4 == 3 { input.axisX = rng.next() * 2 - 1; input.axisY = rng.next() * 2 - 1 }
                }
                let wind = 40 * sin(Double(stepIndex) * 0.02)
                let ea = HelicopterPhysics.step(&a, input: input, dt: dt, wind: wind, waterLevel: -100, mission: mission,
                                                fuelBurnPerSecond: 0.5, feel: .classic)
                let eb = LegacyPhysics.step(&b, input: input, dt: dt, wind: wind, waterLevel: -100, mission: mission,
                                            fuelBurnPerSecond: 0.5)
                #expect(ea == eb)
                #expect(a.x == b.x && a.y == b.y && a.vx == b.vx && a.vy == b.vy && a.tilt == b.tilt && a.facing == b.facing)
                #expect(a.fuel == b.fuel && a.durability == b.durability && a.onGround == b.onGround && a.heading == b.heading)
                if a.x != b.x || a.y != b.y { return }
            }
        }
    }

    // MARK: Inertia

    @Test func thrustLagDelaysAcceleration() {
        var classic = airborne(), refined = airborne()
        _ = fly(&classic, PilotInput(right: true), seconds: 0.1, feel: .classic)
        _ = fly(&refined, PilotInput(right: true), seconds: 0.1, feel: .refined)
        #expect(refined.vx < classic.vx)
        _ = fly(&classic, PilotInput(right: true), seconds: 1.9, feel: .classic)
        _ = fly(&refined, PilotInput(right: true), seconds: 1.9, feel: .refined)
        #expect(abs(refined.vx - classic.vx) / classic.vx < 0.08)
        // 0.37 s are enough for 90 % of the command
        var s = airborne()
        _ = fly(&s, PilotInput(right: true), seconds: 0.37, feel: .refined)
        #expect(s.cmdX >= 0.9)
    }

    @Test func stickSettlesAtItsValue() {
        var s = airborne()
        var input = PilotInput()
        input.axisX = 0.5
        _ = fly(&s, input, seconds: 3, feel: .refined)
        #expect(near(s.cmdX, 0.5, 0.01))
    }

    @Test func tiltStaysLimitedAndSettles() {
        var s = airborne()
        var maxTilt = 0.0
        for _ in 0..<(60 * 6) {
            _ = HelicopterPhysics.step(&s, input: PilotInput(right: true), dt: dt, wind: 0, waterLevel: -100,
                                       mission: mission, fuelBurnPerSecond: 0.5, feel: .refined)
            maxTilt = max(maxTilt, abs(s.tilt))
        }
        #expect(maxTilt <= HelicopterSpec.standard.maxTilt + 1e-12)
        // stop: the tilt comes to rest
        _ = fly(&s, PilotInput(left: true), seconds: 2.5, feel: .refined)
        _ = fly(&s, PilotInput(), seconds: 20, feel: .refined)
        #expect(abs(s.tilt) < 0.02)
    }

    // MARK: Ground effect

    @Test func groundEffectSlowsDescentNearTheGround() {
        func impact(_ feel: FlightFeel, from y: Double) -> Double {
            var s = airborne(y: y)
            let ev = fly(&s, PilotInput(down: true), seconds: 8, feel: feel)
            for e in ev { if case .touchdown(let v, _) = e { return v } }
            return -1
        }
        let c = impact(.classic, from: 60), r = impact(.refined, from: 60)
        #expect(r > 0 && r < c)
        // high above the ground nothing changes
        var a = airborne(y: 600), b = airborne(y: 600)
        _ = fly(&a, PilotInput(down: true), seconds: 1.0, feel: .classic)
        _ = fly(&b, PilotInput(down: true), seconds: 1.0, feel: .refined)
        #expect(near(a.vy, b.vy, 1e-9))
        // climbing and hovering do not change
        var h1 = airborne(y: 40), h2 = airborne(y: 40)
        _ = fly(&h1, PilotInput(up: true), seconds: 1, feel: .classic)
        _ = fly(&h2, PilotInput(up: true), seconds: 1, feel: .refined)
        #expect(near(h1.y, h2.y, 1e-9))
    }

    // MARK: Landing rating and bonus

    private func landGrade(vy: Double, vx: Double = 0, tilt: Double = 0, feel: FlightFeel = .refined) -> LandingGrade? {
        var sim = MissionSimulation(mission: mission, feel: feel)
        var s = HelicopterState(x: 1000, y: 0.2, fuel: 100)
        s.onGround = false
        s.vy = vy; s.vx = vx; s.tilt = tilt
        sim.debugPlaceHelicopter(s)
        let ev = sim.step(input: PilotInput(), dt: dt)
        for e in ev { if case .landed(let g, _) = e { return g } }
        return nil
    }

    @Test func landingGrades() {
        #expect(landGrade(vy: -20) == .smooth)
        #expect(landGrade(vy: -60) == .normal)
        #expect(landGrade(vy: -120) == .hard)
        #expect(landGrade(vy: -20, vx: 40) == .normal)
        #expect(landGrade(vy: -20, tilt: 0.2) == .normal)
        #expect(landGrade(vy: -20, feel: .classic) == nil)
    }

    @Test func softLandingIsPaidOnlyAtWork() {
        // Landing in the open without work: nothing paid.
        var sim = MissionSimulation(mission: mission, feel: .refined)
        var s = HelicopterState(x: 1000, y: 3, fuel: 100)
        s.onGround = false; s.vy = -20
        sim.debugPlaceHelicopter(s)
        steps(&sim, seconds: 3)
        #expect(sim.tally.landingBonus == 0)
        // Landing at the camp with the tank not full: paid once, and not again by merely standing.
        var camp = MissionSimulation(mission: mission, feel: .refined)
        var c = HelicopterState(x: 1500, y: 3, fuel: 50)
        c.onGround = false; c.vy = -20
        camp.debugPlaceHelicopter(c)
        steps(&camp, seconds: 4)
        #expect(camp.tally.landingBonus == 10)
        #expect(camp.livePoints >= 10)
    }

    @Test func hoppingDoesNotPay() {
        var sim = MissionSimulation(mission: mission, feel: .refined)
        var c = HelicopterState(x: 1500, y: 3, fuel: 50)
        c.onGround = false; c.vy = -20
        sim.debugPlaceHelicopter(c)
        steps(&sim, seconds: 2)
        let first = sim.tally.landingBonus
        // short hops of a few units, with the tank always below full
        sim.debugPlaceHelicopter({ var h = sim.heli; h.fuel = 20; return h }())
        for _ in 0..<5 {
            steps(&sim, PilotInput(up: true), seconds: 0.25)
            steps(&sim, PilotInput(down: true), seconds: 1.2)
        }
        #expect(sim.tally.landingBonus == first)
    }

    @Test func classicNeverPaysOrRates() {
        var sim = MissionSimulation(mission: mission)
        var c = HelicopterState(x: 1500, y: 3, fuel: 50)
        c.onGround = false; c.vy = -20
        sim.debugPlaceHelicopter(c)
        var all: [SimEvent] = []
        for _ in 0..<240 { all += sim.step(input: PilotInput(), dt: dt) }
        #expect(!all.contains { if case .landed = $0 { return true }; if case .landingBonus = $0 { return true }; return false })
        #expect(sim.tally.landingBonus == 0)
    }

    // MARK: Purely visual parts

    private func track(_ feel: FlightFeel, wind: Double) -> [Double] {
        var m = mission
        m.wind = WindSpec(base: wind, gusts: [GustSpec(start: 3, duration: 4, strength: 120)])
        var sim = MissionSimulation(mission: m, feel: feel)
        var out: [Double] = []
        var s = HelicopterState(x: 800, y: 300, fuel: 100); s.onGround = false
        sim.debugPlaceHelicopter(s)
        for i in 0..<(60 * 10) {
            sim.step(input: PilotInput(up: i % 120 < 60), dt: dt)
            out += [sim.heli.x, sim.heli.y, sim.heli.vx, sim.heli.vy, sim.heli.tilt, sim.heli.durability]
        }
        return out
    }

    @Test func gustWobbleIsPurelyVisual() {
        var a = FlightFeel.refined, b = FlightFeel.refined
        a.gustWobble = 0; b.gustWobble = 0.07
        #expect(track(a, wind: 15) == track(b, wind: 15))
        // amplitude: quiet at the start (windSlow starts at the wind), visible in a gust, never above 0.12
        var m = mission
        m.wind = WindSpec(base: 40, gusts: [GustSpec(start: 3, duration: 4, strength: 120)])
        var sim = MissionSimulation(mission: m, feel: .refined)
        var early = 0.0, late = 0.0
        var s = HelicopterState(x: 800, y: 300, fuel: 100); s.onGround = false
        sim.debugPlaceHelicopter(s)
        for i in 0..<(60 * 8) {
            sim.step(input: PilotInput(), dt: dt)
            if i < 120 { early = max(early, abs(sim.heli.wobble)) } else { late = max(late, abs(sim.heli.wobble)) }
        }
        #expect(early < 0.01 + 0.012)   // light turbulence only
        #expect(late > 0.01 && late <= 0.12)
    }

    @Test func gearIsPurelyVisual() {
        var a = FlightFeel.refined, b = FlightFeel.refined
        a.gearOmega = 0; b.gearOmega = 14
        #expect(track(a, wind: 10) == track(b, wind: 10))
        var s = HelicopterState(x: 1000, y: 3, fuel: 100)
        s.onGround = false; s.vy = -60
        _ = fly(&s, PilotInput(), seconds: 0.05, feel: .refined)
        var peak = 0.0
        for _ in 0..<30 { _ = fly(&s, PilotInput(), seconds: dt, feel: .refined); peak = max(peak, s.gear) }
        #expect(peak > 0.1)
        _ = fly(&s, PilotInput(), seconds: 1.5, feel: .refined)
        #expect(abs(s.gear) < 0.02)
    }

    // MARK: Rotor wash

    @Test func rotorWashFormula() {
        var classic = MissionSimulation(mission: mission)
        #expect(near(classic.rotorWash, 1, 1e-9))     // standing, engine on: full
        var s = airborne(y: 55); s.fuel = 100
        classic.debugPlaceHelicopter(s)
        #expect(near(classic.rotorWash, 1 - 55 / 110.0, 1e-9))
        var refined = MissionSimulation(mission: mission, feel: .refined)
        refined.debugPlaceHelicopter(airborne(y: 130))
        #expect(refined.rotorWash == 0)
        var dead = airborne(y: 5); dead.fuel = 0
        refined.debugPlaceHelicopter(dead)
        #expect(refined.rotorWash == 0)
    }

    @Test func washClearsSmokeOnlyNotTheFlight() {
        let m = makeFireMission(ignitions: [IgnitionSpec(time: 0, x: 900, intensity: 1)])
        var only = FlightFeel.classic
        only.washSmokeClear = 0.45
        func run(_ feel: FlightFeel) -> (MissionSimulation, [Double]) {
            var sim = MissionSimulation(mission: m, feel: feel)
            var out: [Double] = []
            var s = HelicopterState(x: 880, y: 20, fuel: 100); s.onGround = false
            sim.debugPlaceHelicopter(s)
            for i in 0..<600 {
                sim.step(input: PilotInput(up: i % 100 < 40), dt: dt)
                out += [sim.heli.x, sim.heli.y, sim.heli.vx, sim.heli.vy, sim.heat]
            }
            return (sim, out)
        }
        let (a, ta) = run(.classic), (b, tb) = run(only)
        #expect(ta == tb)
        #expect(a.fire.maxIntensity(from: 0, to: 2000) == b.fire.maxIntensity(from: 0, to: 2000))
        #expect(b.smoke <= a.smoke)
    }

    // MARK: Settings, camera

    @Test func settingsRoundTripAndDefaults() throws {
        let s = FlightSettings()
        #expect(s.mode == .refined && s.cameraLookAhead)
        let back = try JSONDecoder().decode(FlightSettings.self, from: JSONEncoder().encode(s))
        #expect(back == s)
        var classic = FlightSettings(); classic.mode = .classic
        #expect(classic.feel == .classic)
        let noLook = FlightFeel.of(.refined, cameraLookAhead: false)
        let c = FlightFeel.classic
        #expect(noLook.cameraLookX == c.cameraLookX && noLook.cameraLookMax == c.cameraLookMax && noLook.cameraLookCmd == c.cameraLookCmd)
        #expect(noLook.thrustLag == FlightFeel.refined.thrustLag)
    }

    @Test func cameraTarget() {
        let c = CameraLook.target(x: 1000, y: 200, vx: 200, vy: -100, cmdX: 1, feel: .classic)
        #expect(c.x == 1000 + 200 * 0.55 && c.y == 320)
        let r = CameraLook.target(x: 1000, y: 200, vx: 400, vy: -300, cmdX: 1, feel: .refined)
        #expect(r.x <= 1000 + 260 + 1e-9)
        #expect(r.y >= 200 + 120 - 70 - 1e-9)
    }

    @Test func respawnResetsFeelState() {
        var m = mission
        m.wind = WindSpec(base: 40, gusts: [])
        var sim = MissionSimulation(mission: m, feel: .refined)
        var s = HelicopterState(x: 800, y: 300, fuel: 100); s.onGround = false
        s.cmdX = 1; s.wobble = 0.1; s.gear = 0.5; s.durability = 0
        sim.debugPlaceHelicopter(s)
        sim.landing.paid = 3
        sim.landing.pending = true
        steps(&sim, seconds: 0.1)           // crashes
        var respawned = false
        for _ in 0..<(60 * 4) where !respawned {
            respawned = sim.step(input: PilotInput(), dt: dt).contains(.respawned)
        }
        #expect(respawned)
        #expect(sim.landing == LandingFlow())
        #expect(sim.heli.wobble == 0 && sim.heli.gear == 0 && sim.heli.cmdX == 0)
        // the slow wind starts at the wind of the moment: no jolt after the respawn
        #expect(abs(sim.windSlow - sim.wind) < 6)
        steps(&sim, seconds: 1)
        #expect(abs(sim.heli.wobble) < 0.01)
    }
}
