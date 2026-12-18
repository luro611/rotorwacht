# Entwurf: Update-Knopf in Rotorwacht (nach dem Vorbild von Ordnerwerk)

Stand: 18.12.2026, Entwurf von Sonnet, **wartet auf Lutz' Freigabe**; gebaut ist nichts. Auftrag von Lutz: „den gleichen Update-Mechanismus wie bei Ordnerwerk, damit es in der App einen Update-Button gibt“. Risiko insgesamt **hoch**, weil ein Update Programmcode auf andere Macs bringt.

## Was Ordnerwerk macht (gelesen: `rsync_Backup_manager/ENTWURF-Updates.md`, Code `Ordnerwerk/Sources/Updates/`, `Tools/`)

- **Sparkle 2.10.1**, als fertiges Framework unter `Vendor/Sparkle/` im Projekt (kein Swift Package, der Bau lädt nichts aus dem Netz). Ein selbstgebauter Updater wurde bewusst abgelehnt.
- **Quelle der Version:** `appcast.xml` auf **lurohome.de** (HTTPS), die ZIP liegt ebenfalls dort; GitHub-Release ist die Sicherung, kein automatischer Rückfall.
- **Absicherung:** EdDSA-Schlüssel nur für Updates (privat im Schlüsselbund, Sicherung in Keepass, öffentlich in der `Info.plist` als `SUPublicEDKey`), `SUVerifyUpdateBeforeExtraction`, signierter Appcast, keine Downgrades, keine Systemprofil-Daten.
- **Ablauf je Version:** bauen und signieren, `update-vorbereiten.sh` (signiert ZIP, schreibt und prüft Appcast, lädt nichts hoch), GitHub-Release, lurohome-Sitzung lädt ZIP und dann Appcast hoch, `update-pruefen.sh`. Signieren nur durch Lutz im eigenen Terminal, nie in einer Claude-Sitzung.
- **Oberfläche:** Menü „Hilfe → Nach Updates suchen …“ und Einstellung „automatisch prüfen“; Update wartet, bis kein Auftrag läuft.
- **Nicht notarisiert:** Gatekeeper-Verhalten und Freigaben nach dem Update sind in der Sparkle-Doku nicht belegt; Ordnerwerk hat dafür Handtests (U0, U5) vorgesehen. Stand dort: U1 bis U4 gebaut, **Schlüssel von Lutz, U5 und die Veröffentlichung stehen noch aus.**

## Was in Rotorwacht anders ist

| Punkt | Ordnerwerk | Rotorwacht | Folge |
|---|---|---|---|
| Bau | Xcode/XcodeGen | nur `swiftc` (`scripts/build.sh`), kein Xcode | Sparkle.framework muss von Hand eingebettet, gelinkt (`-F`, `-rpath`) und von innen nach außen signiert werden |
| Signatur | Zertifikat „Ordnerwerk Signatur“ | nur **ad-hoc** (`codesign --sign -`) | Sparkle-Doku warnt vor ad-hoc; Update-Identität hängt dann am Build. Vorschlag: eigenes Zertifikat „Rotorwacht Signatur“ wie bei Ordnerwerk |
| Versionsnummer | Build-Nummer steigt | `CFBundleVersion` = „1.2.0“ (Text) | Sparkle braucht eine steigende Zahl; Vorschlag wie dort: Haupt×1.000.000 + Neben×10.000 + Fehler×100 |
| Größe | klein | ZIP 145 MB | Download dauert; Sparkle kann es, Differenzupdates nicht nötig |
| Spiel läuft | Aufträge | Einsatz läuft | Update erst nach dem Einsatz/zurück im Menü anbieten |

## Bausteine mit Risiko

