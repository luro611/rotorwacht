import Foundation

// Flight feel (Planung 11, Block 1.1a): every number of the "refined" flight behaviour lives here.
// `FlightFeel.classic` is exactly the behaviour of 1.0.0 (a frozen copy in the tests proves it).
// Most of it is only for show (spring of the landing gear, hull shaking in gusts, camera, rotor wash); the
// real changes to the flight are the delay of the horizontal thrust and the cushion of the ground effect.

public enum FlightMode: String, Codable, Sendable, CaseIterable {
    case classic, refined
}

/// How a touchdown is rated (refined flight only).
public enum LandingGrade: Equatable, Sendable {
    case smooth, normal, hard
}

public struct FlightFeel: Equatable, Sendable {
    // Inertia
    /// Seconds the horizontal thrust needs to follow the keys. 0 = instantly (classic).
    public var thrustLag = 0.0
    /// The same for an analog stick.
    public var thrustLagAnalog = 0.0
    /// Natural frequency (1/s) and damping of the tilt as a second-order system. 0 = classic first-order follow.
    public var tiltOmega = 0.0
    public var tiltDamping = 0.75
    public var classicTiltRate = 5.0
    // Ground effect and landing gear
    public var groundEffectHeight = 0.0
    public var groundCushion = 0.0
    public var gearOmega = 0.0
    public var gearDamping = 0.35
    public var gearImpulse = 0.07
    public var smoothSpeed = 0.0
    public var smoothSideSpeed = 15.0
    public var smoothTilt = 0.08
    // Gusts at the hull (display only)
    public var gustWobble = 0.0
    public var gustOmega = 9.0
    public var gustDamping = 0.4
    // Rotor wash
    public var washHeight = 110.0
    public var washSmokeClear = 0.0
    public var thrustWash = false
    // Camera
    public var cameraLookX = 0.55
    public var cameraLookCmd = 0.0
    public var cameraLookMax = Double.infinity
    public var cameraFollowX = 3.5
    public var cameraLookY = 0.0
    public var cameraLookYMax = 0.0
    public var cameraFollowY = 2.5
    public var cameraYOffset = 120.0
    /// Points for a smooth landing at work (0 = no landing rating in points).
    public var landingBonus = 0

    public init() {}

    public static let classic = FlightFeel()

    public static let refined: FlightFeel = {
        var f = FlightFeel()
        f.thrustLag = 0.16
        f.thrustLagAnalog = 0.16
        f.tiltOmega = 7
        f.tiltDamping = 0.75
        f.groundEffectHeight = 170
        f.groundCushion = 0.30
        f.gearOmega = 14
        f.smoothSpeed = 30
        f.gustWobble = 0.07
        f.washSmokeClear = 0.45
        f.thrustWash = true
        f.cameraLookX = 0.75
        f.cameraLookCmd = 60
        f.cameraLookMax = 260
        f.cameraFollowX = 2.2
        f.cameraLookY = 0.35
        f.cameraLookYMax = 70
        f.landingBonus = 10
        return f
    }()

    /// The feel for a setting; without look-ahead the camera keeps the classic numbers.
    public static func of(_ mode: FlightMode, cameraLookAhead: Bool = true) -> FlightFeel {
        guard mode == .refined else { return .classic }
        var f = FlightFeel.refined
        if !cameraLookAhead {
            let c = FlightFeel.classic
            f.cameraLookX = c.cameraLookX; f.cameraLookCmd = c.cameraLookCmd; f.cameraLookMax = c.cameraLookMax
            f.cameraFollowX = c.cameraFollowX; f.cameraLookY = c.cameraLookY; f.cameraLookYMax = c.cameraLookYMax
            f.cameraFollowY = c.cameraFollowY; f.cameraYOffset = c.cameraYOffset
        }
        return f
    }

    /// Delay of the thrust for an input (stick or keys).
    func lag(for input: PilotInput) -> Double { input.axisX != nil ? thrustLagAnalog : thrustLag }
}

/// The player's choice, kept in the user defaults.
public struct FlightSettings: Equatable, Codable, Sendable {
    public var mode: FlightMode = .refined
    public var cameraLookAhead = true
    public init() {}
    public var feel: FlightFeel { .of(mode, cameraLookAhead: cameraLookAhead) }
}

/// Where the camera looks (pure function so that it can be tested; the scene smooths the result).
public enum CameraLook {
    /// Target of the camera centre before the clamping to the world, relative to nothing: absolute x and y.
    public static func target(x: Double, y: Double, vx: Double, vy: Double, cmdX: Double, feel: FlightFeel) -> (x: Double, y: Double) {
        var lookX = vx * feel.cameraLookX
        if feel.cameraLookCmd != 0 { lookX += cmdX * feel.cameraLookCmd }
        if feel.cameraLookMax.isFinite { lookX = min(max(lookX, -feel.cameraLookMax), feel.cameraLookMax) }
        var ty = y + feel.cameraYOffset
        if feel.cameraLookY != 0 { ty += min(max(vy * feel.cameraLookY, -feel.cameraLookYMax), feel.cameraLookYMax) }
        return (x + lookX, ty)
    }
}
