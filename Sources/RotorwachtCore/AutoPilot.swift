import Foundation

/// A simple scripted pilot. Used by tests to prove a mission can be won, by the screenshot helper, and by the
/// endless mode to check that a generated Einsatz is solvable. It never flies for the player.
public struct AutoPilot {
    /// Fight fires before rescuing anybody (used for demonstration screenshots).
    public var fireFirst = false
    /// Fly under the bridges (for the bonus) instead of over them.
    public var underBridges = false
    private let spec = HelicopterSpec.standard
    public init(fireFirst: Bool = false, underBridges: Bool = false) { self.fireFirst = fireFirst; self.underBridges = underBridges }

    /// Keys for a wanted horizontal speed. With the delay of the refined flight the pilot looks at the speed he will
    /// have once the thrust has caught up (`vx + thrust · lag`), so that he lets go early enough. Classic: plain `vx`.
    private func horizontalKeys(_ sim: MissionSimulation, desiredVx: Double, into input: inout PilotInput) {
        let h = sim.heli
        var vp = h.vx
        let lag = sim.feel.thrustLag
        if lag > 0 { vp += h.cmdX * spec.horizontalAcceleration * lag }
        let band = lag > 0 ? 8.0 : 12.0
        if vp < desiredVx - band { input.right = true } else if vp > desiredVx + band { input.left = true }
    }

    /// Highest thing to climb over on a stretch: obstacles, and bridges unless the pilot takes the way under them.
    private func overTop(_ m: Mission, from x0: Double, to x1: Double) -> Double? {
        let bridge = underBridges ? nil : m.bridgeTop(from: x0, to: x1)
        guard let o = m.obstacleTop(from: x0, to: x1) else { return bridge }
        return max(o, bridge ?? o)
    }

    /// Seconds until a ground flow (lava, avalanche) reaches a rescue point, nil if none is on its way.
    private func flowEta(_ sim: MissionSimulation, point p: RescuePointSpec) -> Double? {
        var best: Double?
        for f in sim.mission.flowList {
            let lo = min(f.x0, f.x1), hi = max(f.x0, f.x1)
            guard p.x >= lo - 1, p.x <= hi + 1 else { continue }
            // The front arrives at the near edge of the point, seen from where the flow starts.
            let edge = f.x1 >= f.x0 ? p.x - p.width / 2 : p.x + p.width / 2
            let eta = f.start + abs(edge - f.x0) / f.speed - sim.time
            if best == nil || eta < best! { best = eta }
        }
        return best
    }

    /// Nearest place to refuel (camp or outpost) and its pad height.
    private func refuelPlace(_ sim: MissionSimulation, from x: Double) -> (x: Double, top: Double, outpost: Bool) {
        let m = sim.mission
        var best = (x: m.base.x, top: m.baseSurface, outpost: false)
        for o in m.outpostList where abs(o.x - x) < abs(best.x - x) {
            best = (o.x, m.groundHeight(at: o.x), true)
        }
        return best
    }

    private func pickTarget(_ sim: MissionSimulation) -> (x: Double, top: Double, pointIndex: Int?) {
        let m = sim.live
        let heli = sim.heli
        // People hoisted by the cable are not counted until they are aboard (else the pilot would give up mid-hoist).
        let settled = sim.people.filter { $0.state == .aboard || $0.state == .boarding }.count
        let full = settled >= m.capacity
        // Points with waiting people that are not yet lost.
        let open = m.rescuePoints.enumerated().filter { i, _ in
            sim.people.contains { $0.pointIndex == i && ($0.state == .waiting || $0.state == .hoisting) }
        }
        let usable = open.filter { !sim.isBlocked($0.offset) }
        // Iced up: back to a place where the ice melts.
        if sim.ice > 0.7 {
            let r = refuelPlace(sim, from: heli.x)
            return (r.x, r.top, nil)
        }
        // A step of the Einsatz (stand on a spot): nothing aboard, so go there first.
        if settled == 0, let oi = sim.activeLandObjective, let ox = sim.mission.objectiveList[oi].x {
            return refuelOr(sim, (ox, m.surfaceHeight(at: ox), nil))
        }
        if full || open.isEmpty {
            return refuelOr(sim, (m.base.x, m.baseSurface, nil))
        }
        // Blocked points are visited only when nothing else is left.
        let pool = usable.isEmpty ? open : usable
        // The point that is in most danger first: by the time a flow arrives, else flood height and distance.
        let best = pool.min { a, b in
            func score(_ e: (offset: Int, element: RescuePointSpec)) -> Double {
                let travel = abs(e.element.x - heli.x) / 200
                if let eta = flowEta(sim, point: e.element) {
                    // Reachable points by urgency; unreachable ones last.
                    return eta > travel ? eta : 10_000 + eta
                }
                return abs(e.element.x - heli.x) * 0.002 + e.element.top * 0.01 + (m.flowList.isEmpty ? 0 : 5_000)
            }
            return score(a) < score(b)
        }!
        // Nearly full and the next stop has more people than there is room for: fly home first.
        let room = m.capacity - settled
        let waitingThere = sim.people.filter { $0.pointIndex == best.offset && $0.state == .waiting }.count
        if settled > 0, room <= 1, waitingThere > room, best.offset != sim.hz.winch?.pointIndex {
            return refuelOr(sim, (m.base.x, m.baseSurface, nil))
        }
        return refuelOr(sim, (best.element.x, best.element.top, best.offset))
    }

