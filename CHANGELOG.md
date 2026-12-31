# Changelog

Versionen: 0.x bis zum ersten fertigen Stand, dann 1.0.0.

## [1.8.0] – 2026-12-31 – Drei neue Einsätze

- **Drei neue Einsätze** (jetzt 15): „Im Gletscherbruch“ (Vereisung, Seilwinde in den Spalten, Eislawinen), „Sturm im Hafen“ (Kräne, schwankende Decks, Seegang, Blitze) und „Stromausfall im Park“ (Nacht, Gewitter, Riesenrad und Achterbahn im Hintergrund). Je eigene Musik, Hintergründe, Deutsch und Englisch. Klang und Spielgefühl nicht von Hand geprüft.
- **Rang:** Die Schwelle zum Einsatzleiter steigt von 230 auf 280 Punkte. Wer mit 230 bis 279 Punkten Einsatzleiter war, ist nach dem Update wieder Rettungsmeister.

## [1.7.0] – 2026-12-31 – Hintergründe mit Bauwerken

- **Hintergründe mit eigener Geometrie:** Elf Hügelschichten haben jetzt Bauwerke passend zum Einsatz (Dörfer und Kapellen, Blockhütten und Feuerwachtürme, Stege, Seilbahn, Staumauer, Observatorium, Lehmbauten, Brecherwerk, Viadukt, ferne Bohrplattformen). Die Schicht liegt im Spiel 110 Einheiten höher, vorher waren ihre Bauwerke fast ganz verdeckt. Einzelne tief stehende Bauwerke bleiben an manchen Stellen hinter Bäumen und Gelände verborgen. Unter der Hügel- und der mittleren Schicht wird der unterste Bildstreifen gespiegelt fortgesetzt, damit bei tiefem Flug keine Kante sichtbar ist. Bilder: `docs/bilder/1.7/`.
- **Englische Texte:** korrigiert (einheitlich „Quarry Edge“, „flight model“, „lava bombs“, „Blizzard“, „Wildfire“).

## [1.6.0] – 2026-12-22 – Steinschlag, Fachwerk, Hintergründe

- **Altstadt, Steinschlag (Spielfehler):** Trümmer zielten fest auf die Landeflächen, kündigten sich nur mit einer allgemeinen Meldung an, sperrten 22 s und fielen nach dem Räumen sofort wieder auf denselben Platz; wer gerade landete oder einstieg, wurde erneut verschüttet. Jetzt: **Warnringe** mit Sekundenzähler und Staubrieseln an jeder Einschlagstelle, Warnton und Funkspruch („Nachbeben! Trümmer in 6 Sekunden“), 6 s Vorwarnung (vorher 3), Sperre 12 s (vorher 20–22) und eine **Schonzeit** (`grace`, 35 s): Auf einen gesperrten, gerade geräumten, benutzten oder angeflogenen Platz wird kein Stein gezielt, er fällt daneben. Neues optionales Feld `grace` an `volleys` (ohne Feld bleibt alles wie bisher, z. B. Steinbruch). Tests in `HazardTests` (`VolleyTests`).
- **Altstadt, Vordergrund:** Echte Fachwerkhäuser statt flacher Fassaden (`art/fachwerk.py`, nach Altstädten wie Quedlinburg, Celle, Goslar; eigene Geometrie): überkragende Obergeschosse auf Knaggen, Schwellen, Ständer, Fußstreben und Andreaskreuze, Fenster mit Rahmen, Sprossen, Läden und Blumenkästen, Giebel mit Gebälk und Ortgang, Ziegeldach mit Gauben und Schornstein, Material mit Putz, Eichenmaserung und Ziegelfugen. Rettungsdächer tragen ein Steingesims statt eines Dachs. Nur `terrain` der Altstadt neu gerendert. Bilder: `docs/bilder/1.6/`.
- **Hintergründe (A):** Das Hintergrundmaterial (`paint_material` in `art/panorama.py`) bekommt Raumtiefe: Kantenabdunklung (Ambient Occlusion) in Fugen und unter Dächern, großflächiger Tonwechsel gegen flache Flächen. Altstadt: tiefere, härtere Sonne und weniger Himmelslicht, dadurch klarere Schatten. Alle 36 Ebenen (far, hill, near) neu gerendert. Der Gewinn ist bewusst moderat; echte Fotoanmutung bräuchte eigene Geometrie je Einsatz. Bilder: `docs/bilder/1.6/vorher-/nachher-hintergrund-altstadt.jpg`.

## [1.5.1] – 2026-12-20 – Startmenü und Build

- **Startmenü:** Die Tonzeile war breiter als das Menü und drückte „Musik“, „Effekte“ und „Funk“ senkrecht untereinander. Jetzt zwei Zeilen (Musik und Effekte, Funk), Beschriftungen mit fester Breite. Gilt auch für die Pausenkarte. Bild: `docs/bilder/1.5.1/`.
- **Build:** `scripts/build.sh` bricht ab, wenn das Signieren der App oder eines Sparkle-Teils fehlschlägt, mit Meldung, und räumt das halb signierte `build/app` weg.
- **Anleitung:** Die zwölf Einsatzbilder und der Text „Zwölf Einsätze“ standen schon in 1.5.0, keine Änderung nötig.

## [1.5.0] – 2026-12-19 – Hintergründe 1.5 (Zweig `claude/hintergruende-140`)

Plastischere Hintergründe, Menschen, Hubschrauber und ein neuer Einsatz. Nichts davon ist veröffentlicht.
- **Altstadt:** Fachwerk- und Giebelhäuser im Panorama (`Kit.gable_house`: überkragende Obergeschosse, Gebälk, Fensterläden, Schornsteine), Fassaden im Gelände mit Fachwerk, Läden, Ziegeldach und Steinsockel statt Plattenbau-Fenstergitter. Jeder Block ist jetzt eine Häuserzeile aus einzelnen Häusern mit gestuften Dächern (Geländeprofil in `altstadt.json` geteilt, Dachflächen der Rettungspunkte unverändert), Ziegeldach, Ladengeschoss aus Stein mit Eingängen und Markisen, Obergeschosse nach Straßenhöhe.
- **Altstadt-Dächer:** Schornsteine, Gauben und Treppengiebel (`roof_props` in `art/terrain.py`).
- **Über Rotorwacht:** eigenes Fenster (Menü „Rotorwacht“ → Über) mit Siegel, Version, Urheber, Technik, Lizenzen und Kontakt (`AboutView.swift`, deutsch und englisch). Anleitung nennt zwölf Einsätze.
- **Gebirge:** Lawinen kommen später (170, 235, 300, 365 s statt 60 bis 165 s, in der Reihenfolge von Osten nach Westen, Warnzeit 12 s), Böen und Grundwind schwächer, Seilwinde verzeiht mehr (Zone ±52, Tempo bis 40, das Seil zieht den Hubschrauber bei verfeinertem Flug zur Mitte und dämpft die Drift, Fortschritt fällt langsamer zurück). Lawinengalerie innen: dunkler Fels mit Lampen statt flachem Himmel.
- **Fehler behoben:** Der Lichtkegel des Hubschraubers bleibt nach einem Absturz nicht mehr stehen (Nacht und Tunnel).
- **Mittlere Ebene `near-<einsatz>`** (Parallax 0,5, hinter dem Gelände, `NEAR` in `art/panorama.py`): Wälder, Zypressen, Palmen, Büsche, tote Bäume je Einsatz (neue Formen `Kit.shape`). Fehlt das Bild, bleibt es bei den zwei bisherigen Schichten.
- **Menschen:** Helm, Warnweste, Stiefel, Handschuhe, Gesicht, breitere Schultern, mehr Kleidung; 112 statt 64 Pixel je Meter.
- **Hubschrauber:** fünf Rotorblätter, dunkleres Glas, Sensorkugel unter der Nase, Blaulichtleiste, Antenne.
- **Küste, Bohrinsel:** Giebelhäuser und Fischerboote am Hafen, Tanker und Versorgungsboote auf See.
- **Einsatz 12 „Basistunnel“** (`tunnel`): zwei lange Tunnel (je 2100 Einheiten) durch ein Bergmassiv mit Schlucht dazwischen; drinnen wechseln Hindernisse vom Boden (steigen) und von der Decke (tauchen), dazu Tore mit Warnlicht. 13 Menschen am Nordportal, zwei Fahrten nötig. Neues Musikthema, Rangschwelle oben 230.

## [1.4.0] – 2026-12-18

