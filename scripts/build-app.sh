#!/bin/bash
#
# Builds build/LookAway.app.
#
# SIGN_IDENTITY  Code signing identity. Defaults to an ad hoc signature, which only suits local use.

set -euo pipefail
cd "$(dirname "$0")/.."

app=build/LookAway.app
flags=(-c release --arch arm64 --arch x86_64)

swift build "${flags[@]}" --product LookAway
products=$(swift build "${flags[@]}" --show-bin-path)

rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$products/LookAway" "$app/Contents/MacOS/"
cp Resources/Info.plist "$app/Contents/"
cp Resources/AppIcon.icns "$app/Contents/Resources/"

identity=${SIGN_IDENTITY:--}
sign_flags=(--force --options runtime --entitlements Resources/LookAway.entitlements)
if [[ $identity != - ]]; then
    sign_flags+=(--timestamp)
fi
codesign "${sign_flags[@]}" --sign "$identity" "$app"
codesign --verify --strict "$app"
lipo "$app/Contents/MacOS/LookAway" -verify_arch arm64 x86_64

echo "Built $app"
