# 14 Zweisprachigkeit (Deutsch und Englisch) – Entwurf für 1.4

Stand 18.12.2026, Entwurf, noch nicht freigegeben. Risiko: mittel (viele Dateien, wenig Logik).

## Ausgangslage
- Die App ist nur Deutsch. Texte stehen als Literale im Code: rund 83 Oberflächentexte in `Sources/Rotorwacht`, dazu Texte im Core (Funk `Radio.swift`, Meldungen, Übungskurse `Practice.swift`, Rang `Rank.swift`, Stufen `Difficulty.swift`, Wetter/Tageszeit) und in den 11 Einsatzdateien (`title`, `briefing`, Zwischenziele, Wellen, Hinweise).
- Die Homepage ist zweisprachig; die App nie. 1.3.2 meldet de und en in der `Info.plist`, damit Sparkle Deutsch zeigt.

## Entscheidungen (Vorschlag, bitte bestätigen)
1. **Sprache:** Standard = Systemsprache (de oder en, sonst en); Umschalter „Sprache: System | Deutsch | English“ in den Einstellungen, gilt nach Neustart des Einsatzes bzw. beim nächsten Öffnen.
2. **Technik:** String Catalog geht ohne Xcode nicht bequem; stattdessen eigene kleine Schicht `L10n` im Core: Schlüssel → Text je Sprache in Swift-Tabellen (`L10nDE.swift`, `L10nEN.swift`), `L10n.t("key")`. Kein Laufzeit-Bundle, `swiftc`-tauglich, testbar.
3. **Einsatzdateien:** Texte bleiben Deutsch im JSON (Quelle), Englisch in `Missions/en/<id>.json` nur mit den Textfeldern (`title`, `briefing`, Ziele, Wellen, Funk); fehlt ein Feld, Rückfall auf Deutsch.
4. **Spielstände, Bestenlisten, Rang-IDs** bleiben sprachunabhängig (IDs, nicht Texte speichern; Rangnamen aus `L10n`).
5. **Anleitung** (`HelpView`) und Update-Texte: beide Sprachen; Sparkle bringt `en.lproj` mit.
6. **Grafik:** keine Schrift in Bildern (geprüft vor dem Bau; Ausnahmen melden).

## Teilblöcke
- **a** `L10n`-Schicht, Umschalter, Oberfläche (Startmenü, HUD, Pause, Wertung, Einstellungen), Menüs.
- **b** Core-Texte (Funk, Meldungen, Rang, Stufen, Kurse) und Einsatzdateien auf Englisch.
- **c** Anleitung, Changelog-Hinweis, Homepage-Text („jetzt auch auf Englisch“), Screenshots englisch.

## Tests
- Jeder Schlüssel in `de` hat einen in `en` (und umgekehrt); keine leeren Texte.
- Jeder Einsatz hat englischen Titel und Briefing; Rückfall funktioniert.
- Kein deutsches Literal mehr in `Sources/Rotorwacht` außerhalb `L10nDE` (einfacher Such-Test auf bekannte Umlaut-Wörter).
- Format-Texte mit Zahlen (Plural) für 1 und viele.

## Aufwand und Ablauf
Sonnet baut a–c, Opus prüft den Diff einmal je Block, Übersetzung lässt Lutz stichprobenartig lesen. Version 1.4.0, Update über den vorhandenen Knopf.

## Entschieden (Lutz, 18.12.2026)
- Deutsch und Englisch genügen vorerst; die `L10n`-Schicht bleibt trotzdem offen für weitere Sprachen.
- Der Fix aus 1.3.2 (de/en in der `Info.plist`, damit Sparkle Deutsch zeigt) geht in 1.4.0 auf; es gibt keine eigene Version 1.3.2.
- **Funk:** klingt immer wie Luftfahrt-Funk auf Englisch („Cabin full“, „Rescue point clear“, „Winch ready“), auch in der deutschen Oberfläche, weil Englisch die Funksprache der Luftfahrt ist. Die Textleiste (`RadioStrip`) zeigt den englischen Funk; in der deutschen Oberfläche kann darunter in kleiner Schrift die deutsche Übersetzung stehen (Schalter „Funk übersetzen“, Standard an). Zu klären im Bau: Funkwörter und Ablauf nach Phraseologie (kurz, Zahlen einzeln), nicht übersetzt Wort für Wort.