| Baustein | Inhalt | Risiko | Prüfung |
|---|---|---|---|
| U0 Handtest | Wie reagiert ein nicht notarisiertes, selbst signiertes Update (Gatekeeper, Quarantäne)? Läuft Sparkle in einer swiftc-gebauten App? | **hoch** (Ergebnis entscheidet, ob Sparkle oder nur „Hinweis + Download-Seite“) | Lutz am echten Mac; Ergebnisse von Ordnerwerk U0/U5 abwarten und wiederverwenden |
| U1 Einbau | Sparkle unter `Vendor/Sparkle/` mit Prüfsummen, `build.sh` bettet ein und signiert, Info.plist (`SUFeedURL`, `SUPublicEDKey`, `SUVerifyUpdateBeforeExtraction`, kein Profiling), numerische Build-Nummer | hoch | Opus-Diff, Fable bei Release (Lieferkette) |
| U2 Core-Logik | Reine, getestete Teile in `RotorwachtCore`: Build-Nummer aus Version, Vergleich, Zustandsmaschine des Knopfes (prüfen, verfügbar, installieren wartet auf Menü, Fehler) | niedrig | Tests |
| U3 Oberfläche | Knopf „Nach Updates suchen“ im Startmenü und Über-Fenster, Schalter „automatisch prüfen“, Hinweis auf neue Version, Designsprache lurohome, hell und dunkel; kein Update mitten im Einsatz | mittel | Bilder, Opus-Diff |
| U4 Skripte | `updates-schluessel.sh`, `update-vorbereiten.sh` (nur Lutz im Terminal), `update-pruefen.sh`; `pack.sh` bleibt, löscht alte ZIPs | hoch (Schlüssel) | Opus, Lutz |
| U5 Veröffentlichung | Appcast und ZIP auf lurohome.de (lurohome-Sitzung), GitHub-Release; erste Version mit Knopf muss einmal von Hand geladen werden, erst die darauf folgende kann per Update kommen | hoch | Handtest alt → neu |

## Fragen an Lutz

1. **Quelle:** Wie bei Ordnerwerk `appcast.xml` und ZIP auf **lurohome.de**, GitHub-Release nur als Sicherung? (Empfehlung: ja, derselbe Weg, die Webseite hat die ZIP ohnehin.)
2. **Schlüssel:** Eigener EdDSA-Schlüssel und eigenes Zertifikat für Rotorwacht (Empfehlung) statt den von Ordnerwerk mitzubenutzen? Du musst beides einmal selbst im Terminal erzeugen und in Keepass sichern.
3. **Reihenfolge:** Erst die Handtests von Ordnerwerk abwarten (Empfehlung), oder parallel mit Rotorwacht als zweitem Testfall?
4. **Version:** **1.3.0** (Empfehlung; neue Funktion mit Risiko hoch, 1.2.1 bleibt für Block a/b). Die 1.3.0 muss von Hand installiert werden, ab 1.3.1 gibt es den Knopf-Weg.
5. Zuerst nur der **kleine Weg** (Variante C: Knopf zeigt „Neue Version da“ und öffnet die Download-Seite, ohne Sparkle, Risiko niedrig) und Sparkle später? Empfehlung: nur wenn U0 schlecht ausfällt.

---

# Freigabe und Detailentwurf (18.12.2026)

Lutz hat die fünf Empfehlungen freigegeben: Quelle lurohome.de, eigener EdDSA-Schlüssel und eigenes Zertifikat, erst die Handtests von Ordnerwerk abwarten, Version **1.3.0** (1.2.1 für Block a/b), kleiner Weg nur bei schlechtem Handtest. Opus prüft diesen Detailentwurf **vor** dem Bau von U1, U4 und U5; vor dem Release prüft Fable Signatur, Schlüssel und Installation (gibt es Fable nicht, Opus mit `/code-review max`).

**Schon gebaut (ohne Schlüssel, Risiko niedrig):** U2 Core-Logik `Sources/RotorwachtCore/UpdateRules.swift` (Build-Nummer, Schlüssel- und HTTPS-Prüfung, „kann sich selbst ersetzen“, „nicht im Einsatz installieren“) mit `UpdateRulesTests`; 314 Tests grün.

## U1 Einbau (swiftc statt Xcode)

