import Foundation

public enum PersonState: Equatable, Sendable {
    case waiting
    case boarding   // walking to the helicopter, `progress` 0...1
    case hoisting   // on the winch cable, `progress` 0...1
    case aboard
    case leaving    // walking from the helicopter to the camp
    case rescued
    case lost       // taken by the flood
    case injured    // was aboard when the helicopter went down
    case pending    // not there yet: calls for help with a later wave (see `Objectives.swift`)
}

public struct Person: Equatable, Sendable {
    public var id: Int
    public var pointIndex: Int
    /// Where the person waits (world x).
    public var spotX: Double
    public var state: PersonState = .waiting
    public var progress = 0.0
}

public enum SimEvent: Equatable, Sendable {
    case physics(PhysicsEvent)
    case boarded(personID: Int)
    case rescued(personID: Int)
    case lost(personID: Int, pointIndex: Int)
    case floodWarning(pointIndex: Int)
    case fireStarted(x: Double)
    case fireWarning(pointIndex: Int)
    case hurtByFire(personID: Int, pointIndex: Int)
    case scorched(damage: Double)
    case tankFull
    case tankEmpty
    case cabinFull
    case helicopterLost(remaining: Int)
    case respawned
    case finished
    // Hazard building blocks
    case strikeWarning(x: Double)
    case lightning(x: Double, hit: Bool)
    case tremor(kind: String, seconds: Double)
    case objectLaunched(kind: String)
    case impact(kind: String, x: Double, blockedPoint: Int?)
    case struckByObject(kind: String, damage: Double)
    case padBlocked(pointIndex: Int)
    case padCleared(pointIndex: Int)
    case flowWarning(flowIndex: Int, pointIndex: Int?)
    case flowStarted(flowIndex: Int)
    case flowScorched(flowIndex: Int)
    case winchStarted(pointIndex: Int)
    case winchSlipped
    case refueling
    /// Water made the first crust on a lava stream.
    case lavaCooled(flowIndex: Int)
    /// Landed on an outpost that lies under liquid lava: no fuel there until it is crusted.
    case outpostCovered(index: Int)
    // Passages
    case shutterWarning(passage: Int, shutter: Int)
    case shutterClosing(passage: Int, shutter: Int)
    case shutterCrush(passage: Int)
    case passageContact(kind: String, damage: Double)
    // Score
    /// A person arrived at the camp: points with the bonuses of that moment (`combo` = chain length including this one).
    case scored(points: Int, combo: Int)
    /// The chain was cut by damage or a loss (`was` = length of the chain).
    case comboBroken(was: Int)
    /// A flight that brought many people home at once (`all`: everybody of the Einsatz in one flight).
    case flightBonus(points: Int, people: Int, all: Bool)
    /// Flown under a bridge from one end to the other.
    case bridgeBonus(points: Int, passage: Int)
    /// Touched down (refined flight only; hard landings still come with `physics(.touchdown)` and their damage).
    case landed(grade: LandingGrade, verticalSpeed: Double)
    /// A smooth landing at work was paid.
    case landingBonus(points: Int)
    // Obstacles and weather
    case obstacleHit(kind: String, damage: Double, x: Double, y: Double)
    /// Half a coat of ice has built up / the helicopter is free of ice again.
    case iced
    case deiced
    case weatherWarning(kind: String, seconds: Double)
    // Objectives and waves (see `Objectives.swift`)
    case objectiveStarted(index: Int, text: String)
    case objectiveDone(index: Int, text: String, points: Int)
    case waveCalled(index: Int, text: String)
}

public enum MissionOutcome: Equatable, Sendable {
    case completed   // everybody is resolved
    case timeUp
    case failed      // no helicopters left
}

