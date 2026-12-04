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

---

# Detailentwurf 1.1a Flug

Stand: 03.12.2026, Entwurf von Sonnet; Opus hat geprüft (Bericht `pruefung-11a-entwurf.md`, 12 Befunde: 0 hoch, 6 mittel, 6 niedrig), alle sind in diesen Abschnitt eingearbeitet (Kennzeichnung „[B1]“ usw.), Freigabe zum Bau mit diesen Korrekturen. Entscheidungen von Lutz: Standard „verfeinert“ mit Schalter zurück auf „klassisch“; Funk nur Text; Blöcke nacheinander. Im Entwurf wurde kein Code geändert.

## 1. Ist-Stand der Physik (Dateien und Funktionen)

- **`HelicopterPhysics.step(_:input:dt:wind:waterLevel:mission:fuelBurnPerSecond:spec:)`** (`HelicopterPhysics.swift`), ein Schritt je `MissionSimulation.stepHelicopter`, fester Zeitschritt 1/60 s (Tests, Autopilot, App).
  - Waagrecht: `vx += (dir·horizontalAcceleration + wind − vx·drag)·dt` (260, drag 0,5, Grenze 1,15 · 280). `dir` kommt **sofort** aus der Eingabe (`PilotInput.horizontal`: Tastatur −1/0/1, Stick stufenlos). Es gibt keine Verzögerung der Eingabe.
  - Senkrecht: `vy` folgt einem Sollwert (`climbSpeed` 120, `descendSpeed` 140 mal `vertical`) mit `verticalResponse` 2,6/s; ohne Treibstoff Sinken 150 mit 0,8/s.
  - Boden: Berührung bei `y <= floor` (`floor = max(Gelände unter der Rumpfbreite, Wasserstand)`). Aufprall `impact = −vy` vor dem Schritt. Schaden `vExcess·0,3 + hExcess·0,15 + tiltExcess·60`, Grenzen `safeVerticalSpeed` 75, `safeHorizontalSpeed` 80, `safeTilt` 0,25, über `crashVerticalSpeed` 320 Totalschaden. Ereignis `PhysicsEvent.touchdown(verticalSpeed:damage:)` (Schaden 0 = weich). Wasser: weicher Boden, aber nass.
  - **Neigung `tilt` ist heute reine Folge von `vx`**, sie treibt die Bewegung nicht an: `tiltTarget = vx/280·0,42 + dir·0,10`, erster Ordnung mit 5/s. Sie geht nur über `tiltExcess` in den Landeschaden ein (Sicherheit: beim Aufsetzen mit Tempo über rund 150 steigt die Neigung über 0,25).
  - Wind: `MissionSimulation.step` setzt `wind = mission.windAcceleration(at: time)` (`Mission.swift`: Grundwind, `gusts`, `weatherWind` aus `Weather.swift`, dazu Dauerturbulenz `10·sin(0,9 t) + 6·sin(2,3 t + 1)`); nur eine Beschleunigung auf `vx`.
- **`MissionSimulation`** (`MissionSimulation.swift`): `flownSpec` (Vereisung/Hitze in `Climate.swift`), `rideDeck()` setzt `heli.y` auf schwankende Decks, Landung gilt als `onGround && !inWater && |vx| < 1`; Rauch am Hubschrauber `smoke = fire.smoke(atX:y:)` (nur Sicht-Schleier in der App, kein Einfluss auf Rettung/Schaden), Hitze `heat` kostet Haltbarkeit.
- **Punkte** (`Scoring.swift`): `ScoreTally` (Zeit, Kombo, Flug, Brücke), `livePoints`, `MissionResult` mit Standardwerten für neue Felder. Sterne hängen nicht an Bonuspunkten.
- **`AutoPilot.swift`** (426 Zeilen): fünf Stellen vergleichen `vx` mit Soll ± 12 (`cruise`, `steer`, `input` Hauptzweig u. a.), senkrecht Soll ± 8; Landeanflug `desiredVy = −max(18, min(70, Höhe))` bei `|vx| < 35` im Landebereich (|dx| < 50). Der Autopilot kennt keine Verzögerung, er ist ein Zweipunktregler.
- **`Endless.isSolvable`** (`Endless.swift:157`) lässt den Autopiloten jeden erzeugten Einsatz fliegen und entschärft ihn, wenn er scheitert (`generate(verified:)`). Tests: `EndlessTests` (Zeile ~52 alle Basen/Stufen/Seeds), `RescueTests`, `HazardTests`, `ObstacleTests`, `PassageTests`, `ForestFireMissionTests`, `PhysicsTests`, `LandingTests`.
- **App:** Kamera `GameScene.updateCamera` (Vorausschau `vx·0,55`, Glättung 3,5/s waagrecht, Ziel `y + 120` mit 2,5/s senkrecht, Grenzen 640/360…760), Rotorwind-Staub `spawnWash` (Aufruf in der Zeile „Rotor wash near the floor“, alle 0,04 s unter 110 Einheiten), Neigung `heliRoot.zRotation = −tilt`, Windsack, Landestoß `handle(.touchdown)`: Ton, Schütteln, Meldung bei Schaden.
- Einstellungen: `AppModel.sound` mit `UserDefaults` (JSON, Schlüssel „sound“), Ansicht `SoundSettingsView` im `StartView`.

## 2. Struktur `FlightFeel`

Neue Datei `Sources/RotorwachtCore/FlightFeel.swift`. Reiner Wert (`Equatable, Sendable`), wird **nicht** in Einsatzdateien gespeichert.

```swift
public enum FlightMode: String, Codable, Sendable { case classic, refined }

public struct FlightFeel: Equatable, Sendable {
    // Trägheit (Abschnitt 5)
    public var thrustLag: Double          // s, Verzögerung des Schubbefehls waagrecht (Tastatur)
    public var thrustLagAnalog: Double    // s, dasselbe für den Gamepad-Stick [B8]
    public var tiltOmega: Double          // 1/s, Eigenfrequenz der Neigung (0 = altes Verhalten 1. Ordnung)
    public var tiltDamping: Double        // Dämpfungsgrad ζ
    public var classicTiltRate: Double    // 5 (heutiger Wert, nur für klassisch)
    // Bodeneffekt, Federung (Abschnitt 4)
    public var groundEffectHeight: Double // Einheiten über Grund, ab hier Polster
    public var groundCushion: Double      // Anteil, um den die Sinkgeschwindigkeit am Boden gedämpft wird
    public var gearOmega: Double, gearDamping: Double, gearImpulse: Double   // Federung (nur Darstellung)
    public var smoothSpeed: Double, smoothSideSpeed: Double, smoothTilt: Double // Grenzen „weich“
    // Böen (nur Darstellung)
    public var gustWobble: Double         // rad bei 150 Einheiten/s² Böenanteil
    public var gustOmega: Double, gustDamping: Double
    // Rotorabwind (Abschnitt 3)
    public var washHeight: Double         // Einheiten
    public var washSmokeClear: Double     // Anteil, um den der Rauch am Hubschrauber abnimmt
    public var thrustWash: Bool           // Abwind hängt vom Schub ab (verfeinert) oder nur von der Höhe (klassisch)
    // Kamera (Abschnitt 6)
    public var cameraLookX: Double, cameraLookCmd: Double, cameraLookMax: Double, cameraFollowX: Double
    public var cameraLookY: Double, cameraLookYMax: Double, cameraFollowY: Double, cameraYOffset: Double
    public var landingBonus: Int          // 0 = keine Landewertung in Punkten

    public static let classic = FlightFeel(…)
    public static let refined = FlightFeel(…)
    public static func of(_ mode: FlightMode, cameraLookAhead: Bool = true) -> FlightFeel
}
```