    /// Where fuel is scarce (outposts on the map, high levels): refuel first when it would not last to the target and back.
    private func refuelOr(_ sim: MissionSimulation, _ t: (x: Double, top: Double, pointIndex: Int?)) -> (x: Double, top: Double, pointIndex: Int?) {
        let m = sim.mission
        // Without outposts a normal engine has plenty: only the highest levels need the planning.
        guard !m.outpostList.isEmpty || sim.fuelBurn > 0.63, sim.heli.fuel < m.fuel.capacity * 0.9 else { return t }
        let burn = sim.fuelBurn * 1.4
        let toTarget = abs(t.x - sim.heli.x) / 190 * burn
        let back = refuelPlace(sim, from: t.x)
        let backCost = abs(back.x - t.x) / 190 * burn + 10
        // Heat and icy rotors eat into the margin.
        // Without outposts there is only the camp, and a thirsty engine leaves no slack: also count the hovering over a
        // winch and waiting at shutters on the way back.
        var work = 0.0
        let thirsty = m.fuel.burnPerSecond > 1.25
        if m.outpostList.isEmpty || thirsty, t.pointIndex != nil {
            work = m.fuel.burnPerSecond * 12
            if m.passageList.contains(where: { !$0.shutterList.isEmpty && ($0.x0 - t.x) * (back.x - t.x) < 0 }) {
                work += m.fuel.burnPerSecond * 18
            }
        }
        // A trip that does not fit into a tank with the reserve is flown without it (else the pilot would turn back for ever).
        if toTarget + backCost + work > m.fuel.capacity * 0.85 { work = 0 }
        if toTarget + backCost > m.fuel.capacity * 0.85 { return sim.heli.fuel > m.fuel.capacity * 0.5 ? t : (refuelPlace(sim, from: sim.heli.x).x, refuelPlace(sim, from: sim.heli.x).top, nil) }
        if sim.heli.fuel - toTarget - work > backCost { return t }
        let r = refuelPlace(sim, from: sim.heli.x)
        return (r.x, r.top, nil)
    }

    /// Hover above a winch point and hold still while the cable works.
    private func winchInput(_ sim: MissionSimulation, point p: RescuePointSpec) -> PilotInput {
        let h = sim.heli, m = sim.mission
        let dx = p.x - h.x
        var input = PilotInput()
        let near = abs(dx) < 140
        if near {
            // Critically damped hover with the wind worked out: thrust = wanted acceleration - what wind and drag do anyway.
            // With the delay of the refined flight: position and speed as they will be once the thrust has caught up.
            let lag = sim.feel.thrustLag
            let vxP = lag > 0 ? h.vx + h.cmdX * spec.horizontalAcceleration * lag : h.vx
            let dxP = lag > 0 ? dx - vxP * lag : dx
            let wanted = 1.44 * dxP - 2.4 * vxP
            let thrust = wanted - (sim.wind - 0.5 * vxP)
            let limit = lag > 0 ? 45.0 : 35.0
            if thrust > limit { input.right = true } else if thrust < -limit { input.left = true }
        } else {
            let desiredVx = max(-230, min(230, dx * 0.9))
            horizontalKeys(sim, desiredVx: desiredVx, into: &input)
        }
        let floor = m.maxSurface(from: h.x - 60, to: h.x + 60) + 40
        let wantY: Double
        if abs(dx) > 160 {
            let lo = min(h.x, p.x) - 80, hi = max(h.x, p.x) + 80
            wantY = max(m.maxSurface(from: lo, to: hi) + 90, p.top + 90, (overTop(m, from: lo, to: hi) ?? 0) + Obstacle.clearMargin)
        } else {
            wantY = max(floor, p.top + p.cableLength * 0.5)
        }
        let desiredVy = max(-100, min(100, (wantY - h.y) * 1.4))
        if desiredVy > h.vy + 6 { input.up = true } else if desiredVy < h.vy - 6 { input.down = true }
        return input
    }