public struct MissionResult: Equatable, Sendable {
    public var outcome: MissionOutcome
    public var total: Int
    public var rescued: Int
    public var lost: Int
    public var injured: Int
    public var timeUsed: Double
    public var helicoptersLost: Int
    public var score: Int
    public var stars: Int
    /// What the score is made of besides 100 per rescued person (all included in `score`).
    public var timeBonus: Int
    public var comboBonus: Int
    public var flightBonus: Int
    public var bridgeBonus: Int
    /// Points for smooth landings (refined flight only).
    public var landingBonus: Int
    /// Points for finished objectives (Zwischenziele).
    public var objectiveBonus: Int
    /// Longest chain of rescues without damage or loss.
    public var bestCombo: Int

    public init(outcome: MissionOutcome, total: Int, rescued: Int, lost: Int, injured: Int, timeUsed: Double,
                helicoptersLost: Int, score: Int, stars: Int,
                timeBonus: Int = 0, comboBonus: Int = 0, flightBonus: Int = 0, bestCombo: Int = 0, bridgeBonus: Int = 0, landingBonus: Int = 0, objectiveBonus: Int = 0) {
        self.outcome = outcome; self.total = total; self.rescued = rescued; self.lost = lost
        self.injured = injured; self.timeUsed = timeUsed; self.helicoptersLost = helicoptersLost
        self.score = score; self.stars = stars
        self.timeBonus = timeBonus; self.comboBonus = comboBonus; self.flightBonus = flightBonus; self.bestCombo = bestCombo
        self.bridgeBonus = bridgeBonus
        self.landingBonus = landingBonus
        self.objectiveBonus = objectiveBonus
    }
}

public enum SimPhase: Equatable, Sendable {
    case flying
    /// Helicopter destroyed; waiting before the replacement arrives.
    case crashed(timeLeft: Double)
    case finished(MissionResult)
}

public struct MissionSimulation {
    public static let boardInterval = 0.6
    public static let walkTime = 0.8
    public static let crashDelay = 2.5
    public static let finishDelay = 1.5
    /// Seconds without fuel on firm ground outside the camp until the helicopter is written off.
    public static let strandedTime = 2.5
    public static let repairPerSecond = 1.5
    /// Highest height above the water at which the tank still fills.
    public static let skimHeight = 55.0
    public static let dropGravity = 620.0
    /// Seconds of fire exposure before waiting people are warned / hurt.
    public static let fireWarnTime = 4.0
    public static let fireHurtTime = 12.0
    public static let heatDamagePerSecond = 16.0

    public let mission: Mission
    /// The mission with swaying decks where they are now (the same as `mission` if nothing sways).
    public private(set) var live: Mission
    /// Coat of ice on the helicopter, 0...1.
    public internal(set) var ice = 0.0
    /// Heat of the day, 0...1.
    public internal(set) var swelter = 0.0
    public let spec: HelicopterSpec
    /// Flight behaviour of this run (classic = as in 1.0.0).
    public let feel: FlightFeel
    public internal(set) var heli: HelicopterState
    public internal(set) var people: [Person]
    public private(set) var time = 0.0
    public private(set) var floodLevel: Double
    public private(set) var wind = 0.0
    public private(set) var fire: FireField
    public private(set) var drops: [WaterDrop] = []
    /// Smoke at the helicopter (0...1): takes away sight.
    public private(set) var smoke = 0.0
    /// Heat at the helicopter (0...1): costs durability.
    public private(set) var heat = 0.0
    public private(set) var filling = false
    public private(set) var dropping = false
    /// Seconds each rescue point has been close to a fire (0 when safe).
    public private(set) var fireExposure: [Double]
    public internal(set) var hz: HazardState
    /// Bonus points and the current chain of rescues (see `Scoring.swift`).
    public internal(set) var tally = ScoreTally()
    /// State of the objectives and waves.
    public internal(set) var goals: GoalState
    var flightPaid = false
    /// Slow average of the wind (for the gust part that shakes the hull), starts at the wind of the moment.
    var windSlow = 0.0
    var landing = LandingFlow()
    /// Durability at the end of the last step: any drop since then counts as damage.
    var durabilityMark = 0.0
    private var dropAccumulator = 0.0
    private var nextDropID = 0
    private var tankWasFull = true
    private var tankHadWater = true
    private var scorchTimer = 0.0
    private var fireWarned: Set<Int> = []
    /// Helicopters still available, the one in use included.
    public private(set) var helicoptersLeft: Int
    public private(set) var phase: SimPhase = .flying
    private var boardTimer = 0.0
    private var disembarkTimer = 0.0
    private var finishTimer: Double?
    private var warned: Set<Int> = []
    var cabinFullSent = false
    private var strandedTimer = 0.0

