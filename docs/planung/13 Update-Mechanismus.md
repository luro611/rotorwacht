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

1. **Sparkle 2.10.1** (oder die dann stabile) von `github.com/sparkle-project/Sparkle/releases` in einen **neuen eigenen Ordner** laden, Prüfsumme gegen die Release-Seite vergleichen, `Sparkle.framework` (macOS-Slice des XCFramework), `bin/generate_keys` und `bin/sign_update` nach `Vendor/Sparkle/` legen, Prüfsummen in `Vendor/Sparkle/SHA256SUMS`, Version fest im Skript. Der Bau lädt nichts aus dem Netz. Die ZIP/der Ordner `Vendor/` kommt nicht ins Docker-Image und `otf/`-Regel bleibt unberührt.
2. `scripts/build.sh`: `swiftc … -F Vendor/Sparkle -framework Sparkle -Xlinker -rpath -Xlinker @executable_path/../Frameworks`; Framework per `ditto` nach `Contents/Frameworks/`; Signieren **von innen nach außen** (XPC-Dienste im Framework entfernen, da keine Sandbox; dann `Autoupdate`, `Updater.app`, Framework, App; nie `--deep`) mit dem Zertifikat „Rotorwacht Signatur“ (Variable `ROTORWACHT_SIGN_ID`); ohne Zertifikat weiter ad-hoc, aber `pack.sh` verweigert dann ein Update-ZIP (Name `…-adhoc.zip`, überschreibt nie eine echte).
3. `Info.plist` (aus `build.sh`): `SUFeedURL=https://lurohome.de/rotorwacht/appcast.xml`, `SUPublicEDKey` (Platzhalter bis zum Schlüssel; `UpdateRules.isConfigured` ist dann falsch und der Knopf bleibt aus), `SUVerifyUpdateBeforeExtraction=YES`, `SURequireSignedFeed=YES`, `SUEnableSystemProfiling=NO`, `SUEnableAutomaticChecks=NO` bis zur ersten Nachfrage, `SUAutomaticallyUpdate=NO`; **`CFBundleVersion` = `UpdateRules.buildNumber(Version)`** (Zahl), `CFBundleShortVersionString` bleibt „1.3.0“. Der Bau bricht ab, wenn die Nummer nicht größer als die im letzten Appcast ist.
4. Nur `Sources/Rotorwacht` bindet Sparkle ein; `RotorwachtCore` bleibt ohne Sparkle.

## U3 Oberfläche (Designsprache lurohome)

- Im Startmenü unten bei „Ton/Flugverhalten“ eine Zeile **Updates**: Knopf „Nach Updates suchen“ (grau, solange Sparkle prüft; aus mit Hinweis „Updates sind noch nicht eingerichtet“, solange `isConfigured` falsch ist, und mit Hinweis „App nach Programme verschieben“, wenn `canReplaceItself` falsch ist), Schalter „automatisch prüfen“ (Standard aus, erste Nachfrage durch Sparkle), und im Über-Fenster dieselbe Zeile plus Versionsnummer.
- `SPUStandardUpdaterController` im `AppModel`; `updater(_:shouldPostponeRelaunchForUpdate:untilInvokingBlock:)` hält den Neustart, solange ein Einsatz läuft (`mayInstallNow`), und ruft ihn nach dem Zurückkehren ins Menü; im Einsatz selbst erscheint nie ein Update-Fenster (automatische Prüfung wird im Einsatz nicht angezeigt).
- Datenschutzsatz („Es wird nur die Liste der Versionen abgerufen“) erst nach dem Kopfzeilen-Test.

## U4 Skripte (nur Lutz im eigenen Terminal, nie in einer Claude-Sitzung; verweigern ohne Terminal und mit `CLAUDECODE`)

`scripts/signatur-anlegen.sh` (Zertifikat „Rotorwacht Signatur“, Sicherung in `~/Rotorwacht-Signatur-Sicherung`), `scripts/updates-schluessel.sh` (EdDSA-Schlüssel mit eigenem Konto `--account rotorwacht`, öffentlichen Schlüssel in `Vendor/…/schluessel.txt` und in den Bau eintragen, Sicherung exportieren), `scripts/update-vorbereiten.sh <Version>` (`sign_update`, Appcast schreiben mit Übernahme der alten Einträge nach Prüfung ihrer Signatur, Appcast signieren, Prüfung: HTTPS, Länge, Nummer größer als bisher, Signatur mit CryptoKit gegen den Schlüssel aus der gebauten `Info.plist`; lädt nichts hoch), `scripts/update-pruefen.sh <Version>` (liest die öffentlichen URLs). Wiederverwendet wird, was bei Ordnerwerk (`Tools/`) schon geprüft ist; Abweichungen werden benannt.

## U5 Veröffentlichung

Reihenfolge: ZIP auf lurohome.de, `curl -I` prüfen, **dann** Appcast; GitHub-Release als Sicherung. Hochladen nur durch die lurohome-Sitzung auf Lutz' Ja. 1.3.0 ist die erste Version mit Knopf und muss von Hand installiert werden; Test alt → neu erst mit 1.3.1 (Probe-Appcast lokal vorher).

## Was Lutz selbst im Terminal tun muss (erst wenn U4 gebaut ist; ich sage Bescheid)

1. `scripts/signatur-anlegen.sh` – erzeugt das Zertifikat „Rotorwacht Signatur“ im Schlüsselbund (Mac-Passwort bestätigen); Sicherungsdatei in Keepass, Kopie außerhalb des Macs, dann die Datei im Sicherungsordner löschen.
2. `scripts/updates-schluessel.sh` – erzeugt den EdDSA-Schlüssel (Schlüsselbund-Dialog: **„Erlauben“, nicht „Immer erlauben“**), zeigt den öffentlichen Schlüssel, exportiert die Sicherung; ebenfalls Keepass und Kopie außerhalb, Datei löschen. Wiederherstellung einmal üben.
3. Beim Veröffentlichen: `scripts/update-vorbereiten.sh 1.3.0` in seinem Terminal.
Bis dahin ist ein Update-Knopf in der App aus („noch nicht eingerichtet“).