**Voreinstellungen (Startwerte, im Bau mit den Tests aus Abschnitt 8 zu bestätigen):**

| Parameter | klassisch | verfeinert |
|---|---|---|
| `thrustLag` / `thrustLagAnalog` | **0** / 0 | 0,16 / 0,16 |
| `tiltOmega` / `tiltDamping` | 0 (→ 1. Ordnung, `classicTiltRate` 5) | 7,0 / 0,75 |
| `groundEffectHeight` / `groundCushion` | 0 / 0 | 170 / 0,30 |
| `gearOmega` / `gearDamping` / `gearImpulse` | 0 (aus) | 14 / 0,35 / 1/150 |
| `smoothSpeed` / `smoothSideSpeed` / `smoothTilt` | – | 30 / 15 / 0,08 |
| `gustWobble` / `gustOmega` / `gustDamping` | 0 | 0,07 / 9 / 0,4 |
| `washHeight` / `washSmokeClear` / `thrustWash` | 110 / 0 / false | 110 / 0,45 / true |
| `cameraLookX` / `cameraLookCmd` / `cameraLookMax` / `cameraFollowX` | 0,55 / 0 / ∞ (keine Grenze) / 3,5 | 0,75 / 60 / 260 / 2,2 |
| `cameraLookY` / `cameraLookYMax` / `cameraFollowY` / `cameraYOffset` | 0 / 0 / 2,5 / 120 | 0,35 / 70 / 2,5 / 120 |
| `landingBonus` | 0 | 10 |

Der Kamera-Teil der verfeinerten Werte gilt nur bei eingeschalteter Kamera-Vorausschau (Abschnitt 7); sonst nimmt `FlightFeel.of(.refined, cameraLookAhead: false)` die Kamerawerte von `classic`.

**Einbindung (nirgends eine Pflicht für bestehenden Aufruf):**
- `HelicopterPhysics.step(…, spec:, feel: FlightFeel = .classic)`: neues letztes Argument mit Standardwert, alle bestehenden Aufrufe und Tests bleiben unverändert.
- `MissionSimulation.init(mission:spec:feel: FlightFeel = .classic)`, `public let feel`. Die **Standardwerte bleiben klassisch**, damit kein bestehender Test und keine bestehende Seed-Prüfung sich ändert. Die **App** setzt den Wert aus den Einstellungen, neue Tests setzen `.refined` ausdrücklich.
- Neue Zustandsfelder in `HelicopterState` (alle mit Anfangswert 0, bei klassisch bleiben sie 0): `cmdX` (geglätteter Schubbefehl −1…1), `tiltVel`, `gear`, `gearVel`, `wobble`, `wobbleVel` sowie `touchVx`, `touchTilt` [B4] (Geschwindigkeit und Neigung unmittelbar vor dem Aufsetzen, werden nur im Aufsetz-Schritt und nur bei `smoothSpeed > 0` gesetzt). `windSlow` liegt **nicht** hier, sondern als Zustand der Simulation [B5] (siehe Abschnitt 5). `groundClearance` (Höhe über Grund `h`) wird einmal je Schritt im Core berechnet und gespeichert, die App liest nur [B12]. `HelicopterState` bleibt `Equatable`; die vorhandenen Vergleiche in Tests (z. B. Respawn) prüfen den Neustart mit Anfangswerten; ein eigener Test prüft, dass `respawn` alle neuen Felder zurücksetzt [B5].
- Der Feel gilt für **einen Durchlauf**: Wechsel der Einstellung wirkt ab dem nächsten Einsatzstart (auch Üben, Endlos), nicht mitten im Flug.

**Klassisch ist exakt das heutige Verhalten**, weil bei `.classic`: `thrustLag == 0` → `cmdX = dir` im selben Schritt (keine Gleitung, kein Zwischenzustand), `tiltOmega == 0` → alter Pfad `tilt += (target − tilt)·min(1, 5·dt)`, Bodeneffekt/Federung/Böenwackeln/Landewertung übersprungen (`guard feel.… > 0`), Kamerakonstanten = die heutigen. Stolperstellen für den Bau [B7]: Die Neigung nimmt bei `tiltOmega == 0` weiter `dir` (nicht `cmdX`); `accel = cmdX·A` mit `cmdX = dir` ist bitgleich zu `dir·A`; Kamera-Zusätze (`cmdX·0`, `vy·0`) bei klassisch **nicht rechnen**, sondern überspringen (kein `∞·0`, kein `−0`), `cameraLookMax = ∞` heißt „keine Klammer“. Der Beweis ist ein Referenztest (Abschnitt 8, Test 1).

## 3. Rotorabwind

Ein Kennwert im Core, damit er getestet werden kann: `MissionSimulation.rotorWash: Double` (0…1), eine reine Funktion des Zustands:

```
h      = heli.y − Boden unter dem Hubschrauber       // wie die App heute: max(Gelände, Wasser)
w_h    = clamp(1 − h / washHeight, 0, 1)
w_t    = thrustWash ? 0,7 + 0,3·clamp(max(vy,0)/climbSpeed, 0, 1) : 1
rotorWash = (Motor an) ? w_h · w_t : 0
```
Im klassischen Modus ist das genau `1 − h/110` wie heute in `spawnWash` (`power`). Reichweite für die Darstellung: `washReach = 90 + 60·rotorWash` Einheiten seitlich.

**Reine Darstellung (kein Einfluss auf Simulation, nicht in Tests des Spielstands):**
- Teilchen unter dem Hubschrauber nach Untergrund: Staub (Standard), Gischt (Wasser/Flut), Gras/Laub, Schnee, Sand. Wahl aus `Look.of(mission)` (`ArtLooks.swift`, Bodenfarbe) und Wasserstand. Menge und Geschwindigkeit steigen mit `rotorWash`; Höchstzahl Teilchen fest (z. B. 120), damit die Bildrate (1.1b) nicht leidet.
- Feuer: bei Zellen in `washReach` mehr Funken (Rate · (1 + 2·`rotorWash`)), Flammen neigen sich vom Hubschrauber weg.
- Wartende (`sim.people`, Zustand `.waiting`): Haare/Kleidung (leichte Schräge), kleiner Schritt zur Seite (höchstens 6 px, weicher Rücklauf nach 0,4 s). Die Position gehört nur dem Szenenknoten, **nicht** der Simulation; Einstieg, Laufzeiten, Rettung bleiben unverändert.

**Getesteter Einfluss (einziger):** `smoke = fire.smoke(…) · (1 − washSmokeClear · rotorWash)`; verfeinert 0,45. Der Rauch ist heute nur der Sicht-Schleier in der App (`smokeOverlay`), Hitze (`heat`, Haltbarkeit) und Feuerausbreitung bleiben unberührt. Einziger weiterer Leser ist `MusicIntensity.swift` (Intensität der Musik): weniger Rauch am Hubschrauber ändert die Musik minimal, das ist hingenommen [B12]. `h` für `rotorWash` wird einmal je Schritt im Core berechnet (`groundClearance`), die App liest nur; `spawnWash` bekommt eine Obergrenze lebender Teilchen (heute keine).

