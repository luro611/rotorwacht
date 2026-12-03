# Finesse 1.1 (Entwurf, 03.12.2026)

Wunsch von Lutz: mehr Finesse im Spiel, in allen vier Bereichen. Alle zwölf Vorschläge sind freigegeben (03.12.2026). Dieser Entwurf teilt sie in vier Blöcke. Gebaut wird erst nach Lutz' Freigabe des Plans.

Gilt wie immer: nichts aus Choplifter oder anderen Spielen, alles eigene Grafik und eigener Ton (synthetisch), Herkunft in `assets/QUELLEN.md`.

## Reihenfolge und Risiko

| Block | Inhalt | Risiko | Prüfung |
|---|---|---|---|
| 1.1a Flug | 1 Rotorabwind, 2 weicheres Landen, 3 Steuerung mit Gefühl | **hoch** (verändert die Flugphysik; Autopilot, Lösbarkeit der zehn Einsätze und Endlos-Tests hängen daran) | Opus prüft den Detailentwurf **vor** dem Bau, danach den Diff |
| 1.1b Effekte | 4 Wasser und Feuer, 5 Rotor und Licht, 6 Kleine Details | mittel (Leistung, Bildrate) | Opus-Diff |
| 1.1c Ton | 7 Geräuschkulisse, 8 Funk, 9 Musik feilen | mittel (Klang nur per Kennzahlen prüfbar) | Opus-Diff, danach Lutz hört ab |
| 1.1d Missionen | 10 Zwischenziele, 11 Tageszeit und Wetter je Durchlauf, 12 Rang | mittel (Einsatz-JSON, Bestenliste, Fortschritt) | Opus-Diff |

Reihenfolge: a zuerst (Grundlage), b und c danach nacheinander oder parallel in getrennten Dateien, d zuletzt (nutzt Funk aus c für Zwischenziele). Je Block eine Sitzung mit Sonnet, eine Opus-Prüfung je Block, zweite Runde nur bei Befunden ab mittel. Veröffentlichen gesammelt am Ende (1.1.0), Tag nur auf Lutz' Wort.

## 1.1a Flug (Risiko hoch)

1. **Rotorabwind:** Teilchen (Staub, Wasser, Gras, Schnee, Sand je nach Gelände) unter dem Hubschrauber, abhängig von Höhe über Grund und Schub. Wirkt auf Feuer-Zellen (leichter Funkenflug), Rauch und Wartende (Haare, Kleidung, kleiner Schritt zur Seite). Reine Darstellung plus ein kleiner, getesteter Einfluss auf Rauch; kein Einfluss auf die Flugbahn.
2. **Weicheres Landen:** Bodeneffekt (etwas mehr Auftrieb unter ca. 2 Rotordurchmessern), Federung des Fahrwerks mit Nachwippen, Lande-Wertung (weich, mittel, hart) mit kleinem Punktebonus. Harte Landung bleibt wie bisher folgenlos oder schadet nur wie bisher.
3. **Steuerung mit Gefühl:** leichte Trägheit beim Kippen (Neigung folgt der Eingabe mit Verzögerung), Böen spürbar am Rumpf, Kamera schaut in Flugrichtung voraus (sanft, ausschaltbar).
- **Schutz vor Regression:** Alle Werte als Parameter in einer Struktur (`FlightFeel`), Voreinstellung so, dass alle zehn Einsätze und der Autopilot-Test unverändert lösbar bleiben. Eine Einstellung „Flugverhalten: klassisch / verfeinert“ erlaubt den Vergleich und ist der Rückfall, falls es sich schlecht anfühlt.
- **Tests:** Autopilot löst alle Einsätze auf allen fünf Stufen; Endlos-Seeds wie bisher; neue Tests für Bodeneffekt, Landewertung, Trägheit.
- Der Detailentwurf (Parameter, Formeln, Wirkung auf den Autopiloten) wird zuerst geschrieben und von Opus geprüft, **bevor** gebaut wird.

## 1.1b Effekte

4. **Wasser und Feuer:** Löschwasser spritzt, verdampft an Flammen (Dampf), Flammen werfen warmes Licht auf Hubschrauber und Umgebung, Funken steigen auf.
5. **Rotor und Licht:** Rotor als weiche Unschärfe, Scheinwerferkegel in der Nacht, Blitze hellen den Hubschrauber kurz auf.
6. **Kleine Details:** Wartende winken und rennen zum Hubschrauber, Wellen schlagen an Brücken und Pfeiler.
- Neue Bilder, wo nötig, aus Blender (`art/`), sonst SpriteKit-Partikel. Bildrate prüfen (Ziel 60 fps auf dem Mac Studio und auf dem Fremd-Mac); Effektstufe „hoch / niedrig“ in den Einstellungen.

## 1.1c Ton

7. **Geräuschkulisse:** Rotorklang abhängig von Last (Personen an Bord, Wasser im Tank) und Geschwindigkeit, dazu Wind, Regen, Feuer, Wasser je Einsatz. Alles synthetisch in `AudioEngine` bzw. `MusicSynth`.
8. **Funk:** Kurze Meldungen als Text mit Rauschen und Knack („Person an Bord“, „Treibstoff knapp“, „Zweite Meldung eingegangen“), eigene Lautstärke, abschaltbar.
9. **Musik feilen:** Lutz hört ab und nennt Stellen, die nerven oder fehlen; Anpassung der Themen. Dieser Punkt braucht Lutz' Ohren, nicht nur Kennzahlen.

## 1.1d Missionen

10. **Zwischenziele:** Einsätze können Schritte haben (erst Funkmast reparieren, dann evakuieren) und eine zweite Welle Hilferufe mitten im Einsatz. Neue optionale Felder in der Einsatz-JSON (`objectives`, `waves`), alle bestehenden Dateien bleiben gültig.
11. **Tageszeit und Wetter je Durchlauf:** Ein Seed pro Durchlauf wählt Tageszeit und Wetter innerhalb der Grenzen des Einsatzes (Lösbarkeit bleibt gesichert, Prüfung in `validate`).
12. **Rang:** Neun Stufen vom Anwärter bis zum Einsatzleiter, **abgeleitet** aus den vorhandenen Wertungen (kein neues Speicherformat, keine Migration), Anzeige im Menü und in der Wertung.

## Offene Fragen an Lutz

- Soll „verfeinert“ das neue Standard-Flugverhalten sein (mit Schalter zurück auf „klassisch“), oder bleibt „klassisch“ Standard, bis du es freigibst?
- Funk nur als Text, oder später auch mit Sprachausgabe (macOS-Stimme)? Vorschlag: nur Text.
- Reihenfolge b/c parallel oder nacheinander? Vorschlag: nacheinander, damit nur ein Schreiber an den Dateien arbeitet.

## Version

1.1.0, wenn alle vier Blöcke fertig, geprüft und gemergt sind; Zwischenstände ohne Tag.
