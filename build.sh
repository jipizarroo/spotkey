#!/bin/bash
# Builds build/SpotKey.app. Set SIGN_IDENTITY to use a real certificate.
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release --product SpotKey
app=build/SpotKey.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
cp "$(swift build -c release --show-bin-path)/SpotKey" "$app/Contents/MacOS/"
cp Support/Info.plist "$app/Contents/"
codesign --force --options runtime --entitlements Support/SpotKey.entitlements \
  --sign "${SIGN_IDENTITY:--}" "$app"
echo "Built $PWD/$app"
