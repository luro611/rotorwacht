import Foundation

// Tageszeit und Wetter je Durchlauf (Planung 11, Block 1.1d, Punkt 11).
//
// An Einsatz file may carry `variation`: the limits within which each run draws its time of day, precipitation, a fog
// bank and an extra gust. The draw is a pure function of the seed (`Mission.drawn(seed:)`): the same seed gives the same
// Einsatz on every machine, seed 0 and Einsätze without the field give the Einsatz as written.
// The draw is applied to the data of the Einsatz *before* `scaled(for:)`, so the levels scale it like all other weather.

public struct VariationSpec: Codable, Equatable, Sendable {
    /// Allowed times of day: "day" (the sky of the Einsatz, "dusk" where it was night) and "night".
    public var skies: [String]
    /// Allowed precipitation: "keep" (as written), "none", "rain". Nil = keep.
    public var precipitations: [String]? = nil
    /// Strongest extra fog bank (share of the view lost, 0 = none, at most 0.5).
    public var fogMax: Double? = nil
    /// Strongest extra gust (acceleration, 0 = none, at most 40).
    public var gustMax: Double? = nil

    public init(skies: [String], precipitations: [String]? = nil, fogMax: Double? = nil, gustMax: Double? = nil) {
        self.skies = skies; self.precipitations = precipitations; self.fogMax = fogMax; self.gustMax = gustMax
    }

    public static let knownSkies = ["day", "night"]
    public static let knownPrecipitations = ["keep", "none", "rain"]
    public static let fogLimit = 0.5
    public static let gustLimit = 40.0
}

/// What a run drew, for the display and the Bestenliste. `label` is empty for an Einsatz as written.
public struct RunLook: Equatable, Sendable {
    public var night = false
    public var rain = false
    public var fog = false
    public var gust = false
    public var varied = false

    public static let asWritten = RunLook()

    public init(night: Bool = false, rain: Bool = false, fog: Bool = false, gust: Bool = false, varied: Bool = false) {
        self.night = night; self.rain = rain; self.fog = fog; self.gust = gust; self.varied = varied
    }

    /// "Nacht, Regen" etc.; empty when nothing was drawn.
    public var label: String {
        guard varied else { return "" }
        var parts = [night ? tr("Nacht") : tr("Tag")]
        if rain { parts.append(tr("Regen")) }
        if fog { parts.append(tr("Nebel")) }
        if gust { parts.append(tr("Böen")) }
        return parts.joined(separator: ", ")
    }

    /// A label stored in the high-score list (written in whichever language was active then) shown in the current one.
    public static func localized(_ stored: String) -> String {
        let reverse = Dictionary(L10n.english.map { ($0.value, $0.key) }, uniquingKeysWith: { a, _ in a })
        return stored.components(separatedBy: ", ").map { part in
            let de = L10n.english[part] != nil ? part : (reverse[part] ?? part)
            return ["Nacht", "Tag", "Regen", "Nebel", "Böen"].contains(de) ? tr(de) : part
        }.joined(separator: ", ")
    }
}

extension Mission {
    /// The Einsatz as drawn for a run. Pure and deterministic. Without `variation` or with seed 0: unchanged.
    public func drawn(seed: UInt64) -> (mission: Mission, look: RunLook) {
        guard let v = variation, seed != 0 else { return (self, .asWritten) }
        var rng = SeededRandom(seed: seed ^ 0xD1CE_5EED_0000_0001)
        // The same numbers are drawn in every case, so that one choice never shifts the others.
        let skyDraw = rng.int(0...max(0, v.skies.count - 1))
        let rainDraw = rng.int(0...max(0, (v.precipitations ?? ["keep"]).count - 1))
        let fogChance = rng.unit(), fogStart = rng.double(0.15...0.45), fogLength = rng.double(30...50), fogDensity = rng.unit()
        let gustChance = rng.unit(), gustStart = rng.double(0.2...0.6), gustSign = rng.unit(), gustPower = rng.unit()

        var m = self
        var look = RunLook()
        look.varied = true
        var a = m.atmosphere ?? AtmosphereSpec(sky: "dusk", precipitation: nil, ash: nil)

        let sky = v.skies.isEmpty ? "day" : v.skies[skyDraw]
        if sky == "night" { a.sky = "night" } else if a.sky == "night" { a.sky = "dusk" }
        look.night = a.sky == "night"

        switch (v.precipitations ?? ["keep"])[rainDraw] {
        case "rain": a.precipitation = "rain"
        case "none": a.precipitation = nil
        default: break
        }
        look.rain = a.precipitation == "rain"
        m.atmosphere = a

        var events = m.weatherList
        if let fogMax = v.fogMax, fogMax > 0, fogChance < 0.4 {
            let lo = min(0.25, fogMax)
            events.append(WeatherEvent(kind: "fog", start: (fogStart * timeLimit).rounded(), duration: fogLength.rounded(), warn: 8,
                                       density: lo + (fogMax - lo) * fogDensity))
            look.fog = true
        }
        if let gustMax = v.gustMax, gustMax > 0, gustChance < 0.5 {
            let power = gustMax * (0.5 + 0.5 * gustPower)
            events.append(WeatherEvent(kind: "gust", start: (gustStart * timeLimit).rounded(), duration: 7, warn: 6,
                                       strength: (gustSign < 0.5 ? -1 : 1) * power))
            look.gust = true
        }
        m.weather = events.isEmpty ? nil : events
        return (m, look)
    }

    func validateVariation(_ fail: (String) throws -> Never) throws {
        guard let v = variation else { return }
        if v.skies.isEmpty || !v.skies.allSatisfy(VariationSpec.knownSkies.contains) { try fail("variation: skies leer oder unbekannt") }
        if let p = v.precipitations, p.isEmpty || !p.allSatisfy(VariationSpec.knownPrecipitations.contains) { try fail("variation: precipitations leer oder unbekannt") }
        if let f = v.fogMax, f < 0 || f > VariationSpec.fogLimit { try fail("variation: fogMax muss zwischen 0 und \(VariationSpec.fogLimit) liegen") }
        if let g = v.gustMax, g < 0 || g > VariationSpec.gustLimit { try fail("variation: gustMax muss zwischen 0 und \(VariationSpec.gustLimit) liegen") }
    }
}
