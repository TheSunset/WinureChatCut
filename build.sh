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
app="$stage/$appName"
executable="$app/Contents/MacOS/WinureChatCut"
helper="$app/Contents/Helpers/winurechatcut-mcp"
supervisor="$app/Contents/Helpers/winurechatcut-codex-supervisor"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Helpers" "$app/Contents/Resources"
cp Info.plist "$app/Contents/Info.plist"
cp WinureChatCut.icns "$app/Contents/Resources/WinureChatCut.icns"
ditto Skills "$app/Contents/Resources/Skills"
if [[ -x Vendor/whisper/whisper-cli ]]; then
    cp Vendor/whisper/whisper-cli "$app/Contents/Helpers/whisper-cli"
    chmod +x "$app/Contents/Helpers/whisper-cli"
fi
if compgen -G "Vendor/whisper/models/*.bin" > /dev/null; then
    mkdir -p "$app/Contents/Resources/Models"
    cp Vendor/whisper/models/*.bin "$app/Contents/Resources/Models/"
else
    printf '提示：未找到 Whisper 模型，应用仍可构建，但 Whisper 转写需要模型。\n运行 bash scripts/download-whisper-model.sh 下载后重新构建，或稍后在应用中导入模型。\n' >&2
fi
sdk="$(xcrun --sdk macosx --show-sdk-path)"

for architecture in arm64 x86_64; do
    xcrun swiftc -sdk "$sdk" -target "$architecture-apple-macosx15.0" \
        -module-name WinureChatCut -module-cache-path "$stage/modules" -O \
        Timeline.swift ProjectMedia.swift EditProposal.swift AgentSkills.swift MediaAnalysis.swift LiveMCPBridge.swift \
        AntigravityAgent.swift AgentPanel.swift SpeechCaptions.swift TrackStrip.swift \
        TimelineEditing.swift MediaLibraryPane.swift EditorInspector.swift AudioWaveform.swift \
        FinalCutExport.swift StillImage.swift ProjectLibrary.swift ProjectHome.swift CodexProcess.swift CodexAgent.swift \
        StoragePaths.swift ProjectDocument.swift WinureChatCutApp.swift -o "$stage/$architecture"
    xcrun swiftc -sdk "$sdk" -target "$architecture-apple-macosx15.0" \
        -module-name WinureChatCutMCP -module-cache-path "$stage/modules" -O \
        Timeline.swift ProjectMedia.swift StoragePaths.swift ProjectDocument.swift TimelineEditing.swift \
        StillImage.swift ProjectLibrary.swift MediaAnalysis.swift SpeechCaptions.swift LiveMCPBridge.swift \
        EditProposal.swift AgentSkills.swift MCP.swift -o "$stage/mcp-$architecture"
    xcrun clang -isysroot "$sdk" -target "$architecture-apple-macosx15.0" -Wall -Wextra -Werror -O2 \
        CodexSupervisor.c -o "$stage/supervisor-$architecture"
done

xcrun lipo -create "$stage/arm64" "$stage/x86_64" -output "$executable"
xcrun lipo "$executable" -verify_arch arm64 x86_64
xcrun lipo -create "$stage/mcp-arm64" "$stage/mcp-x86_64" -output "$helper"
xcrun lipo "$helper" -verify_arch arm64 x86_64
xcrun lipo -create "$stage/supervisor-arm64" "$stage/supervisor-x86_64" -output "$supervisor"
xcrun lipo "$supervisor" -verify_arch arm64 x86_64
codesign --force --sign - "$helper"
codesign --force --sign - "$supervisor"
if [[ -x "$app/Contents/Helpers/whisper-cli" ]]; then
    codesign --force --sign - "$app/Contents/Helpers/whisper-cli"
fi
ln -s winurechatcut-mcp "$app/Contents/Helpers/openchatcut-mcp"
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
