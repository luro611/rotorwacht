#!/bin/bash
# Baut Rotorwacht mit dem Zertifikat „Rotorwacht Signatur“, prüft die Signatur und packt die Update-ZIP
# dist/Rotorwacht-<Version>.zip (nur die App darin, wie Sparkle es verlangt) samt .sha256.
# Mit --adhoc: Probebau ohne Zertifikat, ZIP heißt …-adhoc.zip und wird nie veröffentlicht.
# Die Download-ZIP für die Webseite (mit LIES MICH) macht weiter scripts/pack.sh.
# Usage: scripts/release.sh [--adhoc]
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/update-gemeinsam.sh
MODUS="${1:-zertifikat}"
case "$MODUS" in zertifikat|--adhoc) ;; *) abbruch "Unbekannte Angabe: $MODUS" ;; esac
VERSION=$(grep -m1 '^## \[[0-9]' CHANGELOG.md | grep -o '[0-9]\+\.[0-9]\+\.[0-9]\+' || echo "0.0.0")
BUILD="$(build_nummer "$VERSION")" || abbruch "Version „$VERSION“ ist nicht von der Form a.b.c."
sparkle_unveraendert
if ! schluessel_gueltig "$(aus_yml SUPublicEDKey)"; then
  if [ "$MODUS" = "--adhoc" ]; then echo "ACHTUNG: kein Update-Schlüssel eingetragen, diese App sucht keine Updates."
  else abbruch "In update.conf steht noch kein öffentlicher Update-Schlüssel. Erst in der Terminal-App: scripts/updates-schluessel.sh"; fi
fi
if [ "$MODUS" = "--adhoc" ]; then ROTORWACHT_ADHOC=1 scripts/build.sh
else
  security find-identity -v -p codesigning | grep -q '"Rotorwacht Signatur"' \
    || abbruch "Zertifikat „Rotorwacht Signatur“ fehlt. Erst scripts/signatur-anlegen.sh ausführen (oder --adhoc für einen Probebau)."
  scripts/build.sh
fi
APP=build/Rotorwacht.app
[ -d "$APP" ] || abbruch "Build ist nicht entstanden"
if [ "$MODUS" = "--adhoc" ]; then scripts/pruefe-signatur.sh "$APP" --adhoc; else scripts/pruefe-signatur.sh "$APP"; fi
[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$APP/Contents/Info.plist")" = "$BUILD" ] || abbruch "CFBundleVersion passt nicht zur Version."
mkdir -p dist
NAMEZIP="Rotorwacht-$VERSION.zip"; [ "$MODUS" = "--adhoc" ] && NAMEZIP="Rotorwacht-$VERSION-adhoc.zip"
rm -f "dist/$NAMEZIP" "dist/$NAMEZIP.sha256"
ditto -c -k --keepParent "$APP" "dist/$NAMEZIP"
( cd dist && shasum -a 256 "$NAMEZIP" > "$NAMEZIP.sha256" )
echo "✓ dist/$NAMEZIP ($(du -h "dist/$NAMEZIP" | cut -f1))"
[ "$MODUS" = "--adhoc" ] && echo "ACHTUNG: ad-hoc signiert, nicht veröffentlichen." || echo "Nächster Schritt (nur Lutz im Terminal): scripts/update-vorbereiten.sh $VERSION"