    public init(mission: Mission, spec: HelicopterSpec = .standard, feel: FlightFeel = .classic) {
        self.mission = mission
        self.feel = feel
        self.windSlow = mission.windAcceleration(at: 0)
        self.live = mission.swayed(at: 0)
        self.swelter = mission.swelter(at: 0)
        self.spec = spec
        self.floodLevel = mission.floodLevel(at: 0)
        self.fire = FireField(mission: mission)
        self.hz = HazardState(mission: mission)
        self.goals = GoalState(mission: mission)
        self.fireExposure = Array(repeating: 0, count: mission.rescuePoints.count)
        self.helicoptersLeft = mission.helicopters
        let sx = mission.startX ?? mission.base.x
        self.heli = HelicopterState(
            x: sx, y: mission.surfaceHeight(at: sx),
            fuel: mission.fuel.capacity, durability: spec.maxDurability)
        self.heli.water = mission.tankSpec.capacity
        self.durabilityMark = spec.maxDurability
        var list: [Person] = []
        var id = 0
        let held = mission.heldBackPoints
        for (pi, p) in mission.rescuePoints.enumerated() {
            // The waiting stand at the two edges of the pad, clear of the skids, one after the other towards the middle.
            for k in 0..<p.people {
                list.append(Person(id: id, pointIndex: pi, spotX: p.x + Self.spotOffset(index: k, width: p.width),
                                   state: held.contains(p.id) ? .pending : .waiting))
                id += 1
            }
        }
        self.people = list
    }

    /// Offset from the pad centre where person `index` waits: alternately left and right, outermost first.
    public static func spotOffset(index k: Int, width: Double) -> Double {
        let side: Double = k % 2 == 0 ? -1 : 1
        let step = Double(k / 2) * 13
        let edge = width / 2 - 14
        return side * max(edge - step, 20)
    }

    // MARK: Queries

    public var aboardCount: Int { people.filter { $0.state == .aboard || $0.state == .boarding || $0.state == .hoisting }.count }
    public var rescuedCount: Int { people.filter { $0.state == .rescued || $0.state == .leaving }.count }
    public var lostCount: Int { people.filter { $0.state == .lost }.count }
    public var injuredCount: Int { people.filter { $0.state == .injured }.count }
    public var timeLeft: Double { max(0, mission.timeLimit - time) }
    public var isFinished: Bool { if case .finished = phase { return true } else { return false } }
    public var result: MissionResult? { if case .finished(let r) = phase { return r } else { return nil } }
    public var inBaseZone: Bool { abs(heli.x - mission.base.x) <= mission.base.width / 2 }

    /// Index of the rescue point the landed helicopter stands on, if any.
    public func rescuePointUnderHelicopter() -> Int? {
        guard heli.onGround, !heli.inWater else { return nil }
        for (i, p) in mission.rescuePoints.enumerated() where !p.isWinch && abs(heli.x - p.x) <= p.width / 2 + spec.halfWidth {
            return i
        }
        return nil
    }

    // MARK: Step

