#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

stage="$(mktemp -d "${TMPDIR:-/tmp}/winurechatcut-build.XXXXXXXX")"
release=""
cleanup() {
    rm -rf "$stage"
    if [[ -n "$release" ]]; then rm -rf "$release"; fi
}
trap cleanup EXIT

appName="WinureChatCut.app"
derivedData="$stage/DerivedData"

xcodebuild \
    -project WinureChatCut.xcodeproj \
    -scheme WinureChatCut \
    -configuration Release \
    -derivedDataPath "$derivedData" \
    build

app="$derivedData/Build/Products/Release/$appName"
executable="$app/Contents/MacOS/WinureChatCut"
helper="$app/Contents/Helpers/winurechatcut-mcp"
supervisor="$app/Contents/Helpers/winurechatcut-codex-supervisor"

verify_arm64() {
    local archs
    archs="$(xcrun lipo -archs "$1")"
    if [[ "$archs" != arm64 ]]; then
        printf '需要仅包含 arm64: %s (%s)\n' "$1" "$archs" >&2
        return 1
    fi
}

verify_arm64 "$executable"
verify_arm64 "$helper"
verify_arm64 "$supervisor"
if [[ -x "$app/Contents/Helpers/whisper-cli" ]]; then
    verify_arm64 "$app/Contents/Helpers/whisper-cli"
fi

# Ensure ad-hoc deep signature is valid after helper bundling
codesign --force --sign - "$helper"
codesign --force --sign - "$supervisor"
if [[ -x "$app/Contents/Helpers/whisper-cli" ]]; then
    codesign --force --sign - "$app/Contents/Helpers/whisper-cli"
fi
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"

mkdir -p build
release="$(mktemp -d "$PWD/build/.winurechatcut-release.XXXXXXXX")"
ditto "$app" "$release/$appName"
codesign --verify --deep --strict "$release/$appName"
output="$PWD/build/$appName"
if [[ -e "$output" ]]; then mv "$output" "$release/previous.app"; fi
if ! mv "$release/$appName" "$output"; then
    if [[ -e "$release/previous.app" ]]; then mv "$release/previous.app" "$output"; fi
    exit 1
fi
printf '%s\n' "$PWD/build/$appName"