**Ausdrücklich ausgeschlossen:** keine Kraft auf den Hubschrauber, keine Wirkung auf Löschwassertropfen (`WaterDrop`, würde das Löschen verändern), keine Wirkung auf Feuerzellen-Zustand (`FireField.step`), keine Wirkung auf Einstieg oder Haltbarkeit der Wartenden. Damit bleibt jeder Spielstand außer dem Rauch-Schleier mit „klassisch“ identisch.

## 4. Bodeneffekt, Federung, Landewertung, Punktebonus

**Bodeneffekt (echte Physik, nur beim Sinken).** Der Rotordurchmesser ist rund 2 · `halfWidth` = 84 Einheiten, „zwei Durchmesser“ ≈ 170 (`groundEffectHeight`).

```
g = clamp(1 − h/groundEffectHeight, 0, 1)²           // 0 oben … 1 am Boden, h wie in Abschnitt 3
Sinken: target = descendSpeed · v · (1 − groundCushion · g)       // nur wenn target < 0 und Motor an
```
Steigen und Schweben bleiben unverändert (kein Zusatzauftrieb, der Schwebeflug und Reiseflug des Autopiloten stört). Am Boden sinkt der Hubschrauber also höchstens mit 140·0,7 = 98 statt 140 Einheiten/s, in 30 Einheiten Höhe mit rund 0,9 des Wertes. `h` wird **vor** der Höhenbewegung aus dem Boden unter der aktuellen Position berechnet (ein zusätzlicher `maxSurface`-Aufruf je Schritt; messen, ob die Endlos-Prüfung merklich langsamer wird). Auf schwankenden Decks gilt `live` wie bisher.

**Federung (nur Darstellung, im Core für Determinismus und Test).** Zustand `gear` (Einfederung 0…1) und `gearVel`:
```
Beim Aufsetzen (Ereignis touchdown, auch weich): gearVel += impact · gearImpulse
jeden Schritt am Boden (semi-implizit, Reihenfolge fest [B9]): gearVel += (−gearOmega²·gear − 2·gearDamping·gearOmega·gearVel)·dt; danach gear += gearVel·dt (mit dem neuen gearVel); gear in 0…1 begrenzen
in der Luft: gear → 0 mit 8/s
```
Mit ω 14 und ζ 0,35 sind es rund 2 bis 3 sichtbare Schwingungen in 0,6 s. `y` des Hubschraubers wird **nicht** verändert (keine Folge für Landung, Einstieg, Brücken). Die App verschiebt nur den Rumpf um `gear·5` Pixel und neigt ihn leicht. Beim Aufsetzen auf schwankendem Deck gilt dasselbe.

**Landewertung.** `enum LandingGrade { smooth, normal, hard }` in `FlightFeel.swift`. Das Ereignis `PhysicsEvent.touchdown(…)` bleibt **unverändert** (Muster in der App und in Tests bleiben gültig). `MissionSimulation` leitet daraus, nur wenn `feel.landingBonus > 0` oder `feel.smoothSpeed > 0`, ein neues `SimEvent.landed(grade:verticalSpeed:)` ab:
- `hard`: Schaden > 0 (wie bisher folgt der Haltbarkeitsverlust, Meldung „Harte Landung“).
- `smooth`: Schaden 0 und `impact ≤ smoothSpeed` (30) und |`touchVx`| ≤ `smoothSideSpeed` (15) und |`touchTilt`| ≤ `smoothTilt` (0,08). **Wichtig [B4]:** Das Ereignis trägt weder `vx` noch `tilt`, und nach dem Schritt sind beide am Boden 0 (`vx = 0`, `tilt = 0`). Darum schreibt `HelicopterPhysics.step` die Werte im Aufsetz-Schritt **vor** dem Zurücksetzen in `touchVx`/`touchTilt`; die Wertung liest nur diese Felder. Test 5 deckt seitliches Tempo und Neigung ausdrücklich ab.
- `normal`: sonst. Wasserlandung wird nicht gewertet.
Meldung bei `smooth`: „Sanfte Landung“ (HUD-Hinweis, kleiner Ton, Staubring), bei `normal` nichts. Klassisch sendet das Ereignis nicht, sodass kein bestehender Ereignisvergleich bricht.

**Punktebonus.** `Scoring.softLandingBonus = 10`, `Scoring.softLandingLimit = 10` je Einsatz (höchstens 100 Punkte, ein Rettungspunkt ist 100). Nur Landungen, die „Arbeit“ haben: auf dem Lager (`inBaseZone`), an einem Rettungspunkt (`rescuePointUnderHelicopter() != nil`) oder einer Außenstelle, geprüft im Schritt nach dem Aufsetzen, sobald `onGround && !inWater` (Bezug: Stelle in `stepHelicopter` nach `landed`). **Gegen Auf-und-Ab-Hüpfen im Lager [B10]:** Bezahlt wird erst, wenn bei dieser Landung tatsächlich Arbeit stattfand (jemand ist eingestiegen, ausgestiegen oder es wurde getankt) **und** seit der letzten bezahlten Landung eine Höhe von mindestens 80 Einheiten über Grund erreicht wurde; Bezahlung am Ende des Aufenthalts (beim nächsten Abheben) statt beim Aufsetzen. Die Hüpf-Variante bringt damit nichts. Neue Felder `ScoreTally.landingBonus`, `MissionResult.landingBonus = 0` (Standardwert im `init`, in `livePoints` eingerechnet), Anzeige in der Wertung neben Brücken-/Flugbonus. **Sterne ändern sich nicht.** Die Bestenlisten speichern heute Gesamtpunkte; Prüfen: `HighScores.swift`/`EndlessScores.swift` auf Felder, die den neuen Wert brauchen (Codable-Standardwert 0, keine Migration).
Der Autopilot setzt mit `max(18, …)` Sinkgeschwindigkeit fast immer unter 30 auf und würde den Bonus bekommen; das ist für Tests unkritisch, Test für Punkte-Obergrenzen bleibt über das Limit begrenzt.

**Harte Landung:** Schadensformel und Grenzen unverändert (`vExcess·0,3 + …`), nur dass der Bodeneffekt die Sinkgeschwindigkeit dicht über dem Boden dämpft, wodurch weniger Landungen hart werden. Keine Strafe, kein neuer Schaden.

## 5. Trägheit und Böen, Wirkung auf den Autopiloten

**Trägheit des Schubs (echte Physik).** Neuer Zustand `cmdX` (−1…1), der der Eingabe `dir` mit Verzögerung folgt:
```
cmdX = thrustLag > 0 ? cmdX + (dir − cmdX) · min(1, dt / thrustLag) : dir     // ausdrücklich ohne Division durch 0 [B6]
Schub waagrecht: accel = engine ? cmdX · horizontalAcceleration : 0       // statt dir
Am Boden und ohne Motor: cmdX = 0
```
Verbrennung, `heading` und `facing` nutzen weiter `dir` (die Absicht des Piloten), nicht `cmdX`. Wirkung: Tippen/Loslassen wirkt etwa 0,16 s weicher; 90 % des Schubs nach 0,37 s. Der Stick (`axisX != nil`) nutzt eine eigene Zahl `thrustLagAnalog` (Voreinstellung verfeinert 0,16 wie Tastatur; klassisch 0), weil `Gamepad.swift` schon Totzone (0,18) und Kennlinie hat und doppelte Glättung zäh wirken kann [B8]. **Offene Abstimmung mit Lutz am Gamepad**; der Autopilot (Tastatur) ist davon nicht betroffen. `cmdX` konvergiert bei Stick 0,5 gegen 0,5 (Test 2).

