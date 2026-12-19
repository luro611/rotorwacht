import Testing
@testable import RotorwachtCore

/// Flat test world (ground 0) with a tunnel from 800 to 1300, roof 200, one door at 1000.
private func tunnelMission(period: Double = 10, open: Double = 4, phase: Double = 0, warn: Double = 1.5, gap: Double? = nil) -> Mission {
    var m = makeMission()
    m.passages = [Passage(id: "t", kind: "tunnel", x0: 800, x1: 1300, roof: 200,
                          shutters: [Shutter(x: 1000, period: period, open: open, phase: phase, warn: warn, gap: gap)])]
    return m
}

private func fly(_ m: Mission, x: Double, y: Double, vx: Double = 0, vy: Double = 0) -> MissionSimulation {
    var sim = MissionSimulation(mission: m)
    var h = HelicopterState(x: x, y: y, fuel: 100)
    h.vx = vx; h.vy = vy; h.onGround = false
    sim.debugPlaceHelicopter(h)
    return sim
}

@Suite struct PassageTests {
    @Test func doorRhythm() {
        let s = Shutter(x: 0, period: 10, open: 4, phase: 0, warn: 1.5)
        #expect(Passage.openness(s, at: 0) == 1)
        #expect(Passage.openness(s, at: 3.9) == 1)
        #expect(near(Passage.openness(s, at: 4.3), 0.5, 0.01))
        #expect(Passage.openness(s, at: 6) == 0)
        #expect(Passage.openness(s, at: 9.4) < 0.1)
        #expect(near(Passage.openness(s, at: 9.7), 0.5, 0.01))
        #expect(Passage.openness(s, at: 10.5) == 1)
        #expect(Passage.light(s, at: 1) == .green)
        #expect(Passage.light(s, at: 3) == .amber)
        #expect(Passage.light(s, at: 5) == .red)
        #expect(Passage.light(s, at: 9.9) == .red)
        #expect(Passage.light(s, at: 10.1) == .green)
        // A phase shifts the cycle.
        var shifted = s; shifted.phase = 6
        #expect(Passage.openness(shifted, at: 0) == 0)
        #expect(Passage.openness(shifted, at: 4) == 1)
    }

