#!/bin/bash
#
# Builds, signs, notarizes and zips LookAway for distribution.
#
# SIGN_IDENTITY   "Developer ID Application: Name (TEAMID)"
# NOTARY_PROFILE  Keychain profile made with: xcrun notarytool store-credentials
# NOTARY_KEYCHAIN Keychain file holding that profile, if it is not in the default one

set -euo pipefail
cd "$(dirname "$0")/.."

: "${SIGN_IDENTITY:?set it to your Developer ID Application identity}"
: "${NOTARY_PROFILE:?set it to your notarytool keychain profile}"
if [[ $SIGN_IDENTITY != "Developer ID Application:"* ]]; then
    echo "SIGN_IDENTITY must be a Developer ID Application identity" >&2
    exit 1
fi

export SIGN_IDENTITY
scripts/build-app.sh

app=build/LookAway.app
version=$(plutil -extract CFBundleShortVersionString raw Resources/Info.plist)
archive=LookAway-$version.zip

notary_flags=(--keychain-profile "$NOTARY_PROFILE" --wait)
if [[ -n ${NOTARY_KEYCHAIN:-} ]]; then
    notary_flags+=(--keychain "$NOTARY_KEYCHAIN")
fi

ditto -c -k --keepParent "$app" "build/$archive"
xcrun notarytool submit "build/$archive" "${notary_flags[@]}"
xcrun stapler staple "$app"
spctl --assess --type execute --verbose "$app"

# Zip again so that the download carries the stapled ticket.
rm "build/$archive"
ditto -c -k --keepParent "$app" "build/$archive"
(cd build && shasum -a 256 "$archive" | tee "$archive.sha256")
