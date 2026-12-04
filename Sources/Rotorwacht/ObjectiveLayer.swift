import SpriteKit
import RotorwachtCore

/// Draws the spots of "land" objectives in world space (Zwischenziele, Planung 11, 1.1d): a flat marker on the ground,
/// a lattice mast with a beacon, and a thin progress bar over the spot while the helicopter works. Only SpriteKit shapes,
/// in the colours of the design language. The rules live in RotorwachtCore (`Objectives.swift`).
final class ObjectiveLayer: SKNode {
    private struct Spot {
        let index: Int
        let root: SKNode
        let beacon: SKShapeNode
        let bar: SKShapeNode
        let barBack: SKShapeNode
        let width: CGFloat
    }
    private var spots: [Spot] = []
    private var clock = 0.0

    private static let accent = SKColor(red: 0.78, green: 0.36, blue: 0.23, alpha: 1)
    private static let accentStrong = SKColor(red: 0.89, green: 0.48, blue: 0.33, alpha: 1)
    private static let steel = SKColor(red: 0.20, green: 0.19, blue: 0.18, alpha: 1)
    private static let soft = SKColor(red: 0.93, green: 0.90, blue: 0.85, alpha: 1)

    init(mission: Mission) {
        super.init()
        zPosition = 3
        for (i, o) in mission.objectiveList.enumerated() where o.isLand {
            guard let x = o.x else { continue }
            let ground = CGFloat(mission.groundHeight(at: x))
            let w = CGFloat(o.spotWidth)
            let root = SKNode()
            root.position = CGPoint(x: x, y: ground)
            addChild(root)

            // Flat marker: a line with a bracket at each end.
            let mark = CGMutablePath()
            mark.move(to: CGPoint(x: -w / 2, y: 2)); mark.addLine(to: CGPoint(x: w / 2, y: 2))
            for s in [-1.0, 1.0] as [CGFloat] {
                mark.move(to: CGPoint(x: s * w / 2, y: 2)); mark.addLine(to: CGPoint(x: s * w / 2, y: 18))
            }
            let line = SKShapeNode(path: mark)
            line.strokeColor = Self.accent; line.lineWidth = 2.5; line.lineCap = .square
            root.addChild(line)

            // Lattice mast at the right end of the spot (so the helicopter stands beside it).
            let mx = w / 2 + 16, mh: CGFloat = 128
            let mast = CGMutablePath()
            mast.move(to: CGPoint(x: mx - 9, y: 0)); mast.addLine(to: CGPoint(x: mx - 2, y: mh))
            mast.move(to: CGPoint(x: mx + 9, y: 0)); mast.addLine(to: CGPoint(x: mx + 2, y: mh))
            let rungs = 7
            for r in 0..<rungs {
                let y0 = CGFloat(r) * mh / CGFloat(rungs), y1 = CGFloat(r + 1) * mh / CGFloat(rungs)
                let k0 = 9 - 7 * y0 / mh, k1 = 9 - 7 * y1 / mh
                mast.move(to: CGPoint(x: mx - k0, y: y0)); mast.addLine(to: CGPoint(x: mx + k1, y: y1))
                mast.move(to: CGPoint(x: mx + k0, y: y0)); mast.addLine(to: CGPoint(x: mx - k1, y: y1))
            }
            // A small dish near the top.
            mast.move(to: CGPoint(x: mx - 14, y: mh - 26)); mast.addLine(to: CGPoint(x: mx + 14, y: mh - 26))
            let m = SKShapeNode(path: mast)
            m.strokeColor = Self.steel; m.lineWidth = 1.6
            root.addChild(m)

            let beacon = SKShapeNode(circleOfRadius: 5)
            beacon.position = CGPoint(x: mx, y: mh + 5)
            beacon.fillColor = Self.accent; beacon.strokeColor = .clear
            root.addChild(beacon)

            let barW: CGFloat = max(80, w)
            let back = SKShapeNode(rect: CGRect(x: -barW / 2, y: 30, width: barW, height: 4))
            back.fillColor = Self.soft.withAlphaComponent(0.8); back.strokeColor = Self.steel.withAlphaComponent(0.5); back.lineWidth = 0.5
            back.isHidden = true
            root.addChild(back)
            let bar = SKShapeNode(rect: CGRect(x: -barW / 2, y: 30, width: barW, height: 4))
            bar.fillColor = Self.accentStrong; bar.strokeColor = .clear
            bar.isHidden = true
            root.addChild(bar)
            spots.append(Spot(index: i, root: root, beacon: beacon, bar: bar, barBack: back, width: barW))
        }
    }
    required init?(coder: NSCoder) { fatalError() }

    func sync(sim: MissionSimulation, dt: Double) {
        clock += dt
        let o = sim.mission.objectiveList
        for s in spots {
            let status = sim.goals.status[s.index]
            switch status {
            case .locked:
                s.root.alpha = 0.45
                s.beacon.alpha = 0.3
            case .active:
                s.root.alpha = 1
                s.beacon.alpha = 0.55 + 0.45 * CGFloat(sin(clock * 5) * 0.5 + 0.5)
            case .done:
                s.root.alpha = 0.85
                s.beacon.alpha = 1
                s.beacon.fillColor = Self.steel
            }
            let p = CGFloat(min(1, sim.goals.progress[s.index] / o[s.index].workSeconds))
            let show = status == .active && p > 0
            s.bar.isHidden = !show
            s.barBack.isHidden = !show
            if show { s.bar.xScale = max(0.001, p); s.bar.position = CGPoint(x: -s.width / 2 * (1 - p), y: 0) }
        }
    }
}