    @discardableResult
    public mutating func step(input: PilotInput, dt: Double) -> [SimEvent] {
        if isFinished { return [] }
        var events: [SimEvent] = []
        let harmedBefore = lostCount + injuredCount
        time += dt
        floodLevel = mission.floodLevel(at: time)
        wind = mission.windAcceleration(at: time)
        if mission.heaves { rideDeck() }
        stepClimate(dt: dt, &events)
        if feel.gustWobble > 0 { stepWobble(dt: dt) }

        updateFlood(&events)
        updateFire(dt: dt, &events)
        updateHazards(dt: dt, &events)
        stepGoals(dt: dt, &events)

        switch phase {
        case .crashed(let left):
            let l = left - dt
            if l <= 0 { respawn(&events) } else { phase = .crashed(timeLeft: l) }
        case .flying:
            stepHelicopter(input: input, dt: dt, &events)
        case .finished:
            break
        }

        updatePeopleProgress(dt: dt, &events)
        // Damage to the helicopter or people lost cut the chain (repairs in the camp only raise durability).
        if heli.durability < durabilityMark - 0.001 || lostCount + injuredCount > harmedBefore { breakCombo(&events) }
        durabilityMark = heli.durability
        checkFinish(dt: dt, &events)
        return events
    }

    /// Moves the swaying decks; a helicopter standing on one goes up and down with it.
    private mutating func rideDeck() {
        let riding = heli.onGround && !heli.inWater
            ? live.rescuePoints.firstIndex { $0.heave != nil && abs(heli.x - $0.x) <= $0.width / 2 + spec.halfWidth && abs(heli.y - $0.top) < 3 }
            : nil
        live = mission.swayed(at: time)
        if let i = riding { heli.y = live.rescuePoints[i].top }
    }

    private mutating func stepHelicopter(input: PilotInput, dt: Double, _ events: inout [SimEvent]) {
        let pe = HelicopterPhysics.step(
            &heli, input: input, dt: dt, wind: wind,
            waterLevel: mission.waterLevel(from: heli.x - spec.halfWidth, to: heli.x + spec.halfWidth, flood: floodLevel),
            mission: live, fuelBurnPerSecond: fuelBurn, spec: flownSpec, feel: feel)
        events += pe.map { .physics($0) }
        if feel.smoothSpeed > 0 { rateLanding(pe, &events) }

        // Out of fuel on the ground away from the camp: no way to take off again, so write it off.
        if heli.fuel <= 0, heli.onGround, !inBaseZone, outpostUnderHelicopter() == nil {
            strandedTimer += dt
            if strandedTimer >= Self.strandedTime {
                strandedTimer = 0
                heli.durability = 0
                crash(&events)
                return
            }
        } else {
            strandedTimer = 0
        }

        stepTank(input: input, dt: dt, &events)
        applyHeat(dt: dt, &events)
        stepWinch(dt: dt, &events)
        stepPassages(dt: dt, &events)
        stepObstacles(dt: dt, &events)

        if heli.durability <= 0 {
            crash(&events)
            return
        }

        let landed = heli.onGround && !heli.inWater && abs(heli.vx) < 1
        if !landed {
            // Lifting off interrupts walking.
            for i in people.indices {
                if people[i].state == .boarding { people[i].state = .waiting; people[i].progress = 0 }
                if people[i].state == .leaving { people[i].state = .aboard; people[i].progress = 0 }
            }
            boardTimer = 0
            disembarkTimer = 0
            flightPaid = false
            if feel.smoothSpeed > 0 { trackFlight() }
            return
        }
        if feel.smoothSpeed > 0 { payLandingIfWorked(&events) }

        if !inBaseZone { flightPaid = false }
        if inBaseZone {
            heli.fuel = min(mission.fuel.capacity, heli.fuel + mission.fuel.refuelPerSecond * dt)
            heli.durability = min(spec.maxDurability, heli.durability + Self.repairPerSecond * dt)
            heli.water = min(mission.tankSpec.capacity, heli.water + mission.tankSpec.fillPerSecond * 1.5 * dt)
            disembarkTimer += dt
            if disembarkTimer >= Self.boardInterval,
               let i = people.firstIndex(where: { $0.state == .aboard }) {
                awardFlight(delivered: aboardCount, &events)
                people[i].state = .leaving
                people[i].progress = 0
                disembarkTimer = 0
            }
            cabinFullSent = false
            hz.refuelSaid = false
        } else if let oi = outpostUnderHelicopter() {
            if outpostIsCovered(oi) {
                if !hz.outpostCoveredSaid { hz.outpostCoveredSaid = true; events.append(.outpostCovered(index: oi)) }
            } else {
                heli.fuel = min(mission.fuel.capacity, heli.fuel + mission.fuel.refuelPerSecond * 0.8 * dt)
                if !hz.refuelSaid { hz.refuelSaid = true; events.append(.refueling) }
            }
        } else if let pi = rescuePointUnderHelicopter(), !isBlocked(pi) {
            boardTimer += dt
            if boardTimer >= Self.boardInterval {
                if aboardCount < mission.capacity {
                    if let i = people.firstIndex(where: { $0.pointIndex == pi && $0.state == .waiting }) {
                        people[i].state = .boarding
                        people[i].progress = 0
                        boardTimer = 0
                    }
                } else if !cabinFullSent,
                          people.contains(where: { $0.pointIndex == pi && $0.state == .waiting }) {
                    cabinFullSent = true
                    events.append(.cabinFull)
                }
            }
        }
    }