Deutsch und Englisch (Planung 14).
- **Sprache:** Startmenü „Sprache: System | Deutsch | English“, gilt sofort (Einsätze werden neu geladen, Bestenlisten und Spielstände bleiben). Standard: Systemsprache, sonst Englisch. Alle Menüs, Anzeigen, Meldungen, Rang- und Stufennamen, Übungskurse, die Bedienungsanleitung und die 11 Einsätze (Titel, Beschreibungen, Rettungspunkte, Ziele) gibt es auf Englisch (`Missions/en/<id>.json`).
- **Funk** ist in beiden Sprachen englisch (Luftfahrt-Phraseologie, z. B. „Cabin full. Return to base.“); in der deutschen Fassung steht die deutsche Übersetzung klein darunter, abschaltbar mit „Funk übersetzen“ (`SoundSettings.radioTranslate`).
- Technik: `L10n.swift` (`tr("Deutscher Text")`, Format `tr("%d an Bord.", n)`), Tabellen `L10nTables+*.swift`, `MissionTexts.swift`; `L10nTests` prüfen, dass jeder Text eine Übersetzung hat und kein Oberflächentext ohne `tr` bleibt. `ROTORWACHT_LANG=de|en` für Entwicklung.
- Update-Fenster auf Deutsch (de und en in der `Info.plist`, vorher zeigte Sparkle Englisch).

## [1.3.1] – 2026-12-18

Hilfe-Menü und Bedienungsanleitung; zugleich die Version, mit der das Update 1.3.0 auf 1.3.1 über den Knopf ausprobiert wird.
- **Menü „Hilfe“** (wie bei Ordnerwerk): „Nach Updates suchen …“ und „Bedienungsanleitung“. Der Eintrag steht nicht mehr unter „Rotorwacht“; die Zeile „Updates“ im Startmenü bleibt.
- **Bedienungsanleitung** (`HelpView.swift`, eigenes Fenster, Designsprache lurohome, hell und dunkel): Ziel, Steuerung (Tastatur und Controller), Ablauf, Rettungspunkte und Landen, Treibstoff und Löschwasser, Wertung und Sterne, Stufen und Rang, Gefahren und Wetter, Üben und Endlos, Einstellungen, Updates. Aus dem Spiel abgeleitet (Eingaben, Wertung, Stufen, Rang).
- `ROTORWACHT_OPEN_HELP=1` öffnet die Anleitung beim Start (Entwicklungshilfe).

## [1.3.0] – 2026-12-18

Update-Knopf in der App. Ohne Tag, bis Lutz ihn ansagt; veröffentlicht wird erst nach bestandenem Testbau-Update (1.3.0 auf 1.3.1) und fertigen Handtests. Block a und b von 1.2 sind weiter offen.

### Updates in der App (Planung 13, Entwurf von Opus geprüft)
- Sparkle 2.10.1 eingebettet (`Vendor/Sparkle`, Prüfsummen), Knopf „Nach Updates suchen“ und Schalter „Automatisch“ im Startmenü und unter „Rotorwacht“ im Menü; erst aktiv mit Schlüssel (`update.conf`) und Ort „Programme“. Kein Update-Fenster und kein Neustart im Einsatz. Build-Nummer steigt mit der Version. Skripte (`release.sh`, `signatur-anlegen.sh`, `updates-schluessel.sh`, `update-vorbereiten.sh`, `update-pruefen.sh`) nach dem Vorbild von Ordnerwerk. Test: `scripts/updatetest/bauen.sh` baut eine eigene Test-App (andere Kennung, Probe-Schlüssel, http nur auf 127.0.0.1, nur in einer Kopie) und `scripts/updatetest/server.py` liefert die Fälle gut, alt, zip-kaputt, liste-kaputt aus.

## [1.2.0] – 2026-12-18

Einsatz 11 und das neue Startmenü-Bild. **Block 1.2a (Abstimmung von Gamepad-Stick, Wellen-, Mast- und Rangschwellen) und Block 1.2b (Musik feilen) sind offen** und warten auf Lutz' Rückmeldung; sie kommen in 1.2.1 oder 1.3. Die Rangschwelle des Einsatzleiters steht jetzt bei 210 (vorher 190), siehe Block 1.2c. Ohne Tag, bis Lutz ihn ansagt.

### Block 1.2c: Einsatz 11 „Felssturz im Steinbruch“ (Planung `docs/planung/12 Vorschlag 1.2.md`)
- Neuer Einsatz `steinbruch` (Look „canyon“, Gefahr `quarry`): Terrassen mit sechs Rettungspunkten, fallende Brocken (`volleys`, sperren Plätze), Abbruchkante mit Seilwinde, Kran, Tag oder Nacht je Durchlauf (`variation`). Ziel „Sprenganlage abschalten“, danach zweite Welle (Kantine, Pumpwerk). Eigenes Musikthema, Funk- und Startmeldung, Übungskurs „Felssturz“.
- Neue Bilder aus Blender (Pads, Gelände, Panorama nur für diesen Einsatz); Bilder `docs/bilder/1.2/`.
- **Rang:** Mit elf Einsätzen steigt die Schwelle des Einsatzleiters von 190 auf 210 Punkte, damit er nicht schon mit den leichteren Stufen erreichbar ist (die anderen Schwellen bleiben). Spielgefühl braucht Lutz' Hand.
- Autopilot löst den Einsatz auf allen Stufen und Varianten; 309 Tests grün.

## [1.1.0] – 2026-12-04

Finesse 1.1 (Planung `docs/planung/11 Finesse 1.1.md`): vier Blöcke, Flug, Effekte, Ton und Missionen, jeder von Opus geprüft. Ohne Tag; der Tag kommt nur auf Lutz' Wort. **Wüste (Einsatz 10) und Pass (Einsatz 9) spielen sich anders** (Ziel, zweite Welle, mehr Menschen und Punkte): alte Bestenlisten und Sterne dieser zwei Einsätze sind mit den neuen nicht vergleichbar. Mit der Variation sind auch die Listen der fünf gewürfelten Einsätze nicht mehr gleich schwer (gekennzeichnet).

### Block 1.1d: Missionen (Zwischenziele, Tageszeit und Wetter je Durchlauf, Rang)
- **Zwischenziele und Wellen** (`Objectives.swift`, Core): zwei neue optionale Felder in der Einsatz-JSON, alle bestehenden Dateien bleiben gültig. `objectives`: Schritte des Einsatzes, Art `land` (am Ort für einige Sekunden gelandet stehen, z. B. Funkmast instand setzen) oder `evacuate` (alle Menschen eines Punkts sind entschieden), mit `after` zu Ketten verbindbar, Bonus 150 Punkte. `waves`: Rettungspunkte, deren Menschen erst später um Hilfe rufen (neuer Zustand `PersonState.pending`: unsichtbar, nicht abholbar, zählt zur Gesamtzahl und hält den Einsatz offen), nach einer Zeit oder nach einem Ziel (plus Verzögerung). Prüfung in `validate` (Kennungen, Kreise, ebenes Gelände am Ort, Wellenzeit höchstens 45 % der Zeit). Stufen skalieren die Wellenzeit mit der Zeit des Einsatzes; Rohwerte der Stufen unverändert. Endlos und Üben spielen den Einsatz ohne Ziele und Wellen (gleiche Seeds wie vorher).
- **Funk** sagt Ziel, erledigtes Ziel und neue Meldung (Text, über das vorhandene System). Anzeige: Zeile „ZIEL“ mit Fortschritt unter der Übersicht, Mast mit Markierung und Fortschrittsbalken an der Stelle (`ObjectiveLayer.swift`), „Bonus Ziele“ in der Wertung. Der Autopilot fliegt aktive Landeziele an, bleibt dort stehen und wartet im Lager auf Wellen.
- **Zwei Einsätze:** Wüste (Einsatz 10): erst den Funkmast am Lager instand setzen, vier Sekunden später gehen die Notrufe von Jeeps und Brunnen ein. Pass (Einsatz 9): bei 150 s zweite Meldung vom Passhaus.
- **Tageszeit und Wetter je Durchlauf** (`Variation.swift`): optionales Feld `variation` (erlaubte Himmel Tag/Nacht, Niederschlag, stärkste Nebelbank, stärkste Böe). `Mission.drawn(seed:)` ist rein und deterministisch (gleicher Seed, gleicher Einsatz; Seed 0 und Einsätze ohne Feld unverändert) und wird vor den Stufen angewendet. Fünf Einsätze tragen es: Hochwasser, Waldbrand, Altstadt, Staudamm, Wüste. Neuer Schalter im Startmenü **Durchläufe: wechselnd | wie geschrieben** (Standard wechselnd). Die Bestenliste zeigt klein, wie geflogen wurde („Nacht, Regen“; `ScoreEntry.look`, optional, alte Dateien laden unverändert), die Wertung auch. Üben und Endlos würfeln nie. Der Autopilot löst jede gewürfelte Variante auf allen fünf Stufen (Test über mehrere Seeds).
- **Rang** (`Rank.swift`): neun Stufen mit eigenen Namen (Anwärter, Helfer, Retter, Rettungsflieger, Bergungsflieger, Staffelflieger, Staffelführer, Rettungsmeister, Einsatzleiter), **abgeleitet** aus den Sternen im Fortschritt (Sterne mal Gewicht der Stufe 1 bis 5; Schwellen 0, 4, 12, 24, 40, 62, 90, 130, 190 von höchstens 450), nichts gespeichert, keine Migration. Anzeige im Startmenü (Name, neun Haarlinien-Segmente, was zum nächsten Rang fehlt) und in der Wertung („Befördert zum …“).
- Nach der Prüfung (Opus): `validate` erkennt die Sackgasse „Ziel `evacuate` auf einem Punkt, den eine von ihm abhängige Welle zurückhält“; Kurzmeldung bei neuer Welle gestrichen (der Funk sagt es); Zielzeile einzeilig; der Satz zu den Zielen steht im Briefing statt in der Kartenzusammenfassung.
- Neue Tests (Ziele und Wellen, Variation, Rang, Bestenliste mit Kennzeichen); Bilder in `docs/bilder/1.1d/`. **Spielgefühl nicht geprüft:** Zeitpunkt der Welle, Dauer am Mast, Rangschwellen und ob Nacht und Regen sich gut anfühlen brauchen Lutz' Hand.

