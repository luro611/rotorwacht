import Foundation

/// The texts of an Einsatz in another language: `Missions/en/<id>.json`. The German texts stay in the main file
/// (source language); what the overlay lacks stays German. Keys of the maps are the ids of the data.
public struct MissionTexts: Codable, Equatable, Sendable {
    public var title: String? = nil
    public var tagline: String? = nil
    public var summary: String? = nil
    public var briefing: String? = nil
    /// Names of the lakes, in the order of the data.
    public var lakes: [String]? = nil
    /// Names of the outposts, in the order of the data.
    public var outposts: [String]? = nil
    /// Rescue point id → name.
    public var rescuePoints: [String: String]? = nil
    /// Objective id → texts.
    public var objectives: [String: ObjectiveTexts]? = nil
    /// Wave id → radio text.
    public var waves: [String: String]? = nil

    public struct ObjectiveTexts: Codable, Equatable, Sendable {
        public var title: String? = nil
        public var start: String? = nil
        public var done: String? = nil
    }
}

extension Mission {
    /// The Einsatz with the texts of the overlay put in.
    public func applying(_ t: MissionTexts) -> Mission {
        var m = self
        if let v = t.title { m.title = v }
        if let v = t.tagline { m.tagline = v }
        if let v = t.summary { m.summary = v }
        if let v = t.briefing { m.briefing = v }
        if let names = t.lakes, var l = m.lakes { for i in l.indices where i < names.count { l[i].name = names[i] }; m.lakes = l }
        if let names = t.outposts, var o = m.outposts { for i in o.indices where i < names.count { o[i].name = names[i] }; m.outposts = o }
        if let n = t.rescuePoints { for i in m.rescuePoints.indices { if let v = n[m.rescuePoints[i].id] { m.rescuePoints[i].name = v } } }
        if let o = t.objectives, var list = m.objectives {
            for i in list.indices {
                guard let x = o[list[i].id] else { continue }
                if let v = x.title { list[i].title = v }
                if let v = x.start { list[i].start = v }
                if let v = x.done { list[i].done = v }
            }
            m.objectives = list
        }
        if let w = t.waves, var list = m.waves { for i in list.indices { if let v = w[list[i].id] { list[i].text = v } }; m.waves = list }
        return m
    }
}

/// English and German wording of the texts an Einsatz sends to the radio, found by either wording.
public struct RadioTexts: Sendable {
    var pairs: [String: (en: String, de: String)] = [:]

    public init() {}

    mutating func add(_ de: String?, _ en: String?) {
        guard let de, let en else { return }
        pairs[de] = (en, de); pairs[en] = (en, de)
    }

    /// Both wordings of a text from the data; a text that is not known stands for both.
    public func pair(_ text: String) -> (en: String, de: String) { pairs[text] ?? (text, text) }
}

extension MissionLibrary {
    /// The overlay of an Einsatz in a language, if there is one.
    public static func texts(_ id: String, language: Language) -> MissionTexts? {
        guard language != .de else { return nil }
        var candidates: [URL?] = [Bundle.main.url(forResource: id, withExtension: "json", subdirectory: "Missions/\(language.rawValue)")]
        candidates.append(URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("Missions/\(language.rawValue)/\(id).json"))
        for case let url? in candidates where FileManager.default.fileExists(atPath: url.path) {
            return try? JSONDecoder().decode(MissionTexts.self, from: Data(contentsOf: url))
        }
        return nil
    }

    /// The radio texts of an Einsatz in both languages (objectives and waves).
    public static func radioTexts(_ id: String) -> RadioTexts {
        var r = RadioTexts()
        guard let de = try? load(id, language: .de) else { return r }
        let en = (try? load(id, language: .en)) ?? de
        for (a, b) in zip(de.objectiveList, en.objectiveList) { r.add(a.start, b.start); r.add(a.done, b.done) }
        for (a, b) in zip(de.waveList, en.waveList) { r.add(a.text, b.text) }
        return r
    }
}
