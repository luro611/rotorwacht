import Foundation

/// Five levels per Einsatz. They scale numbers of the mission data; the data files stay "medium".
/// The raw values of the three older levels are unchanged, so stored progress and lists keep loading.
public enum Difficulty: String, Codable, CaseIterable, Sendable {
    case beginner, easy, medium, hard, pro

    public var label: String {
        switch self {
        case .beginner: tr("Anfänger")
        case .easy: tr("Leicht")
        case .medium: tr("Mittel")
        case .hard: tr("Schwer")
        case .pro: tr("Profi")
        }
    }

    /// Position from easiest (0) to hardest (4).
    public var rank: Int { Self.allCases.firstIndex(of: self)! }

    /// The level `steps` harder (negative: easier), staying within the five.
    public func shifted(by steps: Int) -> Difficulty {
        Self.allCases[max(0, min(Self.allCases.count - 1, rank + steps))]
    }

    /// Time allowed.
    var time: Double { switch self { case .beginner: 1.6; case .easy: 1.3; case .medium: 1; case .hard: 0.85; case .pro: 0.75 } }
    /// Fuel burn, wind, flood and fire speed, hazard damage and flow speed.
    var pressure: Double { switch self { case .beginner: 0.6; case .easy: 0.8; case .medium: 1; case .hard: 1.2; case .pro: 1.35 } }
    /// Warning times (longer when easy).
    var warning: Double { switch self { case .beginner: 1.7; case .easy: 1.3; case .medium: 1; case .hard: 0.8; case .pro: 0.65 } }
    /// How long the shutters stay open (on pro a little more generous than the warnings, else no window fits two doors).
    var doors: Double { switch self { case .beginner: 1.6; case .easy: 1.3; case .medium: 1; case .hard: 0.8; case .pro: 0.74 } }
    /// Height of the openings of passages.
    var opening: Double { switch self { case .beginner: 1.3; case .easy: 1.15; case .medium: 1; case .hard: 0.9; case .pro: 0.85 } }
    var helicopters: Int { switch self { case .beginner: 6; case .easy: 4; case .medium: 3; case .hard: 2; case .pro: 1 } }
}

extension Mission {
    /// The mission as played on a level. Medium returns the data unchanged.
    public func scaled(for level: Difficulty) -> Mission {
        guard level != .medium else { return self }
        var m = self
        let p = level.pressure
        m.timeLimit *= level.time
        m.helicopters = level.helicopters
        m.fuel.burnPerSecond *= p
        m.wind.base *= p
        m.wind.gusts = m.wind.gusts.map { var g = $0; g.strength *= p; return g }
        m.flood.risePerSecond *= p
        if var f = m.fire { f.spreadRate *= p; m.fire = f }
        m.storms = m.storms?.map { var s = $0; s.damage *= p; s.warn *= level.warning; return s }
        m.volleys = m.volleys?.map { var v = $0; v.damage *= p; v.warn *= level.warning; return v }
        m.flows = m.flows?.map { var f = $0; f.speed *= p; f.damagePerSecond *= p; f.warn *= level.warning; if f.kind == "lava" { f.crust = f.crustSeconds * level.warning }; return f }
        m.passages = m.passages?.map { scaledPassage($0, level) }
        // A wave comes at the same share of the time allowed.
        m.waves = m.waves?.map { var w = $0; w.time = $0.time.map { $0 * level.time }; w.delay = $0.delay.map { $0 * level.time }; return w }
        if var i = m.icing { i.rate *= p; m.icing = i }
        if var h = m.heatwave { h.base = min(1, h.base * p); h.pulses = h.pulses.map { var g = $0; g.strength *= p; return g }; m.heatwave = h }
        m.rescuePoints = m.rescuePoints.map { var r = $0; if var h = r.heave { h.amplitude *= min(1.2, p); r.heave = h }; return r }
        m.obstacles = m.obstacles?.map { var o = $0; o.damage = ($0.damage ?? Obstacle.defaultWireDamage) * p; return o }
        m.weather = m.weather?.map { e in
            var w = e
            w.warn *= level.warning
            w.strength = e.strength.map { $0 * p }
            w.density = e.density.map { min(0.9, $0 * p) }
            w.damage = e.damage.map { $0 * p }
            w.strikeWarn = e.strikeWarn.map { $0 * level.warning }
            return w
        }
        return m
    }
}

extension Mission {
    /// Passages on a level: rhythm of the doors, warning time and height of the openings.
    fileprivate func scaledPassage(_ p: Passage, _ level: Difficulty) -> Passage {
        var q = p.variant(level)
        // The variant is applied: the scaled mission carries only its own doors and narrow places.
        q.levels = nil
        let floor = p.floorRef(in: self)
        let room = Passage.heliHeight + Passage.minRoom
        let open = p.roof - floor
        let newOpen = max(room, open * level.opening)
        q.roof = floor + newOpen
        // Narrow places never take more than the room a passage must keep.
        let most = max(0, newOpen - room - 2)
        q.narrows = q.narrows?.map { n in
            var m = n
            if let r = n.rise { m.rise = min(r, most) }
            if let d = n.drop { m.drop = min(d, most) }
            return m
        }
        q.shutters = q.shutters?.map { s in
            var t = s
            let closed = s.period - s.open
            t.open = s.open * level.doors
            // Never so short that the door has no time to close and stay closed (beginner).
            t.period = t.open + max(closed * (2 - level.doors), 2 * s.moveTime + 0.7)
            // The two new levels keep the offset between the doors in step with the longer or shorter cycle.
            if level == .beginner || level == .pro { t.phase = s.phase * t.period / s.period }
            t.warn = s.warn * level.warning
            if let g = s.gap { t.gap = max(Passage.heliHeight + Passage.doorMargin + 4, min(g * level.opening, newOpen)) }
            return t
        }
        return q
    }
}