### Block 1.1c: Ton (Geräuschkulisse und Funk, Punkt 9 „Musik feilen“ bleibt für Lutz' Ohren)
- **Geräuschkulisse** (`Soundscape.swift`, Core, jetzt Grundlage von `AudioEngine`): Der Rotor klingt nach Last (Menschen an Bord und Wasser im Tank: tieferer Schlag, mehr Brummen, feines Turbinenpfeifen), Geschwindigkeit (heller Schlag, mehr Fahrtwind) und Höhe über Grund (nahe am Boden lauter und dumpfer). Dazu je Einsatz ein Klangbett aus den Einsatzdaten (`SoundBed.of`): Regen (Küste, Bohrinsel mit Sturm, Gewitter), Brandung (Küste, Bohrinsel, steigendes Wasser), Grundwind (Pass, Gebirge, Wüste, Sturm); tief über Wasser rauscht es zusätzlich. Wind, Feuer und Wasser wie bisher.
- **Limiter** (`SoftLimiter`) statt hartem Abschneiden. **Pause und Szenenwechsel:** Das Klangbett und die Einzeltöne blenden weich aus und werden dann verworfen, nichts klingt nach.
- **Funk** (`Radio.swift`, Core): kurze Textmeldungen aus Simulationsereignissen („Person an Bord.“, „Treibstoff knapp.“, „Brandmeldung eingegangen.“, „Zweite Meldung eingegangen: neuer Brand.“, „Sanft aufgesetzt.“, „Einsatz beendet. 8 von 10 gerettet.“ u. a.), mit Mindestabstand, ohne Wiederholung, höchstens drei in der Warteschlange, Dringendes zuerst. Einblendung „FUNK“ unter der Übersichtskarte (`RadioStrip`), dazu Knack, Rauschen, Knack. Die Simulation wird nur gelesen, nicht verändert (Test).
- **Einstellungen:** „Funk an/aus“ und Lautstärke „Funk“ im Ton-Bereich, Standard an, gespeichert wie die anderen (`SoundSettings`; ältere gespeicherte Einstellungen bleiben lesbar).
- Nach der Prüfung: „Funk aus“ blendet auch die Einblendung aus; Regen und Brandung lauter (Regen prasselt jetzt), gemeinsame Obergrenze für Wind, Regen, Brandung, Feuer und Wasser; Einsatzende-Meldung geht allen anderen vor; Aufnahme- und Abladezähler werden nicht mehr verschluckt; Einblendung mit Zeilenbegrenzung und Überblendung.
- Zweite Prüfung: Regen leiser (unter dem Rotor, Spitze unter dem Limiter).
- 25 neue Tests (Meldelogik, Mischwerte, Offline-Rendern mit Pegel, Stille, Fade ohne Sprung, Limiter). **Wie es klingt, ist nicht geprüft** (nur Kennzahlen).

### Block 1.1b: Effekte (nur Darstellung)
- Neue Einstellung im Startmenü: **Effekte hoch | niedrig**, Standard hoch, gilt ab dem nächsten Einsatz (`EffectSettings`, Schlüssel `effects`). Niedrig lässt Feuerschein, Funken, weichen Rotor, Scheinwerferkegel, Blitzlicht und Pfeilerwellen weg und begrenzt die Teilchen (60 statt 160 kurzlebige Sprites, Pfeilerschaum hat ein eigenes Limit); die Lauf-Animation der Wartenden bleibt auch bei niedrig an. Die Simulation kennt die Stufe nicht.
- **Wasser und Feuer:** Löschwasser spritzt (Tropfen auf Flugbahn), über Flammen, Lava und feuchtem Boden steigt Dampf auf; Flammen werfen warmes, flackerndes Licht (nachts stärker) auf Umgebung und Hubschrauberrumpf; Funken steigen auf und treiben im Wind.
- **Rotor und Licht:** weicher Rotorschleier als zusätzliche Bewegungsunschärfe; sichtbarer Scheinwerferkegel in der Nacht (heller bei Regen und Nebel); Blitze hellen den Rumpf kurz auf.
- **Kleine Details:** Wartende rennen bei nahem, tiefem Hubschrauber ein paar Schritte auf ihn zu (höchstens 30 Pixel, nur auf der Landefläche, beim Einsteigen ohne Sprung) und winken schneller; Wellen schlagen an Brückenpfeiler (Schaum, Gischt, über das Deck bei hohem Wasser).
- Neu: `EffectsLayer.swift`, `EffectsArt.swift`, `EffectSettingsView.swift`; Bilder in `docs/bilder/1.1b/`. Optik und Bildrate sind noch nicht mit Lutz' Auge geprüft.

### Block 1.1a: Flug


#### Flugverhalten „klassisch / verfeinert“
- Neue Einstellung im Startmenü: **Flugverhalten klassisch | verfeinert**, Standard **verfeinert**; dazu der Schalter „Kamera schaut voraus“. Gilt ab dem nächsten Einsatz. **Klassisch ist exakt das Verhalten von 1.0.0** (ein eingefrorener Nachbau der alten Physik im Test vergleicht Schritt für Schritt). Der Modus wird in den Bestenlisten nicht vermerkt.
- Alle Werte stehen in `FlightFeel` (`Sources/RotorwachtCore/FlightFeel.swift`).

#### Steuerung mit Gefühl
- **Trägheit:** Der waagrechte Schub folgt Tasten und Stick mit 0,16 s Verzögerung; die Neigung ist eine gedämpfte Feder und senkt die Nase schon, wenn der Schub kommt.
- **Böen am Rumpf:** Der schnelle Anteil des Windes lässt den Rumpf zittern (nur Darstellung, die Flugbahn bleibt gleich), dazu ein leises Rütteln der Kamera.
- **Kamera schaut voraus:** Sie schaut in Flugrichtung (und beim Sinken nach unten), weicher und mit Grenze; ausschaltbar.

#### Weicheres Landen
- **Bodeneffekt:** Beim Sinken dicht über dem Boden (unter etwa zwei Rotordurchmessern) dämpft ein Luftpolster die Sinkgeschwindigkeit um bis zu 30 %. Steigen und Schweben bleiben gleich.
- **Federung:** Das Fahrwerk federt beim Aufsetzen ein und wippt nach (nur Darstellung).
- **Landewertung:** sanft, normal, hart. „Sanfte Landung“ (bis 30 Einheiten/s, kaum seitliches Tempo, gerade) wird gemeldet; bei der Arbeit (Einsteigen, Aussteigen, Tanken) gibt es **10 Punkte** (höchstens zehnmal je Einsatz, nur nach mindestens 80 Einheiten Höhe seit der letzten Landung; Zeile „Bonus sanfte Landungen“ in der Wertung). Sterne bleiben unberührt, harte Landungen schaden wie bisher.

#### Rotorabwind
- Staub in der Farbe des Bodens, Gischt über Wasser; Stärke nach Höhe und Schub, mit Obergrenze für die Teilchen. Funken fliegen von den Flammen weg, Wartende neigen sich und treten einen kleinen Schritt zur Seite (nur Darstellung).
- Einziger Einfluss auf das Spiel: weniger Rauch-Schleier am Hubschrauber (bis 45 %). Hitze, Feuer, Löschwasser und Rettung bleiben gleich.

