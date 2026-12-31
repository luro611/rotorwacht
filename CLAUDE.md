# Rotorwacht

Eigenes Hubschrauber-Rettungsspiel für den Mac, nur zum eigenen Gebrauch. Inspiriert vom Genre des C64-Spiels Choplifter, das Lutz früher gern gespielt hat, aber **kein Nachbau**: eigenes Thema (Katastrophenrettung), eigener Name, eigene Figuren, Grafiken, Einsätze, Musik und Geräusche, in heutiger Grafik.

## Stand

- **Vorbereitet:** 1.8.0 (31.12.2026, drei neue Einsätze Gletscher, Hafen, Freizeitpark; jetzt 15) liegt auf `main`, Notizen in `dist/notizen-1.8.0.html`; Lutz startet `scripts/veroeffentlichen.sh`.
- **Phase:** Version 1.7.0 (31.12.2026, Hintergründe mit Bauwerken) ist veröffentlicht; davor 1.6.0 (22.12.2026) (lurohome.de, Appcast, GitHub-Release `v1.6.0`; Lutz hat das Update eingespielt, läuft): Steinschlag mit Warnringen und Schonzeit, Fachwerkhäuser im Altstadt-Vordergrund, Hintergründe mit mehr Raumtiefe.
- **Offen:** Hintergründe fotorealistischer bräuchte eigene Geometrie je Einsatz; Spielgefühl (Gamepad, Wellenzeit, Mast, Rangschwellen 210/230, Nacht/Regen), Musik 1.2b, englische Texte lesen; Zertifikatssicherung `~/Rotorwacht-Signatur-Sicherung` in KeePass und außerhalb des Macs ablegen, dann Ordner löschen.
- **Veröffentlichen:** Claude baut, merged und bereitet Notizen `dist/notizen-<Version>.html` vor, ohne auf Zuruf zu warten; Lutz startet dann nur `scripts/veroeffentlichen.sh` im eigenen Terminal (Signieren, Upload, Webseite, Tag, Push, Release in einem Zug).
- **Frühere Stände** (Einzelheiten im `CHANGELOG.md`): 1.5.0 Hintergrund-Ebenen und Einsatz 12, 1.4.0 Deutsch/Englisch, 1.3.0 Selbstaktualisierung, 1.2.0 Steinbruch, 1.1.0 Finesse (`docs/planung/11 Finesse 1.1.md`).
- **1.1a Flug:** Einstellung „Flugverhalten klassisch | verfeinert“ (Standard verfeinert, `FlightFeel.swift`, `FlightSettingsView`), Schubverzögerung, Bodeneffekt, Federung, Landewertung, Böenwackeln, Rotorabwind, Autopilot mit Vorhersage; klassisch = exakt 1.0.0 (`Tests/…/LegacyPhysics.swift`).
- **1.1b Effekte:** Einstellung „Effekte hoch | niedrig“ (`EffectSettings`/`EffectBudget`, `EffectsLayer.swift`), Dampf, Spritzer, Feuerschein, Funken, weicher Rotor, Scheinwerferkegel; nur Darstellung. `ROTORWACHT_EFFECTS=high|low`.
- **1.1c Ton:** Geräuschkulisse (`Soundscape.swift`) und Funk als Text (`Radio.swift`, `RadioStrip`, `SoundSettings.radioOn/radioVolume`). Klang nur per Kennzahlen geprüft; Punkt 9 (Musik feilen) wartet auf Lutz' Ohren.
- **1.1d Missionen:** Zwischenziele und Wellen (`objectives`, `waves`, `Objectives.swift`, `PersonState.pending`, `ObjectiveLayer.swift`; Wüste mit Funkmast, Pass mit zweiter Meldung), Tageszeit und Wetter je Durchlauf (`variation`, `Variation.swift`, `Mission.drawn(seed:)`, Schalter „Durchläufe“, `ScoreEntry.look`), Rang (`Rank.swift`, neun Stufen, abgeleitet aus dem Fortschritt, `RankViews.swift`). Endlos und Üben spielen über `Mission.withoutGoals()` ohne Ziele und Wellen und würfeln nie. Bilder `docs/bilder/1.1d/`.
- **Spielgefühl braucht Lutz' Hand** (Flug, Effekte, Ton, Wellenzeit, Dauer am Mast, Rangschwellen, Nacht und Regen).
- **Davor:** 0.10.0 (Grafik) und 0.9.0 sind auf `main` gemergt, ohne Tag; 0.8.1/0.8.0, 0.7.0, 0.6.0, 0.5.0, 0.4.0, 0.3.0 tragen Tags (`v0.1.0` bis `v0.8.1`). Genaue Stände je Version im `CHANGELOG.md`.
- Bis 19.11.2026 hieß das Projekt „Wühltisch“ (erster Entwurf mit Kaufhaus-Thema, Missverständnis: gemeint war Choplifter, nicht „Shoplifter“).