    /// Whether an obstacle (or bridge deck) lies ahead within reach that the helicopter would not clear at its height.
    private func blocked(_ sim: MissionSimulation, direction dir: Double) -> Bool {
        let m = sim.mission, h = sim.heli
        var envelopes = m.obstacleList.map { $0.envelope(in: m) }
        if !underBridges { envelopes += m.passageList.filter(\.isBridge).map { (x0: $0.x0 - 12, x1: $0.x1 + 12, top: $0.deckTop) } }
        for e in envelopes {
            let entry = dir > 0 ? e.x0 : e.x1, exit = dir > 0 ? e.x1 : e.x0
            let before = (entry - h.x) * dir, past = (h.x - exit) * dir
            if before < 320, past < 0, h.y < e.top + Obstacle.clearMargin - 25 { return true }
        }
        return false
    }

    /// Step aside from an announced lightning strike.
    private func dodge(_ sim: MissionSimulation) -> PilotInput? {
        for s in sim.hz.strikes where s.age == nil {
            guard let cell = sim.mission.stormList.first(where: { s.x >= $0.x0 - 1 && s.x <= $0.x1 + 1 }) else { continue }
            let d = sim.heli.x - s.x
            if abs(d) < cell.radius + 60 {
                var input = PilotInput()
                var away: Double = d >= 0 ? 1 : -1
                // Refined flight (the pilot coasts further): not into an obstacle on the way out, the other way instead.
                if sim.feel.thrustLag > 0, blocked(sim, direction: away), !blocked(sim, direction: -away) { away = -away }
                if away > 0 { input.right = true } else { input.left = true }
                let want = sim.mission.maxSurface(from: sim.heli.x - 70, to: sim.heli.x + 70) + 60
                if sim.heli.y < want { input.up = true }
                return input
            }
        }
        return nil
    }

    // MARK: Fire fighting

    /// Rescue points with waiting people and the distance to the nearest flame (only those within reach).
    private func threatened(_ sim: MissionSimulation) -> [(index: Int, distance: Double, cell: Int)] {
        guard sim.mission.fire != nil else { return [] }
        var out: [(Int, Double, Int)] = []
        for (pi, p) in sim.mission.rescuePoints.enumerated()
        where sim.people.contains(where: { $0.pointIndex == pi && $0.state == .waiting }) {
            var best: (Double, Int)?
            for (ci, c) in sim.fire.cells.enumerated() where c.burning {
                let d = abs(sim.fire.center(of: ci) - p.x)
                if best == nil || d < best!.0 { best = (d, ci) }
            }
            if let b = best, b.0 < (fireFirst ? 900 : 460) { out.append((pi, b.0, b.1)) }
        }
        return out.sorted { $0.1 < $1.1 }
    }

    private func cruise(_ sim: MissionSimulation, x targetX: Double, hoverY: Double, maxSpeed: Double = 230) -> PilotInput {
        let h = sim.heli, m = sim.mission
        let dx = targetX - h.x
        var input = PilotInput()
        var desiredVx = max(-maxSpeed, min(maxSpeed, dx * 0.9))
        if abs(dx) < 250 { desiredVx = max(-110, min(110, dx * 0.7)) }
        // Refined flight coasts further: below the top of an obstacle ahead, climb first.
        if sim.feel.thrustLag > 0, abs(dx) > 1, blocked(sim, direction: dx > 0 ? 1 : -1) { desiredVx = 0 }
        horizontalKeys(sim, desiredVx: desiredVx, into: &input)
        let lo = min(h.x, targetX) - 80, hi = max(h.x, targetX) + 80
        let clear = abs(dx) > 250 ? m.maxSurface(from: lo, to: hi) + 90 : m.maxSurface(from: h.x - 70, to: h.x + 70) + 45
        let over = (overTop(m, from: abs(dx) > 250 ? lo : h.x - 70, to: abs(dx) > 250 ? hi : h.x + 70) ?? -1000) + Obstacle.clearMargin
        let wantY = max(clear, hoverY, over)
        let desiredVy = max(-110, min(110, (wantY - h.y) * 1.4))
        if desiredVy > h.vy + 8 { input.up = true } else if desiredVy < h.vy - 8 { input.down = true }
        return input
    }