#### Autopilot
- Rechnet mit der Verzögerung (sagt die Geschwindigkeit voraus), hält über der Seilwinde mit Vorhersage, gibt vor den Toren mehr Vorlauf, weicht Blitzen nicht in Hindernisse hinein aus, steigt vor Hindernissen erst und kreist nach dem Tunnel nicht mehr um den Landeplatz. Im klassischen Flug fliegt er unverändert.
- Der Endlos-Lauf (`EndlessRun.feel`) beweist die Lösbarkeit mit dem Flugverhalten des Spielers (`EndlessGenerator.generate(…, feel:)`); klassisch erzeugt dieselben Einsätze wie 1.0.0, verfeinert entschärft die seltenen Fälle, die der Autopilot sonst nicht schafft.

#### Tests
- `FlightFeelTests` (Physik, Landewertung, Bonus, Darstellung, Abwind, Einstellungen, Kamera) und `AutopilotFeelTests` (alle Einsätze auf allen Stufen mit verfeinertem Flug); Nachbau der alten Physik in `LegacyPhysics.swift`.

## [1.0.0] – 2026-12-01

Der erste fertige Stand (Rückmeldung von Lutz zu 0.10, Planung `docs/planung/10 Erster fertiger Stand 1.0.md`).

### Brücken sind offen
- Eine Brücke ist nur noch ihr niedriges Deck (40 Einheiten mit Geländer) auf Pfeilern: darüber, dahinter und darunter ist Himmel. **Drüberfliegen geht immer.** Auf dem Deck setzt der Hubschrauber auf, von unten ist es eine Decke, an den Enden eine Wand. Die Tunnel durch Berge bleiben Pflichtwege.
- **Bonus Brücken:** Wer unten von einem Ende zum anderen durchfliegt, bekommt 75 Punkte (je Richtung einmal pro Flug, nach einer Landung wieder; höchstens viermal je Brücke). Ein „+75“ unter dem Deck zeigt es an; die Wertungskarte hat die Zeile „Bonus Brücken“.
- Neue Bilder für alle vier Brücken (Steinviadukt, Stahlträger, Ziegelviadukt, Holzbrücke) als flaches Deck mit durchbrochenem Geländer.

### Lava ist löschbar
- Wasser, das auf einen Lavastrom fällt, lässt die Stelle erstarren: eine dunkle Kruste mit glühenden Rissen und „fest 42 s“ darüber (Anfänger länger, Profi kürzer). Auf der Kruste gibt es keine Hitze, man kann tief fliegen und landen, danach schmilzt sie wieder. Die Übersichtsleiste zeigt Krusten grau. Wasser gibt es im Meer und im Lager; ein Hinweis erklärt es beim ersten Lavastrom.
- Ein Außenposten unter flüssiger Lava tankt nicht mehr (Hinweis), unter einer Kruste wieder.
- Geprüft: Lager und Außenposten von Vulkan, Pass und Wüste werden auf allen fünf Stufen nie von Lava oder Flutwelle bedeckt (`LavaTests.fuelStaysReachable`). Im Vulkan-Einsatz endet der Lavastrom bei x=6000, das Lager beginnt bei 6690: Er deckt den Weg zum Tunnel zu, nicht den Tankplatz selbst.

### Tunnel sind verschieden
- **Engstellen:** Felszacken von der Decke, Buckel und Schneewehen vom Boden, mit Warnstreifen. Treffen wie an Decke und Wand.
- **Je Stufe eigene Abschnitte:** Anzahl der Tore und der Engstellen wachsen von Anfänger bis Profi (Daten `levels` an der Durchfahrt).
- **Je Einsatz eigene Bauart:** Vulkan als Lavaröhre (roher Fels, Stahlbögen, glühende Risse, rotes Licht), Gebirge als offene Betongalerie mit Fensterfeldern und Tageslicht, Pass als **1000 Einheiten langer** Scheiteltunnel (gemauertes Ziegelgewölbe, gelbe Lampen) mit **vier Toren** (2 mehr als bisher) und auf Anfänger und Leicht drei.
- Der Autopilot nimmt die Tore einzeln, wartet zwischen ihnen und hält die Höhe an Engstellen; alle Einsätze bleiben auf allen Stufen und im Endlosmodus ohne Treffer lösbar.

### Hintergründe
- Fernberge mit schrägen Graten und Gesteinsstruktur statt senkrechter Falten, Talnebel zwischen den Bergketten, feinere Netze, höhere Auflösung (1,5 Pixel je Einheit). Weiterhin nur eigene Blender-Grafik.

### Weiteres
- Nach der Prüfung 0.10: Die Unterkante der Shutter-Tore springt nicht mehr; Tunnelberge liegen hinter dem Hubschrauber; Bildtest prüft alle Tunnel- und Brückenbilder; `CLAUDE.md` nennt die Größe der Bilder (jetzt etwa 130 MB).
- Der Autopilot steigt erst senkrecht, wenn eine Wand voraus liegt (Hauswände in der Altstadt).
- Entwicklungshilfe: `ROTORWACHT_AGE=<s>` und `ROTORWACHT_POUR=<x>` spulen die Zeit vor und werfen Wasser ab (für Fotos).

### Ungeprüft
Spielgefühl von Brückendeck, Engstellen, den vier Toren und der Lava-Kruste mit echter Hand; Schwierigkeit der neuen Tunnelstufen; Wirkung der neuen Hintergründe im Spiel (Lesbarkeit); Bildrate auf anderen Macs.

## [0.10.0] – 2026-11-27

Nur Grafik (Rückmeldung zu 0.9, Planung `docs/planung/09 Grafik 0.10.md`). Spielregeln, Einsatzdaten und Kollisionsmaße sind unverändert.

- **Tunnel** (Vulkan, Gebirge, Pass): statt eines Kastens ein Berg. Felswand mit Vorsprüngen, Klüften und Schnee oder Asche, unregelmäßiger Umriss, Berghänge dahinter, die im Gelände verschwinden, gemauerte Portale mit Pfeilern, beleuchteter Innenraum (Betonröhre mit Rippen, Nischen, Notausgangsschildern und Lampen; am Vulkan roher Fels mit Stahlbögen).
- **Shutter:** breiteres Rolltor mit Warnstreifen und roten Kanten, Kasten und Führungspfosten gestreift, auf beiden Seiten eine große Ampel mit Leuchtschein, farbiger Schein am Boden, Warnleuchten, die beim Gelb und während der Torbewegung blinken. Der Treffbereich ist gleich geblieben.
- **Brücken** (Unterführungen) statt der Hochhaus-Klötze als erkennbare Bauwerke: Steinaquädukt in der Altstadt, genietetes Stahlfachwerk im Hochwasser, in der Schlucht eine hölzerne Gerüstbrücke und ein Ziegelviadukt; passende Pfeiler. Sie reichen weiter bis an die Flughöhe, weil man nicht darüber hinweg kann.
- **Personen** 1,3-fach größer; die Füße stehen wie bisher auf der Fläche.
- **Hintergründe** aller zehn Einsätze neu: Berge mit Erosionsrinnen, Fels, Wald und Schnee, Dunst und Tiefe, tiefes Seitenlicht; je Einsatz eigene Landschaft (Flutebene mit Höfen und Kirche, Waldbrand mit Rauchsäulen, nächtliche Küste mit Leuchtturm und Dörfern, Stadt mit Türmen und Kuppeln, Vulkan mit Aschewolke und Lava, Hochgebirge, Meer mit Förderplattformen, Schlucht mit gebrochenem Damm, verschneiter Pass, Dünen und Oasen). Neue gerenderte Wolken (`art/clouds.py`) statt weicher Flecken.
- Entwicklungshilfe: `ROTORWACHT_CAMERA=x,…` und `scripts/shots.sh` fotografieren feste Stellen aller Einsätze.

### Ungeprüft

Wirkung im laufenden Spiel mit echter Hand (Lesbarkeit von Hubschrauber, Wartenden und Gefahren vor den neuen Hintergründen, Warnlichter in Bewegung), Bildrate auf anderen Macs, Fenstergrößen.

## [0.9.0] – 2026-11-27

Neue Einsätze und fünf Stufen (Entscheidung von Lutz am 27.11.2026): Planung `docs/planung/08 Neue Einsätze 0.9.md`.

### Fünf Stufen

- **Anfänger, leicht, mittel, schwer, Profi.** Mittel ist unverändert (Wert der Einsatzdatei), die Werte der alten drei Stufen bleiben. Anfänger hat 6 Hubschrauber, mehr Zeit und lange Vorwarnung; Profi 1 Hubschrauber, wenig Zeit, knappen Treibstoff, kurze Vorwarnung und schnelle Shutter.
- Alte `progress.json`, Bestenlisten und die Endlos-Liste werden weiter geladen (Tests mit Dateien im Format von 0.8).
- **Endlosmodus** folgt jetzt der gewählten Stufe: Die Rampe verschiebt sich um bis zu zwei Schritte, der Bestand zu Beginn ist 7 bis 3 Hubschrauber, die Bestenliste gibt es je Stufe (die bisherige Liste ist die von „mittel“).
- Startmenü mit fünf Einsatzkarten je Reihe (scrollt, wenn das Fenster zu niedrig ist); Bestenliste und Endlos-Fenster mit allen fünf Stufen.