1. **Sparkle 2.10.1** (oder die dann stabile) von `github.com/sparkle-project/Sparkle/releases` in einen **neuen eigenen Ordner** laden, Prüfsumme gegen die Release-Seite vergleichen, `Sparkle.framework` (macOS-Slice des XCFramework), `bin/generate_keys` und `bin/sign_update` nach `Vendor/Sparkle/` legen, Prüfsummen in `Vendor/Sparkle/SHA256SUMS`, Version fest im Skript. Der Bau lädt nichts aus dem Netz. **[B1]** Genau **2.10.1** festnageln (wie Ordnerwerk, dessen U0 damit lief; „oder die dann stabile“ gestrichen, ein Wechsel ist eine bewusste Änderung). `build.sh` prüft `SHA256SUMS` vor dem Einbetten und bricht bei Abweichung ab. Sparkles Lizenztext kommt nach `Vendor/Sparkle/LICENSE` und in `assets/QUELLEN.md`/Über-Fenster. Architektur: das Framework ist universal; baut `build.sh` nur für die eigene Architektur, ist das in Ordnung, sonst muss die Binärdatei beider Architekturen gelinkt werden. Die ZIP/der Ordner `Vendor/` kommt nicht ins Docker-Image und `otf/`-Regel bleibt unberührt.
2. `scripts/build.sh`: `swiftc … -F Vendor/Sparkle -framework Sparkle -Xlinker -rpath -Xlinker @executable_path/../Frameworks`; Framework per `ditto` nach `Contents/Frameworks/`; Signieren **von innen nach außen** (**[B2]** XPC-Dienste **nicht entfernen**, sondern wie Ordnerwerk `release.sh` mitsignieren: `XPCServices/Downloader.xpc`, `Installer.xpc`, dann `Autoupdate`, `Updater.app`, Framework, App, jeweils mit `--force --preserve-metadata=entitlements`; nie `--deep` zum Signieren. Grund: Das Entfernen ist eine Abweichung vom in Ordnerwerk U0 geprüften Stand und spart nichts; wer es doch will, braucht einen eigenen Handtest. Danach `codesign --verify --strict --deep` und Prüfung, dass **alle** Teile dieselbe Signaturidentität tragen) mit dem Zertifikat „Rotorwacht Signatur“ (Variable `ROTORWACHT_SIGN_ID`); ohne Zertifikat weiter ad-hoc; die ZIP heißt dann `…-adhoc.zip` und überschreibt nie eine echte. **[B3]** Die Sperre sitzt in `update-vorbereiten.sh`: Es verweigert eine `-adhoc`-ZIP und eine App, deren Signatur nicht „Rotorwacht Signatur“ ist (`codesign -dvv`), nicht erst `pack.sh`.
3. `Info.plist` (aus `build.sh`): `SUFeedURL=https://lurohome.de/rotorwacht/appcast.xml`, `SUPublicEDKey` (Platzhalter bis zum Schlüssel; `UpdateRules.isConfigured` ist dann falsch und der Knopf bleibt aus), `SUVerifyUpdateBeforeExtraction=YES`, `SURequireSignedFeed=YES`, `SUEnableSystemProfiling=NO`, `SUEnableAutomaticChecks=NO` (**[B4]** Ist der Schlüssel gesetzt, fragt Sparkle nie selbst; die App stellt die **eigene** Erstfrage mit „Nein“ als Vorgabe und setzt dann `automaticallyChecksForUpdates`. Sparkles eigenes Fenster hätte „automatisch“ als Vorgabe, so Ordnerwerk Abschnitt 9 Nr. 13), `SUAutomaticallyUpdate=NO`; **`CFBundleVersion` = `UpdateRules.buildNumber(Version)`** (Zahl), `CFBundleShortVersionString` bleibt „1.3.0“. **[B5]** Die Prüfung „Nummer größer als im letzten Appcast“ gehört nach `update-vorbereiten.sh`, nicht in `build.sh` (der Bau lädt nichts aus dem Netz); `build.sh` bricht nur ab, wenn `buildNumber` `nil` ergibt. Zusätzlich `LSMinimumSystemVersion` der App = `sparkle:minimumSystemVersion` im Appcast (aus der App gelesen, wie Ordnerwerk).
4. Nur `Sources/Rotorwacht` bindet Sparkle ein; `RotorwachtCore` bleibt ohne Sparkle.

## U3 Oberfläche (Designsprache lurohome)