**Neigung zweiter Ordnung (Darstellung plus Landeschaden).** Das Ziel bleibt die alte Formel, nur mit `cmdX` statt `dir` (die Nase senkt sich also sichtbar *bevor* das Tempo kommt):
```
target = clamp(vx/maxHorizontalSpeed·maxTilt + cmdX·0,10, ±maxTilt)
tiltVel += (tiltOmega²·(target − tilt) − 2·tiltDamping·tiltOmega·tiltVel)·dt
tilt   += tiltVel·dt;  tilt auf ±maxTilt begrenzen; am Boden: tilt = 0, tiltVel = 0
```
Überschwingen bei ζ 0,75 etwa 2,8 % (ungeklammert, mit der Klammer auf ±`maxTilt` kleiner); dieselbe Reihenfolge wie bei der Federung (erst `tiltVel`, dann `tilt`), bei ω·dt = 0,12 stabil [B9]. `tilt` geht weiter nur über `tiltExcess` in den Landeschaden ein; bei den langsamen Landungen des Autopiloten (|vx| < 35) bleibt es klein (< 0,06), Gefahr für Landeschaden daher gering (Test 9).

**Böen am Rumpf (nur Darstellung).** Der Windwert und die Böenformeln (`Mission.windAcceleration`) bleiben **unverändert**, ebenso ihre Wirkung auf `vx`. Neuer Zustand:
```
windSlow += (wind − windSlow)·min(1, dt/2)             // langsamer Mittelwert, Zustand der SIMULATION, nicht von HelicopterState
gustPart = wind − windSlow                             // der schnelle Anteil
// Vorbelegung [B5]: windSlow = aktueller wind bei init() und bei respawn(), sonst kippt der Rumpf beim Start
// und nach jedem Neustart wegen des Grundwinds (wind.base) sichtbar. Alternative ohne Zustand:
// gustPart = wind − (wind.base + weatherWind), analytisch.
wobbleTarget = clamp(gustPart/150, −1.5, 1.5)·gustWobble
Feder zweiter Ordnung wie bei tilt (gustOmega, gustDamping) → wobble
```
Die App addiert `wobble` auf `heliRoot.zRotation` und ±2 Pixel senkrechtes Rütteln am Rumpf, gleichzeitig dezentes Kamera-Rütteln (höchstens 1,5 px) bei starker Böe und eine Stoßstärke für den Rotorton (Weitergabe an `AudioEngine`, Feinschliff in 1.1c). **`wobble` fließt in keine Berechnung ein** (nicht in `tilt`, nicht in Schaden), damit Lösbarkeit und Landung unberührt bleiben.

### Autopilot anpassen

Ursache des Problems: Der Zweipunktregler (Soll ± 12) schaltet bei verzögertem Schub zu spät ab, die Geschwindigkeit überschwingt um `horizontalAcceleration · thrustLag ≈ 42` und im Landebereich (|vx| < 35) pendelt er. Lösung, **ohne klassisches Verhalten zu ändern**:
1. Neue private Hilfe `horizontalKeys(_ h: HelicopterState, desiredVx: Double, spec:, feel:) -> (left: Bool, right: Bool)`. Sie vergleicht die **vorhergesagte** Geschwindigkeit `vp = h.vx + h.cmdX · spec.horizontalAcceleration · feel.thrustLag` mit Soll ± 12. Bei `thrustLag == 0` ist `vp == vx`, das Verhalten ist bitgleich (Wert bei klassisch gar nicht erst rechnen).
2. Es gibt genau **vier** Stellen mit `h.vx < desiredVx − 12 …` [B2]: `AutoPilot.swift` Zeilen 127 (`winchInput`, Zweig „nicht nah“), 182 (`cruise`), 236 (`steer`) und 410 (Hauptzweig `input(for:)`). Sie rufen die Hilfe auf. `dodge` und `obstacleInput` haben **keinen** eigenen `vx`-Vergleich (`dodge` drückt nur eine Richtung, `obstacleInput` und `passageInput` rufen `steer`) und ändern sich dort nicht; Zusatzprüfung für `dodge` siehe unten.
   - **Seilwinde nahe am Punkt [B2]** (`winchInput`, `near`): kein `vx`-Vergleich, sondern ein PD-Regler mit Schwelle `thrust > ±35` aus `wanted = 1,44·dx − 2,4·vx` und `thrust = wanted − (wind − 0,5·vx)`. Das ist die gegen Schubverzug empfindlichste Stelle (Pendeln um den Punkt, das Seil verlangt Ruhe). Vorhersage: `dxP = dx − (vx + cmdX·A·lag)·lag` und `vxP = vx + cmdX·A·lag`, mit `dxP`/`vxP` statt `dx`/`vx` in `wanted`; Schwelle bei Verzögerung 35 → 45. Bei `thrustLag == 0` unverändert. Eigener Test: Winden-Einsatz auf allen Stufen, Schweben ohne Pendeln (Ausschlag um den Punkt höchstens 25 Einheiten nach 5 s) und Rettung gelingt.
   - **Tore und Shutter [B1]:** `Passage.canCross(…, lead:, before:, after:)` (`Passages.swift` ~148-163) rechnet mit sofort erreichter Fahrt `speed` (190); mit Verzug fehlen rund 0,2 bis 0,4 s bis zum Tor, und die schmalen Fenster der obersten Stufe (`clear(lead: 0.2, before: 0.85, after: 0.85)`, `AutoPilot.swift` ~324) haben kaum Reserve. Darum in `passageInput` bei `feel.thrustLag > 0` jeden `lead`-Wert um `thrustLag + 0,25` (Anlaufzeit) erhöhen (`0 → 0,41`, `0,2 → 0,61`, `0,4 → 0,81`), bei `thrustLag == 0` unverändert. **Das ist die erste Gegenmaßnahme** in der Reihenfolge unten. Eigener Test: alle Tunnel- und Brückeneinsätze, Stufe „pro“, ohne Treffer durch Tore, ohne Verlust.
   - **Ausweichen vor Blitzen [B2]** (`dodge`): Die Warnzeit des Einschlags (`strikeWarn`, Standard 2,6 s) gegen Verzug (0,16 s) und Beschleunigungszeit nachrechnen: Wegstrecke bis aus dem Radius (`radius` 170) mit `A·t` bei Verzug; Test: Einsatz mit Gewitter, Hubschrauber wird nicht getroffen (Schaden 0), auf allen Stufen.
3. Senkrecht bleibt alles gleich (kein Verzug in der senkrechten Antwort). Der Bodeneffekt verlängert den Landeanflug nur geringfügig; der Autopilot reagiert über `h.vy` ohnehin als Regelkreis.
4. Landebereich: Bedingung `abs(h.vx) < 35` bleibt, weil der Autopilot dort durch die Vorhersage nicht mehr pendelt.
5. Annahme zur Prüfung: mit `thrustLag 0,16` löst der Autopilot alle Einsätze. Wenn nicht, Reihenfolge der Gegenmaßnahmen: (0) `lead` an den Toren erhöhen (Punkt 2, erste Maßnahme), (a) `deadband` ± 12 auf ± 16 bei Verzögerung, (b) `thrustLag` 0,12, (c) Verzögerung nur für Tastatur, nicht für Stick, (d) Vorhersage mit Luftwiderstand `vp = vx + cmdX·A·lag − vx·drag·lag`. Nicht erlaubt: Einsatzdateien (Zeiten, Menschen, Brennstoff) lockern, nur um den Test grün zu bekommen.