    private mutating func updatePeopleProgress(dt: Double, _ events: inout [SimEvent]) {
        for i in people.indices {
            switch people[i].state {
            case .boarding:
                people[i].progress += dt / Self.walkTime
                if people[i].progress >= 1 {
                    people[i].state = .aboard
                    people[i].progress = 0
                    events.append(.boarded(personID: people[i].id))
                }
            case .leaving:
                people[i].progress += dt / Self.walkTime
                if people[i].progress >= 1 {
                    people[i].state = .rescued
                    people[i].progress = 0
                    events.append(.rescued(personID: people[i].id))
                    awardRescue(&events)
                }
            default: break
            }
        }
    }

    private mutating func updateFlood(_ events: inout [SimEvent]) {
        for (pi, p) in mission.rescuePoints.enumerated() {
            let hasPeopleThere = people.contains { $0.pointIndex == pi && ($0.state == .waiting || $0.state == .boarding) }
            guard hasPeopleThere else { continue }
            if floodLevel > p.top + 8 {
                for i in people.indices where people[i].pointIndex == pi
                    && (people[i].state == .waiting || people[i].state == .boarding) {
                    people[i].state = .lost
                    events.append(.lost(personID: people[i].id, pointIndex: pi))
                }
            } else if floodLevel > p.top - 35, !warned.contains(pi) {
                warned.insert(pi)
                events.append(.floodWarning(pointIndex: pi))
            }
        }
    }

    // MARK: Water and fire

    private mutating func stepTank(input: PilotInput, dt: Double, _ events: inout [SimEvent]) {
        let tank = mission.tankSpec
        // Fill by skimming low over open water (or sitting in it).
        let level = mission.waterLevel(from: heli.x - spec.halfWidth, to: heli.x + spec.halfWidth, flood: floodLevel)
        let surface = mission.maxSurface(from: heli.x - spec.halfWidth, to: heli.x + spec.halfWidth)
        let overWater = level > surface && heli.y - level < Self.skimHeight && heli.fuel > 0
        filling = overWater && heli.water < tank.capacity
        if filling { heli.water = min(tank.capacity, heli.water + tank.fillPerSecond * dt) }

        // Release: droplets inherit the helicopter's speed, so they fly on before they fall.
        dropping = false
        if input.drop, heli.water >= 1, !heli.onGround, heli.fuel > 0 {
            dropping = true
            dropAccumulator += tank.dropPerSecond * dt
            while dropAccumulator >= 1, heli.water >= 1 {
                dropAccumulator -= 1
                heli.water -= 1
                nextDropID += 1
                let n = Double(nextDropID)
                let jitter = sin(n * 12.9898) * 43758.5453
                let r = jitter - jitter.rounded(.down) - 0.5   // deterministic, -0.5...0.5
                drops.append(WaterDrop(
                    id: nextDropID,
                    x: heli.x + r * 36, y: heli.y + 6,
                    vx: heli.vx * 0.92 + r * 40, vy: heli.vy * 0.5 - 20))
            }
        } else {
            dropAccumulator = 0
        }
        if heli.water >= tank.capacity - 0.01 {
            if !tankWasFull { events.append(.tankFull) }
            tankWasFull = true
            tankHadWater = true
        } else {
            tankWasFull = false
            if heli.water < 1 {
                if tankHadWater { events.append(.tankEmpty) }
                tankHadWater = false
            } else {
                tankHadWater = true
            }
        }
    }