- **Hintergründe 1.5 (Zweig `claude/hintergruende-140`, nicht gemergt):** Schicht `near-<einsatz>` (Parallax 0,5), Altstadt-Häuser, neue Menschen und Hubschrauber, Einsatz 12 `tunnel`. Siehe CHANGELOG „Unreleased“. `art/panorama.py --layer=near` rendert nur die mittlere Schicht.

## Bauen und Testen

- `scripts/install.sh [--open]` baut und legt die App unter /Applications ab (Start per Doppelklick oder Spotlight, kein Terminal nötig). `scripts/build.sh [--run]` baut `build/Rotorwacht.app` mit `swiftc` (nur Command Line Tools, kein Xcode). `scripts/test.sh` führt die Tests (Swift Testing) aus.
- **Warum nicht `swift build`:** Die installierte Toolchain (CLT 27.2) hat eine unpassende Paketverwaltung (`PackageDescription` lässt sich nicht linken, XCBuild bricht ab), `swift build`/`swift test` laufen hier nicht. `Package.swift` liegt trotzdem bei und sollte mit Xcode oder einer heilen Toolchain funktionieren (nicht geprüft). Kein XCTest in den CLT, daher Swift Testing.
- Code: `Sources/RotorwachtCore` (Logik, ohne UI, getestet), `Sources/Rotorwacht` (App). Neue Bausteine 0.9: `Climate.swift` (`heave` am Rettungspunkt, `icing`, `heatwave`, Flows `surge`; die Simulation führt `live` mit den schwankenden Decks). Stufen: `Difficulty` (beginner, easy, medium, hard, pro; Rohwerte der alten nie ändern). Einsätze als JSON in `Sources/RotorwachtCore/Missions/` (`MissionLibrary.all` listet die im Menü angebotenen, in Reihenfolge). Feuer: `Fire.swift` (Zellen, Ausbreitung, Löschen), Tank und Tropfen in `MissionSimulation`. Gefahren-Bausteine (`Hazards.swift` Daten und Zustand, `SimHazards.swift` Regeln; Durchfahrten `passages` in `Passages.swift`: Brücken sind nur ein Deck (`deckTop`, Bonus `Scoring.bridgeBonus`), Tunnel sind Berge mit Shuttern, Engstellen `narrows` und Stufenvarianten `levels` (`Passage.variant`); löschbare Lava in `Lava.swift`, Entwurf in `docs/planung/05 Mehr Spannung.md`, Darstellung `PassageLayer.swift`, Bilder `art/passages.py`; Übungsmodus `Practice.swift`, Bestenliste `HighScores.swift`, Ansicht `HighScoreViews.swift`): Gewitterzellen `storms`, Salven `volleys` (Trümmer, Lavabrocken), Bodenströme `flows` (Lava, Lawine), Seilwinde (`access: "winch"` am Rettungspunkt), `outposts`, Seegang `flood.swell`, `atmosphere`, `look`; alle Felder optional. Stufen: `Difficulty.swift` (`Mission.scaled(for:)`), Fortschritt: `PlayerProgress.swift`. Die App zeichnet die Gefahren in `HazardLayer.swift` (Weltebene) und `AtmosphereLayer.swift` (Wetter, Nacht, Blitzlicht), Landschaftsstile in `ArtLooks.swift`.
- Hindernisse und Wetter (0.7a): `obstacles` (`Obstacles.swift`: Hochspannungsleitung, Kran, Seilbahn, Windrad; Zeitfunktionen für Treffer und Bild, Hülle immer überfliegbar, Prüfung in `validate`) und `weather` (`Weather.swift`: `gust`, `windShift`, `fog`, `thunder` mit Vorwarnung; Gewitter erzeugt abgeleitete `StormCell`s mit `until`). App: `ObstacleLayer.swift`, Wetter und Windsack in `AtmosphereLayer.swift` (auch ohne `atmosphere`), Bilder `art/obstacles.py`. Entwurf: `docs/planung/06 Abwechslung 0.7.md`. Der Autopilot fliegt über die Hülle (`obstacleInput` in `AutoPilot.swift`).
- Neue Dateien 1.1d im Core: `Objectives.swift`, `Variation.swift`, `Rank.swift`; Tests `ObjectiveTests`, `VariationTests`, `RankTests`.
- Koordinaten: x nach rechts, y nach oben, Einheiten = Bildpunkte der 1280x720-Szene. Das Lager steht rechts.
- Entwicklungshilfe: `ROTORWACHT_AGE=<s>` und `ROTORWACHT_POUR=<x>` spulen die Zeit vor und werfen Wasser ab; `ROTORWACHT_SHOTS=<Ordner>` (mit `ROTORWACHT_MISSION=<id>`, `ROTORWACHT_UNLOCK_ALL=1` und `ROTORWACHT_TIMES=10,20,…` für die Zeitpunkte) startet den Einsatz mit Autopilot und legt Bildschirmfotos ab (`DebugShots.swift`). Der Fortschritt wird dabei nicht angefasst.

