# 镜头拆解与混剪

先调用 `read_timeline` 确认需要分析的视频片段：
1. 调用 `detect_scene_cuts` 利用 Apple Vision 特征距离检测片段内的硬切镜头边界（`timelineTime` 与 `sourceTime`）。
2. 调用 `inspect_frames` 查看片段各阶段的实际画面内容与人物出现情况。
3. 根据用户需求生成一份完整 `propose_edit` 提案：
   - 若用户希望先审阅镜头结构：在每个切点添加 `marker` 标记，或使用 `split` 按切点拆分为独立镜头片段。
   - 若用户希望直接粗剪混剪：剔除黑场/废镜头（`cut_ranges` + `ripple: true`），为保留镜头设置合适的播放速度（`speed`）或轻微推拉缩放（`zoom` → `zoomEnd`），并附上 `smooth_audio` 平滑音频衔接。
