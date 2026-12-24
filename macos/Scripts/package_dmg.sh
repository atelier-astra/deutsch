#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
BUILD_DIR="$ROOT_DIR/build"

# The release is a universal, locally ad-hoc-signed app. It is not notarized.
"$SCRIPT_DIR/build_app.sh" --universal
APP="$BUILD_DIR/Deutsch.app"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist")"
case "$VERSION" in ''|*[!0-9.]*) echo "Invalid version in app bundle" >&2; exit 1 ;; esac
STAGE="$(mktemp -d "${TMPDIR:-/tmp}/deutsch-dmg.XXXXXX")"
trap 'rm -rf "$STAGE"' EXIT
mkdir -p "$STAGE/contents"
ditto "$APP" "$STAGE/contents/Deutsch.app"
cp "$ROOT_DIR/../THIRD_PARTY_NOTICES.md" "$STAGE/contents/THIRD_PARTY_NOTICES.md"
ln -s /Applications "$STAGE/contents/Applications"
hdiutil create -volname "Deutsch $VERSION" -srcfolder "$STAGE/contents" -format UDZO -imagekey zlib-level=9 "$STAGE/Deutsch-$VERSION.dmg"
mv -f "$STAGE/Deutsch-$VERSION.dmg" "$BUILD_DIR/Deutsch-$VERSION.dmg"
(cd "$BUILD_DIR" && shasum -a 256 "Deutsch-$VERSION.dmg" > SHA256SUMS.txt)
codecheck="$(codesign -dvv "$APP" 2>&1)"
case "$codecheck" in *Signature=adhoc*) ;; *) echo "Expected an ad-hoc signature" >&2; exit 1 ;; esac
codesign --verify --deep --strict "$APP"
lipo -info "$APP/Contents/MacOS/GermanGuide"
(cd "$BUILD_DIR" && shasum -a 256 -c SHA256SUMS.txt)
printf 'Built %s\n' "$BUILD_DIR/Deutsch-$VERSION.dmg"
printf '%s\n' 'This ad-hoc-signed app and DMG are not notarized.'
