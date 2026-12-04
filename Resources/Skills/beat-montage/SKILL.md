# 音乐卡点混剪

1. 先调用 `read_timeline` 找到背景音乐片段（通常在 A1/A2 负轨）和待混剪的视频片段。
2. 调用 `detect_beats`（可调整 `sensitivity` 0.3–0.8，默认 0.5）获取估算 BPM 和精准节拍时间列表 `beats`。
3. 结合 `detect_scene_cuts` 或 `inspect_frames` 挑选画质与动态最强的高光片段，通过 `propose_edit` 将每个视频片段的入出点与轨道位置严格对齐到 `beats[].timelineTime`（或每 2/4 拍一换镜头），并在关键重拍添加时间线标记针。
4. 建议在重拍切换处配合「冲击缩放 / 闪白冲击 / 向左推入」转场强化节奏感。
