import Foundation

// Rang (Planung 11, Block 1.1d, Punkt 12): nine ranks from Anwärter to Einsatzleiter, derived from the stars in
// `PlayerProgress`. Nothing is stored: the rank is always computed from the records, so there is no new file format
// and no migration. Endless runs and practice do not count.

public enum Rank: Int, CaseIterable, Sendable, Comparable {
    case anwaerter, helfer, retter, rettungsflieger, bergungsflieger, staffelflieger, staffelfuehrer, rettungsmeister, einsatzleiter

    public static func < (a: Rank, b: Rank) -> Bool { a.rawValue < b.rawValue }

    public var label: String {
        switch self {
        case .anwaerter: tr("Anwärter")
        case .helfer: tr("Helfer")
        case .retter: tr("Retter")
        case .rettungsflieger: tr("Rettungsflieger")
        case .bergungsflieger: tr("Bergungsflieger")
        case .staffelflieger: tr("Staffelflieger")
        case .staffelfuehrer: tr("Staffelführer")
        case .rettungsmeister: tr("Rettungsmeister")
        case .einsatzleiter: tr("Einsatzleiter")
        }
    }

    /// Rank points from which the rank is held.
    public var threshold: Int { Self.thresholds[rawValue] }
    public static let thresholds = [0, 4, 12, 24, 40, 62, 90, 130, 230]

    /// The rank held with that many points.
    public static func of(points: Int) -> Rank {
        allCases.last { points >= $0.threshold } ?? .anwaerter
    }

    public var next: Rank? { Rank(rawValue: rawValue + 1) }
}

/// Where the player stands: rank, points, and what is missing for the next one.
public struct RankStanding: Equatable, Sendable {
    public var rank: Rank
    public var points: Int
    public var next: Rank?
    /// Points still missing for `next` (0 at the top).
    public var missing: Int
    /// Share of the way from this rank to the next, 0...1 (1 at the top).
    public var fraction: Double

    public init(points: Int) {
        let r = Rank.of(points: points)
        rank = r
        self.points = points
        next = r.next
        if let n = r.next {
            missing = max(0, n.threshold - points)
            fraction = Double(points - r.threshold) / Double(n.threshold - r.threshold)
        } else {
            missing = 0
            fraction = 1
        }
    }
}

extension Difficulty {
    /// Weight of a level in the rank points: a star on Profi counts five times a star on Anfänger.
    public var rankWeight: Int { rank + 1 }
}

extension PlayerProgress {
    /// Highest possible rank points with the shipped Einsätze: stars (3) × weights (1+2+3+4+5) × number of Einsätze.
    public static func maxRankPoints(missions: Int) -> Int { 3 * 15 * missions }

    /// Sum over all records of stars × weight of the level. Only Einsätze that still exist count.
    public func rankPoints(missions: [String] = MissionLibrary.all) -> Int {
        var sum = 0
        for id in missions {
            for level in Difficulty.allCases { sum += (best(id, level)?.stars ?? 0) * level.rankWeight }
        }
        return sum
    }

    public func standing(missions: [String] = MissionLibrary.all) -> RankStanding { RankStanding(points: rankPoints(missions: missions)) }
    public var rank: Rank { standing().rank }
}