**Lösbarkeit sichern.**
- Neuer Test über alle Einsätze der `MissionLibrary` × fünf Stufen (`Difficulty.allCases`, `Mission.scaled(for:)`) mit `feel: .refined`: Ergebnis nicht `failed`, Sterne ≥ Sterne des gleichen Laufs mit `.classic`, genutzte Zeit höchstens das 1,15-Fache, höchstens so viele verlorene Hubschrauber (`helicoptersLost`). Gleiche Gerüste wie die vorhandenen Autopilot-Tests (`RescueTests`/`HazardTests`).
- **Endlos:** `EndlessGenerator.isSolvable(_:base:feel:)` bekommt `feel` (Standard `.classic`). `generate(verified: true)` prüft **beide** Feels (zuerst `.classic` wie heute, dann `.refined`); erst wenn beide bestehen, wird der Einsatz ausgegeben. Dadurch bleibt der Seed → Einsatz-Zuordnung wie in 1.0.0, außer wo „verfeinert“ scheitert (dann greift die vorhandene Entschärfung). Mehrkosten: höchstens die doppelte Prüfzeit; im Bau messen (Ziel: Erzeugung eines Einsatzes unter ~2 s). **Empfehlung von Opus (zum Bau zu entscheiden, im Zweifel diese Variante):** Laufzeitprüfung nur mit `.classic` (Seeds wie 1.0.0, Klassisch-Spieler sehen keine Einsätze, die nur wegen „verfeinert“ entschärft wurden); `.refined` als Test über viele Seeds, bei Fehlern den **Autopiloten** verbessern, nicht den Generator. Rückfall bei zu großer Verlangsamung: Prüfung nur mit `.classic` zur Laufzeit und die `.refined`-Prüfung als Test-Durchlauf über viele Seeds (Test 7), mit dem Wissen, dass ein einzelner, vom Autopiloten nicht lösbarer Seed dann möglich ist.
- Die Reihenfolge der Würfel und Zufallszahlen im Generator darf sich nicht ändern (keine neuen `random`-Aufrufe), damit alte Seeds gleich bleiben.

## 6. Kamera-Vorausschau (nur App, `GameScene.updateCamera`)

Heute: Ziel-x = `x + vx·0,55`, Glättung `1 − exp(−3,5·dt)`, Ziel-y = `y + 120` (Glättung 2,5/s).

Verfeinert (Konstanten aus `FlightFeel`, mit eingeschalteter Vorausschau):
```
lookX  = clamp(vx·cameraLookX + cmdX·cameraLookCmd, ±cameraLookMax)      // 0,75 · vx + 60·cmdX, höchstens ±260
lookY  = clamp(vy·cameraLookY, ±cameraLookYMax)                          // 0,35 · vy, höchstens ±70 (beim Sinken schaut die Kamera nach unten voraus)
tx = clamp(x + lookX, 640, world.width − 640);  ty = clamp(y + cameraYOffset + lookY, 360, 760)
Glättung waagrecht 1 − exp(−cameraFollowX·dt) mit 2,2/s (weicher, kein Ruckeln bei Richtungswechsel)
```
Der Hubschrauber bleibt dadurch mindestens rund 380 px vom Bildrand (Bildbreite 1280). Bei Fahrt gegen eine Wand (Geschwindigkeit fällt auf 0) kehrt die Kamera sanft zurück. Das Rütteln `shake` und `DebugShots.cameraOverride` bleiben, ebenso die Grenzen 640 und 360…760. `applyCamera` (Parallax) ändert sich nicht. Weil `cmdX` aus dem Core kommt, steht die Vorausschau auf dem Absicht-Signal, nicht auf der erst später folgenden Geschwindigkeit.

Prüfen im Bau: HUD-Minikarte und Wegweiser verwenden die Kamera-Position nicht für Logik (`grep camPos`); die Kamera darf nie die Spielbarkeit verschlechtern (Wartende oder Hindernis bleiben im Bild: Kontrolle mit `DebugShots` auf `tunnel`- und `obstacle`-Einsätzen).

## 7. Einstellung „Flugverhalten: klassisch / verfeinert“

- **Datenmodell (Core, testbar):** `public struct FlightSettings: Equatable, Codable, Sendable { var mode: FlightMode = .refined; var cameraLookAhead = true; var feel: FlightFeel { .of(mode, cameraLookAhead: cameraLookAhead) } }`, Standard **verfeinert**, Vorausschau an.
- **Speicherung** wie `sound`: `AppModel.flight` als `@Published` mit `didSet` (JSON in `UserDefaults`, Schlüssel `"flight"`), beim Start Standard bei fehlendem oder unlesbarem Wert (`?? FlightSettings()`).
- **Oberfläche:** `FlightSettingsView` neben `SoundSettingsView` im `StartView` (ähnliche Form, Designsprache lurohome): Segmentschalter „Flugverhalten: klassisch | verfeinert“, darunter ein Satz („Verfeinert: Hubschrauber reagiert weicher, Böen sind spürbar, Landungen werden gewertet. Klassisch: wie in 1.0.“), Schalter „Kamera schaut voraus“. Die Einstellung gilt ab dem nächsten Einsatz.
- **Weitergabe:** `GameScene` (und Üben, Endlos, `DebugShots`) legt `MissionSimulation(mission:, feel: model.flight.feel)` an. `DebugShots` bekommt `ROTORWACHT_FEEL=classic|refined` (Standard `refined`), damit Bilder vergleichbar sind.
- **Geprüft [B11]:** Üben und Endlos starten über dieselbe `GameScene` (eine Stelle legt die `MissionSimulation` an, `GameScene.swift:90`), der Modus gilt dort gleich. `PlayerProgress` und Sterne bleiben unberührt. Unbekannter oder fehlender Wert im Schlüssel `"flight"` fällt auf `FlightSettings()` zurück.
- **Bestenlisten:** Ein Eintrag trägt den Modus **nicht**, Einträge aus der 1.0-Zeit stammen aus klassischem Verhalten; im Wertungsbildschirm und im README steht, dass der Modus nicht gespeichert wird [B11]; Landebonus (höchstens 100 Punkte) ist klein gegenüber den Rettungspunkten. Wenn Lutz getrennte Listen will, wäre das eine neue Frage, nicht Teil von 1.1a (siehe Risiko 3).

## 8. Testplan (Swift Testing, `scripts/test.sh` im Hintergrund)

Neue Datei `Tests/RotorwachtCoreTests/FlightFeelTests.swift` und Ergänzungen in `RescueTests`/`EndlessTests`:

