#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

swift build -c release --product Stopwatch --arch arm64 --arch x86_64
BIN_DIR="$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)"

APP_DIR="build/Stopwatch.app"
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"

cp "$BIN_DIR/Stopwatch" "$APP_DIR/Contents/MacOS/Stopwatch"
cp Resources/Info.plist "$APP_DIR/Contents/Info.plist"
cp assets/icons/AppIcon.icns "$APP_DIR/Contents/Resources/AppIcon.icns"
printf 'APPL????' > "$APP_DIR/Contents/PkgInfo"

codesign --force --sign - "$APP_DIR"

echo "Built $APP_DIR"