### Vier neue Einsätze (7 bis 10)

- **Bohrinsel im Sturm:** Brand auf zwei Plattformen (Tank über dem Meer füllen), schwankendes Schiff und Rettungsfloß, Seilwinde am Kranmast, Gewitter, Kran.
- **Schlucht und Staudamm:** Flutwelle vom gebrochenen Damm, Felsnadeln, zwei Brücken zum Unterfliegen, Seilwinde am Felsturm.
- **Schneesturm am Pass:** Autos und Hütten, Whiteout mit Schneetreiben, Vereisung, Straßenmeisterei zum Enteisen und Tanken, Lawinengalerie mit Shuttern.
- **Wüste mit Sandsturm:** Karawane, Forschungsstation, Sandstürme mit treibendem Sand, Hitze, Außenposten, Windrad.
- Jeder mit eigenem Gelände, Panorama und Landeplätzen (Blender), eigenem Musikthema, Bestenliste und einer Übungsstrecke. Freischalten der Reihe nach.

### Neue Bausteine (`RotorwachtCore/Climate.swift`)

- Schwankende Landefläche (`heave`), Vereisung (`icing`, Anzeige „Eis“), Hitze (`heatwave`, Anzeige „Hitze“), Flutwelle (`flows`, Art `surge`). Ohne Lake füllt der Autopilot den Tank im Meer.
- Der Endlosmodus hat die Bausteine Vereisung und Hitze und nimmt die neuen Einsätze als Grundlagen.

### Autopilot und Tests

- Der Autopilot plant auf den hohen Stufen Treibstoff, Wartezeit an Shuttern und den Rückweg ein und enteist.
- Alle zehn Einsätze sind auf allen fünf Stufen per Autopilot lösbar (ohne Ausfall, mindestens 66 % gerettet). 208 Tests.
- `scripts/test.sh` baut jetzt mit `-O`: Die Tests selbst laufen in Sekunden statt Minuten.
- `scripts/render-art.sh` reicht `--only=<Einsatz>` an die Skripte durch (bisher wurde immer alles neu gerendert).
- Übungsfenster mit zwei Spalten; die Kartenüberschriften im Startmenü brechen um.

### Nach der Prüfung (Opus, 27.11.2026)

- **Endlosmodus immer schaffbar:** Der Generator lässt den Autopiloten jeden erzeugten Einsatz einmal fliegen (mindestens ein Stern, mit zwei Hubschraubern). Gelingt es nicht, wird so wenig wie möglich entschärft: zuerst ohne Zusatzbausteine, dann mit weniger Menschen und mehr Zeit, erst dann eine Datenstufe leichter. In einer Probe mit je 500 Einsätzen blieb Anfänger bis Mittel unverändert, Schwer und Profi wurden in rund 6 % entschärft, keiner blieb unlösbar; die Erzeugung dauert im Mittel 0,1 s, höchstens 0,5 s. `EndlessTests` prüfen jetzt alle fünf Stufen.
- Hitze und Vereisung kommen nicht mehr zusammen in einen Endlos-Einsatz.
- Unter Brücken ist man vor der Flutwelle nicht mehr sicher (nur Tunnel schützen); die Welle wird so hoch gezeichnet, wie sie schadet.
- „Langsamer“ im Übungsmodus mildert auch Wind, Wetter, Eis, Hitze und Seegang.
- Startmenü: Der Controller-Fokus scrollt mit.
- Bohrinsel: Der Hinweis beim leeren Tank nennt das Meer.

### Ungeprüft

Spielgefühl der neuen Einsätze und Stufen mit echter Hand, Klang der neuen Musik, Menü und Darstellung bei kleinen Fenstern und mit Controller.

## [0.8.1] – 2026-11-21

- **Fehler behoben:** Beim Ausschalten der Musik (und bei jeder Änderung der Tonregler) stürzte die App ab. Ursache: `AppModel.sound.didSet` setzte den Wert bei jedem Aufruf erneut und rief sich damit endlos selbst auf (Stacküberlauf). Jetzt wird nur noch neu gesetzt, wenn der Wert wirklich außerhalb des Bereichs liegt.
- Neu: `scripts/install.sh` (App nach „Programme“) und `scripts/pack.sh` (fertige ZIP zum Weitergeben).

## [0.8.0] – 2026-11-20

Feinschliff, keine neuen Spielregeln (Planung `docs/planung/07 Feinschliff 0.8.md`).

- **Sturmnacht an der Küste lesbarer:** Die Dunkelheit deckt weniger (Schleier 60 statt 86 Prozent, bläulich), das Leuchten um den Hubschrauber ist größer, Fernberge und Hügel der Nacht sind heller. Hubschrauber, Gelände und Wartende sind nun auch außerhalb des Scheinwerferkegels zu erkennen; der Kegel bleibt die Hauptlichtquelle.
- **Fernberge im Hochwasser-Einsatz zurückgenommen** (gilt auch für den Waldbrand, gleiche Landschaft): niedriger (62 Prozent der Höhe), stärker im Dunst, heller und ruhiger. Panoramen neu gerendert (`scripts/render-art.sh panorama`).
- **Prüfung 0.7 (Opus):** Der Bericht nennt nur die vier Fehler des Endlos-Tests mit Hindernissen und Wetter; sie sind im Stand 0.7.0 behoben, 191 Tests grün (bestätigt). Weitere niedrige Befunde gibt es dort nicht.
- **Doku:** README auf 0.7/0.8, neue Bildschirmfotos (`start-0.8`, `sturmnacht-0.8`, `hochwasser-0.8`), Stand in `CLAUDE.md`.

## [0.7.0] – 2026-11-20

Abwechslung (Entscheidung von Lutz am 20.11.2026): Planung `docs/planung/06 Abwechslung 0.7.md`. Gebaut in zwei Teilen: 0.7a (Hindernisse, Wetter) und 0.7b (Punkte, Endlosmodus).

### Hindernisse und Wetter (0.7a)

#### Hindernisse (`obstacles`)

- **Neuer Gefahren-Baustein**, alle Felder in der Einsatzdatei optional. Vier Arten: Hochspannungsleitung (`powerline`, zwei Drähte mit Durchhang zwischen zwei Masten), Kran (`crane`, schwenkender Ausleger mit Seil und Last), Seilbahn (`cablecar`, Gondel fährt auf dem Tragseil hin und her) und Windrad (`windmill`, drei drehende Flügel).
- **Treffer:** Drähte, Seile und Tragseile kosten 40 Haltbarkeit (`damage`, Abklingzeit 0,7 s) mit Funken; feste Teile (Flügel, Ausleger, Last, Gondel, Türme, Masten) zerstören den Hubschrauber. Bewegung und Treffer nutzen dieselben Zeitfunktionen (`Obstacle.shapes(at:in:)`).
- **Immer überfliegbar:** Die Hülle liegt mindestens 150 Einheiten unter der Flughöhengrenze und mindestens 70 Einheiten von Rettungspunkten, Lager, Außenposten und Durchfahrten entfernt (`validate`). Unterfliegen oder Durchfliegen der Lücken ist ein Risiko, kein Zwang.
- **Stufen:** Schaden der Drähte × Druck (leicht 0,8, schwer 1,2).
- **Einsätze:** Hochwasser Leitung zwischen den Rettungspunkten „Laden“ und „Hügel“, Waldbrand Leitung vor dem Stausee, Küste zwei Windräder auf dem Weg zum Lager, Altstadt Baukran auf dem Dach, Vulkan Seilbahn am Hang, Hochgebirge Leitung über dem Tal. Kein Gelände geändert.
- **Autopilot:** steigt vor einem Hindernis auf die Hülle plus 80, hält die Höhe, bis es hinter ihm liegt, und plant Reiseflug und Anflug über der Hülle. Unter einer Brücke oder in einem Tunnel greift das nicht (dort führt die Durchfahrtslogik).
- **Grafik:** Blender-Modelle in `art/obstacles.py` (`scripts/render-art.sh obstacles`): Mastkopf und Schaftteile, Kranturm, Ausleger, Last, Seilbahnstütze, Gondel, Windradturm, Flügel, Nabe. Drähte und Seile zeichnet die App als Linien, Ausleger, Gondel und Flügel bewegen sich nach der Einsatzzeit (`ObstacleLayer.swift`).
- Logik: `RotorwachtCore/Obstacles.swift`.

#### Wetterwechsel (`weather`)

