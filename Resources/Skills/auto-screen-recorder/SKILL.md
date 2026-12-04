# 录屏演示精修（软件/产品 Demo）

1. 若尚未录制，可引导用户点击工具栏「导入 → 录制屏幕演示（ScreenCaptureKit）」，停止后会自动入库并上轨。
2. 调用 `read_timeline`、`detect_silences` 与 `inspect_frames` 定位录屏中的空白等待区间和核心界面操作时刻：
   - 剪除超过 0.6 秒的无效等待/加载停顿（`cut_ranges` + `ripple: true`）。
   - 对讲解语音调用 `transcribe_clip` 生成字幕，并用 `clean_script` 清理口癖。
3. 使用 `render_html_effect` 在关键操作节点上方叠放透明重点提示徽章/步骤卡片（V2 轨），或使用关键帧缩放聚焦界面细节。