## Flugverhalten (seit 1.1a)

- `FlightFeel` (`Sources/RotorwachtCore/FlightFeel.swift`) hält alle Zahlen; `FlightFeel.classic` ist das Verhalten von 1.0.0, `.refined` das neue. `MissionSimulation(mission:spec:feel:)` und `HelicopterPhysics.step(…, feel:)` haben den Standard `.classic`, nur die App (aus `FlightSettings`, UserDefaults-Schlüssel `flight`) und neue Tests setzen `.refined`. Wirkt ab dem nächsten Einsatz; der Modus steht nicht in den Bestenlisten.
- Echte Physik nur: Schubverzögerung `thrustLag` (`cmdX`) und Bodeneffekt (nur beim Sinken). Nur Darstellung: Federung (`gear`), Böenwackeln (`wobble`), Rotorabwind (`rotorWash`, einzig der Rauch-Schleier hängt daran), Kamera (`CameraLook`).
- Landewertung `SimEvent.landed`, Bonus `Scoring.softLandingLimit`, Bezahlung erst bei Arbeit und nach 80 Einheiten Höhe.
- Autopilot: neue Logik nur bei `feel.thrustLag > 0` (klassisch bleibt bitgleich): `horizontalKeys` mit Vorhersage, Winde, Tore (`lead` + `commit`), Landebereich, Blitzausweichen, Fluten, Feuer mit Tankreserve. Der Endlos-Lauf prüft mit dem Flugverhalten des Spielers (`EndlessRun.feel`, `generate(…, feel:)`); klassisch gibt dieselben Seeds wie 1.0.0.
- Entwicklungshilfe: `ROTORWACHT_FEEL=classic|refined` für `DebugShots`. `scripts/build.sh` und `pack.sh` lesen die Version nur aus Überschriften `## [x.y.z]` (nicht aus „Unreleased“).

## Sprachen (seit 1.4)

- Deutsch ist die Quellsprache im Code: jeder sichtbare Text als `tr("Deutscher Text")`, mit Zahlen/Namen als Format `tr("%d an Bord.", n)`; Englisch steht in `Sources/RotorwachtCore/L10nTables+*.swift`. SwiftUI-Literale (`Text("…")`, `Button("…")`) immer mit `tr`, sonst meldet `L10nTests`. Einsatztexte englisch in `Missions/en/<id>.json` (`MissionTexts`). Funk ist immer englisch (`RadioMessage(en:de:)`), deutsch nur als kleine Übersetzung. `ROTORWACHT_LANG=de|en`.

## Musik (seit 0.5.0)

- Alles synthetisch, keine Tondateien. Core: `Music.swift` (Themen `MusicTheme`, Tonleitern, 8-Takt-Form, `MusicScore`), `MusicSynth.swift` (Sequenzer, Stimmen, Echo, Limiter; keine Allokation beim Rendern), `MusicMixer.swift` (Überblenden, Nutzerlautstärke, Pause), `MusicIntensity.swift` (`IntensityTracker`, `SoundSettings`). App: `MusicPlayer.swift` (eigene AVAudioEngine, getrennt von `AudioEngine` für Effekte), `SoundSettingsView.swift`. `AppModel` füttert die Intensität aus dem `HUDSnapshot`.
- Neue Einsatz-Musik: `MusicTheme.forMission` ergänzen und `spec` im Enum; `MusicTests` verlangen ein eigenes Thema je Einsatz.
- Klang nur per Kennzahlen geprüft (Offline-Rendern), nicht abgehört.

## Grafik (seit 0.4.0)

