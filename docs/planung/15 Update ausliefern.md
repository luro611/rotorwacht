# Update-Knopf live bringen (Plan, 19.12.2026)

Stand: Bausteine aus Planung 13 sind in der App (Sparkle, Knopf, `update.conf` mit Schlüssel und Feed `https://lurohome.de/rotorwacht/appcast.xml`, Skripte, Testbau `scripts/updatetest/`). Tags `v1.3.0`, `v1.3.1` und `dist/update/` (1.3.1 + appcast) liegen lokal. **Nicht erledigt:** Testbau-Update bestanden, Veröffentlichung auf lurohome.de. Die jetzige App (1.4.0, Zweig `claude/hintergruende-140`) ist ungemergt und ohne Tag.

Risiko **hoch** (Programmcode auf fremde Macs). Vor dem Release prüft Fable, sonst Opus `/code-review max`: Signatur, Schlüssel, Installation.

## Schritte
1. **Merge-Weg klären (Lutz):** Zweig `claude/hintergruende-140` nach `main`, Version 1.4.0 (CHANGELOG-Abschnitt aus „Unreleased“ machen). Nur auf Ansage.
2. **Handtests 1 bis 6** aus Planung 13 mit `scripts/updatetest/bauen.sh` (ad-hoc, Probe-Schlüssel, lokaler Server, kein echter Schlüssel): alt → neu, Einsatz-Schutz, Ort (Programme), Ablehnung bei falscher Signatur/älterer Version. Das kann Claude vorbereiten; die Prüfung am Bildschirm macht Lutz.
3. **Release-Bau (nur Lutz im Terminal):** `scripts/release.sh`, dann `scripts/update-vorbereiten.sh 1.4.0 --notizen …`. Schlüsselbund-Dialog „Erlauben“, nie „Immer erlauben“.
4. **Prüfung** (Fable/Opus max) von Signatur, Appcast, Installation.
5. **Hochladen** durch die lurohome-Sitzung auf Lutz' Ja: ZIP auf lurohome.de, `curl -I` prüfen, **dann** Appcast; GitHub-Release als Sicherung.
6. **Erste Installation von Hand** (1.3.x oder 1.4.0 mit Knopf); danach `scripts/update-pruefen.sh`.

## Was Lutz tun muss
- Merge und Versionsnummer freigeben (1).
- Handtests am Bildschirm (2).
- Release-Skripte im eigenen Terminal (3).
- Upload-Ja (5).
