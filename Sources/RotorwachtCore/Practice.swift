import Foundation

/// Practice mode: a short course per hazard, built from the existing Einsatz files. No score, no list entry,
/// no progress; unlimited helicopters, after a loss the next one stands at the start of the course at once.
public struct PracticeCourse: Equatable, Sendable {
    public var id: String
    public var title: String
    public var hint: String
    /// Einsatz file the course is built from.
    public var missionID: String
    /// Where the helicopter starts and restarts (world x).
    public var startX: Double
}

public enum Practice {
    public static var courses: [PracticeCourse] { [
        PracticeCourse(id: "unterfuehrung", title: tr("Brücke unterfliegen"), hint: tr("Unten durch gibt Bonuspunkte, die Decke nicht berühren."), missionID: "altstadt", startX: 6350),
        PracticeCourse(id: "tunnel", title: tr("Tunnel mit Shuttern"), hint: tr("Gelb warnt, Rot ist zu. Im Tor steckenbleiben verliert den Hubschrauber."), missionID: "vulkan", startX: 6900),
        PracticeCourse(id: "galerie", title: tr("Lawinengalerie"), hint: tr("Shutter im Wind, dazu Lawinen vor dem Tunnel."), missionID: "gebirge", startX: 6800),
        PracticeCourse(id: "bruecke", title: tr("Brücke über der Flut"), hint: tr("Die Flut verengt die Öffnung. Drüber geht immer."), missionID: "hochwasser", startX: 4300),
        PracticeCourse(id: "blitze", title: tr("Blitze"), hint: tr("Roter Strahl, dann zur Seite fliegen."), missionID: "kueste", startX: 3000),
        PracticeCourse(id: "salven", title: tr("Trümmer und Nachbeben"), hint: tr("Trümmer fallen, Plätze werden gesperrt."), missionID: "altstadt", startX: 2300),
        PracticeCourse(id: "lava", title: tr("Lava und Lavabrocken"), hint: tr("Gestrichelte Bahnen zeigen die Brocken. Wasser lässt die Lava erstarren."), missionID: "vulkan", startX: 4400),
        PracticeCourse(id: "lawine", title: tr("Lawinen und Seilwinde"), hint: tr("Schwebe ruhig über dem Vorsprung, das Seil zieht hoch."), missionID: "gebirge", startX: 3700),
        PracticeCourse(id: "flutwelle", title: tr("Flutwelle und Brücken"), hint: tr("Die Welle kommt von hinten. Die Brücken kannst du über- oder unterfliegen."), missionID: "staudamm", startX: 2800),
        PracticeCourse(id: "eis", title: tr("Vereisung"), hint: tr("Eis macht träge, an der Straßenmeisterei taut es ab."), missionID: "pass", startX: 3300),
        PracticeCourse(id: "sandsturm", title: tr("Sandsturm"), hint: tr("Wenig Sicht, starker Wind: ruhig und hoch fliegen."), missionID: "wueste", startX: 4800),
        PracticeCourse(id: "felssturz", title: tr("Felssturz"), hint: tr("Rote Warnzeichen zeigen die Brocken, gesperrte Plätze sind kurz tabu."), missionID: "steinbruch", startX: 1000),
        PracticeCourse(id: "deck", title: tr("Schwankende Decks"), hint: tr("Sanft aufsetzen, der Hubschrauber fährt mit der Fläche."), missionID: "bohrinsel", startX: 6500),
        PracticeCourse(id: "feuer", title: tr("Löschen"), hint: tr("Tank über dem See füllen, Leertaste wirft Wasser ab."), missionID: "waldbrand", startX: 600),
    ] }

    public static func course(_ id: String) -> PracticeCourse? { courses.first { $0.id == id } }
}

extension Mission {
    public var isPractice: Bool { practice ?? false }

    /// Gentler hazards: longer open and warning times, fewer and slower strikes, flood and flows slower, less wind,
    /// fog, ice, heat and sway.
    public func slowed() -> Mission {
        var m = self
        m.flood.risePerSecond *= 0.5
        m.storms = m.storms?.map { var s = $0; s.interval *= 1.5; s.warn *= 1.6; s.damage *= 0.7; return s }
        m.volleys = m.volleys?.map { var v = $0; v.interval *= 1.5; v.warn *= 1.6; v.damage *= 0.7; return v }
        m.flows = m.flows?.map { var f = $0; f.speed *= 0.6; f.warn *= 1.6; f.damagePerSecond *= 0.7; return f }
        if var i = m.icing { i.rate *= 0.5; i.thaw *= 1.5; m.icing = i }
        if var h = m.heatwave { h.base *= 0.6; h.pulses = h.pulses.map { var g = $0; g.strength *= 0.6; return g }; m.heatwave = h }
        m.rescuePoints = m.rescuePoints.map { var r = $0; if var h = r.heave { h.amplitude *= 0.5; h.period *= 1.4; r.heave = h }; return r }
        m.wind.base *= 0.7
        m.wind.gusts = m.wind.gusts.map { var g = $0; g.strength *= 0.7; return g }
        m.weather = m.weather?.map { e in
            var w = e
            w.warn *= 1.6
            w.strength = e.strength.map { $0 * 0.6 }
            w.density = e.density.map { $0 * 0.7 }
            w.damage = e.damage.map { $0 * 0.7 }
            return w
        }
        m.passages = m.passages?.map { p in
            var q = p
            q.shutters = p.shutters?.map { s in
                var t = s
                let closed = s.period - s.open
                t.open = s.open * 1.5
                t.period = t.open + closed
                t.warn = s.warn * 1.6
                return t
            }
            return q
        }
        return m
    }

    /// The Einsatz as a practice course on a level: no time limit, no fuel burn, restart at the course start.
    public func practiced(course: PracticeCourse, level: Difficulty, slow: Bool) -> Mission {
        var m = scaled(for: level).withoutGoals()
        if slow { m = m.slowed() }
        m.practice = true
        m.startX = course.startX
        m.timeLimit = 100_000
        m.fuel.burnPerSecond = 0
        m.helicopters = 1
        return m
    }
}
