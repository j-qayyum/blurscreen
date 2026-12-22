#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
root="$PWD"
work="$root/.build/local"
config="$root/Resources/Build.xcconfig"
app="$root/.build/BlurScreen.app"
stage="$(mktemp -d "$root/.build-stage.XXXXXXXX")"
trap 'rm -rf "$stage"' EXIT

read_setting() {
    awk -v name="$1" '$1 == name && $2 == "=" { sub(/^[^=]*= */, ""); print; exit }' "$config"
}

minimum_version="$(read_setting MACOSX_DEPLOYMENT_TARGET)"
mkdir -p "$work/module-cache" "$stage/app/Contents/"{MacOS,Resources}
staged_contents="$stage/app/Contents"

sources=("$root"/Sources/*.swift)
for architecture in arm64 x86_64; do
    xcrun swiftc -O -whole-module-optimization -swift-version 5 \
        -module-cache-path "$work/module-cache" \
        -target "$architecture-apple-macosx$minimum_version" \
        -o "$stage/BlurScreen-$architecture" "${sources[@]}"
done
xcrun lipo -create "$stage/BlurScreen-arm64" "$stage/BlurScreen-x86_64" \
    -output "$staged_contents/MacOS/BlurScreen"

cp "$root/Resources/BlurScreen.icns" "$staged_contents/Resources/"
cp "$root/Resources/PrivacyInfo.xcprivacy" "$staged_contents/Resources/"
cp "$root/LICENSE" "$staged_contents/Resources/"

info="$staged_contents/Info.plist"
cp "$root/Resources/Info.plist" "$info"
plutil -replace CFBundleExecutable -string "BlurScreen" "$info"
plutil -replace CFBundleIdentifier -string "$(read_setting PRODUCT_BUNDLE_IDENTIFIER)" "$info"
plutil -replace CFBundleShortVersionString -string "$(read_setting MARKETING_VERSION)" "$info"
plutil -replace CFBundleVersion -string "$(read_setting CURRENT_PROJECT_VERSION)" "$info"
plutil -replace LSMinimumSystemVersion -string "$minimum_version" "$info"
plutil -insert CFBundleIconFile -string "BlurScreen.icns" "$info"
touch "$staged_contents/PkgInfo"
printf 'APPL????' > "$staged_contents/PkgInfo"

mv "$stage/app" "$stage/BlurScreen.app"
codesign --force --sign - --options runtime --entitlements "$root/Resources/BlurScreen.entitlements" "$stage/BlurScreen.app"
codesign --verify --strict "$stage/BlurScreen.app"
rm -rf "$app"
mv "$stage/BlurScreen.app" "$app"
printf '%s\n' "$app"