    /// Fire mission: fly to the flames closest to people and drop water, or refill at a lake.
    private func fightInput(_ sim: MissionSimulation) -> PilotInput? {
        let m = sim.mission
        let h = sim.heli
        let threats = threatened(sim)
        guard let worst = threats.first else { return nil }
        // Refined flight: keep the fuel for the way home (the fire fight alone would empty the tank far from the camp).
        if sim.feel.thrustLag > 0, !h.onGround, h.fuel < abs(m.base.x - h.x) / 170 * sim.fuelBurn * 1.5 + 8 { return nil }
        // Someone is about to be hurt: collect them if there is room, instead of fighting on.
        if !fireFirst {
            if sim.fireExposure[worst.index] > 4.5, sim.aboardCount < m.capacity { return nil }
            if sim.aboardCount >= m.capacity - 1 { return nil }
        }
        if h.water < 18 || (sim.filling && h.water < 90) {
            if let lake = m.lakeList.min(by: { abs(($0.x0 + $0.x1) / 2 - h.x) < abs(($1.x0 + $1.x1) / 2 - h.x) }) {
                let cx = (lake.x0 + lake.x1) / 2
                return cruise(sim, x: cx, hoverY: lake.level + 28, maxSpeed: 200)
            }
            // No lake: skim the sea, wherever there is enough open water nearest.
            guard let sea = stride(from: 200.0, to: m.world.width - 200, by: 100)
                .filter({ m.maxSurface(from: $0 - 130, to: $0 + 130) < sim.floodLevel - 20 })
                .min(by: { abs($0 - h.x) < abs($1 - h.x) }) else { return nil }
            return cruise(sim, x: sea, hoverY: sim.floodLevel + 28, maxSpeed: 200)
        }
        let tx = sim.fire.center(of: worst.cell)
        var input = cruise(sim, x: tx, hoverY: m.groundHeight(at: tx) + 85)
        // Sweep: drop while above the burning stretch near the people.
        let over = sim.fire.maxIntensity(from: h.x - 70, to: h.x + 70) > 0.1
        input.drop = over && h.y - m.surfaceHeight(at: h.x) < 230
        return input
    }

    // MARK: Passages

    /// Where the pilot waits in front of a passage and how far in front of it the crossing counts as started.
    private static let stageDistance = 160.0
    private static let commitDistance = 130.0
    private static let crossSpeed = 190.0
    private static let narrowSpeed = 130.0
    private static let innerCommit = 90.0
    private static let innerStage = 125.0
    private static let tailDistance = Passage.bodyHalfWidth + 30

    private func steer(_ sim: MissionSimulation, vx desiredVx: Double, y wantY: Double) -> PilotInput {
        let h = sim.heli
        var input = PilotInput()
        horizontalKeys(sim, desiredVx: desiredVx, into: &input)
        let desiredVy = max(-110, min(110, (wantY - h.y) * 1.4))
        if desiredVy > h.vy + 8 { input.up = true } else if desiredVy < h.vy - 8 { input.down = true }
        return input
    }

