#!/bin/bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
    echo "用法：bash scripts/package-dmg.sh <WinureChatCut.xcarchive>" >&2
    exit 64
fi

root="$(cd "$(dirname "$0")/.." && pwd)"
app="$1/Products/Applications/WinureChatCut.app"
plist="$app/Contents/Info.plist"
if [[ ! -f "$plist" ]]; then
    echo "error: 归档内找不到 WinureChatCut.app：$app" >&2
    exit 1
fi

version="$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$plist")"
if [[ ! "$version" =~ ^[0-9]+(\.[0-9]+){0,2}$ ]]; then
    echo "error: 无效的应用版本号：$version" >&2
    exit 1
fi

for executable in MacOS/WinureChatCut Helpers/whisper-cli Helpers/winurechatcut-mcp Helpers/winurechatcut-codex-supervisor; do
    architectures="$(xcrun lipo -archs "$app/Contents/$executable")"
    if [[ " $architectures " != *" arm64 "* || " $architectures " != *" x86_64 "* ]]; then
        echo "error: $executable 需要同时包含 arm64 和 x86_64。" >&2
        exit 1
    fi
done
if [[ -n "$(find "$app" -type f \( -iname '*.bin' -o -iname '*.gguf' \) -print -quit)" ]]; then
    echo "error: 此 DMG 不包含 Whisper 模型。请在 Xcode 清理构建目录后重新归档。" >&2
    exit 1
fi
/usr/bin/codesign --verify --deep --strict "$app"

mkdir -p "$root/dist"
work="$(mktemp -d "$root/dist/.dmg-staging.XXXXXXXX")"
trap 'rm -rf "$work"' EXIT
payload="$work/payload"
mkdir "$payload"
/usr/bin/ditto "$app" "$payload/WinureChatCut.app"
ln -s /Applications "$payload/Applications"

filename="WinureChatCut-$version.dmg"
/usr/bin/hdiutil create -quiet -volname WinureChatCut -srcfolder "$payload" -fs HFS+ -format UDZO "$work/$filename"
/usr/bin/hdiutil verify -quiet "$work/$filename"
if [[ -d "$root/dist/$filename" || -L "$root/dist/$filename" ]]; then
    echo "error: DMG 输出目标被目录或链接占用。" >&2
    exit 1
fi
mv -f "$work/$filename" "$root/dist/$filename"
printf 'DMG: %s\n' "$root/dist/$filename"
