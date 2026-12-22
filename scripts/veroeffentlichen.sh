#!/bin/bash
# Veröffentlicht die oberste Version aus dem CHANGELOG in einem Zug:
# signieren, Update-ZIP und appcast hochladen, Webseite (Download) hochladen, Tag, Push, GitHub-Release.
#
#   scripts/veroeffentlichen.sh             NUR VON LUTZ in der Terminal-App
#   scripts/veroeffentlichen.sh --pruefen   prüft nur die Voraussetzungen, ändert nichts
#
# Bricht beim ersten Fehler ab. Noch einmal starten ist erlaubt: Erledigtes wird übersprungen.
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/update-gemeinsam.sh"
cd "$PROJ"
NUR_PRUEFEN=0
case "${1:-}" in --pruefen) NUR_PRUEFEN=1 ;; "") ;; *) abbruch "Unbekannte Angabe: $1" ;; esac
[ "$NUR_PRUEFEN" = 1 ] || nur_von_hand

WEB="$PROJ/../Webseiten/lurohome"
VERSION=$(grep -m1 '^## \[[0-9]' CHANGELOG.md | grep -o '[0-9]\+\.[0-9]\+\.[0-9]\+')
NOTIZEN="dist/notizen-$VERSION.html"
MACZIP="build/Rotorwacht-$VERSION-mac.zip"
FEED="$(aus_yml SUFeedURL)"

echo "== Rotorwacht $VERSION: Voraussetzungen"
[ "$(git branch --show-current)" = main ] || abbruch "Nicht auf dem Zweig main."
[ -z "$(git status --porcelain)" ] || abbruch "Es gibt nicht committete Änderungen."
[ -f "$NOTIZEN" ] || abbruch "$NOTIZEN fehlt."
[ -x "$WEB/deploy.sh" ] && [ -f "$WEB/.env" ] || abbruch "Webseiten-Ordner oder .env fehlt: $WEB"
[ -z "$(git -C "$WEB" status --porcelain -- src logos)" ] || abbruch "In lurohome gibt es nicht committete Änderungen an src/ oder logos/."
command -v lftp >/dev/null || abbruch "lftp fehlt."
[ "$(gh api user --jq .login)" = luro611 ] || abbruch "gh ist nicht als luro611 angemeldet (gh auth switch --user luro611)."
ONLINE=$(curl -fsS -H 'Cache-Control: no-cache' "$FEED" | grep -o -m1 'shortVersionString>[0-9.]*\|shortVersionString="[0-9.]*' | grep -o '[0-9][0-9.]*') \
  || abbruch "Versionsliste nicht lesbar: $FEED"
echo "   online: $ONLINE, neu: $VERSION"
[ "$NUR_PRUEFEN" = 0 ] || { echo "OK: alles bereit."; exit 0; }

ja_gefragt "Rotorwacht $VERSION jetzt veröffentlichen (lurohome.de und GitHub)?" || exit 0

# Zugang zur Webseite wie in lurohome/deploy.sh: Passwort aus dem Schlüsselbund.
ftp_befehl() (
  ZUGANG="" FTP_HOST="" FTP_USER="" FTP_DIENST=""
  source "$WEB/.env"
  [ "$ZUGANG" = ftps ] || abbruch "lurohome/.env: ZUGANG ist nicht ftps."
  LFTP_PASSWORD=$(security find-generic-password -a "$FTP_USER" -s "${FTP_DIENST:-web-ftp-lurohome.de}" -w) \
    || abbruch "Kein FTP-Passwort im Schlüsselbund."
  export LFTP_PASSWORD
  lftp -c "set ftp:ssl-force true; set ftp:ssl-protect-data true; set ssl:verify-certificate true; set net:max-retries 2; set cmd:fail-exit true; open --user $FTP_USER --env-password ftp://$FTP_HOST; $1"
)

echo "== Download-ZIP bauen"
scripts/pack.sh

if [ "$ONLINE" = "$VERSION" ]; then
  echo "== Update ist schon online, Signieren übersprungen"
else
  [ -f "dist/Rotorwacht-$VERSION.zip" ] || scripts/release.sh
  echo "== Signieren (Schlüsselbund-Dialog: Erlauben)"
  scripts/update-vorbereiten.sh "$VERSION" --notizen "$NOTIZEN"
  [ -f "dist/update/Rotorwacht-$VERSION.zip" ] && grep -q "Rotorwacht-$VERSION.zip" dist/update/appcast.xml \
    || abbruch "Nicht signiert, nichts hochgeladen."
  echo "== Update-ZIP hochladen"
  ftp_befehl "put -O /rotorwacht/ dist/update/Rotorwacht-$VERSION.zip"
  URL="${FEED%/*}/Rotorwacht-$VERSION.zip"
  LAENGE=$(curl -fsSI "$URL" | tr -d '\r' | awk 'tolower($1)=="content-length:"{n=$2} END{print n}')
  [ "$LAENGE" = "$(stat -f %z "dist/update/Rotorwacht-$VERSION.zip")" ] || abbruch "ZIP online unvollständig: $URL"
  echo "== Versionsliste hochladen"
  ftp_befehl "put -O /rotorwacht/ dist/update/appcast.xml"
fi
scripts/update-pruefen.sh "$VERSION"

echo "== Webseite mit neuem Download"
ABLAGE="$WEB/extras/rotorwacht-download"
cp "$MACZIP" "$ABLAGE/"
find "$ABLAGE" -maxdepth 1 -name 'Rotorwacht-*-mac.zip' ! -name "Rotorwacht-$VERSION-mac.zip" -delete
( cd "$WEB" && ./deploy.sh --jetzt )
curl -fsSI "${FEED%/*}/download/Rotorwacht-$VERSION-mac.zip" >/dev/null || abbruch "Download-ZIP ist online nicht erreichbar."

if [ "$ONLINE" != "$VERSION" ]; then
  echo "== Alte Version $ONLINE auf dem Server löschen"
  ftp_befehl "rm -f /rotorwacht/Rotorwacht-$ONLINE.zip /rotorwacht/download/Rotorwacht-$ONLINE-mac.zip"
fi

echo "== Tag, Push, GitHub-Release"
git rev-parse -q --verify "refs/tags/v$VERSION" >/dev/null || git tag -a "v$VERSION" -m "Rotorwacht $VERSION"
git push origin main "v$VERSION"
gh release view "v$VERSION" >/dev/null 2>&1 \
  || gh release create "v$VERSION" "$MACZIP" --title "Rotorwacht $VERSION" --notes-file "$NOTIZEN"

echo "✓ Fertig: Rotorwacht $VERSION ist veröffentlicht."