- Im Startmenü unten bei „Ton/Flugverhalten“ eine Zeile **Updates**: Knopf „Nach Updates suchen“ (grau, solange Sparkle prüft; aus mit Hinweis „Updates sind noch nicht eingerichtet“, solange `isConfigured` falsch ist, und mit Hinweis „App nach Programme verschieben“, wenn `canReplaceItself` falsch ist), Schalter „automatisch prüfen“ (Standard aus, erste Nachfrage durch Sparkle), und im Über-Fenster dieselbe Zeile plus Versionsnummer.
- `SPUStandardUpdaterController` im `AppModel`; `updater(_:shouldPostponeRelaunchForUpdate:untilInvokingBlock:)` hält den Neustart, solange ein Einsatz läuft (`mayInstallNow`), und ruft ihn nach dem Zurückkehren ins Menü; im Einsatz selbst erscheint nie ein Update-Fenster. **[B6]** Mechanismus (fehlte): Sparkle-Benutzerführung mit `supportsGentleScheduledUpdateReminders`, `standardUserDriverShouldHandleShowingScheduledUpdate` liefert im Einsatz (auch pausiert, Endlos und Üben) `false`; die Meldung kommt erst im Menü. Das Spiel läuft im Vollbild, ein Sparkle-Fenster würde Tasteneingaben stehlen. Zusätzlich beendet Sparkle die App auch ohne Nachfrage („Installieren beim Beenden“, Ordnerwerk 9 Nr. 12): `applicationShouldTerminate` bzw. der Fortschritt wird wie beim normalen Beenden gesichert; Pause zählt als Einsatz.
- Datenschutzsatz („Es wird nur die Liste der Versionen abgerufen“) erst nach dem Kopfzeilen-Test.

## U4 Skripte (nur Lutz im eigenen Terminal, nie in einer Claude-Sitzung; verweigern ohne Terminal und mit `CLAUDECODE`)

`scripts/signatur-anlegen.sh` (Zertifikat „Rotorwacht Signatur“, Sicherung in `~/Rotorwacht-Signatur-Sicherung`), `scripts/updates-schluessel.sh` (EdDSA-Schlüssel mit eigenem Konto `--account rotorwacht`, öffentlichen Schlüssel in `Vendor/…/schluessel.txt` und in den Bau eintragen, Sicherung exportieren), `scripts/update-vorbereiten.sh <Version>` (`sign_update`, Appcast schreiben mit Übernahme der alten Einträge nach Prüfung ihrer Signatur, Appcast signieren, Prüfung: HTTPS, Länge, Nummer größer als bisher, Signatur mit CryptoKit gegen den Schlüssel aus der gebauten `Info.plist`; lädt nichts hoch), `scripts/update-pruefen.sh <Version>` (liest die öffentlichen URLs). Wiederverwendet wird, was bei Ordnerwerk (`Tools/`) schon geprüft ist; Abweichungen werden benannt.

## U5 Veröffentlichung

Reihenfolge: ZIP auf lurohome.de, `curl -I` prüfen, **dann** Appcast; GitHub-Release als Sicherung. Hochladen nur durch die lurohome-Sitzung auf Lutz' Ja. 1.3.0 ist die erste Version mit Knopf und muss von Hand installiert werden; Test alt → neu erst mit 1.3.1 (Probe-Appcast lokal vorher). **[B7]** Änderung: Der Weg alt → neu (Testbau 1.3.0 → Testbau 1.3.1 gegen lokalen Probe-Appcast, mit dem echten Schlüssel signiert, Ablauf wie Ordnerwerk `Tools/updatetest`/`updateprobe`) muss **vor** der Veröffentlichung von 1.3.0 bestanden sein, nicht danach: Ein falscher Schlüssel oder eine falsche Feed-URL in 1.3.0 ließe sich nie per Update reparieren (kein Schlüsselwechsel ohne Developer-ID, Ordnerwerk 2.4), alle müssten von Hand neu laden.

## Was Lutz selbst im Terminal tun muss (erst wenn U4 gebaut ist; ich sage Bescheid)

1. `scripts/signatur-anlegen.sh` – erzeugt das Zertifikat „Rotorwacht Signatur“ im Schlüsselbund (Mac-Passwort bestätigen); Sicherungsdatei in Keepass, Kopie außerhalb des Macs, dann die Datei im Sicherungsordner löschen.
2. `scripts/updates-schluessel.sh` – erzeugt den EdDSA-Schlüssel (Schlüsselbund-Dialog: **„Erlauben“, nicht „Immer erlauben“**), zeigt den öffentlichen Schlüssel, exportiert die Sicherung; ebenfalls Keepass und Kopie außerhalb, Datei löschen. Wiederherstellung einmal üben.
3. Beim Veröffentlichen: `scripts/update-vorbereiten.sh 1.3.0` in seinem Terminal.
Bis dahin ist ein Update-Knopf in der App aus („noch nicht eingerichtet“).

---

# Prüfung des Detailentwurfs durch Opus (18.12.2026)