    private mutating func stepDrops(dt: Double, _ events: inout [SimEvent]) {
        guard !drops.isEmpty else { return }
        var alive: [WaterDrop] = []
        alive.reserveCapacity(drops.count)
        for var d in drops {
            d.vy -= Self.dropGravity * dt
            d.vx += (wind * 0.4 - d.vx * 0.35) * dt
            d.x += d.vx * dt
            d.y += d.vy * dt
            let ground = mission.surfaceHeight(at: d.x)
            var hitHeight = ground
            if let i = fire.index(at: d.x), fire.cells[i].burning { hitHeight += 20 + 50 * fire.cells[i].intensity }
            let waterLevel = mission.waterLevel(from: d.x, to: d.x, flood: floodLevel)
            if lavaIndex(at: d.x) != nil { hitHeight = max(hitHeight, ground + 14) }
            if d.y <= max(hitHeight, waterLevel) {
                if waterLevel <= ground { fire.douse(at: d.x); soakLava(at: d.x, &events) }
            } else if d.x >= 0, d.x <= mission.world.width {
                alive.append(d)
            }
        }
        drops = alive
    }

    private mutating func updateFire(dt: Double, _ events: inout [SimEvent]) {
        for x in fire.step(dt: dt, time: time, wind: wind) { events.append(.fireStarted(x: x)) }
        stepDrops(dt: dt, &events)
        guard mission.fire != nil else { return }

        // Waiting people near flames are in danger; they have time while the fire is still approaching.
        for (pi, p) in mission.rescuePoints.enumerated() {
            let near = fire.maxIntensity(from: p.x - p.width / 2 - 70, to: p.x + p.width / 2 + 70)
            if near > 0.25 { fireExposure[pi] += dt * near } else { fireExposure[pi] = max(0, fireExposure[pi] - dt) }
            if fireExposure[pi] < 1 { fireWarned.remove(pi) }
            let waiting = people.indices.filter {
                people[$0].pointIndex == pi && (people[$0].state == .waiting || people[$0].state == .boarding)
            }
            guard !waiting.isEmpty else { continue }
            if fireExposure[pi] >= Self.fireHurtTime {
                for i in waiting {
                    people[i].state = .injured
                    events.append(.hurtByFire(personID: people[i].id, pointIndex: pi))
                }
            } else if fireExposure[pi] >= Self.fireWarnTime, !fireWarned.contains(pi) {
                fireWarned.insert(pi)
                events.append(.fireWarning(pointIndex: pi))
            }
        }
        smoke = fire.smoke(atX: heli.x, y: heli.y)
        if feel.washSmokeClear > 0 { smoke *= 1 - feel.washSmokeClear * rotorWash }
    }

    private mutating func applyHeat(dt: Double, _ events: inout [SimEvent]) {
        guard mission.fire != nil else { heat = 0; return }
        heat = fire.heat(atX: heli.x, y: heli.y)
        guard heat > 0.02, !heli.onGround || heat > 0.1 else { return }
        let damage = Self.heatDamagePerSecond * heat * dt
        heli.durability = max(0, heli.durability - damage)
        scorchTimer -= dt
        if scorchTimer <= 0 { scorchTimer = 2.5; events.append(.scorched(damage: damage)) }
    }