- **Zeitplan je Einsatz**, jedes Ereignis mit `start`, `duration` und `warn` (Vorwarnung): `gust` (zusätzliche Böe), `windShift` (Grundwind dreht, baut sich in wenigen Sekunden auf und ab), `fog` (Nebelbank, überall oder zwischen `x0` und `x1`, `tint` „fog“ oder „dust“) und `thunder` (aufziehendes Gewitter: Blitze wie bei `storms`, in der Vorwarnung dunkelt der Himmel).
- **Vorwarnung:** Hinweis im Einsatz mit Signal („Böen im Anmarsch“, „Nebelbank zieht auf“) und ein **Windsack** links unten, der die Windrichtung und -stärke zeigt und vor einer Böe oder einem Windwechsel einen gelben Pfeil mit den Sekunden in der kommenden Richtung blinken lässt.
- **Nebel** schränkt nur die Sicht ein (runder freier Fleck um den Hubschrauber, der mit der Dichte schrumpft), keine Regel ändert sich. Die Darstellung steht in `AtmosphereLayer.swift` und läuft auch in Einsätzen ohne `atmosphere`.
- **Stufen:** Stärke, Gewitterschaden und Nebeldichte × Druck, Vorwarnzeit × Warnfaktor (leicht länger, schwer kürzer).
- **Einsätze:** Hochwasser Nebelbank über dem Fluss, Waldbrand Gewitter, Küste Windwechsel und Sturmböen, Altstadt Staubwolke, Vulkan Windwechsel, Hochgebirge Böe mit Vorwarnung und Nebelbank.
- Logik: `RotorwachtCore/Weather.swift`.

#### Tests

- 19 neue Tests, zusammen 173 grün. `ObstacleTests`: Treffer und freie Wege je Art, Zeitfunktionen, Hülle über allen Teilen, Prüfung schlechter Daten, Stufen, Wetter (Wind, Nebel, Warnung genau einmal, Gewitterfenster), **Verteilung auf die Einsätze, Platz um die Hindernisse und Autopilot ohne einen Treffer in allen sechs Einsätzen auf allen Stufen**.

## Teil 0.7b: Punkte und Endlosmodus

### Punkte: Zeitbonus, Kombos, Flugbonus

- Neben den 100 Punkten je Gerettetem gibt es **Zeitbonus** (bis 40 je Gerettetem, anteilig zur Restzeit), **Kombo** (5 je früherem Glied der Kette, höchstens 50; die Kette bricht bei Schaden am Hubschrauber, verlorenen oder verletzten Menschen und verlorenem Hubschrauber) und **Flugbonus** (50 bei voller Kabine, 300, wenn alle Menschen des Einsatzes in einem Flug ankommen). Abzüge und Restsekunden wie bisher.
- **Sterne bleiben unberührt**, alte Punktzahlen waren nie höher als die neue Formel (Boni kommen nur dazu), bestehende Tests unverändert.
- Im Einsatz oben „Punkte“ und „Kombo ×n“, Meldungen bei Rettung, Kettenbruch und Flugbonus; auf der Wertungskarte die Zeilen Bonus Zeit, Kombo (längste Serie) und Flüge. Die Bestenliste nimmt die neuen Punkte. Logik: `RotorwachtCore/Scoring.swift`, `MissionResult` hat dafür vier neue Felder (`timeBonus`, `comboBonus`, `flightBonus`, `bestCombo`), die Simulation hat drei neue Ereignisse (`scored`, `comboBroken`, `flightBonus`).
- 7 neue Tests (`ScoringTests`).

### Endlosmodus

- Knopf **„Endlos“** im Startmenü (Fenster mit Regeln, Bestenliste, „Lauf starten“). Zufällig zusammengesetzte Einsätze aus den Grundlagen der sechs Einsätze, einer nach dem anderen, immer schwerer; **5 Hubschrauber für den ganzen Lauf** (nach je 3 geschafften Stufen einer dazu, höchstens 6). Eine Stufe ist geschafft mit mindestens einem Stern; sonst endet der Lauf.
- **Bausteine zentral** in `EndlessKit.blocks` (Gewitter, Nebelbank, Windwechsel, Zusatzböen, durstiger Motor); neue Bausteine (0.7a) werden dort als ein Eintrag ergänzt. Der Startwert legt Reihenfolge der Einsätze und alle Abwandlungen fest (`SeededRandom`, überall gleich).
- **Eigene Bestenliste** (`~/Library/Application Support/Rotorwacht/endless.json`): Stufen, dann Punkte, Top 10, Name wie bei den Einsätzen. Endlos-Ergebnisse berühren Einsatz-Listen und Fortschritt nicht. Die Wertungskarte zeigt Stand des Laufs (Stufen, Punkte, Hubschrauber im Bestand), „Nächster Einsatz“ bzw. „Neuer Lauf“.
- **Lösbarkeit geprüft:** `EndlessTests` lässt den Autopiloten jede Grundlage auf fünf Stufen (bis 20) mit je sechs Startwerten fliegen; bei der Entwicklung 720 Läufe über zwölf Startwerte und Stufen bis 30 ohne Ausfall. Dabei sind Bausteine eingeschränkt worden (siehe Detailentwurf in der Planung).
- Neue Dateien: `Endless.swift`, `EndlessScores.swift`, `Scoring.swift`, `EndlessViews.swift` (App), `EndlessTests`, `ScoringTests`.
- **Zusammen mit 0.7a:** Die Grundlagen bringen jetzt `obstacles` und `weather` mit (Windräder, Leitungen, Kran, Seilbahn; Nebel, Windwechsel, Gewitter). Der Generator fügt Nebelbank und Windwechsel als Bausteine hinzu, setzt keine eigenen Hindernisse dazu (jede Grundlage hat schon ihre, mit Platz um Landeplätze und Durchfahrten), legt Gewitter nie in Einsätze mit eigenem Gewitter, Salven oder „Uhr“ (Lava, Feuer, steigendes Wasser) und lässt bei Einsätzen mit Uhr höchstens zwei Bausteine zu; bei steigendem Wasser bleiben die Menschenzahlen wie entworfen. Ein Baustein, der die Daten ungültig macht, wird verworfen. Die Probe lief über 1200 Läufe (20 Startwerte, Stufen 1 bis 30) mit einem Ausfall (Altstadt, Stufe 16, Startwert 17: 9 von 19 gerettet, der Autopilot ist dort knapp); die Tests nutzen sechs Startwerte auf fünf Stufen.
- **Ungeprüft:** Spielgefühl (Schwierigkeitskurve, Bestand an Hubschraubern, Höhe der Boni) und die Darstellung der neuen Oberfläche mit echter Hand. Der Startwert eines Laufs wird noch nicht angezeigt.

## [0.6.0] – 2026-11-20

Mehr Spannung (Rückmeldung von Lutz nach 0.5.0: zu langweilig): Durchfahrten und eine Bestenliste. Entwurf und Regeln: `docs/planung/05 Mehr Spannung.md`.

### Durchfahrten (`passages`)

- **Neuer Gefahren-Baustein:** Unterführung (`bridge`) und Tunnel (`tunnel`) mit Shuttern. Alle Felder in der Einsatzdatei sind optional. Über der Decke ist die Spanne bis zur Flughöhengrenze massiv (Brückenbauwerk, Fels): Man kann **nicht darüber fliegen**, nur hindurch.
- **Shutter** gehen nach festem Takt auf und zu (`period`, `open`, `phase`, `warn`, `gap`, `move`). Ampel an beiden Seiten: grün offen, **gelb blinkend** mit Klacken in der Vorwarnzeit, rot ab Schließbeginn. **Wird der Hubschrauber getroffen oder bleibt er im Tor stecken, ist er verloren** (Ersatz aus dem Lager).
- **Decke und Stirnwand:** Berührung der Decke drückt nach unten und kostet Haltbarkeit; wer von der Seite hineinfliegt, wird gestoppt und beschädigt. Fliegende Objekte über der Decke verschwinden, Lawinen und Lava schaden im Tunnel nicht (die Galerie schützt).
- **Stufen** skalieren Takt (offene und geschlossene Zeit), Vorwarnzeit und Höhe der Öffnung (leicht 1,15 / schwer 0,9 der Öffnungshöhe, nie unter Hubschrauberhöhe plus 36).
- **Einsätze:** Brücke in 1 Hochwasser (die Öffnung schrumpft mit der Flut) und 4 Altstadt (Unterführung vor dem Lager), Tunnel mit zwei Shuttern in 5 Vulkan (Hangtunnel) und 6 Hochgebirge (Lawinengalerie). Alle liegen zwischen Lager und den Rettungspunkten (in 1 teils), kein Gelände geändert. Rettungspunkte liegen nicht im Tunnel.
- **Autopilot** (für Tests und Bildschirmfotos): wartet vor dem Tor in Korridorhöhe, bis ein Zeitfenster für alle Tore passt (`Passage.canCross`), fliegt dann durch und steigt danach langsam über das Gelände.
- **Grafik:** Felswand und Betonbauwerk über dem Durchflug sowie Shutter-Teile (Lamellen, Warnleiste, Gehäuse, Lampen) sind Blender-Modelle (`art/passages.py`, `scripts/render-art.sh passages`); die Shutter fahren als bewegliche SpriteKit-Teile, das Tunnelinnere ist dunkel mit Deckenlampen, der Scheinwerfer des Hubschraubers leuchtet die Umgebung an (`PassageLayer.swift`). Hinweise im Einsatz, Klacken bei der Vorwarnung, dumpfer Schlag beim Schließen.
- Logik: `RotorwachtCore/Passages.swift`; Tests: `PassageTests` (Takt, Ereignisse, Treffer durch Shutter und Tür, Decke, Stirnwand, Objekte, Ströme, Prüfung schlechter Daten, Stufen, Lage der Durchfahrten, **Zeitfenster in beide Richtungen für jeden Einsatz und jede Stufe, Autopilot ohne einen Treffer auf allen Stufen**).