Geprüft gegen `rsync_Backup_manager/ENTWURF-Updates.md` (inklusive Abschnitt 9 „Beim Bauen“ und Opus-Prüfung), `Ordnerwerk/Sources/Updates/UpdateWache.swift`, `Tools/release.sh` und die Rotorwacht-Dateien `UpdateRules.swift`, `UpdateRulesTests.swift`, `scripts/build.sh`. Die Korrekturen stehen oben im Text mit [B1] bis [B7]; hier der Rest. Urteil: Der Entwurf ist im Kern tragfähig und folgt Ordnerwerk, hatte aber **zwei Abweichungen mit Risiko** (B2, B7) und mehrere Lücken.

## Befunde

| Nr. | Risiko | Befund | Stand |
|---|---|---|---|
| B2 | hoch | XPC-Dienste entfernen weicht vom geprüften Ordnerwerk-Stand ab (dort werden `Downloader.xpc`/`Installer.xpc` mitsigniert) | im Text korrigiert; **Lutz entscheidet** |
| B7 | hoch | Test alt → neu erst mit 1.3.1, also nach Veröffentlichung von 1.3.0: ein Fehler im Schlüssel oder der Feed-URL bliebe für immer in den Installationen | im Text korrigiert (Freigabekriterium vor Veröffentlichung) |
| B3 | mittel | „`pack.sh` verweigert ein Update-ZIP“ und „Name `-adhoc.zip`“ widersprachen sich; die Sperre muss in `update-vorbereiten.sh` sitzen (Ordnerwerk 9 Nr. 6) | korrigiert |
| B4 | mittel | `SUEnableAutomaticChecks=NO` plus „erste Nachfrage durch Sparkle“ geht nicht: ist der Schlüssel gesetzt, fragt Sparkle nie; sonst wäre die Vorgabe „ja“ | korrigiert (eigene Erstfrage, Vorgabe Nein) |
| B5 | mittel | „Bau bricht ab, wenn Nummer nicht größer als im letzten Appcast“ braucht Netz, der Bau lädt aber nichts | verschoben nach `update-vorbereiten.sh`; `LSMinimumSystemVersion` ergänzt |
| B6 | mittel | „im Einsatz kein Update-Fenster“ ohne Mechanismus; Vollbildspiel, Sparkle-Fenster stiehlt Eingaben; „Installieren beim Beenden“ nicht bedacht | Mechanismus ergänzt |
| B1 | mittel | Sparkle-Version „oder die dann stabile“, keine Prüfsummenprüfung im Bau, Lizenztext fehlte | festgenagelt, Prüfung und Lizenz ergänzt |

## Weitere Lücken, die U3/U4 beim Bau beachten müssen (nicht oben eingearbeitet)

- **[B8] Schlüsselumgang aus Ordnerwerk 9 Nr. 14 übernehmen:** `updates-schluessel.sh` legt nie einen neuen Schlüssel an, wenn schon einer in den Bau eingetragen ist; Klartext-Sicherung löschen, sobald sicher abgelegt; Wiederherstellung einmal üben; `.gitignore` um `*.eddsa`, `sparkle_private*`, `sparkle-key*` erweitern; **`sign_update` immer mit `--account rotorwacht`**, sonst signiert es mit dem Standard- oder Ordnerwerk-Schlüssel; Prüfung mit CryptoKit gegen den Schlüssel aus der gebauten `Info.plist`. Verlust des Schlüssels heißt: alle laden von Hand neu (kein Wechsel ohne Developer-ID). Der Entwurf nannte das nicht; in `CLAUDE.md` die Regel „Signieren nur Lutz im Terminal, im Schlüsselbund-Dialog nie ‚Immer erlauben‘“ aufnehmen.
- **[B9] Appcast:** als allerletzten Schritt mit `sign_update` signieren und danach nicht mehr ändern (auch keine Zeilenenden); alte Einträge erst nach Prüfung ihrer Signatur übernehmen; `SURequireSignedFeed` schützt bei Fehlschlag nur 20 Tage (`SUSignedFeedFailureExpirationInterval`, Standard lassen, `update-pruefen.sh` gelegentlich laufen lassen); Rückzug einer Version in umgekehrter Reihenfolge (erst Appcast zurück, dann ZIP); Appcast mit kurzem Cache (lurohome-Sitzung legt fest).
- **[B10] 145-MB-ZIP:** Die lurohome-Sitzung muss vorab klären: Dateigrößengrenze und Timeouts des Webservers, `Content-Length` = `length` im Appcast, kein Umkomprimieren, Bereichsanfragen. Sparkle lehnt bei abweichender Länge ab. Speicherplatz am Mac beachten (ZIP nach Gebrauch entfernen, CLAUDE.md-Regel).
- **[B11] Datenschutzsatz** erst nach dem Kopfzeilen-Test (steht schon); `SUEnableSystemProfiling=NO` ausdrücklich eintragen (steht schon).
- **[B12] Handtests, die Rotorwacht von Ordnerwerk U0/U5 übernimmt oder selbst macht:** Gatekeeper/Quarantäne bei unnotarisiertem Update, App in `/Applications` vs. `~/Applications`, Abbruch mitten im Ersetzen, Sparkle-Fenster auf Deutsch.