    private mutating func crash(_ events: inout [SimEvent]) {
        if !mission.isPractice { helicoptersLeft -= 1 }
        for i in people.indices where people[i].state == .aboard || people[i].state == .boarding
            || people[i].state == .leaving || people[i].state == .hoisting {
            // Those already stepping out at the camp count as rescued; the rest are injured.
            let stepping = people[i].state == .leaving
            people[i].state = stepping ? .rescued : .injured
            people[i].progress = 0
            if stepping { awardRescue(&events) }
        }
        breakCombo(&events)
        hz.underRun = [:]
        hz.lastHeliX = nil
        // The cable goes down with the helicopter: no stale cable or winch bar while the replacement is on its way.
        hz.winchProgress = Array(repeating: 0, count: mission.rescuePoints.count)
        hz.winchHolding = false
        hz.winch = nil
        events.append(.helicopterLost(remaining: helicoptersLeft))
        if helicoptersLeft <= 0 {
            finish(.failed, &events)
        } else {
            phase = .crashed(timeLeft: mission.isPractice ? 0.4 : Self.crashDelay)
        }
    }

    private mutating func respawn(_ events: inout [SimEvent]) {
        let sx = mission.startX ?? mission.base.x
        heli = HelicopterState(
            x: sx, y: mission.surfaceHeight(at: sx),
            fuel: mission.fuel.capacity, durability: spec.maxDurability)
        heli.water = mission.tankSpec.capacity
        windSlow = wind
        landing = LandingFlow()
        ice = 0
        hz.winchProgress = Array(repeating: 0, count: mission.rescuePoints.count)
        hz.winchHolding = false
        hz.winch = nil
        boardTimer = 0
        disembarkTimer = 0
        hz.underRun = [:]
        hz.lastHeliX = nil
        phase = .flying
        events.append(.respawned)
    }

    private mutating func checkFinish(dt: Double, _ events: inout [SimEvent]) {
        if isFinished { return }
        let open = people.contains { [.pending, .waiting, .boarding, .aboard, .leaving, .hoisting].contains($0.state) }
        if !open {
            finishTimer = (finishTimer ?? Self.finishDelay) - dt
            if let t = finishTimer, t <= 0 { finish(.completed, &events) }
        } else if time >= mission.timeLimit {
            // Whoever is still aboard at the horn is counted as not rescued.
            for i in people.indices where people[i].state == .aboard || people[i].state == .hoisting { people[i].state = .injured }
            finish(.timeUp, &events)
        }
    }

    private mutating func finish(_ outcome: MissionOutcome, _ events: inout [SimEvent]) {
        let total = people.count
        let rescued = rescuedCount
        let lost = lostCount
        let injured = injuredCount + people.filter { [.pending, .waiting, .aboard, .boarding, .hoisting].contains($0.state) }.count
        let heliLost = mission.helicopters - helicoptersLeft
        var score = rescued * Scoring.perPerson - heliLost * Scoring.perHelicopterLost
            + tally.timeBonus + tally.comboBonus + tally.flightBonus + tally.bridgeBonus + tally.landingBonus + tally.objectiveBonus
        if outcome == .completed { score += Int(timeLeft) }
        score = max(0, score)
        var stars = 0
        let ratio = total == 0 ? 1.0 : Double(rescued) / Double(total)
        if ratio >= 0.5 { stars = 1 }
        if ratio >= 0.8 { stars = 2 }
        if rescued == total && heliLost == 0 { stars = 3 }
        let result = MissionResult(
            outcome: outcome, total: total, rescued: rescued, lost: lost, injured: injured,
            timeUsed: min(time, mission.timeLimit), helicoptersLost: heliLost, score: score, stars: stars,
            timeBonus: tally.timeBonus, comboBonus: tally.comboBonus, flightBonus: tally.flightBonus,
            bestCombo: tally.bestCombo, bridgeBonus: tally.bridgeBonus, landingBonus: tally.landingBonus,
            objectiveBonus: tally.objectiveBonus)
        phase = .finished(result)
        events.append(.finished)
    }
}

// MARK: - Test hooks

extension MissionSimulation {
    /// For tests: put the helicopter somewhere.
    public mutating func debugPlaceHelicopter(_ state: HelicopterState) { heli = state }

    /// For tests: set the state of one person.
    public mutating func debugSetState(_ index: Int, _ state: PersonState) { people[index].state = state }