    /// Flies through an underpass or tunnel on the way to `target`: waits in front of closing doors until a window fits.
    private func passageInput(_ sim: MissionSimulation, target: (x: Double, top: Double, pointIndex: Int?)) -> PilotInput? {
        let m = sim.mission, h = sim.heli
        let dir: Double = target.x > h.x ? 1 : -1
        for (pi, p) in m.passageList.enumerated() where p.isTunnel || underBridges {
            let entry = dir > 0 ? p.x0 : p.x1, exit = dir > 0 ? p.x1 : p.x0
            let before = (entry - h.x) * dir
            let past = (h.x - exit) * dir
            guard (target.x - exit) * dir > 0, before < 500 else { continue }
            if past >= Self.tailDistance {
                // Just out of the passage: climb slowly until the terrain ahead is cleared, then the normal flight takes over.
                guard past < Self.tailDistance + 320 else { continue }
                // Refined flight: the pilot drifts a little around the landing spot; no climbing away from it again.
                if sim.feel.thrustLag > 0, abs(target.x - h.x) < 120, target.pointIndex == nil || h.y < target.top + 150 { continue }
                let lo = min(h.x, h.x + dir * 420) - 70, hi = max(h.x, h.x + dir * 420) + 70
                let need = max(m.maxSurface(from: lo, to: hi) + 70, target.top + 70, (overTop(m, from: lo, to: hi) ?? 0) + Obstacle.clearMargin)
                if h.y < need - 15 { return steer(sim, vx: dir * 70, y: need) }
                continue
            }
            let floor = sim.passageFloor(pi)
            let limit = p.shutterList.compactMap(\.gap).min().map { floor + $0 } ?? p.roof
            var top = min(p.roof, limit), bottom = floor
            // The next narrow place not yet behind: keep the height that fits it.
            let narrow = p.narrowList
                .filter { ((dir > 0 ? $0.x1 : $0.x0) - h.x) * dir > -(Passage.bodyHalfWidth + 4) }
                .min { ((dir > 0 ? $0.x0 : $0.x1) - h.x) * dir < ((dir > 0 ? $1.x0 : $1.x1) - h.x) * dir }
            let close = narrow.map { ((dir > 0 ? $0.x0 : $0.x1) - h.x) * dir < 200 } ?? false
            if close, let n = narrow { bottom += n.riseBy; top = min(top, p.roof - n.dropBy) }
            var y = bottom + max(min(14, (top - bottom - Passage.heliHeight) / 2), (top - bottom - Passage.heliHeight) / 2)
            // A ground flow in front of the doors: fly and wait as high as the opening allows.
            let hot = m.flowList.enumerated().filter { fi, f in
                guard let s = sim.hz.flows[fi].span else { return false }
                return (f.kind == "lava" || f.kind == "surge") && s.hi > min(entry - dir * 260, exit) && s.lo < max(entry - dir * 260, exit)
            }
            if let c = hot.map(\.element.clearance).max() { y = max(y, min(floor + c + 4, top - Passage.heliHeight - 12)) }
            let inBand = h.y >= bottom + 4 && h.y + Passage.heliHeight <= top - 4
            let speed = p.narrowList.isEmpty ? Self.crossSpeed : Self.narrowSpeed
            // In a narrow place that does not match the height yet: get the height first.
            func advance() -> PilotInput {
                if close, let n = narrow, !inBand, ((dir > 0 ? n.x0 : n.x1) - h.x) * dir < 90, ((dir > 0 ? n.x0 : n.x1) - h.x) * dir > Passage.bodyHalfWidth {
                    return steer(sim, vx: 0, y: y)
                }
                return steer(sim, vx: dir * speed, y: y)
            }
            // Doors are taken one at a time: the next one ahead, with a place to wait before it.
            let ahead = p.shutterList
                .filter { ($0.x - h.x) * dir > -(Passage.bodyHalfWidth + Shutter.halfThickness) }
                .sorted { ($0.x - h.x) * dir < ($1.x - h.x) * dir }
            // Wait at the staging point, descending to the corridor height once the ground allows it.
            func wait(at stage: Double, outside: Bool) -> PilotInput {
                // Close to it only the ground under the skids counts, else a roof beside the spot keeps the pilot too high.
                let near = !p.shutterList.isEmpty && abs(h.x - stage) < 45
                let lo = near ? h.x - spec.halfWidth - 2 : min(h.x, stage) - 70
                let hi = near ? h.x + spec.halfWidth + 2 : max(h.x, stage) + 70
                let wantY = outside ? max(y, m.maxSurface(from: lo, to: hi) + (near ? 4 : 30)) : y
                var vx = max(-110, min(110, (stage - h.x) * 0.7))
                // Do not stop short of the spot (the controller ignores small speed differences).
                if abs(stage - h.x) > 8, abs(vx) < 30 { vx = stage > h.x ? 30 : -30 }
                return steer(sim, vx: vx, y: wantY)
            }
            guard let door = ahead.first else {
                // No door ahead (a bridge, or past the last one): line up outside, then fly through.
                if before <= Self.commitDistance || (before <= Self.stageDistance + 40 && inBand) { return advance() }
                return wait(at: entry - dir * Self.stageDistance, outside: true)
            }
            let first = !p.shutterList.contains { (door.x - $0.x) * dir > 1 }
            let distance = (door.x - h.x) * dir
            // Distances to the door: the entrance is approached from outside, doors inside from closer.
            let lead = first ? (door.x - entry) * dir : 0
            // Refined flight: the pilot is still coasting when he reaches the staging point, so he commits later.
            let trim = sim.feel.thrustLag > 0 ? 35.0 : 0
            let commit = (first ? lead + Self.commitDistance : Self.innerCommit) - trim
            let stageAt = first ? lead + Self.stageDistance : Self.innerStage
            let stage = door.x - dir * stageAt
            func clear(lead: Double, before: Double, after: Double) -> Bool {
                // The delay of the thrust costs time before the door (refined flight); the margins stay as they are.
                let extra = sim.feel.thrustLag * 1.25
                return p.canCross(in: m, flood: sim.floodLevel, from: h.x, direction: dir, at: sim.time, speed: speed,
                           lead: lead + extra, before: before, after: after, doors: [door])
            }
            if distance <= commit {
                // Close to the door: go on, unless it is about to close and there is still room to stop.
                if first || distance < 55 || clear(lead: 0, before: 0.2, after: 0.35) { return advance() }
                return steer(sim, vx: 0, y: y)
            }
            let launching = distance <= stageAt + 40
            if launching, inBand || !first, clear(lead: 0.4, before: 1.0, after: 1.0) { return advance() }
            // Already accelerating into a window: go on, with narrower margins (narrow windows on the highest level).
            if door.open < 5, launching, inBand || !first, h.vx * dir > 18, distance > commit - 5,
               clear(lead: 0.2, before: 0.85, after: 0.85) { return advance() }
            return wait(at: stage, outside: first)
        }
        return nil
    }