    @Test func warningAndClosingEventsComeOncePerCycle() {
        var sim = MissionSimulation(mission: tunnelMission())
        var warnings: [Double] = [], closings: [Double] = []
        for _ in 0..<(60 * 25) {
            for e in sim.step(input: PilotInput(), dt: 1.0 / 60) {
                if case .shutterWarning = e { warnings.append(sim.time) }
                if case .shutterClosing = e { closings.append(sim.time) }
            }
        }
        #expect(warnings.count == 3 && closings.count == 3)
        for (w, c) in zip(warnings, closings) { #expect(near(c - w, 1.5, 0.05)) }
        #expect(near(warnings[0], 2.5, 0.05) && near(warnings[1], 12.5, 0.05))
    }

    @Test func closedDoorDestroysTheHelicopter() {
        var sim = fly(tunnelMission(), x: 975, y: 60, vx: 100)
        var crushed = false
        for _ in 0..<(60 * 30) {   // flies into the door while it is closed (closed from 4.6 s)
            sim.debugPlaceHelicopter({ var h = sim.heli; if sim.time < 5 { h.x = 975; h.vx = 0 }; return h }())
            for e in sim.step(input: PilotInput(), dt: 1.0 / 60) { if case .shutterCrush = e { crushed = true } }
            if crushed { break }
        }
        #expect(crushed)
        #expect(sim.helicoptersLeft == 2)
    }

    @Test func doorClosingOnTheHelicopterCrushesIt() {
        // Hovering in the doorway when the door comes down.
        var sim = fly(tunnelMission(), x: 1000, y: 60)
        var crushed = false
        for _ in 0..<(60 * 6) {
            sim.debugPlaceHelicopter({ var h = sim.heli; h.x = 1000; h.y = 60; h.vx = 0; h.vy = 0; h.onGround = false; return h }())
            for e in sim.step(input: PilotInput(), dt: 1.0 / 60) { if case .shutterCrush = e { crushed = true } }
        }
        #expect(crushed)
    }

    @Test func openDoorLetsTheHelicopterThrough() {
        var sim = fly(tunnelMission(period: 40, open: 30), x: 700, y: 60, vx: 150)
        var hit = false
        for _ in 0..<(60 * 8) {
            sim.debugPlaceHelicopter({ var h = sim.heli; h.y = 60; h.vy = 0; h.vx = 150; h.onGround = false; return h }())
            for e in sim.step(input: PilotInput(), dt: 1.0 / 60) {
                if case .shutterCrush = e { hit = true }
                if case .passageContact = e { hit = true }
            }
        }
        #expect(!hit)
        #expect(sim.heli.x > 1300)
        #expect(sim.helicoptersLeft == 3)
    }

    @Test func roofStopsAndHurts() {
        var sim = fly(tunnelMission(period: 40, open: 30), x: 1150, y: 100, vy: 120)
        var contact = false
        for _ in 0..<60 {
            for e in sim.step(input: PilotInput(up: true), dt: 1.0 / 60) { if case .passageContact(let k, _) = e, k == "roof" { contact = true } }
        }
        #expect(contact)
        #expect(sim.heli.y + Passage.heliHeight <= 200.001)
        #expect(sim.heli.durability < 100)
    }

    @Test func passagesCannotBeFlownOver() {
        // High and fast against the end wall: stopped in front, damaged, never above the roof inside the span.
        var sim = fly(tunnelMission(period: 40, open: 30), x: 600, y: 400, vx: 250)
        for _ in 0..<(60 * 6) {
            sim.debugPlaceHelicopter({ var h = sim.heli; h.y = 400; h.vy = 0; h.onGround = false; return h }())
            sim.step(input: PilotInput(right: true), dt: 1.0 / 60)
            #expect(sim.heli.x <= 800 - Passage.bodyHalfWidth + 0.001)
        }
        #expect(sim.heli.durability < 100)
    }

    @Test func fallingObjectsOverThePassageAreGone() {
        var m = tunnelMission()
        m.volleys = [Volley(kind: "debris", start: 0, interval: 1, repeats: 1, count: 1, stagger: 0, x0: 1100, x1: 1100, spawnY: 500,
                            speedMin: 0, speedMax: 0, angleMin: 0, angleMax: 0, gravity: 100, warn: 0, radius: 20, damage: 10, blockTime: 0)]
        var sim = MissionSimulation(mission: m)
        steps(&sim, seconds: 1)
        #expect(sim.hz.objects.isEmpty && sim.hz.rubble.isEmpty)
    }

    @Test func groundFlowsDoNotReachIntoATunnel() {
        var m = tunnelMission(period: 40, open: 30)
        m.flows = [Flow(id: "f", kind: "avalanche", start: 0, warn: 0, x0: 700, x1: 1400, speed: 50, length: 600, damagePerSecond: 50, clearance: 120)]
        var sim = fly(m, x: 1100, y: 60)
        for _ in 0..<(60 * 6) {
            sim.debugPlaceHelicopter({ var h = sim.heli; h.x = 1100; h.y = 60; h.vx = 0; h.vy = 0; h.onGround = false; return h }())
            sim.step(input: PilotInput(), dt: 1.0 / 60)
        }
        #expect(sim.heli.durability == 100)
    }

    @Test func badPassageDataIsRejected() throws {
        var m = tunnelMission()
        m.passages![0].roof = 90                       // too low for the helicopter
        #expect(throws: Mission.ValidationError.self) { try m.validate() }
        m = tunnelMission(); m.passages![0].shutters![0].x = 2000
        #expect(throws: Mission.ValidationError.self) { try m.validate() }
        m = tunnelMission(period: 5, open: 4)         // no time to close and open
        #expect(throws: Mission.ValidationError.self) { try m.validate() }
        m = tunnelMission(); m.passages![0].kind = "cave"
        #expect(throws: Mission.ValidationError.self) { try m.validate() }
        m = tunnelMission(); m.passages![0].x1 = 700
        #expect(throws: Mission.ValidationError.self) { try m.validate() }
        m = tunnelMission(); m.passages![0].x0 = 400; m.passages![0].x1 = 700   // rescue point at 500
        #expect(throws: Mission.ValidationError.self) { try m.validate() }
        m = tunnelMission(); m.passages![0].kind = "bridge"
        #expect(throws: Mission.ValidationError.self) { try m.validate() }
        #expect(throws: Never.self) { try tunnelMission().validate() }
    }

    @Test func levelsScaleRhythmWarningAndOpening() throws {
        let m = try MissionLibrary.load("vulkan")
        let easy = m.scaled(for: .easy).passages![0], hard = m.scaled(for: .hard).passages![0], mid = m.passages![0]
        let floor = mid.floorRef(in: m)
        #expect(easy.shutters![0].open > mid.shutters![0].open && hard.shutters![0].open < mid.shutters![0].open)
        #expect(easy.shutters![0].warn > mid.shutters![0].warn && hard.shutters![0].warn < mid.shutters![0].warn)
        #expect(easy.roof - floor > mid.roof - floor && hard.roof - floor < mid.roof - floor)
        #expect(hard.roof - floor >= Passage.heliHeight + Passage.minRoom)
        for level in Difficulty.allCases { try m.scaled(for: level).validate() }
        #expect(m.scaled(for: .medium) == m)
    }

    // MARK: Bridges (open since 1.0)

    /// Flat world with a bridge from 800 to 1000, underside 200.
    private func bridgeMission() -> Mission {
        var m = makeMission()
        m.passages = [Passage(id: "b", kind: "bridge", x0: 800, x1: 1000, roof: 200)]
        return m
    }

    /// Keeps the helicopter at height `y` with speed `vx` for a while and collects the events.
    private func glide(_ sim: inout MissionSimulation, y: Double, vx: Double, seconds: Double) -> [SimEvent] {
        var events: [SimEvent] = []
        for _ in 0..<Int(seconds * 60) {
            var h = sim.heli
            h.y = y; h.vy = 0; h.vx = vx; h.onGround = false
            sim.debugPlaceHelicopter(h)
            events += sim.step(input: PilotInput(), dt: 1.0 / 60)
        }
        return events
    }

    private func bonuses(_ events: [SimEvent]) -> Int {
        events.filter { if case .bridgeBonus = $0 { return true } else { return false } }.count
    }

    @Test func aBridgeCanBeFlownOver() throws {
        try bridgeMission().validate()
        var sim = fly(bridgeMission(), x: 700, y: 300, vx: 150)
        let e = glide(&sim, y: 300, vx: 150, seconds: 3)
        #expect(sim.heli.x > 1050)
        #expect(sim.heli.durability == 100)
        #expect(bonuses(e) == 0)
    }

    @Test func flyingUnderABridgePaysOncePerDirectionAndFlight() {
        var sim = fly(bridgeMission(), x: 700, y: 60, vx: 150)
        #expect(bonuses(glide(&sim, y: 60, vx: 150, seconds: 3)) == 1)
        #expect(sim.tally.bridgeBonus == Scoring.bridgeBonus)
        #expect(sim.livePoints == Scoring.bridgeBonus)
        // Back again: the other direction pays too, then neither does until a landing.
        #expect(bonuses(glide(&sim, y: 60, vx: -150, seconds: 3)) == 1)
        #expect(bonuses(glide(&sim, y: 60, vx: 150, seconds: 3)) == 0)
        sim.debugPlaceHelicopter(HelicopterState(x: 1500, y: 0, fuel: 100))
        sim.step(input: PilotInput(), dt: 1.0 / 60)
        var h = sim.heli; h.x = 700; h.y = 60; h.onGround = false
        sim.debugPlaceHelicopter(h)
        sim.step(input: PilotInput(), dt: 1.0 / 60)
        #expect(bonuses(glide(&sim, y: 60, vx: 150, seconds: 3)) == 1)
    }

    @Test func bridgeBonusHasALimitAndNeedsTheWholeSpan() {
        var sim = fly(bridgeMission(), x: 700, y: 60, vx: 150)
        // In and back out of the same end: nothing.
        var e = glide(&sim, y: 60, vx: 150, seconds: 1.2)
        e += glide(&sim, y: 60, vx: -150, seconds: 1.5)
        #expect(bonuses(e) == 0)
        // Dropping in from above in the middle and flying out: nothing.
        sim = fly(bridgeMission(), x: 900, y: 60, vx: 150)
        #expect(bonuses(glide(&sim, y: 60, vx: 150, seconds: 2)) == 0)
        // Never more often than the limit, landings or not.
        sim = fly(bridgeMission(), x: 700, y: 60)
        var paid = 0
        for _ in 0..<5 {
            var h = HelicopterState(x: 700, y: 0, fuel: 100)
            sim.debugPlaceHelicopter(h)
            sim.step(input: PilotInput(), dt: 1.0 / 60)
            h.y = 60; h.onGround = false
            sim.debugPlaceHelicopter(h)
            sim.step(input: PilotInput(), dt: 1.0 / 60)
            paid += bonuses(glide(&sim, y: 60, vx: 150, seconds: 3))
        }
        #expect(paid == Scoring.bridgeLimit)
    }

    @Test func theDeckIsSolidFromBelowFromAboveAndAtTheEnds() {
        // From below: ceiling.
        var sim = fly(bridgeMission(), x: 900, y: 100, vy: 120)
        var kinds: [String] = []
        for _ in 0..<60 { for e in sim.step(input: PilotInput(up: true), dt: 1.0 / 60) { if case .passageContact(let k, _) = e { kinds.append(k) } } }
        #expect(kinds.contains("roof"))
        #expect(sim.heli.y + Passage.heliHeight <= 200.001)
        // From above: it rests on the deck.
        sim = fly(bridgeMission(), x: 900, y: 300)
        for _ in 0..<(60 * 4) { sim.step(input: PilotInput(down: true), dt: 1.0 / 60) }
        #expect(near(sim.heli.y, 240, 0.001))
        #expect(sim.helicoptersLeft == 3)
        // At the end: a wall.
        sim = fly(bridgeMission(), x: 700, y: 200, vx: 200)
        _ = glide(&sim, y: 200, vx: 200, seconds: 2)
        #expect(sim.heli.x <= 800 - Passage.bodyHalfWidth + 0.001)
        #expect(sim.heli.durability < 100)
    }

    @Test func aBridgeTooCloseToTheCeilingIsRejected() {
        var m = bridgeMission()
        m.passages![0].roof = 800
        #expect(throws: Mission.ValidationError.self) { try m.validate() }
    }

    /// The pilot can also take the way under every bridge, on every level, and is paid for it.
    @Test(arguments: ["hochwasser", "altstadt", "staudamm"], Difficulty.allCases)
    func autopilotCanFlyUnderTheBridges(id: String, level: Difficulty) throws {
        let m = try MissionLibrary.load(id).scaled(for: level)
        var sim = MissionSimulation(mission: m)
        let pilot = AutoPilot(underBridges: true)
        var contacts: [SimEvent] = []
        while !sim.isFinished && sim.time < m.timeLimit + 10 {
            for e in sim.step(input: pilot.input(for: sim), dt: 1.0 / 60) {
                if case .passageContact = e { contacts.append(e) }
            }
        }
        #expect(contacts.isEmpty, "Treffer: \(contacts)")
        #expect(sim.tally.bridgeBonus > 0)
    }

    // MARK: The Einsätze

    @Test func theEinsaetzeWithPassagesHaveThemBetweenCampAndPeople() throws {
        let expected = ["hochwasser": "bridge", "altstadt": "bridge", "vulkan": "tunnel", "gebirge": "tunnel",
                        "staudamm": "bridge", "pass": "tunnel", "tunnel": "tunnel"]
        for id in MissionLibrary.all {
            let m = try MissionLibrary.load(id)
            guard let kind = expected[id] else { #expect(m.passageList.isEmpty); continue }
            let p = try #require(m.passageList.first)
            #expect(p.kind == kind)
            // The camp lies behind the passage with people on the far side: a tunnel cannot be avoided, a bridge
            // lies on the way.
            #expect(m.rescuePoints.contains { $0.x + $0.width / 2 < p.x0 })
            #expect(m.base.x - m.base.width / 2 > p.x1)
            #expect(p.isTunnel == !p.shutterList.isEmpty)
        }
    }

    /// For every Einsatz, level, direction and door a window exists from the waiting spot before it, and soon enough.
    @Test(arguments: MissionLibrary.all, Difficulty.allCases)
    func aWindowToCrossExists(id: String, level: Difficulty) throws {
        let m = try MissionLibrary.load(id).scaled(for: level)
        for p in m.passageList {
            for dir in [1.0, -1.0] {
                for door in p.shutterList {
                    let first = !p.shutterList.contains { (door.x - $0.x) * dir > 1 }
                    let start = first ? (dir > 0 ? p.x0 - 160 : p.x1 + 160) : door.x - dir * 125
                    var found: Double?
                    var t = 0.0
                    while t < 40 {
                        if p.canCross(in: m, flood: m.floodLevel(at: t), from: start, direction: dir, at: t,
                                      speed: p.narrowList.isEmpty ? 190 : 130, doors: [door]) { found = t; break }
                        t += 0.1
                    }
                    let f = try #require(found, "kein Fenster in \(id) \(level) \(dir) Tor \(door.x)")
                    #expect(f < 20, "Wartezeit zu lang")
                }
            }
        }
    }

    /// 1.0: the tunnels differ from Einsatz to Einsatz and from level to level; one is clearly longer.
    @Test func tunnelsDifferByEinsatzAndLevel() throws {
        let ids = ["vulkan", "gebirge", "pass"]
        let tunnels = try ids.map { try #require(MissionLibrary.load($0).passageList.first) }
        #expect(Set(tunnels.map { $0.x1 - $0.x0 }).count == 3)
        #expect(tunnels[2].x1 - tunnels[2].x0 >= 1000)
        #expect(tunnels[2].shutterList.count == 4)
        #expect(Set(tunnels.map { "\($0.shutterList.map(\.x)) \($0.narrowList.map(\.x0))" }).count == 3)
        for (id, t) in zip(ids, tunnels) {
            let m = try MissionLibrary.load(id)
            let kinds = Difficulty.allCases.map { l -> String in
                let p = m.scaled(for: l).passages![0]
                return "\(p.shutterList.count) \(p.narrowList.count) \(Int(p.roof)) \(p.narrowList.map { Int($0.riseBy + $0.dropBy) })"
            }
            #expect(Set(kinds).count >= 4, "\(t.id): \(kinds)")
            let counts = Difficulty.allCases.map { m.scaled(for: $0).passages![0] }.map { $0.shutterList.count + $0.narrowList.count }
            #expect(counts == counts.sorted(), "\(id): \(counts)")
        }
    }

    @Test func narrowPlacesAreSolid() throws {
        var m = tunnelMission(period: 40, open: 30)
        m.passages![0].roof = 220
        m.passages![0].narrows = [Narrow(x0: 1120, x1: 1200, rise: 40), Narrow(x0: 860, x1: 900, drop: 60)]
        try m.validate()
        // Resting on a floor block.
        var sim = fly(m, x: 1160, y: 80)
        for _ in 0..<(60 * 3) { sim.step(input: PilotInput(down: true), dt: 1.0 / 60) }
        #expect(near(sim.heli.y, 40, 0.001))
        // Pushed down under a hanging one.
        sim = fly(m, x: 880, y: 60, vy: 100)
        for _ in 0..<60 { sim.step(input: PilotInput(up: true), dt: 1.0 / 60) }
        #expect(sim.heli.y + Passage.heliHeight <= 160.001)
        m.passages![0].narrows = [Narrow(x0: 1020, x1: 1100, rise: 40)]
        #expect(throws: Mission.ValidationError.self) { try m.validate() }   // too close to the door
        m.passages![0].narrows = [Narrow(x0: 1120, x1: 1200, rise: 120)]
        #expect(throws: Mission.ValidationError.self) { try m.validate() }   // no room left
    }

    /// The scripted pilot flies the passages without a single hit.
    @Test(arguments: ["hochwasser", "altstadt", "vulkan", "gebirge", "staudamm", "pass"], Difficulty.allCases)
    func autopilotCrossesWithoutHits(id: String, level: Difficulty) throws {
        let m = try MissionLibrary.load(id).scaled(for: level)
        var sim = MissionSimulation(mission: m)
        let pilot = AutoPilot()
        var contacts: [String] = []
        var crossings = 0
        var side = true
        while !sim.isFinished && sim.time < m.timeLimit + 10 {
            for e in sim.step(input: pilot.input(for: sim), dt: 1.0 / 60) {
                switch e {
                case .shutterCrush, .passageContact: contacts.append("\(e) x=\(Int(sim.heli.x)) y=\(Int(sim.heli.y)) t=\(Int(sim.time))")
                default: break
                }
            }
            if sim.heli.x < m.passageList[0].x0 && side { crossings += 1; side = false }
            if sim.heli.x > m.passageList[0].x1 && !side { crossings += 1; side = true }
        }
        #expect(contacts.isEmpty, "Treffer: \(contacts)")
        #expect(crossings >= 2, "Durchfahrt wurde nicht geflogen")
    }
}