1. **`classicMatchesLegacy` (Rückfall-Beweis) [B7]:** *Vor* der Änderung werden aus dem heutigen Code Referenzwerte erzeugt (Schritt 0 im Bau, `git stash` nicht nutzen: kleines Hilfsprogramm oder einmaliger Testlauf, Zahlen in die Testdatei eintragen): für drei Einsätze (Hochwasser, Waldbrand, Tunnel/Brücken) lässt der Autopilot 60 s fliegen, aufgezeichnet werden x, y, vx, vy, tilt, fuel jeder 60. Schritt. Der Test fliegt dasselbe mit `.classic` und verlangt Gleichheit (Genauigkeit 1e-9, wegen `sin`/`exp` auf verschiedenen CPUs). Er deckt außerdem Gamepad-Eingabe (`axisX`/`axisY`), vereiste und überhitzte Läufe (`flownSpec`) und schwankende Decks (`heaves`) ab und vergleicht den vollständigen `HelicopterState` (Equatable) samt Ereignisliste, nicht nur einzelne Zahlen. Besser als hartkodierte Zahlen, wenn der Aufwand klein ist: eine eingefrorene Kopie der alten `step`-Funktion als Testhilfe (nur im Testziel) und Vergleich über viele zufällige Eingabefolgen. Dazu ein Test, dass `PilotInput`-Sequenzen (Tippen, Halten, Wechsel) gleich bleiben.
2. **`thrustLagDelaysAcceleration`:** verfeinert: 0,1 s nach Druck ist `vx` kleiner als klassisch, nach 2 s beinahe gleich (Differenz < 8 %). `cmdX` erreicht nach 0,37 s mindestens 0,9; bei Stick-Eingabe 0,5 (`axisX`) konvergiert `cmdX` gegen 0,5, nicht gegen 1 [B8].
3. **`tiltNeverExceedsMaxAndSettles`:** Neigung bleibt ≤ `maxTilt` · 1,0, Überschwingen < 5 %, Ruhe nach Stopp in 1,5 s < 0,02.
4. **`groundEffectSlowsDescentNearGround`:** Fall aus 25 Einheiten mit `down`: Aufprallgeschwindigkeit verfeinert < klassisch; aus 400 Einheiten Höhe zu Beginn gleich schnell wie klassisch bis 170 Einheiten über dem Boden; Steigen und Schweben unverändert (`hoversWithoutInput` bleibt grün).
5. **`softLandingGrades`:** Aufsetzen mit vy −20 (sanft), −60 (normal), −120 (hart, Schaden > 0); mit seitlichem Tempo 40 oder Neigung 0,2 nicht sanft; Wasser wird nicht gewertet; klassisch sendet kein `.landed`.
6. **`softLandingBonusIsLimitedAndNeedsWork`:** Bonus nur im Lager, an Rettungspunkt oder Außenstelle; nicht in der freien Landschaft; höchstens `softLandingLimit` Zahlungen je Einsatz; `livePoints` und `MissionResult.landingBonus` stimmen; Sterne gleich mit und ohne Bonus.
7. **`autopilotSolvesAllMissionsRefined`:** alle Einsätze der `MissionLibrary` × fünf Stufen mit `.refined` (Kriterien oben), **und zusätzlich [B3]** mit `AutoPilot(underBridges: true)` auf allen Einsätzen mit Brücken (Mindestanforderung: `Scoring.bridgeBonus` wird wie im klassischen Lauf mindestens einmal gezahlt, nicht nur „nicht gescheitert“) und mit `AutoPilot(fireFirst: true)` auf den Feuer-Einsätzen (Schweben mit `cruise` bei Höhe 85, Löschen gelingt). Die Kriterien „Zeit höchstens 1,15-fach“ und „Sterne ≥ klassisch“ werden erst **nach einem Messlauf** festgelegt (Sterne hängen an der Zeit und können in knappen Einsätzen flackern): Messwerte klassisch und verfeinert in die Testdatei schreiben, Schwelle daraus ableiten; Fehlermeldung nennt Einsatz, Stufe und Seed. Zusatztests: Winde, Tore (Stufe pro) und Blitzausweichen wie oben. Zusätzlich `autopilotSolvesEndlessSeedsRefined`: dasselbe Muster wie `EndlessTests` Zeile ~52 (alle Basen, mehrere Stufen, die dort verwendeten Seeds) mit `isSolvable(…, feel: .refined)`.
8. **`generationIsIndependentOfFeelSetting`:** `generate(seed:stage:…)` liefert denselben Einsatz (gleiche JSON-Darstellung) mit und ohne die neue Prüfung, solange beide Feels bestehen (Seeds aus `EndlessTests`).
9. **`autopilotLandingsStayWithoutDamage`:** Beim Autopiloten treten in `.refined` keine `.touchdown`-Ereignisse mit Schaden > 0 auf (alle Einsätze, Stufe mittel).
10. **`gearIsPurelyVisual`:** zwei Läufe mit Federung an und aus (nur `gearOmega` verändert) liefern gleiche `heli.x/y/vx/vy`, gleiche Ereignisse; `gear` klingt innerhalb 1 s unter 0,02 ab.
11. **`gustWobbleIsPurelyVisual`** (zusätzlich [B5]: in den ersten 2 s ohne Böe und nach `respawn` keine Amplitude über 0,01 rad; [B9]: `tilt` bleibt in beiden Läufen bit-identisch): gleiche Läufe mit `gustWobble` 0 und 0,07 haben identische Flugbahn und Schaden; `wobble` zeigt bei Böen Amplitude > 0.01 rad und bleibt ≤ 0,12 rad.
12. **`washClearsSmokeOnly`** (zusätzlich [B12]: Flugbahn gleich zwischen `.classic` und einem Feel, bei dem nur `washSmokeClear` gesetzt ist, sonst klassisch): `rotorWash` am Boden mit Motor = 1 (klassisch gleich `1 − h/110` für alle h); verfeinert bei h ≥ 110 gleich 0, ohne Motor 0; `smoke` verfeinert < klassisch bei Rauch und Wash > 0; `heat`, `fire.cells`, `drops`, Personenzustände identisch zu klassisch bei gleichem Eingabeverlauf (**Beweis „nie die Flugbahn“**).
13. **`flightSettingsRoundTrip`:** `FlightSettings` Codable hin und zurück; fehlender Schlüssel ergibt Standard (verfeinert, Vorausschau an); `FlightFeel.of(.refined, cameraLookAhead: false)` hat Kamera-Konstanten gleich `classic`.
14. **Kamera:** die Kameraformel liegt als reine Funktion `CameraLook.target(heli:feel:…)` im Core (testbar): klassisch gleich der heutigen Formel; verfeinert hält |lookX| ≤ 260 und lässt den Hubschrauber im Bild.
15. **Neue Felder und Wiederaufnahme [Hinweise Opus]:** `respawnResetsFeelState` (alle neuen Felder wieder 0, `windSlow` mit aktuellem Wind belegt); `pauseResumeIsDeterministic` (gleiche Schrittfolge nach Pause ergibt gleiches Ergebnis; die Pause hängt am Akkumulator in `GameScene`, nicht an der Simulation).
16. **Manuell/Bilder (nicht automatisierbar):** `DebugShots` mit `ROTORWACHT_FEEL=classic|refined` auf drei Einsätzen, Abwindbilder je Untergrund, Federung (Folge von Bildern beim Aufsetzen), Kamera an Tunnel und Brücke. **Spielgefühl** prüft Lutz mit der Hand (Tastatur und Gamepad); dafür der Schalter.

Alle bestehenden Tests (222) müssen unverändert grün bleiben, ohne dass ein Wert in ihnen angepasst wird.

