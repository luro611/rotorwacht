import Foundation

// Zwischenziele und Wellen (Planung 11, Block 1.1d, Punkt 10). Both are optional parts of an Einsatz file:
//
//  - `objectives`: steps of the Einsatz ("first repair the radio mast"). Kinds: "land" (stand on a spot for some
//    seconds) and "evacuate" (everybody of one rescue point is resolved).
//  - `waves`: rescue points whose people are not there yet (`PersonState.pending`) and call for help later, at a
//    time or after an objective.
//
// Everything here is a function of the mission time and the simulation state, so tests and replays repeat exactly.

public struct Objective: Codable, Equatable, Sendable {
    public var id: String
    /// "land" or "evacuate".
    public var kind: String
    /// Short name for the display, e.g. "Funkmast instand setzen".
    public var title: String
    /// land: centre and width of the spot, seconds of standing there.
    public var x: Double? = nil
    public var width: Double? = nil
    public var seconds: Double? = nil
    /// evacuate: id of the rescue point.
    public var point: String? = nil
    /// Becomes active only once this other objective is done.
    public var after: String? = nil
    /// Radio texts when the objective becomes active and when it is done.
    public var start: String? = nil
    public var done: String? = nil
    /// Bonus points for doing it (default `Scoring.objectiveBonus`).
    public var bonus: Int? = nil

    public var isLand: Bool { kind == "land" }
    public var spotWidth: Double { width ?? 140 }
    public var workSeconds: Double { seconds ?? 5 }
    public var bonusPoints: Int { bonus ?? Scoring.objectiveBonus }
    public var startText: String { start ?? "Ziel: \(title)." }
    public var doneText: String { done ?? "\(title): erledigt." }
}

public struct Wave: Codable, Equatable, Sendable {
    public var id: String
    /// Ids of rescue points whose people call for help with this wave.
    public var points: [String]
    /// Seconds after the start of the Einsatz, or …
    public var time: Double? = nil
    /// … after this objective is done, plus `delay` seconds.
    public var after: String? = nil
    public var delay: Double? = nil
    /// Radio text.
    public var text: String? = nil

    public var callText: String { text ?? "Neue Meldung eingegangen." }
}

public enum ObjectiveStatus: Equatable, Sendable { case locked, active, done }

/// Runtime state of the objectives and waves of one run.
public struct GoalState: Equatable, Sendable {
    public var status: [ObjectiveStatus]
    /// Seconds of work done (land objectives).
    public var progress: [Double]
    public var doneAt: [Double?]
    public var waveCalled: [Bool]

    init(mission: Mission) {
        status = Array(repeating: .locked, count: mission.objectiveList.count)
        progress = Array(repeating: 0, count: mission.objectiveList.count)
        doneAt = Array(repeating: nil, count: mission.objectiveList.count)
        waveCalled = Array(repeating: false, count: mission.waveList.count)
    }
}

extension Mission {
    public var objectiveList: [Objective] { objectives ?? [] }
    public var waveList: [Wave] { waves ?? [] }

    /// Ids of rescue points whose people are held back by a wave.
    var heldBackPoints: Set<String> { Set(waveList.flatMap(\.points)) }

    /// The Einsatz without the steps and waves: as played in endless mode and in practice (the people are all there from the start).
    public func withoutGoals() -> Mission {
        var m = self
        m.objectives = nil
        m.waves = nil
        return m
    }

    func validateObjectives(_ fail: (String) throws -> Never) throws {
        let ids = objectiveList.map(\.id)
        if Set(ids).count != ids.count { try fail("Ziele: Kennungen doppelt") }
        for o in objectiveList {
            guard ["land", "evacuate"].contains(o.kind) else { try fail("Ziel \(o.id): Art \(o.kind) unbekannt") }
            if let a = o.after {
                if a == o.id || !ids.contains(a) { try fail("Ziel \(o.id): after \(a) unbekannt") }
            }
            if o.kind == "land" {
                guard let x = o.x, x >= 0, x <= world.width else { try fail("Ziel \(o.id): Ort fehlt oder liegt außerhalb der Welt") }
                if o.spotWidth <= 0 || o.spotWidth > 400 { try fail("Ziel \(o.id): Breite unzulässig") }
                if o.workSeconds < 1 || o.workSeconds > 20 { try fail("Ziel \(o.id): seconds muss zwischen 1 und 20 liegen") }
                let lo = x - o.spotWidth / 2, hi = x + o.spotWidth / 2
                var low = Double.infinity, high = -Double.infinity
                for i in 0...8 {
                    let h = groundHeight(at: lo + (hi - lo) * Double(i) / 8)
                    low = min(low, h); high = max(high, h)
                }
                if high - low > 6 { try fail("Ziel \(o.id): Gelände ist dort nicht eben") }
                if low < highestWater + 20 { try fail("Ziel \(o.id): liegt zu tief (Wasser)") }
            } else {
                guard let p = o.point, rescuePoints.contains(where: { $0.id == p }) else { try fail("Ziel \(o.id): Rettungspunkt fehlt oder ist unbekannt") }
            }
            if o.bonusPoints < 0 { try fail("Ziel \(o.id): Bonus unzulässig") }
        }
        // No cycle among the prerequisites.
        for o in objectiveList {
            var seen: Set<String> = [o.id]
            var cur = o.after
            while let c = cur {
                if !seen.insert(c).inserted { try fail("Ziel \(o.id): Kreis in after") }
                cur = objectiveList.first { $0.id == c }?.after
            }
        }
        // Dead end: an objective that waits for its own point, held back by a wave that waits for this very objective.
        for w in waveList {
            guard let a = w.after else { continue }
            var chain: Set<String> = [a]
            var cur = objectiveList.first { $0.id == a }?.after
            while let c = cur, chain.insert(c).inserted { cur = objectiveList.first { $0.id == c }?.after }
            for o in objectiveList where o.kind == "evacuate" && chain.contains(o.id) {
                if let p = o.point, w.points.contains(p) { try fail("Welle \(w.id): Sackgasse, Ziel \(o.id) wartet auf einen Punkt, den die Welle erst ruft") }
            }
        }
        var held: Set<String> = []
        let waveIDs = waveList.map(\.id)
        if Set(waveIDs).count != waveIDs.count { try fail("Wellen: Kennungen doppelt") }
        for w in waveList {
            if w.points.isEmpty { try fail("Welle \(w.id): keine Punkte") }
            for p in w.points {
                if !rescuePoints.contains(where: { $0.id == p }) { try fail("Welle \(w.id): Rettungspunkt \(p) unbekannt") }
                if !held.insert(p).inserted { try fail("Welle \(w.id): Rettungspunkt \(p) steht in mehreren Wellen") }
            }
            if (w.time == nil) == (w.after == nil) { try fail("Welle \(w.id): genau eines von time und after angeben") }
            if let t = w.time, t < 0 || t > timeLimit * 0.45 { try fail("Welle \(w.id): time muss zwischen 0 und 45 % der Zeit liegen") }
            if let a = w.after {
                if !ids.contains(a) { try fail("Welle \(w.id): after \(a) unbekannt") }
                if (w.delay ?? 0) < 0 { try fail("Welle \(w.id): delay unzulässig") }
            }
        }
    }
}

