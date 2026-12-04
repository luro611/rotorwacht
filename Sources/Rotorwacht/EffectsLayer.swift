import SpriteKit
import RotorwachtCore

/// Short-lived picture effects of block 1.1b in world space: water that splashes or turns to steam where it lands,
/// and foam where waves break on bridge piers. Display only; the simulation is never touched. The number of living
/// sprites is capped by the effect level.
final class EffectsLayer: SKNode {
    private let mission: Mission
    private let budget: EffectBudget
    /// Piers of the bridges: x, top of the pier (underside of the deck).
    private let piers: [(x: CGFloat, roof: CGFloat)]
    private var pierTimer = 0.0
    private var clock = 0.0

    init(mission: Mission, budget: EffectBudget) {
        self.mission = mission
        self.budget = budget
        var list: [(CGFloat, CGFloat)] = []
        for p in mission.passageList where p.isBridge {
            for x in [p.x0 - 6, p.x1 + 6] { list.append((CGFloat(x), CGFloat(p.roof))) }
        }
        piers = list
        super.init()
        zPosition = 11.6
        addChild(pierLayer)
    }
    required init?(coder: NSCoder) { fatalError() }

    /// Foam of the piers lives in its own container with its own limit.
    private let pierLayer = SKNode()
    private var hasRoom: Bool { children.count - 1 < budget.maxNodes }
    private var pierRoom: Bool { pierLayer.children.count < budget.maxPierNodes }

    // MARK: Water that lands

    /// A drop of extinguishing water has landed at `p`: steam over flames, lava and damp ground, droplets elsewhere.
    func dropLanded(at p: CGPoint, burning: Bool) {
        if burning {
            // Steam: pale puffs that rise and spread, a bit larger the more the level allows.
            for _ in 0..<budget.steamPuffs where hasRoom {
                let s = SKSpriteNode(texture: Art.puff())
                let size = CGFloat.random(in: 26...44)
                s.size = CGSize(width: size, height: size)
                s.color = SKColor(red: 0.93, green: 0.95, blue: 0.96, alpha: 1)
                s.colorBlendFactor = 0.6
                s.alpha = 0.5
                s.position = CGPoint(x: p.x + CGFloat.random(in: -14...14), y: p.y + CGFloat.random(in: 0...10))
                addChild(s)
                let rise = CGFloat.random(in: 40...78), dur = Double.random(in: 0.8...1.3)
                s.run(.sequence([
                    .group([.moveBy(x: CGFloat.random(in: -18...18), y: rise, duration: dur),
                            .fadeOut(withDuration: dur), .scale(to: 2.4, duration: dur)]),
                    .removeFromParent()]))
            }
        }
        splash(at: p, count: burning ? max(1, budget.splashDroplets / 3) : budget.splashDroplets, power: burning ? 0.6 : 1)
    }

    /// Droplets that fly up and fall back along a parabola.
    private func splash(at p: CGPoint, count: Int, power: CGFloat) {
        for _ in 0..<count where hasRoom {
            let d = SKSpriteNode(texture: Art.waterDrop(), size: CGSize(width: 4, height: 7))
            d.position = p
            d.zPosition = 0.1
            addChild(d)
            let vx = CGFloat.random(in: -70...70) * power, vy = CGFloat.random(in: 70...150) * power
            let g: CGFloat = 420, dur = 0.55
            d.run(.sequence([
                .customAction(withDuration: dur) { n, t in
                    n.position = CGPoint(x: p.x + vx * t, y: p.y + vy * t - 0.5 * g * t * t)
                    n.zRotation = atan2(vy - g * t, vx) - .pi / 2
                    n.alpha = 1 - t / CGFloat(dur) * 0.6
                },
                .removeFromParent()]))
        }
    }

    // MARK: Waves on piers

    /// Foam where flood or lake water stands against a bridge pier; breaks in rhythm with the swell.
    func syncPiers(sim: MissionSimulation, dt: Double, camX: CGFloat) {
        clock += dt
        guard budget.pierWaves, !piers.isEmpty else { return }
        pierTimer -= dt
        guard pierTimer <= 0 else { return }
        pierTimer = 0.16
        for pier in piers where abs(pier.x - camX) < 760 {
            let x = Double(pier.x)
            let water = CGFloat(mission.waterLevel(from: x - 24, to: x + 24, flood: sim.floodLevel))
            let ground = CGFloat(sim.live.surfaceHeight(at: x))
            guard water > ground + 2, water < pier.roof + 60 else { continue }
            // A wave "hits" now and then; stronger seas hit harder.
            let swell: CGFloat = mission.flood.swell != nil ? 1.6 : 1
            let beat = sin(clock * 1.7 + Double(pier.x) * 0.013)
            guard beat > 0.35 else { continue }
            let over = water > pier.roof - 10     // reaches the deck: spray goes over the road
            let count = Int(Double(over ? 3 : 2) * Double(swell))
            for _ in 0..<count where pierRoom {
                let side: CGFloat = Bool.random() ? 1 : -1
                let s = SKSpriteNode(texture: Art.puff())
                let size = CGFloat.random(in: 14...26) * swell
                s.size = CGSize(width: size, height: size)
                s.alpha = 0.7
                s.position = CGPoint(x: pier.x + side * CGFloat.random(in: 14...24), y: water + 2)
                pierLayer.addChild(s)
                let up = CGFloat.random(in: 14...38) * swell * (over ? 1.6 : 1)
                s.run(.sequence([
                    .group([.moveBy(x: side * CGFloat.random(in: 6...26), y: up, duration: 0.55),
                            .fadeOut(withDuration: 0.55), .scale(to: 1.9, duration: 0.55)]),
                    .removeFromParent()]))
            }
            // Foam collar at the waterline of the pier.
            if pierRoom {
                let collar = SKSpriteNode(texture: Art.rotorHaze(), size: CGSize(width: 70, height: 10))
                collar.alpha = 0.75
                collar.position = CGPoint(x: pier.x, y: water + 1)
                pierLayer.addChild(collar)
                collar.run(.sequence([.group([.scaleX(to: 1.5, duration: 0.5), .fadeOut(withDuration: 0.5)]), .removeFromParent()]))
            }
        }
    }
}
