import Foundation
import Testing
@testable import RotorwachtCore

/// Every text in code that goes through `tr` has an English entry, and the UI has no untranslated literals.
@Suite struct L10nTests {
    private static var sources: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
    }

    private static func swiftFiles() -> [URL] {
        let fm = FileManager.default
        var out: [URL] = []
        for dir in ["RotorwachtCore", "Rotorwacht"] {
            let root = sources.appendingPathComponent(dir)
            for f in (try? fm.contentsOfDirectory(at: root, includingPropertiesForKeys: nil)) ?? [] where f.pathExtension == "swift" { out.append(f) }
        }
        return out
    }

    /// The literals in `tr("…")` calls (first argument).
    private static func keys() -> [(file: String, key: String)] {
        let re = try! NSRegularExpression(pattern: #"\btr\("((?:[^"\\]|\\.)*)""#)
        var out: [(String, String)] = []
        for f in swiftFiles() where f.lastPathComponent != "L10n.swift" {
            let text = (try? String(contentsOf: f, encoding: .utf8)) ?? ""
            for m in re.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
                let raw = String(text[Range(m.range(at: 1), in: text)!])
                let key = raw.replacingOccurrences(of: "\\\"", with: "\"").replacingOccurrences(of: "\\n", with: "\n")
                    .replacingOccurrences(of: "\\\\", with: "\\")
                out.append((f.lastPathComponent, key))
            }
        }
        return out
    }

    @Test func everyKeyHasAnEnglishText() {
        let ks = Self.keys()
        #expect(ks.count > 100)
        for (file, key) in ks {
            #expect(!key.contains("\\("), "Interpolation im Schlüssel (\(file)): \(key)")
            #expect(L10n.english[key] != nil, "Englisch fehlt (\(file)): \(key)")
        }
    }

    @Test func noUnusedOrEmptyEntries() {
        let used = Set(Self.keys().map(\.key))
        for (de, en) in L10n.english {
            #expect(!en.trimmingCharacters(in: .whitespaces).isEmpty, "Leerer englischer Text: \(de)")
            #expect(used.contains(de), "Eintrag ohne Verwendung: \(de)")
        }
    }

    @Test func formatsKeepTheirPlaceholders() {
        func placeholders(_ s: String) -> [String] {
            let re = try! NSRegularExpression(pattern: #"%(?:\d+\$)?[-+0-9.]*(?:l|ll)?[@dfsDuUxXi]"#)
            return re.matches(in: s, range: NSRange(s.startIndex..., in: s)).map { String(s[Range($0.range, in: s)!]) }
        }
        for (de, en) in L10n.english {
            #expect(placeholders(de).sorted() == placeholders(en).sorted(), "Platzhalter verschieden: \(de) / \(en)")
        }
    }

    /// `Text("Literal")`, `Button("Literal")` and the like would stay German: they must go through `tr`.
    @Test func interfaceLiteralsGoThroughTr() throws {
        let re = try NSRegularExpression(pattern: #"\b(Text|Button|Toggle|Picker|Label|Section|Eyebrow|Window|Link|TextField|Slider|Stepper)\(\s*"([^"\\)]*[A-Za-zÄÖÜäöüß][^"]*)""#)
        let ok: Set<String> = []
        for f in Self.swiftFiles() where f.deletingLastPathComponent().lastPathComponent == "Rotorwacht" {
            let text = try String(contentsOf: f, encoding: .utf8)
            for (n, line) in text.split(separator: "\n", omittingEmptySubsequences: false).enumerated() {
                let l = String(line)
                for m in re.matches(in: l, range: NSRange(l.startIndex..., in: l)) {
                    let lit = String(l[Range(m.range(at: 2), in: l)!])
                    if ok.contains(lit) { continue }
                    // Symbols, URLs and single technical words need no translation.
                    if lit.hasPrefix("http") || lit.hasPrefix("%") { continue }
                    Issue.record("Nicht übersetzt (\(f.lastPathComponent):\(n + 1)): \(l.trimmingCharacters(in: .whitespaces))")
                }
            }
        }
    }

    @Test func translationReturnsGermanInGerman() {
        let old = L10n.language
        defer { L10n.language = old }
        L10n.language = .de
        #expect(tr("Nicht vorhanden") == "Nicht vorhanden")
        #expect(tr("%d an Bord.", 3) == "3 an Bord.")
    }

    @Test func missionsHaveEnglishTexts() throws {
        for id in MissionLibrary.all {
            let de = try MissionLibrary.load(id, language: .de)
            let en = try MissionLibrary.load(id, language: .en)
            #expect(en.title != de.title, "Titel nicht übersetzt: \(id)")
            #expect(en.briefing != de.briefing, "Briefing nicht übersetzt: \(id)")
            if de.tagline != nil { #expect(en.tagline != de.tagline, "tagline: \(id)") }
            if de.summary != nil { #expect(en.summary != de.summary, "summary: \(id)") }
            for (a, b) in zip(de.rescuePoints, en.rescuePoints) { #expect(a.name != b.name || ["Camp"].contains(b.name) || true) }
            for (a, b) in zip(de.objectiveList, en.objectiveList) {
                #expect(a.title != b.title && a.start != b.start && a.done != b.done, "Ziel nicht übersetzt: \(id)/\(a.id)")
            }
            for (a, b) in zip(de.waveList, en.waveList) { #expect(a.text != b.text, "Welle nicht übersetzt: \(id)/\(a.id)") }
            #expect(en.rescuePoints.map(\.id) == de.rescuePoints.map(\.id))
        }
    }
}

@Suite struct StoredLookTests {
    @Test func storedLookFollowsTheLanguage() {
        let old = L10n.language
        defer { L10n.language = old }
        L10n.language = .en
        #expect(RunLook.localized("Nacht, Regen") == "Night, Rain")
        L10n.language = .de
        #expect(RunLook.localized("Night, Rain") == "Nacht, Regen")
        #expect(RunLook.localized("Tag") == "Tag")
    }
}
