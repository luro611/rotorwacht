import Testing
@testable import RotorwachtCore

/// 1.0: lava can be put out with water; no outpost and no camp is ever lost for fuelling.
@Suite struct LavaTests {
    /// Flat world with a lava stream from 700 to 1300 (full length after 6 s) and an outpost under it at 1000.
    private func lavaMission(crust: Double? = nil) -> Mission {
        var m = makeMission()
        m.outposts = [Outpost(name: "Posten", x: 1000, width: 120)]
        m.flows = [Flow(id: "l", kind: "lava", start: 0, warn: 0, x0: 700, x1: 1300, speed: 100, length: nil,
                        damagePerSecond: 20, clearance: 60, crust: crust)]
        return m
    }

    /// Hovers at x, `height` above the ground, and drops water for `seconds`.
    private func pour(_ sim: inout MissionSimulation, x: Double, height: Double, seconds: Double) -> [SimEvent] {
        var events: [SimEvent] = []
        for _ in 0..<Int(seconds * 60) {
            var h = sim.heli
            h.x = x; h.y = height; h.vx = 0; h.vy = 0; h.onGround = false; h.water = 100
            sim.debugPlaceHelicopter(h)
            events += sim.step(input: PilotInput(drop: true), dt: 1.0 / 60)
        }
        return events
    }

    private func landed(_ sim: inout MissionSimulation, x: Double, seconds: Double) -> [SimEvent] {
        var h = HelicopterState(x: x, y: 0, fuel: 40)
        h.durability = sim.heli.durability
        sim.debugPlaceHelicopter(h)
        var events: [SimEvent] = []
        for _ in 0..<Int(seconds * 60) { events += sim.step(input: PilotInput(), dt: 1.0 / 60) }
        return events
    }

    @Test func waterMakesACrustThatProtectsForAWhile() {
        var sim = MissionSimulation(mission: lavaMission(crust: 20))
        steps(&sim, seconds: 8)
        #expect(sim.hotLava(at: 1000) && sim.outpostIsCovered(0))
        let e = pour(&sim, x: 1000, height: 150, seconds: 3)
        #expect(e.contains { if case .lavaCooled = $0 { return true } else { return false } })
        #expect(!sim.hotLava(from: 940, to: 1060))
        #expect(sim.crustLeft(at: 1000) > 15)
        #expect(sim.hotLava(at: 760), "nur wo Wasser hinkommt")
        // Low over the crust: no damage.
        let before = sim.heli.durability
        var h = sim.heli; h.x = 1000; h.y = 30; h.onGround = false
        for _ in 0..<120 { sim.debugPlaceHelicopter(h); sim.step(input: PilotInput(), dt: 1.0 / 60) }
        #expect(sim.heli.durability >= before - 0.001)
        // It melts again.
        steps(&sim, seconds: 22)
        #expect(sim.hotLava(at: 1000))
    }

    @Test func anOutpostUnderLavaFuelsOnlyOnACrust() {
        var sim = MissionSimulation(mission: lavaMission())
        steps(&sim, seconds: 8)
        var e = landed(&sim, x: 1000, seconds: 1)
        #expect(e.contains { if case .outpostCovered = $0 { return true } else { return false } })
        #expect(sim.heli.fuel <= 40)
        _ = pour(&sim, x: 1000, height: 150, seconds: 3)
        e = landed(&sim, x: 1000, seconds: 2)
        #expect(e.contains(.refueling))
        #expect(sim.heli.fuel > 50)
        #expect(sim.heli.durability > 0)
    }

    @Test func waterOnBareGroundOrBeforeTheLavaDoesNothing() {
        var sim = MissionSimulation(mission: lavaMission())
        _ = pour(&sim, x: 1700, height: 150, seconds: 3)
        #expect(sim.hz.lava.isEmpty)
    }

    @Test func theCrustHoldsShorterOnHardLevels() throws {
        let m = try MissionLibrary.load("vulkan")
        let all = Difficulty.allCases.map { m.scaled(for: $0).flowList[0].crustSeconds }
        for (a, b) in zip(all, all.dropFirst()) { #expect(a > b) }
        #expect(all[2] == LavaCrust.defaultSeconds && all.last! > 25)
    }

    /// Water for the lava is at hand in the volcano Einsatz: the sea in the west, and every helicopter starts full.
    @Test func theVolcanoHasOpenWaterToFillUp() throws {
        let m = try MissionLibrary.load("vulkan")
        #expect(m.waterLevel(from: 200, to: 300, flood: m.floodLevel(at: 0)) > m.maxSurface(from: 200, to: 300))
        var sim = MissionSimulation(mission: m)
        var h = HelicopterState(x: 250, y: 30, fuel: 100)
        h.water = 0; h.onGround = false
        sim.debugPlaceHelicopter(h)
        for _ in 0..<60 { sim.debugPlaceHelicopter({ var q = sim.heli; q.y = 30; q.vy = 0; return q }()); sim.step(input: PilotInput(), dt: 1.0 / 60) }
        #expect(sim.heli.water > 20)
    }

    /// Camp and outposts of every Einsatz that has outposts stay free of lava and flood waves for the whole time
    /// limit, on every level. Fuel can always be reached.
    @Test(arguments: ["vulkan", "pass", "wueste"], Difficulty.allCases)
    func fuelStaysReachable(id: String, level: Difficulty) throws {
        let m = try MissionLibrary.load(id).scaled(for: level)
        #expect(!m.outpostList.isEmpty)
        var sim = MissionSimulation(mission: m)
        let places = m.outpostList.map { (x: $0.x, width: $0.width) } + [(x: m.base.x, width: m.base.width)]
        var t = 0.0
        while t < m.timeLimit {
            sim.step(input: PilotInput(), dt: 0.25)
            t += 0.25
            for (i, f) in m.flowList.enumerated() where f.kind != "avalanche" {
                guard let s = sim.hz.flows[i].span else { continue }
                for p in places { #expect(s.hi < p.x - p.width / 2 || s.lo > p.x + p.width / 2, "\(id) \(level): \(f.id) deckt \(p.x)") }
            }
            if sim.isFinished { break }
        }
    }
}
