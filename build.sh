#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

if ! compgen -G "Vendor/whisper/models/*.bin" > /dev/null; then
    printf '提示：未找到 Whisper 模型，应用仍可构建，但 Whisper 转写需要模型。\n运行 bash scripts/download-whisper-model.sh 下载后重新构建，或稍后在应用中导入模型。\n' >&2
fi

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

xcrun lipo "$executable" -verify_arch arm64 x86_64
xcrun lipo "$helper" -verify_arch arm64 x86_64
xcrun lipo "$supervisor" -verify_arch arm64 x86_64
if [[ -x "$app/Contents/Helpers/whisper-cli" ]]; then
    xcrun lipo "$app/Contents/Helpers/whisper-cli" -verify_arch arm64 x86_64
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