## 9. Risiken und Rückfall

1. **Autopilot gegen Trägheit (höchstes Risiko).** Pendeln im Landebereich oder zu langsames Warten an Toren kann Einsätze auf einer der 50 Kombinationen kippen. Gegenmaßnahmen in fester Reihenfolge (Abschnitt 5, Punkt 5); Messgröße ist Test 7. **Rückfall:** `thrustLag` auf 0 setzen (nur Zahl in `refined`): die **waagrechte Bewegung** ist dann identisch zu klassisch und die Autopilot-Vorhersage entfällt. Bodeneffekt, Neigung zweiter Ordnung und Landewertung bleiben als Unterschiede (sie ändern Flugbahn bzw. Ereignisse). Vollständig klassisch ist nur `FlightMode.classic` [B6].
2. **Endlos-Seeds und Prüfkosten.** Die doppelte Prüfung verlangsamt die Erzeugung und kann Seeds, die unter „verfeinert“ scheitern, entschärfen, sodass derselbe Seed anders aussieht als in 1.0 (Bestenliste-Vergleichbarkeit der Endlos-Stufen). **Rückfall:** Laufzeitprüfung nur mit `.classic` (Seeds identisch zu 1.0.0), `.refined`-Prüfung nur als Test über viele Seeds.
3. **Spielgefühl nicht per Test prüfbar und Vergleichbarkeit der Punkte.** Werte wie 0,16 s, 0,30, ω 14 sind geschätzt; ob es „besser“ ist, entscheidet nur die Hand (Lutz), per Schalter jederzeit klassisch. Der Landebonus gilt nur in „verfeinert“ (höchstens 100 Punkte), Bestenlisten mischen die Modi. **Rückfall:** `landingBonus` auf 0 setzen oder Modus in der Liste sichtbar machen (Entscheidung von Lutz).
4. Kleinere Risiken: Bodeneffekt verlängert den Landeanflug leicht (Zeit-Test, Faktor 1,15); zusätzlicher `maxSurface`-Aufruf je Schritt (Endlos-Prüfung messen); Abwind-Teilchen und Funken kosten Bildrate (Teilchenobergrenze, Feinschliff und Effektstufe in 1.1b); `HelicopterState`-Vergleiche in Tests wegen neuer Felder (Standard 0 lässt sie unverändert); Kamera-Vorausschau gegen Wand kann Wartende aus dem Bild nehmen (Kontrolle mit Bildern).

## 10. Reihenfolge im Bau (für die Bau-Sitzung)

0. Referenzwerte für Test 1 aus dem **heutigen** Code erzeugen und einchecken (Test zuerst, ergibt grün).
1. `FlightFeel`, `FlightSettings`, Zustandsfelder, `feel`-Parameter mit Standard `.classic`; Test 1 bleibt grün.
2. Trägheit (Schub, Neigung) + Tests 2, 3; Autopilot-Vorhersage; Test 7 (zunächst nur wenige Einsätze, dann alle).
3. Bodeneffekt, Federung, Landewertung, Bonus + Tests 4, 5, 6, 9, 10.
4. Böenwackeln, Abwind-Kennwert und Rauch + Tests 11, 12.
5. Endlos-Prüfung beider Feels + Tests 7 (Seeds), 8; Zeit messen.
6. App: Einstellung, `FlightSettingsView`, Kamera, Rumpf-Darstellung, Abwind-Teilchen, Landemeldung; Test 13, 14; Bilder (Test 15).
7. `CHANGELOG.md` (ohne Versionsnummer, als 1.1.0-Zwischenstand), `CLAUDE.md`-Abschnitt „Flug“ kurz ergänzen, `scripts/test.sh` komplett im Hintergrund.
Opus prüft danach den Diff (ein Durchlauf je Block).

---

# Detailentwurf 1.1d Missionen

Stand: 04.12.2026, Entwurf von Sonnet. Risiko mittel (Einsatz-JSON, Simulation, Bestenliste). Alles Neue ist optional; alle zehn bestehenden Dateien bleiben unverändert gültig, der Spielstand (`progress.json`, `highscores.json`) bekommt kein neues Pflichtfeld und keine Migration.

## 1. Zwischenziele und Wellen (Punkt 10)

**Neue optionale Felder** in `Mission` (`Objectives.swift`, neue Datei im Core):

- `objectives: [Objective]?` mit `id`, `kind`, `title` (Kurzform für die Anzeige), optional `start` und `done` (Funktext), optional `after` (Kennung eines anderen Ziels: erst wenn das erledigt ist, wird dieses aktiv), `bonus` (Punkte, Standard `Scoring.objectiveBonus` = 150).
  - `kind: "land"`: am Ort `x` (Breite `width`, Standard 140) mit dem Hubschrauber **stehen** (gelandet, nicht im Wasser, Tempo 0) für `seconds` (Standard 5, Fortschritt zählt hoch, fällt bei Abheben langsam zurück). Beispiel: Funkmast instand setzen.
  - `kind: "evacuate"`: erledigt, wenn alle Menschen des Rettungspunkts `point` entschieden sind (gerettet, verloren oder verletzt); der Bonus kommt nur, wenn alle gerettet wurden. Beispiel: erst die Schule räumen, dann geht die nächste Meldung ein.
- `waves: [Wave]?` mit `id`, `points` (Kennungen von Rettungspunkten), entweder `time` (Sekunden nach Start) oder `after` (Ziel-Kennung, plus `delay` Sekunden), optional `text` (Funkmeldung). Die Menschen dieser Punkte sind bis dahin **nicht da**: neuer `PersonState.pending` (unsichtbar, nicht abholbar, nicht gefährdet, zählt aber zur Gesamtzahl und hält den Einsatz offen). Zur Welle werden sie `.waiting`.

**Simulation:** `stepGoals` in `MissionSimulation.step` (nach `updateHazards`), Zustand `goals: GoalState` (Status je Ziel `locked|active|done`, Fortschritt, fällige Wellen). Neue Ereignisse `objectiveStarted(index:text:)`, `objectiveDone(index:text:points:)`, `waveCalled(index:text:)`; der Text steckt im Ereignis, damit `RadioDirector` rein aus Ereignissen arbeitet (Prioritäten: Welle dringend, Ziel normal). Bonus in `ScoreTally.objectiveBonus`, `livePoints`, `MissionResult.objectiveBonus` (Standard 0, `init` bleibt aufrufbar wie bisher). Sterne unverändert.

**Prüfung `validate`:** eindeutige Kennungen, `after` verweist auf ein anderes Ziel ohne Kreis, Wellenpunkte existieren und stehen in höchstens einer Welle, jede Welle hat genau `time` oder `after`, `time` höchstens 45 % von `timeLimit` (so gilt es auch auf Profi mit skalierter Zeit), `land`-Ort liegt in der Welt, Gelände dort innerhalb von 6 Einheiten eben und höher als `highestWater + 20`, `seconds` 1 bis 20.

**Stufen:** `scaled(for:)` skaliert `time` und `delay` der Wellen mit `level.time` (gleicher Anteil der Zeit). Rohwerte von `Difficulty` bleiben.

**Nicht in Endlos und Übungsmodus:** `EndlessGenerator` und `practiced` setzen `objectives` und `waves` auf `nil` (die Punkte sind dann von Anfang an da, wie in 1.0.0); dadurch bleiben die Endlos-Seeds und Übungskurse gleich.