## Zu `UpdateRules.swift` und `UpdateRulesTests.swift` (für U3, ändere ich nicht)

Die Regeln sind richtig und gut getestet (Reihenfolge der Build-Nummern, Grenzen, Platzhalter, HTTPS, Translokation). Verbesserungen, alle klein:

1. `buildNumber` nimmt führende Nullen an (`"01.2.3"` ergibt dieselbe Nummer wie `"1.2.3"`); besser ablehnen, Test dazu.
2. `isConfigured` prüft nur HTTPS; zusätzlich den Host auf `lurohome.de` festlegen (verhindert versehentliche oder untergeschobene andere Feed-Adresse), Test dazu.
3. `canReplaceItself` prüft nur den Pfad, nicht, ob der Ordner schreibbar ist (`/Applications` ist für Nicht-Administratoren nicht schreibbar, Sparkle fragt dann nach Passwort oder scheitert still, siehe Ordnerwerk 1.2 Punkt 4). Schreibbarkeit des Elternordners ergänzen oder den Hinweis dazu im Knopf zeigen; Symlinks (`resolvingSymlinksInPath`) mitbedenken.
4. `mayInstallNow(missionRunning:)` ist nur eine Negation. Beim Bau von U3 soll der Zustand „Pause, Endlos, Üben“ ausdrücklich als „Einsatz läuft“ gelten (siehe B6), sonst bringt die Funktion nichts.

## Was Lutz entscheiden muss

1. **XPC-Dienste mitsignieren statt entfernen (B2)** – Empfehlung: ja, wie Ordnerwerk.
2. **Freigabekriterium B7:** 1.3.0 wird erst veröffentlicht, nachdem ein Testbau 1.3.1 per Sparkle erfolgreich aktualisiert wurde – Empfehlung: ja.
3. **Host-Pin auf lurohome.de in `isConfigured`** (Punkt 2 oben) – Empfehlung: ja.

## Handtests (Stand 18.12.2026; Schlüssel und Zertifikat sind angelegt, `update.conf` trägt den öffentlichen Schlüssel)

Reihenfolge, alles am echten Mac von Lutz; Ergebnisse hier eintragen:
1. **Probebau 1.3.0 und 1.3.1** mit echtem Zertifikat (`scripts/release.sh` je Version), `update-vorbereiten.sh` je Version, Appcast und ZIP **lokal** ausliefern (`python3 -m http.server`, Feed-URL für den Test per Testbau auf `http://localhost` ist NICHT erlaubt: der Test braucht einen Probe-Feed mit HTTPS oder die Prüfung in einem eigenen Testbau mit Host-Ausnahme, die nie ins Release kommt; Verfahren in U0 von Ordnerwerk `Tools/updatetest` ansehen und übernehmen).
2. **Quarantäne und Gatekeeper:** Nach dem Update `xattr -l /Applications/Rotorwacht.app`, Start ohne Rechtsklick-Öffnen? (Ordnerwerk U0/U5 abwarten und Ergebnis übernehmen.)
3. **Einsatz-Schutz:** Update im Einsatz gefunden: kein Fenster, Meldung im Menü, Neustart erst danach; Fortschritt und Bestenliste bleiben.
4. **Ort:** App auf dem Schreibtisch: Knopf gesperrt mit Hinweis; in `~/Applications` und `/Applications`: geht.
5. **Ablehnung:** Appcast mit älterer Version, veränderter ZIP und falschem Schlüssel: Sparkle bietet nichts an.
6. **Kopfzeilen** (Mitschnitt am lokalen Server): erst danach kommt der Datenschutzsatz in die App.
