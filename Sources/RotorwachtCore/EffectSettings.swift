import Foundation

/// Effect level (block 1.1b): how much extra picture the scene draws. Display only, the simulation never reads it.
public enum EffectLevel: String, Codable, Sendable, CaseIterable {
    case high, low
}

/// What each level switches on and how many short-lived sprites the effect layer may hold at once.
public struct EffectBudget: Equatable, Sendable {
    /// Upper limit of living sprites in the effect layer (splashes, steam, foam).
    public var maxNodes: Int
    /// Separate limit for the foam on bridge piers, so that it never uses up the room of splashes and steam.
    public var maxPierNodes: Int
    /// Warm glow around flames and on the helicopter, rising sparks.
    public var fireLight: Bool
    public var sparks: Bool
    /// Soft rotor blur, visible headlight cone at night, lightning light on the helicopter.
    public var softRotor: Bool
    public var headlightBeam: Bool
    public var lightningLight: Bool
    /// Waves that break on bridge piers.
    public var pierWaves: Bool
    /// Waiting people run a few steps towards the helicopter.
    public var runners: Bool
    /// Droplets of a water drop that hits the ground, puffs of steam on flames.
    public var splashDroplets: Int
    public var steamPuffs: Int

    public static let high = EffectBudget(maxNodes: 160, maxPierNodes: 50, fireLight: true, sparks: true, softRotor: true, headlightBeam: true,
                                          lightningLight: true, pierWaves: true, runners: true, splashDroplets: 7, steamPuffs: 4)
    public static let low = EffectBudget(maxNodes: 60, maxPierNodes: 0, fireLight: false, sparks: false, softRotor: false, headlightBeam: false,
                                         lightningLight: false, pierWaves: false, runners: true, splashDroplets: 2, steamPuffs: 1)

    public static func of(_ level: EffectLevel) -> EffectBudget { level == .high ? .high : .low }
}

/// The player's choice, kept in the user defaults. Applies from the next Einsatz.
public struct EffectSettings: Equatable, Codable, Sendable {
    public var level: EffectLevel = .high
    public init() {}
    public var budget: EffectBudget { .of(level) }
}
