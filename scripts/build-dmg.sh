#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

VERSION="$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' Resources/Info.plist)"
OUT_DIR="build"
APP_DIR="$OUT_DIR/Stopwatch.app"
STAGE_DIR="$OUT_DIR/dmg-root"
DMG_PATH="$OUT_DIR/Stopwatch-$VERSION.dmg"

./scripts/build-app.sh

rm -rf "$STAGE_DIR" "$DMG_PATH"
mkdir -p "$STAGE_DIR"
cp -R "$APP_DIR" "$STAGE_DIR/Stopwatch.app"
ln -s /Applications "$STAGE_DIR/Applications"

hdiutil create \
    -volname "Stopwatch $VERSION" \
    -srcfolder "$STAGE_DIR" \
    -ov \
    -format UDZO \
    "$DMG_PATH" >/dev/null

rm -rf "$STAGE_DIR"

echo "Built $DMG_PATH"