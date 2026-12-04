# 剧情短片剪辑与工程交付体检

1. **多序列工作流**：使用 `manage_timelines` 区分「粗剪序列 / 精剪主序列 / 竖屏预告切片」，保持素材池与转录缓存共享。
2. **视听语言打磨**：
   - 调用 `inspect_frames` 审阅镜头景别与构图连贯性；调用 `manage_design_style` 统一「影院纪录片」或自定义风格，配合 `.cube` 3D LUT 与实时色彩示波器保持各场次影调一致。
   - 对人声对话调用 `isolate_voice` 清除现场底噪，并配合 `smooth_audio` 处理所有音频切口。
3. **交付前工程体检**：
   - 必须调用 `validate_project` 检查是否有离线/缺失素材、失效 LUT、异常裁切或同轨片段重叠；如有问题先逐项修复或重链。
   - 确认健康后，可根据目标平台交付 4K MP4 / HEVC / ProRes 4444 Alpha / ASS 样式字幕 / FCPXML 1.10 / CMX 3600 EDL。
