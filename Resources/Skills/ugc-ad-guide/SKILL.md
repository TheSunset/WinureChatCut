# 电商带货 / UGC 产品广告精剪

1. **口播提纯与快节奏**：
   - 调用 `transcribe_clip` 生成逐字时间轴文稿。
   - 同时调用 `detect_silences` 与 `clean_script` 找出所有超过 0.35s 的气口停顿和口癖词（嗯/啊/那个），一次性波纹剪除并 `smooth_audio`，让前 3 秒零废话直击痛点。
2. **竖屏构图与人脸锁定**：
   - 切换为 9:16 竖屏画幅（`manage_timelines` 或 `propose_edit`），调用 `auto_reframe` 通过 Vision 人脸追踪自动生成平滑居中关键帧，确保主播始终处于安全区。
3. **强视觉卖点强化**：
   - 应用「爆款口播干货」Design Style（综艺醒目黄字 + Q 弹弹出动画）。
   - 在价格/核心卖点节点调用 `render_html_effect` 或 `manage_motion_graphics` 叠加醒目卖点徽章。
