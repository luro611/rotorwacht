#!/bin/bash
# Baut die Test-App „Rotorwacht Updatetest“ für die Update-Handtests (Planung 13), nach dem Vorbild von Ordnerwerk.
# Gebaut wird aus einer KOPIE unter ~/Rotorwacht-Updatetest; nur dort werden geändert: Kennung, Datenordner, Adresse der
# Liste (http auf 127.0.0.1), Probe-Schlüssel und die http-Ausnahme. Im Projekt und damit im Release ändert sich nichts.
# Der echte Update-Schlüssel wird nie benutzt.
#
#   scripts/updatetest/bauen.sh      ad-hoc signiert (keine Passwortfragen), baut Versionen 1.2.90 (alt) und 1.2.99 (neu)
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/update-gemeinsam.sh"
T="$HOME/Rotorwacht-Updatetest"
Q="$T/quelle"
ADRESSE="http://127.0.0.1:8322"
ALT=1.2.90; NEU=1.2.99; AELTER=1.2.80
sparkle_unveraendert

mkdir -p "$T"
rm -rf "$Q" "$T/app" "$T/server"
mkdir -p "$Q" "$T/app" "$T/server"
for teil in Sources Vendor scripts update.conf CHANGELOG.md; do ditto "$PROJ/$teil" "$Q/$teil"; done
baue_werkzeug "$T/werkzeug"
rm -f "$T/probe-schluessel"
OEFFENTLICH="$("$T/werkzeug" probeschluessel "$T/probe-schluessel")"

# Änderungen nur an der Kopie. Passt eine Stelle nicht mehr, bricht der Bau ab.
python3 - "$Q" "$ADRESSE/appcast.xml" "$OEFFENTLICH" <<'PY'
import re, sys, pathlib
wurzel, adresse, schluessel = pathlib.Path(sys.argv[1]), sys.argv[2], sys.argv[3]
def ersetze(datei, alt, neu, alle=False):
    p = wurzel / datei
    t = p.read_text()
    if alt not in t: sys.exit(f"Stelle nicht gefunden in {datei}: {alt}")
    p.write_text(t.replace(alt, neu) if alle else t.replace(alt, neu, 1))
ersetze("Sources/RotorwachtCore/UpdateRules.swift", 'return url.scheme == "https" && url.host == feedHost',
        'return (url.scheme == "https" && url.host == feedHost) || (url.scheme == "http" && url.host == "127.0.0.1")')
ersetze("Sources/Rotorwacht/AppModel.swift", '"Rotorwacht/', '"Rotorwacht-Updatetest/', alle=True)
b = "scripts/build.sh"
ersetze(b, "de.lurohome.rotorwacht", "de.lurohome.rotorwacht.updatetest", alle=True)
ersetze(b, "<key>CFBundleDisplayName</key><string>Rotorwacht</string>", "<key>CFBundleDisplayName</key><string>Rotorwacht Updatetest</string>")
ersetze(b, "<key>SUVerifyUpdateBeforeExtraction</key>", "<key>NSAppTransportSecurity</key><dict><key>NSAllowsArbitraryLoads</key><true/></dict>\n  <key>SUVerifyUpdateBeforeExtraction</key>")
c = "update.conf"
p = wurzel / c
t = re.sub(r'SUPublicEDKey: ".*"', f'SUPublicEDKey: "{schluessel}"', p.read_text())
t = re.sub(r'SUFeedURL: ".*"', f'SUFeedURL: "{adresse}"', t)
p.write_text(t)
PY

baue() {  # $1 = Version
  local version="$1" build ziel app
  build="$(build_nummer "$version")"
  echo "Bauen $version …"
  ( cd "$Q" && sed -i '' -E "0,/^## \[[0-9]/s//&/" CHANGELOG.md 2>/dev/null || true
    python3 - "$version" <<'PY'
import re, sys
t = open("CHANGELOG.md").read()
t = re.sub(r'^## \[[0-9]+\.[0-9]+\.[0-9]+\]', f'## [{sys.argv[1]}]', t, count=1, flags=re.M)
open("CHANGELOG.md", "w").write(t)
PY
    ROTORWACHT_ADHOC=1 scripts/build.sh >/dev/null )
  ziel="$T/app/$version"; app="$ziel/Rotorwacht Updatetest.app"
  mkdir -p "$ziel"
  ditto "$Q/build/Rotorwacht.app" "$app"
  [ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$app/Contents/Info.plist")" = "$build" ] || abbruch "Build-Nummer passt nicht."
  codesign --verify --deep --strict "$app"
  ditto -c -k --keepParent "$app" "$ziel/Rotorwacht-Updatetest-$version.zip"
}
baue "$ALT"
baue "$NEU"

# Fälle für den Server: je ein Ordner mit eigener, unterschriebener Liste.
SIGN=("$SPARKLE/bin/sign_update" --ed-key-file "$T/probe-schluessel")
ZIPNAME="Rotorwacht-Updatetest-$NEU.zip"
fall() {  # $1 = Ordner, $2 = Version in der Liste
  local d="$T/server/$1" signatur
  mkdir -p "$d"
  cp "$T/app/$NEU/$ZIPNAME" "$d/"
  signatur="$("${SIGN[@]}" "$d/$ZIPNAME")"   # edSignature="…" length="…"
  cat > "$d/appcast.xml" <<XML
<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
  <channel>
    <title>Rotorwacht Updatetest</title>
    <item>
      <title>Version $2</title>
      <sparkle:version>$(build_nummer "$2")</sparkle:version>
      <sparkle:shortVersionString>$2</sparkle:shortVersionString>
      <sparkle:minimumSystemVersion>14.0</sparkle:minimumSystemVersion>
      <description><![CDATA[<h2>Was ist neu</h2><ul><li>Nur ein Test.</li></ul>]]></description>
      <enclosure url="$ADRESSE/$ZIPNAME" $signatur type="application/octet-stream"/>
    </item>
  </channel>
</rss>
XML
  "${SIGN[@]}" "$d/appcast.xml" >/dev/null
}
fall gut "$NEU"
fall alt "$AELTER"
fall zip-kaputt "$NEU"
# Ein Byte in der Mitte ändern, Länge bleibt gleich: nur die Unterschrift kann das merken.
python3 - "$T/server/zip-kaputt/$ZIPNAME" <<'PY'
import sys
with open(sys.argv[1], "r+b") as f:
    f.seek(0, 2); mitte = f.tell() // 2
    f.seek(mitte); b = f.read(1); f.seek(mitte); f.write(bytes([b[0] ^ 0xFF]))
PY
fall liste-kaputt "$NEU"
sed -i '' 's/Nur ein Test\./Nachtraeglich geaendert./' "$T/server/liste-kaputt/appcast.xml"
mkdir -p "$T/server/download"
cp "$T/app/$ALT/Rotorwacht-Updatetest-$ALT.zip" "$T/server/download/"
echo gut > "$T/server/fall"
rm -rf "$Q/build"
echo "Fertig. Server starten: python3 scripts/updatetest/server.py"