    // MARK: Obstacles

    /// Before an obstacle on the way: stop and climb until the helicopter is above its envelope, hold the height while over it,
    /// then the normal flight goes on (it cruises above obstacles too).
    private func obstacleInput(_ sim: MissionSimulation, target: (x: Double, top: Double, pointIndex: Int?)) -> PilotInput? {
        let m = sim.mission, h = sim.heli
        guard abs(target.x - h.x) > 1 else { return nil }
        let dir: Double = target.x > h.x ? 1 : -1
        // Under a roof there is no way up: the passage logic leads out of a tunnel; under a bridge fly on until clear.
        if !underBridges, let p = m.passageList.first(where: { $0.isBridge && $0.isUnder(x: h.x, y: h.y) }) {
            return steer(sim, vx: dir * 110, y: min(h.y, p.roof - Passage.heliHeight - 14))
        }
        if let pi = m.passageIndex(at: h.x), m.passageList[pi].isTunnel || h.y < m.passageList[pi].roof { return nil }
        var envelopes = m.obstacleList.map { $0.envelope(in: m) }
        if !underBridges { envelopes += m.passageList.filter(\.isBridge).map { (x0: $0.x0 - 12, x1: $0.x1 + 12, top: $0.deckTop) } }
        for e in envelopes {
            let entry = dir > 0 ? e.x0 : e.x1, exit = dir > 0 ? e.x1 : e.x0
            let before = (entry - h.x) * dir, past = (h.x - exit) * dir
            guard (target.x - entry) * dir > 0, past < 70, before < 420 else { continue }
            let need = e.top + Obstacle.clearMargin
            if h.y < need - 25 {
                return steer(sim, vx: before < 200 ? 0 : dir * 60, y: need)
            }
            // Over the obstacle: keep the height until it is behind (other plans, like a passage, must not take the helicopter down here).
            if before <= 25 { return steer(sim, vx: dir * 110, y: need) }
        }
        return nil
    }