- Alle Bilder kommen aus Blender (`brew install --cask blender`), erzeugt von Python-Skripten in `art/` (`lib.py`, `helicopter.py`, `people.py`, `pads.py`, `terrain.py`, `panorama.py`); `scripts/render-art.sh [heli|people|pads|terrain|panorama|passages|obstacles|clouds]` rendert neu. Die PNGs liegen in `Sources/Rotorwacht/Renders` (im Repository, rund 130 MB; jedes Neu-Rendern bleibt in der Git-Historie, nur rendern, was sich geändert hat). Maßstab: 16 pt je Meter, Pads 2 px je Einheit, Gelände 1,5 px.
- Geladen wird über `Renders.swift` (`Render.texture`, `HeliSprite`, `FigureSprite`, Pad-Sprites mit Anker in der Mitte der Landefläche aus `pads/pads.json`). Fehlende Bilder fallen für Gelände und Panoramen auf den alten Code zurück.
- Ändert sich ein Gelände oder ein Rettungspunkt in einer Einsatzdatei, muss `pads` und `terrain` neu gerendert werden. `PadTests` prüfen Flächen, Breite und Sprites.
- Hintergründe (0.10, 1.0 mit Gesteinsstruktur im Material, schrägen Graten und Talnebel `valley_mist`; 1,5 px je Einheit): `art/panorama.py` baut je Einsatz eine eigene Fern- und Hügelschicht (`FAR`, `HILL`, Dunstfarbe `SKYHAZE`, Licht `LIGHT`), Wolken aus `art/clouds.py` (`Renders/sky`, Menge und Tönung in `Look.clouds`). Der Nacht-Schleier steht in `Art.nightCone`. Tunnelbilder (`flank-`, `mass-`, `interior-`, `jamb-`, `narrow-<einsatz>-floor/roof`; Bauart je Einsatz in `ROCKS[...]['style']`: cave, gallery, vault), Brücken (`mass-` als flaches Deck, `pier-`, Bauart je Brücke in `BRIDGE_KIND`) und Shutterteile aus `art/passages.py`; ändert sich eine Durchfahrt oder ihr Gelände, `passages` neu rendern. `scripts/shots.sh <Ordner> [Einsatz …]` fotografiert feste Stellen.

## Planung

Liegt unter `docs/planung/`:

- `01 Offene Fragen.md`: Fragen zu Spielprinzip, Steuerung, Grafik und Technik
- `02 Spielkonzept.md`: freigegeben 19.11.2026 (Katastrophenrettung, sechs Einsätze, Umfang 0.1)

## Projekt-Eckdaten

- **Name:** Rotorwacht (Ordner und Repo `rotorwacht`).
- **Plattform:** GitHub `luro611/rotorwacht` (privat). Nicht Codeberg.
- **Lizenz:** MIT für den Code (`LICENSE`), CC BY 4.0 für eigene Grafik und Ton (`LICENSE-ASSETS.md`), Schriften OFL (festgelegt 20.11.2026).
- **Versionen:** 0.x bis zum ersten fertigen Stand, dann 1.0.0.
- **Technik:** native Mac-App mit Swift, SpriteKit und SwiftUI, unnotarisiert (kein Apple-Entwicklerkonto; nicht wieder ansprechen).
- **Steuerung:** Pfeiltasten zum Fliegen, Leertaste für Löschwasser, Esc Pause.
- **Grafik:** detailreiche, hochauflösende 2D-Grafik mit Parallax, Licht und Partikeln (kein Pixel-Look).

## Eigenständigkeit (verbindlich)

- Keine Namen, Figuren, Sprites, Levelpläne, Musik, Texte oder Bildschirmaufbauten aus Choplifter oder anderen bestehenden Spielen übernehmen, auch nicht abgewandelt. Kein Kriegs-/Geisel-Thema.
- Übernommen wird nur das allgemeine Spielprinzip (seitlich fliegen, Menschen abholen, zur Basis bringen).
- Grafik und Ton selbst erstellt oder frei lizenziert (CC0), Herkunft in `assets/QUELLEN.md`.
- Keine ROMs, Disk-Images oder Dateien des Originals ins Repository.

## Designsprache

Das Spielfeld hat eine eigene Grafik. Menü, Einstellungen und Über-Fenster folgen der Designsprache von lurohome (`/Users/luro/Documents/Projekte/Webseiten/lurohome/src/style.css`, Schriften aus `lurohome/src/fonts/`, hell und dunkel). Marke luro: Siegel kompakt auf dem Startbildschirm, Wortmarke als Fußzeile.

## Regeln

- Keine Zugangsdaten oder privaten Daten im Repository; Zugangsdaten nur in `.env`, im Repository nur `.env.example`.

## Updates (seit 1.3, Planung 13)

- Den Update-Schlüssel (`scripts/updates-schluessel.sh`, `update-vorbereiten.sh` ohne `--probe`) und das Zertifikat (`signatur-anlegen.sh`) benutzt **nur Lutz im eigenen Terminal**, nie eine Claude-Sitzung; im Schlüsselbund-Dialog für den Update-Schlüssel „Erlauben“, nie „Immer erlauben“; nur beim Signier-Zertifikat „Rotorwacht Signatur“ darf Lutz „Immer erlauben“ wählen (Entscheidung 19.12.2026, spart die sechs Fragen beim Signieren). Private Schlüssel nie ins Repository, nie in einen Chat.
- 1.3.0 wird erst veröffentlicht, wenn ein Testbau 1.3.1 per lokalem Probe-Appcast erfolgreich aktualisiert wurde (ohne Developer-ID ist ein Schlüsselwechsel nicht möglich). Vor dem Release prüft Fable (sonst Opus `/code-review max`) Signatur, Schlüssel und Installation.
