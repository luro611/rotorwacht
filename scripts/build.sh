#!/bin/bash
# Builds Rotorwacht.app without Xcode and without SwiftPM (only the Command Line Tools are needed).
# Usage: scripts/build.sh [--run]
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION=$(grep -m1 '^## \[[0-9]' CHANGELOG.md | grep -o '[0-9]\+\.[0-9]\+\.[0-9]\+' || echo "0.0.0")
OUT=build/app
# Update settings (Planung 13): public key and feed address come from update.conf.
conf() { sed -nE "s/^$1:[[:space:]]*\"([^\"]*)\".*/\1/p" update.conf | head -1; }
SU_KEY=$(conf SUPublicEDKey); SU_FEED=$(conf SUFeedURL)
# Sparkle compares CFBundleVersion: major*1,000,000 + minor*10,000 + patch*100.
IFS=. read -r V1 V2 V3 <<<"$VERSION"
[[ "$VERSION" =~ ^[0-9]{1,3}\.[0-9]{1,2}\.[0-9]{1,2}$ ]] || { echo "FEHLER: Version \"$VERSION\" ist nicht von der Form a.b.c (b, c unter 100)." >&2; exit 1; }
BUILDNO=$((10#$V1 * 1000000 + 10#$V2 * 10000 + 10#$V3 * 100))
# Sparkle must be exactly the checked 2.10.1 (checksums + codesign of the vendored framework), see Planung 13 [B1].
source scripts/update-gemeinsam.sh
sparkle_unveraendert
SPARKLE=Vendor/Sparkle
APP=build/Rotorwacht.app
rm -rf "$OUT" "$APP"
mkdir -p "$OUT" "$APP/Contents/MacOS" "$APP/Contents/Resources"

echo "• Core (game logic)"
swiftc -O -parse-as-library -wmo -target arm64-apple-macos14.0 -module-name RotorwachtCore \
  -emit-module -emit-module-path "$OUT/RotorwachtCore.swiftmodule" \
  -c Sources/RotorwachtCore/*.swift -o "$OUT/RotorwachtCore.o"

echo "• App"
swiftc -O -parse-as-library -target arm64-apple-macos14.0 -I "$OUT" -module-name Rotorwacht \
  "$OUT/RotorwachtCore.o" Sources/Rotorwacht/*.swift \
  -F "$SPARKLE" -framework Sparkle -Xlinker -rpath -Xlinker @executable_path/../Frameworks \
  -o "$APP/Contents/MacOS/Rotorwacht"

echo "• Bundle"
mkdir -p "$APP/Contents/Frameworks"
ditto "$SPARKLE/Sparkle.framework" "$APP/Contents/Frameworks/Sparkle.framework"
cp "$SPARKLE/LICENSE" "$APP/Contents/Resources/Sparkle-LICENSE.txt"
cp -R Sources/Rotorwacht/Fonts Sources/Rotorwacht/Images Sources/Rotorwacht/Renders "$APP/Contents/Resources/"
cp -R Sources/RotorwachtCore/Missions "$APP/Contents/Resources/"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleDevelopmentRegion</key><string>de</string>
  <key>CFBundleLocalizations</key><array><string>de</string><string>en</string></array>
  <key>CFBundleName</key><string>Rotorwacht</string>
  <key>CFBundleDisplayName</key><string>Rotorwacht</string>
  <key>CFBundleIdentifier</key><string>de.lurohome.rotorwacht</string>
  <key>CFBundleExecutable</key><string>Rotorwacht</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$BUILDNO</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>NSPrincipalClass</key><string>NSApplication</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>LSApplicationCategoryType</key><string>public.app-category.games</string>
  <key>SUFeedURL</key><string>$SU_FEED</string>
  <key>SUPublicEDKey</key><string>$SU_KEY</string>
  <key>SUVerifyUpdateBeforeExtraction</key><true/>
  <key>SURequireSignedFeed</key><true/>
  <key>SUEnableSystemProfiling</key><false/>
  <key>SUEnableAutomaticChecks</key><false/>
  <key>SUAutomaticallyUpdate</key><false/>
  <key>SUScheduledCheckInterval</key><integer>86400</integer>
</dict></plist>
PLIST

# App icon from the luro seal.
ICONSET="$OUT/AppIcon.iconset"
mkdir -p "$ICONSET"
SRC=Sources/Rotorwacht/Images/siegel-hell.png
for s in 16 32 64 128 256 512; do
  sips -z $s $s "$SRC" --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) "$SRC" --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns" || true

# Signing, inside out, never with --deep: Sparkle parts, then the framework, then the app. With the certificate
# "Rotorwacht Signatur" (scripts/signatur-anlegen.sh) if it exists, otherwise ad-hoc (development build, no update ZIP).
ID=$(security find-identity -v -p codesigning 2>/dev/null | awk -v n='"Rotorwacht Signatur"' 'index($0, n) && !g {print $2; g=1}')
if [ -n "${ID:-}" ] && [ "${ROTORWACHT_ADHOC:-}" != 1 ]; then MODE=zertifikat; else ID=-; MODE=adhoc; fi
sign() {
  codesign --force --preserve-metadata=entitlements --sign "$ID" "$1" >/dev/null 2>&1 || {
    echo "Signieren fehlgeschlagen: $1, Abbruch." >&2; rm -rf "$OUT"; exit 1; }
}
FW="$APP/Contents/Frameworks/Sparkle.framework"
sign "$FW/Versions/B/XPCServices/Downloader.xpc"
sign "$FW/Versions/B/XPCServices/Installer.xpc"
sign "$FW/Versions/B/Autoupdate"
sign "$FW/Versions/B/Updater.app"
sign "$FW"
codesign --force --sign "$ID" --identifier de.lurohome.rotorwacht "$APP" >/dev/null 2>&1 || { echo "Signieren fehlgeschlagen (codesign), Abbruch." >&2; rm -rf "$OUT"; exit 1; }
echo "  signed: $MODE"
echo "✓ $APP (version $VERSION)"
if [ "${1:-}" = "--run" ]; then open "$APP"; fi
