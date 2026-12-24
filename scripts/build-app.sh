#!/bin/bash
#
# Builds build/LookAway.app.

set -euo pipefail
cd "$(dirname "$0")/.."

app=build/LookAway.app
flags=(-c release)

swift build "${flags[@]}" --product LookAway
products=$(swift build "${flags[@]}" --show-bin-path)

rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
cp "$products/LookAway" "$app/Contents/MacOS/"
cp Resources/Info.plist "$app/Contents/"
codesign --force --sign - "$app"
codesign --verify --strict "$app"

echo "Built $app"