    /// For tests: move people aboard instead of picking them up.
    public mutating func debugSetPeople(aboard count: Int) {
        var n = people.count
        for _ in 0..<count {
            people.append(Person(id: n, pointIndex: 0, spotX: 0, state: .aboard))
            n += 1
        }
    }
}

// MARK: - Flight feel (Planung 11, 1.1a)

/// Bookkeeping of the landing rating: which touchdown may still be paid and whether the helicopter has been up high since.
struct LandingFlow: Equatable {
    var pending = false
    var landedBefore = false
    var launchY = 0.0
    var gain = 0.0
    /// Smooth landings paid in this Einsatz.
    var paid = 0
}

extension MissionSimulation {
    /// Height above the floor under the helicopter (terrain, deck or water, whichever is higher).
    public var groundClearance: Double {
        let w = mission.waterLevel(from: heli.x - spec.halfWidth, to: heli.x + spec.halfWidth, flood: floodLevel)
        return heli.y - max(live.maxSurface(from: heli.x - spec.halfWidth, to: heli.x + spec.halfWidth), w)
    }

    /// Strength of the rotor wash at the ground, 0...1: nearer the ground and with more thrust it is stronger.
    /// Classic: only the height (as the dust effect of 1.0.0 did).
    public var rotorWash: Double {
        guard heli.fuel > 0 else { return 0 }
        let h = min(max(1 - groundClearance / feel.washHeight, 0), 1)
        let thrust = feel.thrustWash ? 0.7 + 0.3 * min(max(heli.vy, 0) / spec.climbSpeed, 1) : 1
        return h * thrust
    }

    /// Reach of the wash sideways in units.
    public var washReach: Double { 90 + 60 * rotorWash }

    /// The shaking of the hull: a spring that is pushed by the quick part of the wind (display only).
    mutating func stepWobble(dt: Double) {
        windSlow += (wind - windSlow) * min(1, dt / 2)
        let part = min(max((wind - windSlow) / 150, -1.5), 1.5) * feel.gustWobble
        let w = feel.gustOmega
        heli.wobbleVel += (w * w * (part - heli.wobble) - 2 * feel.gustDamping * w * heli.wobbleVel) * dt
        heli.wobble += heli.wobbleVel * dt
    }

    /// Rates a touchdown from the physics events.
    mutating func rateLanding(_ pe: [PhysicsEvent], _ events: inout [SimEvent]) {
        for e in pe {
            switch e {
            case .liftoff:
                landing.launchY = heli.y
                landing.gain = 0
                landing.pending = false
            case .touchdown(let v, let damage):
                let grade: LandingGrade
                if damage > 0 { grade = .hard }
                else if v <= feel.smoothSpeed && abs(heli.touchVx) <= feel.smoothSideSpeed && abs(heli.touchTilt) <= feel.smoothTilt { grade = .smooth }
                else { grade = .normal }
                events.append(.landed(grade: grade, verticalSpeed: v))
                // Counts when the helicopter has been up at least 80 units since the last landing (no hopping for points).
                let eligible = !landing.landedBefore || landing.gain >= 80
                landing.pending = grade == .smooth && eligible
                landing.landedBefore = true
                landing.gain = 0
            default: break
            }
        }
    }

    /// While flying: how high the helicopter has been since it took off.
    mutating func trackFlight() {
        landing.gain = max(landing.gain, heli.y - landing.launchY)
    }

    /// A smooth landing is paid as soon as work is done there: somebody boards or leaves, or the tank fills.
    mutating func payLandingIfWorked(_ events: inout [SimEvent]) {
        guard landing.pending, feel.landingBonus > 0, landing.paid < Scoring.softLandingLimit else { return }
        let busy = people.contains { $0.state == .boarding || $0.state == .leaving }
        let refuelling = (inBaseZone || outpostUnderHelicopter() != nil) && heli.fuel < mission.fuel.capacity - 0.5
        guard busy || refuelling else { return }
        landing.pending = false
        landing.paid += 1
        tally.landingBonus += feel.landingBonus
        events.append(.landingBonus(points: feel.landingBonus))
    }
}
