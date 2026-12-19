import Foundation

// Two languages: Deutsch (source language of all texts in code) and English.
// Design: docs/planung/14 Zweisprachig 1.4.md.
//
// Rule: every user-visible text in code is written in German as `tr("Deutscher Text")`. For English, `tr` looks the
// German text up in `L10n.english`. Texts with numbers or names use a format: `tr("%d an Bord.", n)` (`%d`, `%@`,
// `%.1f`); the key itself never contains an interpolation `\(...)`. A missing English entry falls back to German and
// is caught by `L10nTests`.

public enum Language: String, CaseIterable, Codable, Sendable {
    case de, en
    public var label: String { self == .de ? "Deutsch" : "English" }
}

/// The user's choice: follow the system or fix one language.
public enum LanguageChoice: String, CaseIterable, Codable, Sendable {
    case system, de, en

    public var resolved: Language {
        switch self {
        case .de: .de
        case .en: .en
        case .system: Self.systemLanguage
        }
    }

    /// German if the first preferred language of the system is German, else English.
    public static var systemLanguage: Language {
        (Locale.preferredLanguages.first ?? "en").lowercased().hasPrefix("de") ? .de : .en
    }
}

public enum L10n {
    private static let lock = NSLock()
    private static var current: Language = .de

    /// The language of all texts from now on. Set by the app at start and on a change of the setting.
    public static var language: Language {
        get { lock.lock(); defer { lock.unlock() }; return current }
        set { lock.lock(); current = newValue; lock.unlock() }
    }

    /// German text → English text. Filled from the tables in `L10nTables`.
    public static let english: [String: String] = L10nTables.all.reduce(into: [:]) { $0.merge($1) { a, _ in a } }

    static func lookup(_ de: String) -> String {
        language == .en ? (english[de] ?? de) : de
    }
}

/// The German text, or its English translation when the language is English.
public func tr(_ de: String) -> String { L10n.lookup(de) }

/// With a format: `tr("%d von %d gerettet.", a, b)`.
public func tr(_ de: String, _ args: CVarArg...) -> String {
    String(format: L10n.lookup(de), arguments: args)
}

/// Tables per area, each in its own file (`L10nTables+<Area>.swift`).
public enum L10nTables {
    static var all: [[String: String]] { [core, ui, scene, help, about] }
}
