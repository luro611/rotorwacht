#!/bin/bash
# Prüft die Signatur einer gebauten Rotorwacht.app ab 1.3.0 (mit Sparkle; ältere Bauten ohne Sparkle.framework fallen durch).
# Aufruf: scripts/pruefe-signatur.sh <Pfad/zu/Rotorwacht.app> [--adhoc]
#   ohne --adhoc: erwartet die Zertifikat-Signatur (Release). Fehler, wenn die Identität („designated
#                 requirement“) am cdhash hängt, wenn App und Sparkle-Teile verschiedene Zertifikate tragen
#                 oder die Kennung nicht stimmt.
#   mit --adhoc:  erwartet die normale ad-hoc-Signatur des Entwicklungsbaus.
# Exit 0 = in Ordnung, 1 = Fehler.
set -uo pipefail

APP="${1:-}"; MODUS="${2:-zertifikat}"
[ -d "$APP" ] || { echo "FEHLER: App nicht gefunden: $APP"; exit 1; }
FEHLER=0
fehler() { echo "FEHLER: $*"; FEHLER=1; }

dr()   { codesign -dr - "$1" 2>&1 | sed -n 's/^# designated => //p; s/^designated => //p'; }
kennung() { codesign -dv "$1" 2>&1 | sed -n 's/^Identifier=//p'; }

codesign --verify --strict "$APP" 2>/dev/null   || fehler "App-Signatur ungültig"

FW="$APP/Contents/Frameworks/Sparkle.framework"
[ -d "$FW" ] || fehler "Sparkle.framework fehlt im Paket"
SPARKLE_TEILE=("$FW/Versions/B/XPCServices/Downloader.xpc" "$FW/Versions/B/XPCServices/Installer.xpc"
               "$FW/Versions/B/Autoupdate" "$FW/Versions/B/Updater.app" "$FW")
for teil in "${SPARKLE_TEILE[@]}"; do
  codesign --verify --strict "$teil" 2>/dev/null || fehler "Signatur ungültig: ${teil#"$APP/"}"
done
codesign --verify --deep --strict "$APP" 2>/dev/null || fehler "Gesamtprüfung der App (mit allen Teilen) schlägt fehl"

DR_APP="$(dr "$APP")"
echo "App:   $DR_APP"

if [ "$MODUS" = "--adhoc" ]; then
  # Ausgabe erst einfangen: "codesign | grep -q" bricht mit pipefail durch SIGPIPE zufällig ab.
  INFO_APP="$(codesign -dv "$APP" 2>&1)"
  case "$INFO_APP" in *Signature=adhoc*) ;; *) fehler "App ist nicht ad-hoc signiert";; esac
else
  INFO_APP="$(codesign -dv "$APP" 2>&1)"
  case "$INFO_APP" in *Signature=adhoc*) fehler "App ist ad-hoc signiert";; esac
  case "$DR_APP"   in *cdhash*) fehler "Identität der App hängt am cdhash (ad-hoc?). Freigaben überleben kein Update.";; esac
  FP_APP="$(printf '%s' "$DR_APP"   | sed -n 's/.*certificate leaf = \(H"[0-9a-f]*"\).*/\1/p')"
  [ -n "$FP_APP" ] || fehler "App: kein „certificate leaf“ in der Identität"
  for teil in "${SPARKLE_TEILE[@]}"; do
    FP_T="$(dr "$teil" | sed -n 's/.*certificate leaf = \(H"[0-9a-f]*"\).*/\1/p')"
    [ -n "$FP_T" ] && [ "$FP_T" = "$FP_APP" ] || fehler "Nicht mit demselben Zertifikat signiert: ${teil#"$APP/"}"
  done
  [ "$(kennung "$APP")"   = "de.lurohome.rotorwacht" ]       || fehler "App-Kennung stimmt nicht"
fi

[ "$FEHLER" = 0 ] && echo "OK: Signatur entspricht dem Modus „${MODUS#--}“." || exit 1