    public func input(for sim: MissionSimulation) -> PilotInput {
        let m = sim.live
        let h = sim.heli
        guard case .flying = sim.phase else { return PilotInput() }
        if let d = dodge(sim) { return d }
        if !h.onGround, let f = fightInput(sim) { return f }
        let target = pickTarget(sim)
        if !h.onGround, !m.obstacleList.isEmpty || !m.passageList.isEmpty, let o = obstacleInput(sim, target: target) { return o }
        if !h.onGround, !m.passageList.isEmpty, let p = passageInput(sim, target: target) { return p }
        if let pi = target.pointIndex, m.rescuePoints[pi].isWinch, !(h.onGround && !h.inWater && sim.people.contains { $0.state == .boarding || $0.state == .leaving }) {
            if h.onGround { return PilotInput(up: true) }
            return winchInput(sim, point: m.rescuePoints[pi])
        }

        // Landed: stay while people walk, otherwise lift off when work is done here.
        if h.onGround && !h.inWater {
            let busy = sim.people.contains { $0.state == .boarding || $0.state == .leaving }
            if busy { return PilotInput() }
            if sim.objectiveWorking != nil { return PilotInput() }
            if sim.outpostUnderHelicopter() != nil, h.fuel < m.fuel.capacity * 0.97 || sim.ice > 0.1 { return PilotInput() }
            if sim.inBaseZone, sim.ice > 0.1 { return PilotInput() }
            if sim.inBaseZone {
                let aboard = sim.aboardCount > 0
                let needFuel = h.fuel < m.fuel.capacity * 0.97
                // Nobody left to fetch but a wave still to come: wait in the camp.
                let waitForWave = sim.pendingCount > 0 && !sim.people.contains { $0.state == .waiting || $0.state == .hoisting }
                if aboard || needFuel || waitForWave { return PilotInput() }
            }
            if let pi = sim.rescuePointUnderHelicopter() {
                let waiting = sim.people.contains { $0.pointIndex == pi && $0.state == .waiting }
                if waiting && sim.aboardCount < m.capacity && !sim.isBlocked(pi) { return PilotInput() }
            }
            return PilotInput(up: true)
        }

        let dx = target.x - h.x
        // Refined flight drifts a little around the spot: once low over it the zone is wider (no climbing away again).
        let lowOver = sim.feel.thrustLag > 0 && h.y - max(m.maxSurface(from: h.x - 45, to: h.x + 45), sim.floodLevel) < 100
        let landingZone = abs(dx) < (lowOver ? 68 : 50)
        // Cruise altitude: clear everything between here and the target.
        let lo = min(h.x, target.x) - 60, hi = max(h.x, target.x) + 60
        let overObstacles = (overTop(m, from: lo, to: hi) ?? -1000) + Obstacle.clearMargin
        let cruise = max(m.maxSurface(from: lo, to: hi) + 100, target.top + 90, overObstacles)
        let surfaceHere = max(m.maxSurface(from: h.x - 45, to: h.x + 45), sim.floodLevel)

        var desiredVx = max(-260, min(260, dx * 0.9))
        if abs(dx) < 300 { desiredVx = max(-110, min(110, dx * 0.7)) }
        // A wall right ahead (between houses, at a cliff): straight up first.
        if abs(dx) > 150 {
            let ahead = dx > 0 ? m.maxSurface(from: h.x, to: h.x + 90) : m.maxSurface(from: h.x - 90, to: h.x)
            // Only a real step, not a slope one can fly up.
            if ahead > h.y - 4, ahead - m.maxSurface(from: h.x - 20, to: h.x + 20) > 150 { desiredVx = 0 }
        }
        // Wind pushes; the proportional controller below compensates.
        var input = PilotInput()
        horizontalKeys(sim, desiredVx: desiredVx, into: &input)

        var desiredVy: Double
        if landingZone && abs(h.vx) < 35 {
            let height = h.y - surfaceHere
            desiredVy = -max(18, min(70, height * 1.0))
            // Refined flight: a pad that the flood has reached is not landed on (the helicopter would drown on it).
            if sim.feel.thrustLag > 0, target.pointIndex != nil, sim.floodLevel > target.top - 1 {
                desiredVy = max(-110, min(110, (sim.floodLevel + 45 - h.y) * 1.4))
            }
        } else {
            let corridor = m.maxSurface(from: min(h.x, target.x) - 70, to: max(h.x, target.x) + 70) + 60
            let wantY = abs(dx) < 300 ? max(target.top + 70, surfaceHere + 40, corridor, overObstacles) : cruise
            desiredVy = max(-110, min(110, (wantY - h.y) * 1.4))
        }
        if desiredVy > h.vy + 8 { input.up = true }
        else if desiredVy < h.vy - 8 { input.down = true }
        return input
    }
}