### Übungsmodus

- Knopf **„Üben“** im Startmenü: neun kurze Übungsstrecken (Unterführung, Tunnel mit Shuttern, Lawinengalerie, Brücke über der Flut, Blitze, Trümmer und Nachbeben, Lava, Lawinen mit Seilwinde, Löschen), gebaut aus den vorhandenen Einsatzdateien mit eigenem Startpunkt (`Practice.swift`). Wahl von Stufe und **„Langsamer“** (milderes Tempo aller Gefahren).
- Unbegrenzt Hubschrauber (Anzeige ∞), nach einem Verlust sofort der nächste am Start der Strecke, kein Treibstoffverbrauch, keine Zeitgrenze. **Keine Wertung, kein Eintrag in die Bestenliste, Fortschritt unverändert.** Alle Einsätze sind darüber ohne Sperre übbar.
- 5 neue Tests (`PracticeTests`); zusammen 154 Tests grün.

### Bestenliste

- Je Einsatz und Stufe die zehn besten Ergebnisse (Name, Punkte, Sterne, Datum), lokal in `~/Library/Application Support/Rotorwacht/highscores.json`. Gleiche Punkte: mehr Sterne, dann der frühere Eintrag; 0 Punkte kommen nicht hinein; Namen auf 16 Zeichen gekürzt, leer wird „Pilot“.
- **Startmenü:** Knopf „Bestenliste“ neben den Stufen (Fenster mit Einsatz und Stufe zum Wählen). **Wertungskarte:** Liste der Stufe rechts neben dem Ergebnis, der eigene neue Platz hervorgehoben.
- **Name:** vor dem ersten Eintrag einmal auf der Wertungskarte abgefragt (Standard: Benutzername des Macs), später änderbar in den Einstellungen (Cmd+,).
- Logik in `RotorwachtCore/HighScores.swift`, 8 neue Tests (`HighScoreTests`: Reihenfolge, Gleichstand, Zehnerliste, 0 Punkte, getrennte Listen, Namen, Speichern und beschädigte Datei, Umbenennen); zusammen 149 Tests ohne Übungsmodus.
- Nicht mit dem Controller bedienbar (Bestenliste im Startmenü nur mit Maus oder Tastatur).

## [0.5.0] – 2026-11-20

### Gamepad

Controller (Xbox, PlayStation, MFi) zusätzlich zur Tastatur, über das Framework GameController.

- **Fliegen:** linker Stick analog (Totzone, Kurve; dosiert Fahrt und Steig-/Sinkgeschwindigkeit weich) und Steuerkreuz (volle Ausschläge). Tastatur unverändert; sobald eine Pfeiltaste gehalten wird, gilt die Tastatur.
- **A / Kreuz** Löschwasser, **Start / Menü** Pause, im Menü Stick oder Steuerkreuz wählen (mit Wiederholung), A bestätigen, B zurück (Pause: B setzt fort, Wertung: B zum Start). Fokusrahmen in Terrakotta, nur mit verbundenem Controller.
- Hinweis zum Controller im Startmenü und im neuen Einstellungsfenster (Cmd+,) mit Belegung und Totzone-Regler. Abtrennen im Einsatz pausiert und zeigt es im Pausenfenster an.
- Logik ohne Oberfläche in `RotorwachtCore/Gamepad.swift` (`GamepadInterpreter`, `GridFocus`), `PilotInput` hat dafür optionale Analogachsen (`axisX`, `axisY`); Anbindung in `Sources/Rotorwacht/GamepadController.swift`.
- 11 neue Tests (Totzone, Kurve, Steuerkreuz, Hysterese, Tasten, Wiederholung, Fokus, analoges Steigen); zusammen 110. Mit echtem Controller noch nicht geprüft.

### Musik und Klang

Eigene Musik, vollständig im Code erzeugt (keine Aufnahmen, keine fremden Stücke, nichts zu lizenzieren).

- **Menümusik** (ruhig, D-dorisch, Glockenmelodie) und **je Einsatz ein eigener Musikteppich** mit eigener Tonart, Tonleiter, Tempo und Melodie: Hochwasser (a-Moll, Flöte), Waldbrand (E-phrygisch, Blech, kräftiger Puls), Sturmnacht (fis-Moll, tief und weit), Altstadt (d-harmonisch Moll, gezupft, drängend), Vulkan (C-phrygisch-dominant, schwer und langsam), Hochgebirge (Es-lydisch, Glocken, offen). Die Melodie je Thema ist über den Startwert festgelegt und bleibt von Spiel zu Spiel erkennbar.
- **Intensität aus dem Spielzustand:** Zeitdruck (letztes Drittel), knapper Treibstoff, steigende Flut, Feuer, Rauch und Hitze, Schaden, dazu kurze Schübe bei verlorenen Personen, Treffern und verlorenen Hubschraubern. Bei höherer Intensität kommen nacheinander Bass, Arpeggio, Schlagwerk und hohe Tickstimmen dazu, das Tempo steigt um bis zu 14 %; sie steigt in etwa zwei Sekunden, fällt in etwa acht.
- **Abschluss bei der Wertung:** kurzes Siegesmotiv (mindestens ein Stern) oder ruhiger, absteigender Ausklang (sonst); danach Stille bis zum Menü, dort kehrt die Menümusik zurück.
- **Einstellungen** in Startmenü und Pausenkarte: Musik an/aus, Lautstärke Musik, Lautstärke Effekte (getrennt, wird gespeichert). Alle Pegeländerungen laufen als Rampen: Themenwechsel blenden über, Pause und Fensterwechsel blenden aus und halten die Musik an derselben Stelle an.
- **Technik:** Logik ohne Oberfläche in `RotorwachtCore` (`Music.swift` Themen, Tonleitern, Muster; `MusicSynth.swift` Synthesizer und Sequenzer; `MusicMixer.swift` Überblenden, Lautstärke, Pause; `MusicIntensity.swift` Intensitätskurve und Einstellungen), Wiedergabe mit eigener `AVAudioEngine` in `MusicPlayer.swift`, getrennt von den Effekten.
- 17 neue Tests (`MusicTests`): Startwert und Determinismus, alle Töne in der Tonleiter, Schichten je Intensität, Intensitätskurve, Überblenden, Pause, Aus/An, Abschlüsse sowie Offline-Rendern aller Themen bei drei Intensitäten (Spitzenpegel unter 0,95, Effektivpegel 0,08–0,15, keine stille Sekunde, keine Sprünge zwischen Samples). Der Klang selbst ist nicht automatisch prüfbar und muss von Lutz probegehört werden.

## [0.4.0] – 2026-11-20

Grafik-Überarbeitung: alles aus gerenderten 3D-Modellen (Blender, per Python-Skript, `art/`).

- **Hubschrauber:** moderner zweimotoriger Rettungshubschrauber (eigenes Design, rot-weiß) mit ummanteltem Heckrotor, Seilwinde, Suchscheinwerfer und Kufen; 9 Blickwinkel für das Wenden von links über die Frontansicht nach rechts, drehender Rotor als Scheibe, blinkende Lichter, Schatten auf dem Untergrund.
- **Menschen:** fünf Figurtypen mit Winken, Laufen, Einsteigen und Hochziehen; die Füße stehen immer auf der Fläche (Fehler „schwebende Personen“ behoben).
- **Landeplätze:** jeder Rettungspunkt hat eine erkennbare, ebene Landefläche mit H-Markierung (Dach, Turm, Plattform, Wiese, Pflaster, Bootsdeck, Leuchtturm); mindestens so breit wie die Kufen, die Wartenden stehen am Rand. Seilwinden-Vorsprünge haben eine Markierung. Einsatzdateien entsprechend angepasst (Geländeplateaus, breitere Flächen, Altstadt-Plätze).
- **Gelände, Gebäude und Panoramen** je Einsatz gerendert (Gras, Erde, Fels, Schnee, Asche, Häuserfassaden, Bäume, Felsen, ferne Berge und Hügel); Wetter und Feuer bleiben SpriteKit-Partikel.
- Lager als gerendertes Bild mit ebener Fläche.
- Tests: neue `PadTests` (Fläche eben und breit genug, Personen auf der Fläche, Sprites vorhanden); zusammen 99.
- Werkzeug: Blender (`brew install --cask blender`), `scripts/render-art.sh` erzeugt alle Bilder neu; die Bilder liegen im Repository (`Sources/Rotorwacht/Renders`, etwa 50 MB).

