# Vorschlag 1.2 (Entwurf, 18.12.2026)

Stand: Vorschlag von Sonnet, **wartet auf Lutz' Freigabe**; gebaut wird erst danach. Ausgangspunkt: 1.1.0 ist gemergt, Tag `v1.1.0` nur auf Lutz' Ansage. Gilt wie immer: nichts aus Choplifter oder anderen Spielen, Grafik und Ton selbst erzeugt.

## Woher die Punkte kommen

Offen aus 1.1 (`docs/planung/11 Finesse 1.1.md`, `CHANGELOG.md`): Musik feilen (Punkt 9, braucht Lutz' Ohren), Abstimmung des Gamepad-Sticks (`thrustLagAnalog`), Spielgefühl-Schwellen (Wellenzeit, Dauer am Mast, Rangschwellen, Nacht und Regen), Effekte und Bildrate mit echtem Auge. Dazu: aktuelles Startmenü-Bild für die Webseite (das alte zeigt „Version 1.0.0“).

## Blöcke

| Block | Inhalt | Risiko | Prüfung |
|---|---|---|---|
| 1.2a Abstimmung | Gamepad-Stick (`thrustLagAnalog`, Totzone, Kennlinie) und Schwellen (Welle, Mast, Rang) nach Lutz' Rückmeldung nachstellen; Flugverhalten-Voreinstellung bei Bedarf; nur Zahlen in `FlightFeel`, `Rank`, Einsatz-JSON | niedrig bis mittel (Autopilot-Tests müssen grün bleiben) | Opus-Diff |
| 1.2b Musik | Themen nach Lutz' Hörnotizen anpassen (zu laut, nervt, fehlt); `MusicTests` bleiben | mittel (nur Kennzahlen prüfbar) | Opus-Diff, danach hört Lutz ab |
| 1.2c Neue Einsätze | ein bis zwei neue Einsätze mit den vorhandenen Bausteinen (Ziele, Wellen, Variation); Gelände und Pads neu rendern | mittel (Autopilot muss lösen, Renders gross im Repo) | Opus-Diff |
| 1.2d Anzeige und Web | Startmenü-Bild neu (Rang, Flugverhalten), Bilder für die Webseite, `docs/bilder/1.2/` | niedrig | Sichtprüfung |

Hoch ist nichts; ein Fable-Prüfgang ist nicht nötig, solange keine Physik und kein Speicherformat angefasst werden.

## Offene Fragen an Lutz

1. Welche Blöcke sollen in 1.2 rein? Vorschlag: a, b und d sofort; c nur, wenn du neue Einsätze willst (sonst 1.3).
2. Rückmeldung zum Spielgefühl von 1.1 (Stick, Welle, Mast, Rang, Nacht und Regen, Musik): ohne sie sind a und b nur Platzhalter.
3. Versionszählung: 1.2.0 bei Abschluss, Zwischenstände ohne Tag?

## Sofort machbar ohne Rückmeldung

Block d (Startmenü-Bild) braucht nichts von Lutz; Bild über `DebugShots` oder Bildschirmfoto der gebauten 1.1.0-App.
