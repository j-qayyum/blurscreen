#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
root="$PWD"
work="$root/.build/local"
config="$root/Resources/Build.xcconfig"
app="$root/.build/ScreenTuck.app"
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
    xcrun swiftc -Osize -Xlinker -dead_strip -whole-module-optimization -swift-version 5 \
        -module-cache-path "$work/module-cache" \
        -target "$architecture-apple-macosx$minimum_version" \
        -o "$stage/ScreenTuck-$architecture" "${sources[@]}"
done
xcrun lipo -create "$stage/ScreenTuck-arm64" "$stage/ScreenTuck-x86_64" \
    -output "$staged_contents/MacOS/ScreenTuck"

xcrun strip -x "$staged_contents/MacOS/ScreenTuck"

cp "$root/Resources/ScreenTuck.icns" "$staged_contents/Resources/"
cp "$root/Resources/PrivacyInfo.xcprivacy" "$staged_contents/Resources/"
cp "$root/LICENSE" "$staged_contents/Resources/"

info="$staged_contents/Info.plist"
cp "$root/Resources/Info.plist" "$info"
plutil -replace CFBundleExecutable -string "ScreenTuck" "$info"
plutil -replace CFBundleIdentifier -string "$(read_setting PRODUCT_BUNDLE_IDENTIFIER)" "$info"
plutil -replace CFBundleShortVersionString -string "$(read_setting MARKETING_VERSION)" "$info"
plutil -replace CFBundleVersion -string "$(read_setting CURRENT_PROJECT_VERSION)" "$info"
plutil -replace LSMinimumSystemVersion -string "$minimum_version" "$info"
plutil -insert CFBundleIconFile -string "ScreenTuck.icns" "$info"
touch "$staged_contents/PkgInfo"
printf 'APPL????' > "$staged_contents/PkgInfo"

mv "$stage/app" "$stage/ScreenTuck.app"
codesign --force --sign - --options runtime --entitlements "$root/Resources/ScreenTuck.entitlements" "$stage/ScreenTuck.app"
codesign --verify --strict "$stage/ScreenTuck.app"
rm -rf "$app"
mv "$stage/ScreenTuck.app" "$app"
printf '%s\n' "$app"