## [0.3.0] – 2026-11-19

Die Einsätze 3 bis 6 und die Kampagne.

- **Einsatz 3 „Sturmnacht an der Küste“:** Nacht mit Scheinwerferkegel am Hubschrauber und Leuchtfeuern an den Rettungspunkten, Gewitterzellen mit Blitzschlag (roter Strahl und Kreis kündigen jeden Blitz vorher an), Seegang mit Wellen und Gischt, Rettungspunkte auf Klippen, einem Fischkutter und dem Leuchtturm.
- **Einsatz 4 „Erdbeben in der Altstadt“:** enge Plätze und Gassen zwischen Häuserzeilen, Dachlandeplätze; Nachbeben kündigen sich mit Grollen und Kamerawackeln an, Trümmer fallen, treffen den Hubschrauber und sperren Landeplätze, bis der Schutt geräumt ist; Staubwolken.
- **Einsatz 5 „Vulkanausbruch auf der Insel“:** Ascheregen nimmt die Sicht, Lavabrocken fliegen auf angezeigten gestrichelten Flugbahnen, ein Lavastrom läuft den Hang hinab und nimmt Rettungspunkte, knapper Treibstoff mit Außenposten zum Tanken.
- **Einsatz 6 „Lawinen im Hochgebirge“:** Seilwinde statt Landen auf Felsvorsprüngen (über dem Vorsprung schweben, ruhig halten, nicht höher als das Seil; Pfeil runter holt das Seil näher, keine neue Taste), starker Wind, Lawinen als Gefahr.
- **Neue Gefahren als wiederverwendbare Bausteine** in `RotorwachtCore` (`Hazards.swift`, `SimHazards.swift`), in den Einsatzdateien frei kombinierbar: Gewitterzelle (`storms`), fallende und fliegende Objekte (`volleys`: Trümmer, Lavabrocken, Felsen), Bodenströme (`flows`: Lava, Lawine), Seilwinde (`access: "winch"`), Außenposten (`outposts`), Seegang (`flood.swell`), Atmosphäre (`atmosphere`: Nacht, Asche, Schnee, Staub) und Landschaftsstil (`look`).
- **Drei Stufen** (leicht, mittel, schwer) je Einsatz: skalieren Zeit, Hubschrauber (4/3/2), Treibstoffverbrauch, Wind, Flut- und Feuertempo, Schaden und Tempo der Gefahren sowie die Vorwarnzeit. Mittel ist der Wert der Datei.
- **Einsatzauswahl für alle sechs:** der nächste Einsatz wird frei, sobald der vorige mit mindestens einem Stern geschafft ist (auf irgendeiner Stufe). Sterne und Punkte je Einsatz und Stufe werden lokal gespeichert (`~/Library/Application Support/Rotorwacht/progress.json`).
- Autopilot kann jetzt Seilwinde, Außenposten, Blitze und gesperrte Plätze (für die Tests und Bildschirmfotos).
- Ton: Donner, Grollen, Lavaknall. Anzeige: Seilwinden-Balken, Lava- und Lawinenstrecken und Außenposten in der Übersichtsleiste.
- 30 neue Tests (Blitz, Salven und Nachbeben, Flugbahn, Lava, Lawine, Seilwinde, Außenposten, Seegang, Asche, Stufen, Fortschritt und Freischalten, Laden und Autopilot aller sechs Einsätze auf allen drei Stufen); zusammen 94.

## [0.2.1] – 2026-11-19

Behebung der Befunde aus der Opus-Prüfung von 0.1.0.

- Leerer Tank auf festem Boden außerhalb des Lagers: nach 2,5 s gilt der Hubschrauber als verloren, Ersatz kommt ins Lager (vorher hing das Spiel bis zum Zeitende).
- Wartende Person blieb nach unterbrochenem Einsteigen halb durchsichtig.
- Flut-Meldung einmal je Rettungspunkt statt je Person.
- Landeerkennung am Rettungspunkt bis zur Kufenbreite des Hubschraubers (stand auf dem Dach, aber niemand stieg ein).
- Texturen für Partikel (Dampf, Regen, Flammen, Tropfen, Brandspuren, Markierung) werden einmal erzeugt statt bei jedem Aufruf; Wellenlinien nur noch mit 30 Hz.
- Ton: keine Speicherzuteilung mehr auf dem Audio-Thread; Beenden stoppt und löst die Audio-Engine.
- `Mission.validate()` prüft Einsatzdateien (Böen ohne Dauer, doppelte Geländepunkte, Größen); Fehler im JSON werden nicht mehr als „nicht gefunden“ gemeldet.
- Neue Tests: Sackgasse, Dachkante, Prüfung der Einsätze, Schrittweiten-Unabhängigkeit (64 Tests).

## [0.2.0] – 2026-11-19

Löschen und Waldbrand.

- **Löschwasser auf der Leertaste:** Tank mit Füllanzeige („Wasser“), Füllen im Tiefflug (unter etwa 55 Einheiten) über Fluss, See oder Flut sowie im Lager, Abwurf als einzelne Tropfen, die die Fluggeschwindigkeit mitnehmen und dann fallen (Trägheit, Wind).
- **Feuer als Spielmechanik:** Brände breiten sich Zelle für Zelle über brennbares Gelände aus, bergauf und mit dem Wind schneller, brennen aus und hinterlassen Asche. Wasser kühlt und macht den Boden nass; nasser Boden brennt nicht, ein Wasserstreifen vor der Flammenfront hält sie auf.
- Feuer bedroht Rettungspunkte: Wartende werden erst gewarnt, nach gut zehn Sekunden Nähe zu den Flammen verletzt. Rauch nimmt die Sicht, Hitze kostet Haltbarkeit.
- **Einsatz 2 „Waldbrand am Hang“** (24 Menschen, zwei Seen, drei Brandherde, Wind bergauf) als `waldbrand.json`. Neue Einsatzfelder (Tank, Seen, Brennzonen, Zündungen) sind optional, Einsatz 1 bleibt unverändert.
- **Einsatzauswahl** im Startmenü (Einsatz 1 und 2), Wertung und Anzeige je Einsatz.
- Grafik: Feuer, Rauch, Wasserdampf und Tropfen als Partikel, Brandspuren am Boden, Rauch- und Hitzeschleier; Seen mit Wellen. Ton: Feuerprasseln, Zischen beim Abwurf, Plätschern beim Füllen, Zündgeräusch.
- Anzeige: Wasserbalken, Brandmarken in der Übersichtsleiste.
- 23 neue Tests (Tank, Abwurf, Ausbreitung, Löschen, Wind, Hang, Gefahr für Wartende, Hitze, Rauch, Laden von Einsatz 2, Autopilot-Probe).

## [0.1.0] – 2026-11-19

Erster spielbarer Stand.

- Einsatz 1 „Hochwasser im Flusstal“ von Start bis Wertung: 28 Menschen auf Dächern, Anhöhen und einem Wasserturm, Lager mit Landeplatz am rechten Rand, steigende Flut, Böen, Regen.
- Fliegen mit Trägheit und Neigung, Wenden, sanftes Landen (zu hart oder zu schnell kostet Haltbarkeit), Ein- und Aussteigen, 12 Plätze, Treibstoff, Haltbarkeit, 3 Hubschrauber, Esc = Pause.
- Wertung mit Sternen; Menschen, die das Wasser erreicht, gelten als verloren.
- Platzhaltergrafik aus Code mit Parallax (Himmel, Berge, bewaldete Hügel, Spielebene), Abwind-Staub und Gischt, Windsack, synthetisierter Rotor-, Wind- und Signalton.
- Anzeige: Treibstoff, Haltbarkeit, an Bord, gerettet/gesamt, Zeit, Hubschrauber, Übersichtsleiste. Startbildschirm, Pause und Wertung in der lurohome-Designsprache mit luro-Siegel und Wortmarke.
- Einsatzdaten als JSON (`Sources/RotorwachtCore/Missions/hochwasser.json`).
- 35 Unit-Tests (Flugphysik, Landen, Ein-/Aussteigen, Flut, Absturz, Wertung, Autopilot-Probe).
- Bauen ohne Xcode: `scripts/build.sh`, `scripts/test.sh`.
