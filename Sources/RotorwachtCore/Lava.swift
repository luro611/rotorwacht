import Foundation

// Lava can be put out with water (since 1.0, docs/planung/10 Erster fertiger Stand 1.0.md): drops that strike a lava
// stream soak the stretch they hit; a soaked cell turns into a solid crust for `Flow.crustSeconds`. On a crust one can
// fly low and land, an outpost under it fuels again. Afterwards the lava underneath is hot again. The front of the
// stream is not held up, and people it reaches are lost as before.

/// State of one stretch (`LavaCrust.cellWidth` wide) of the ground under lava.
public struct LavaCell: Equatable, Sendable {
    /// Water collected, 0...1; at 1 the surface is solid.
    public var soak = 0.0
    /// Time until which the crust holds (0: still liquid).
    public var until = 0.0
}

public enum LavaCrust {
    public static let cellWidth = 40.0
    /// Reach of one drop and how much it soaks the cell right under it.
    public static let radius = 72.0
    public static let soakPerDrop = 0.3
    public static let defaultSeconds = 45.0
    public static func index(of x: Double) -> Int { Int((x / cellWidth).rounded(.down)) }
    public static func center(of i: Int) -> Double { (Double(i) + 0.5) * cellWidth }
}

extension Flow {
    /// Seconds a crust made by water holds.
    public var crustSeconds: Double { crust ?? LavaCrust.defaultSeconds }
}

extension MissionSimulation {
    /// Seconds the crust at `x` still holds, 0 where the ground is not crusted.
    public func crustLeft(at x: Double) -> Double {
        max(0, (hz.lava[LavaCrust.index(of: x)]?.until ?? 0) - time)
    }

    /// Whether a lava stream covers `x` right now (crusted or not).
    public func lavaIndex(at x: Double) -> Int? {
        mission.flowList.indices.first { i in
            guard mission.flowList[i].kind == "lava", let s = hz.flows[i].span else { return false }
            return x >= s.lo && x <= s.hi
        }
    }

    /// Liquid lava at `x`: covered and not crusted.
    public func hotLava(at x: Double) -> Bool { lavaIndex(at: x) != nil && crustLeft(at: x) <= 0 }

    /// Whether any part of the stretch is liquid lava.
    public func hotLava(from x0: Double, to x1: Double) -> Bool {
        stride(from: x0, through: x1, by: 10).contains { hotLava(at: $0) } || hotLava(at: x1)
    }

    /// Outpost under the helicopter can only fuel when it is not under liquid lava.
    public func outpostIsCovered(_ index: Int) -> Bool {
        let o = mission.outpostList[index]
        return hotLava(from: o.x - o.width / 2, to: o.x + o.width / 2)
    }

    /// A drop struck the ground at `x`. Returns true if it hit lava.
    @discardableResult
    mutating func soakLava(at x: Double, _ events: inout [SimEvent]) -> Bool {
        guard let fi = lavaIndex(at: x) else { return false }
        let seconds = mission.flowList[fi].crustSeconds
        for i in LavaCrust.index(of: x - LavaCrust.radius)...LavaCrust.index(of: x + LavaCrust.radius) {
            let c = LavaCrust.center(of: i)
            let d = abs(c - x)
            guard d <= LavaCrust.radius, lavaIndex(at: c) == fi else { continue }
            var cell = hz.lava[i] ?? LavaCell()
            // A crust that has melted starts again from nothing.
            if cell.until > 0, cell.until <= time { cell = LavaCell() }
            cell.soak = min(1, cell.soak + LavaCrust.soakPerDrop * max(0.35, 1 - d / LavaCrust.radius))
            if cell.soak >= 1 {
                if cell.until <= time, !hz.lavaSaid {
                    hz.lavaSaid = true
                    events.append(.lavaCooled(flowIndex: fi))
                }
                cell.until = time + seconds
            }
            hz.lava[i] = cell
        }
        return true
    }
}
