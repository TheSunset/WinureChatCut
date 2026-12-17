#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
stage="$(mktemp -d "${TMPDIR:-/tmp}/winurechatcut-smoke.XXXXXXXX")"
trap 'rm -rf "$stage"' EXIT

mkdir -p "$stage/modules" "$stage/results" "$stage/agents"

echo "==> 1. Timeline editing rules smoke test"
xcrun swiftc -module-cache-path "$stage/modules" \
    -target arm64-apple-macos15.0 \
    Sources/Core/Timeline.swift Sources/Core/ProjectMedia.swift Sources/Core/StoragePaths.swift \
    Sources/Core/TimelineEditing.swift SmokeTests/TimelineDragSmoke.swift \
    -o "$stage/timeline"
"$stage/timeline"

echo "==> 2. Media compositor, captions & export smoke test"
ffmpeg_bin="${FFMPEG:-ffmpeg}"
h264_encoder="${H264_ENCODER:-libx264}"
"$ffmpeg_bin" -loglevel error -y -f lavfi -i color=red:s=320x240:r=30:d=2 -f lavfi -i sine=duration=2 \
    -c:v "$h264_encoder" -c:a aac -shortest "$stage/red.mp4"
"$ffmpeg_bin" -loglevel error -y -f lavfi -i color=blue:s=240x320:r=30:d=2 \
    -c:v "$h264_encoder" "$stage/blue.mp4"
"$ffmpeg_bin" -loglevel error -y -i "$stage/blue.mp4" -frames:v 1 "$stage/still.png"
xcrun swiftc -module-cache-path "$stage/modules" \
    -target arm64-apple-macos15.0 \
    Sources/Core/Timeline.swift Sources/Core/ProjectMedia.swift Sources/Core/StoragePaths.swift \
    Sources/Core/ProjectDocument.swift Sources/Core/TimelineEditing.swift Sources/Core/EditProposal.swift \
    Sources/Core/AgentSkills.swift Sources/Core/MediaAnalysis.swift Sources/Core/FinalCutExport.swift \
    Sources/Core/StillImage.swift SmokeTests/Smoke.swift \
    -o "$stage/check"
"$stage/check" "$stage/red.mp4" "$stage/blue.mp4" "$stage/results" "$stage/still.png"

echo "==> 3. Codex / Antigravity / Live MCP smoke test"
xcrun clang -Wall -Wextra -Werror -O2 Sources/Supervisor/CodexSupervisor.c -o "$stage/supervisor"
xcrun swiftc -module-cache-path "$stage/modules" \
    -target arm64-apple-macos15.0 \
    Sources/Core/ExpandedMCPTools.swift Sources/Core/VisionPeopleMatte.swift \
    Sources/Core/LocalResourceCatalog.swift Sources/Core/MemoryStore.swift Sources/Core/FinalCutExport.swift \
    Sources/Core/Timeline.swift Sources/Core/ProjectMedia.swift Sources/Core/StoragePaths.swift \
    Sources/Core/ProjectDocument.swift Sources/Core/TimelineEditing.swift Sources/Core/EditProposal.swift \
    Sources/Core/AgentSkills.swift Sources/Core/MediaAnalysis.swift Sources/Core/SpeechCaptions.swift \
    Sources/Core/LiveMCPBridge.swift Sources/Core/ProjectLibrary.swift Sources/Core/StillImage.swift \
    Sources/App/CodexProcess.swift Sources/App/CodexAgent.swift Sources/App/AntigravityAgent.swift \
    SmokeTests/CodexSmoke.swift \
    -o "$stage/codex-smoke"
"$stage/codex-smoke" "$stage/agents" "$stage/supervisor" "$stage/red.mp4"

echo "All smoke tests passed!"
