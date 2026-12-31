#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

VERSION="$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' Resources/Info.plist)"
OUT_DIR="build"
APP_DIR="$OUT_DIR/Stopwatch.app"
STAGE_DIR="$OUT_DIR/dmg-root"
DMG_PATH="$OUT_DIR/Stopwatch-$VERSION.dmg"

./scripts/build-app.sh

TEMP_DMG="$OUT_DIR/Stopwatch-$VERSION-rw.dmg"
MOUNT_DIR="$OUT_DIR/dmg-mount"
rm -rf "$STAGE_DIR" "$DMG_PATH" "$TEMP_DMG" "$MOUNT_DIR"
mkdir -p "$STAGE_DIR"
cp -R "$APP_DIR" "$STAGE_DIR/Stopwatch.app"
cp assets/icons/AppIcon.icns "$STAGE_DIR/.VolumeIcon.icns"
ln -s /Applications "$STAGE_DIR/Applications"

hdiutil create \
    -volname "Stopwatch $VERSION" \
    -srcfolder "$STAGE_DIR" \
    -ov \
    -fs HFS+ \
    -format UDRW \
    "$TEMP_DMG" >/dev/null

# Mark the volume as having a custom icon so Finder shows the app icon.
mkdir -p "$MOUNT_DIR"
hdiutil attach -readwrite -noverify -noautoopen -mountpoint "$MOUNT_DIR" "$TEMP_DMG" >/dev/null
trap 'hdiutil detach "$MOUNT_DIR" >/dev/null 2>&1 || true; rm -rf "$MOUNT_DIR" "$TEMP_DMG"' EXIT
SetFile -c icnC "$MOUNT_DIR/.VolumeIcon.icns"
SetFile -a C "$MOUNT_DIR"
hdiutil detach "$MOUNT_DIR" >/dev/null
trap - EXIT

hdiutil convert "$TEMP_DMG" \
    -format UDZO \
    -ov \
    -o "$DMG_PATH" >/dev/null

# Give the .dmg file itself the app icon in Finder as well.
# This uses the standard `icns` resource + custom-icon Finder flag mechanism.
TMP_ICON="$OUT_DIR/AppIcon-tmp.icns"
TMP_RSRC="$OUT_DIR/AppIcon-tmp.rsrc"
cp assets/icons/AppIcon.icns "$TMP_ICON"
sips -i "$TMP_ICON" >/dev/null
DeRez -only icns "$TMP_ICON" > "$TMP_RSRC"
Rez -append "$TMP_RSRC" -o "$DMG_PATH"
SetFile -a C "$DMG_PATH"

rm -rf "$STAGE_DIR" "$MOUNT_DIR" "$TEMP_DMG" "$TMP_ICON" "$TMP_RSRC"

echo "Built $DMG_PATH"