**Autopilot:** `pickTarget` kennt aktive `land`-Ziele (Ziel anfliegen, wenn nichts an Bord ist; sonst erst abliefern) und bleibt stehen, solange der Fortschritt läuft; ohne offene Punkte, aber mit wartender Welle oder offenem Ziel, wartet er im Lager bzw. fliegt das Ziel an. `pending`-Menschen zählt er nicht als offene Punkte.

**Die zwei Einsätze:**

- **Wüste** (Sandsturm, keine Uhr, die Menschen töten könnte): Ziel `funk` „Funkmast instand setzen“ (Landen auf ebener Stelle zwischen Station und Jeep), danach Welle `nachricht` mit den Punkten `jeep` und `brunnen` („Funk steht. Zwei weitere Notrufe.“). Erst Funkmast, dann evakuieren.
- **Pass** (Schneesturm): Welle `zweiter-ruf` mit `passhaus` bei 150 s („Zweite Meldung: Passhaus meldet Eingeschlossene.“). Reine zweite Welle ohne Ziel.
- Falls der Autopilot eines der Bauten auf einer Stufe nicht löst, wird der Einsatz angepasst (Zeitpunkt, Ort), nie die Stufenwerte.

**App:** Zeile „Ziel: …“ im HUD (mit Fortschrittsbalken bei `land`), Mast mit Ring an der Stelle (`ObjectiveLayer.swift`, nur SpriteKit-Formen, ohne Blender), Wartende der Welle erscheinen erst bei Aufruf, Funkmeldung über das vorhandene Funksystem, Zeile „Bonus Ziele“ in der Wertung, Mini-Karte zeigt Punkte erst ab Aufruf.

## 2. Tageszeit und Wetter je Durchlauf (Punkt 11)

**Optionales Feld** `variation: VariationSpec?` mit den erlaubten Grenzen: `skies` (erlaubte Himmel: `"day"` = der Himmel des Einsatzes, `"dusk"` wo er Nacht war, und `"night"`), `precipitations` (`"none"`, `"rain"`), `fogMax` (stärkste Nebelbank, 0 = keine, höchstens 0,5), `gustMax` (stärkste zusätzliche Böe, höchstens 40). `Mission.drawn(seed:)` ist **rein und deterministisch** (`SeededRandom`): wählt Himmel, Niederschlag, ob und wann eine Nebelbank kommt (Start 15 bis 45 % der Zeit, 30 bis 50 s, überall) und eine Zusatzböe; liefert den Einsatz mit gesetzter `atmosphere` und ergänztem `weather` plus ein Kennzeichen `RunLook` (`label`, z. B. „Nacht, Regen“). Gleicher Seed gibt gleichen Einsatz; Seed 0 gibt den Einsatz wie geschrieben.

**Lösbarkeit:** `validate` prüft die Grenzen; ein Test lässt den Autopiloten jeden Einsatz mit `variation` auf allen fünf Stufen über mehrere Seeds lösen (nicht gescheitert, mindestens ein Stern). Einsätze ohne Feld bleiben unverändert (keine Wirkung).

**Vergleichbarkeit:** Schalter im Startmenü „Durchläufe: wechselnd | wie geschrieben“ (UserDefaults `variation`, Standard wechselnd). Bestenliste: `ScoreEntry.look: String?` (optional, alte Dateien laden unverändert); die Liste zeigt die Kennzeichnung klein hinter dem Namen, Wertungskarte zeigt sie unter der Überschrift. Übungsmodus und Endlos: nie gewürfelt.

**Gewählt:** hochwasser (Tag/Nacht, Regen, Nebel, Böe), waldbrand (Tag/Nacht, Böe, kein Regen), altstadt (Tag/Nacht, Nebel), staudamm (Tag/Nacht, Regen, Böe), wueste (Tag/Nacht, Böe). Küste, Pass, Vulkan, Gebirge und Bohrinsel behalten ihr Wetter (Look gehört zum Einsatz).

## 3. Rang (Punkt 12)

Neun Stufen, **abgeleitet**, nie gespeichert: `Rank` (Core, `Rank.swift`) mit eigenen deutschen Namen: Anwärter, Helfer, Retter, Rettungsflieger, Bergungsflieger, Staffelflieger, Staffelführer, Rettungsmeister, Einsatzleiter. Rangpunkte = Summe über alle Einsätze und Stufen (`PlayerProgress.records`) von Sterne × Gewicht der Stufe (Anfänger 1, Leicht 2, Mittel 3, Schwer 4, Profi 5); höchstens 450. Schwellen 0, 4, 12, 24, 40, 62, 90, 130, 190. `PlayerProgress.rankPoints`, `.rank`, `RankStanding` (Rang, Punkte, nächster Rang, fehlende Punkte). Endlos und Üben zählen nicht. Ein Stern auf Mittel (3 Punkte) bringt noch keinen Rang, drei Einsätze mit je einem Stern auf Mittel den „Retter“, alles auf Mittel mit drei Sternen (90) den „Staffelführer“, der Einsatzleiter braucht (190) viel Profi und Schwer.

**Anzeige:** Startmenü: Zeile unter der Überschrift „Rang · Retter · 14 von 24 bis Rettungsflieger“ mit Haarlinien-Balken (`RankBadge`, Designsprache lurohome). Wertungskarte: Zeile „Rang“, und „Befördert zum …“, wenn dieser Durchlauf den Rang erhöht hat (Rang vor und nach `progress.record`).

## 4. Tests (Core, Swift Testing)

Objectives/Waves: Dateien ohne Felder laden gleich (alle zehn); `validate`-Fehler je Regel; Welle nach Zeit, Welle nach Ziel mit Verzögerung; `pending`-Menschen sind nicht abholbar, halten den Einsatz offen, zählen in `total`; Ziel `land` (Fortschritt, Rückgang, Bonus, nur einmal), Ziel `evacuate` (Bonus nur wenn alle gerettet), Kette `after`; Ereignisse und Funktexte; Stufen skalieren Wellenzeit; Endlos/Üben ohne Felder; Autopilot löst Wüste und Pass auf allen fünf Stufen (klassisch und verfeinert).
Variation: gleicher Seed gleicher Einsatz, Seed 0 = Original, Grenzen eingehalten über viele Seeds, `validate`, Autopilot über Seeds und Stufen, alte Bestenliste lädt, neues Kennzeichen wird gespeichert.
Rang: Schwellen, Monotonie, Höchstwert, leere Fortschrittsdatei, alte Datei mit drei Stufen, Befördern vor/nach `record`.

## 5. Reihenfolge im Bau und Commits

1. Entwurf (dieser Abschnitt).
2. Core: Zwischenziele und Wellen mit Tests, dann Einsatzdateien (Wüste, Pass).
3. Core: Rang mit Tests.
4. Core: Variation mit Tests, Einsatzdateien.
5. App: HUD-Zeile, Mast, Wartende, Rang, Schalter, Kennzeichen; Bildschirmfotos nach `docs/bilder/1.1d/`.
6. Doku (CHANGELOG 1.1.0, CLAUDE.md).

Ungeprüft bleibt das Spielgefühl (Zeitpunkt der Welle, Länge des Landens am Mast, Rangschwellen, ob Nacht und Regen sich gut anfühlen); das braucht Lutz' Hand.
