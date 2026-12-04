import SpriteKit

/// Textures of block 1.1b (drawn from code, additive light mostly).
extension Art {
    /// Warm glow of flames: round, orange to red, soft edge. Shown additive.
    private static let cached_fireGlow: SKTexture = make_fireGlow()
    static func fireGlow() -> SKTexture { cached_fireGlow }
    private static func make_fireGlow() -> SKTexture {
        texture(CGSize(width: 128, height: 128)) { ctx in
            let g = gradient([(0, 0xffb050, 0.85), (0.35, 0xff7a30, 0.42), (1, 0xff5a20, 0)])
            ctx.drawRadialGradient(g, startCenter: CGPoint(x: 64, y: 64), startRadius: 0, endCenter: CGPoint(x: 64, y: 64), endRadius: 64, options: [])
        }
    }

    /// Soft flat ellipse: the blur of the rotor disc.
    private static let cached_rotorHaze: SKTexture = make_rotorHaze()
    static func rotorHaze() -> SKTexture { cached_rotorHaze }
    private static func make_rotorHaze() -> SKTexture {
        texture(CGSize(width: 128, height: 32)) { ctx in
            ctx.saveGState()
            ctx.translateBy(x: 64, y: 16)
            ctx.scaleBy(x: 1, y: 0.25)
            let g = gradient([(0, 0xf4f4ee, 0.55), (0.6, 0xe4e6e0, 0.3), (1, 0xe4e6e0, 0)])
            ctx.drawRadialGradient(g, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 64, options: [])
            ctx.restoreGState()
        }
    }

    /// Visible light cone of the headlight in the dark; same geometry as `nightCone` (800 x 800, cone to +x, 38 degrees, reach 195).
    private static let cached_lightBeam: SKTexture = make_lightBeam()
    static func lightBeam() -> SKTexture { cached_lightBeam }
    private static func make_lightBeam() -> SKTexture {
        let s: CGFloat = 800
        return texture(CGSize(width: s, height: s)) { ctx in
            let center = CGPoint(x: s / 2, y: s / 2)
            ctx.saveGState()
            let half: CGFloat = 0.30
            let path = CGMutablePath()
            path.move(to: center)
            path.addArc(center: center, radius: 190, startAngle: -half, endAngle: half, clockwise: false)
            path.closeSubpath()
            ctx.addPath(path); ctx.clip()
            let g = gradient([(0, 0xfff2d0, 0.5), (0.5, 0xffe9c0, 0.2), (1, 0xffe9c0, 0)])
            ctx.drawRadialGradient(g, startCenter: center, startRadius: 4, endCenter: center, endRadius: 190, options: [])
            ctx.restoreGState()
        }
    }
}