// MARK: - Simulation

extension MissionSimulation {
    /// The active land objective the helicopter stands on, if any (the pilot stays while it works).
    public var objectiveWorking: Int? {
        guard case .flying = phase else { return nil }
        for (i, o) in mission.objectiveList.enumerated() where o.isLand && goals.status[i] == .active {
            if standsOn(o) { return i }
        }
        return nil
    }

    private func standsOn(_ o: Objective) -> Bool {
        heli.onGround && !heli.inWater && abs(heli.vx) < 1 && abs(heli.x - (o.x ?? -10_000)) <= o.spotWidth / 2
    }

    /// Next active land objective that is not done (for the pilot and the display).
    public var activeLandObjective: Int? {
        mission.objectiveList.indices.first { mission.objectiveList[$0].isLand && goals.status[$0] == .active }
    }

    /// People still held back by a wave.
    public var pendingCount: Int { people.filter { $0.state == .pending }.count }

    mutating func stepGoals(dt: Double, _ events: inout [SimEvent]) {
        let objectives = mission.objectiveList
        guard !objectives.isEmpty || !mission.waveList.isEmpty else { return }
        // Objectives become active (the ones without a prerequisite at once).
        for (i, o) in objectives.enumerated() where goals.status[i] == .locked {
            let ready = o.after.flatMap { a in objectives.firstIndex { $0.id == a } }.map { goals.status[$0] == .done } ?? true
            if ready {
                goals.status[i] = .active
                events.append(.objectiveStarted(index: i, text: o.startText))
            }
        }
        // Work on the active ones.
        for (i, o) in objectives.enumerated() where goals.status[i] == .active {
            if o.isLand {
                let alive: Bool = { if case .flying = phase { return true } else { return false } }()
                if alive, standsOn(o) { goals.progress[i] += dt } else { goals.progress[i] = max(0, goals.progress[i] - dt * 0.5) }
                if goals.progress[i] >= o.workSeconds { completeObjective(i, points: o.bonusPoints, &events) }
            } else if let pid = o.point, let pi = mission.rescuePoints.firstIndex(where: { $0.id == pid }) {
                let open = people.contains { $0.pointIndex == pi && [.pending, .waiting, .boarding, .hoisting, .aboard, .leaving].contains($0.state) }
                if !open {
                    let allSaved = people.filter { $0.pointIndex == pi }.allSatisfy { $0.state == .rescued }
                    completeObjective(i, points: allSaved ? o.bonusPoints : 0, &events)
                }
            }
        }
        // Waves call for help.
        for (wi, w) in mission.waveList.enumerated() where !goals.waveCalled[wi] {
            var due = false
            if let t = w.time { due = time >= t }
            else if let a = w.after, let oi = objectives.firstIndex(where: { $0.id == a }), let at = goals.doneAt[oi] {
                due = time >= at + (w.delay ?? 0)
            }
            guard due else { continue }
            goals.waveCalled[wi] = true
            for pid in w.points {
                guard let pi = mission.rescuePoints.firstIndex(where: { $0.id == pid }) else { continue }
                for i in people.indices where people[i].pointIndex == pi && people[i].state == .pending { people[i].state = .waiting }
            }
            events.append(.waveCalled(index: wi, text: w.callText))
        }
    }

    private mutating func completeObjective(_ i: Int, points: Int, _ events: inout [SimEvent]) {
        goals.status[i] = .done
        goals.doneAt[i] = time
        tally.objectiveBonus += points
        events.append(.objectiveDone(index: i, text: mission.objectiveList[i].doneText, points: points))
    }
}
