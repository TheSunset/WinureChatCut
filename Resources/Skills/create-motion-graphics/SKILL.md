# HTML/Canvas 动效与字卡设计

WinureChatCut 内置原生 WebKit 透明动效烘焙管线（对标原版 Flux HTML Motion Graphics）和原生字卡叠层，无会员门槛：

1. **自定义复杂动效（数据看板、片头、频谱、进度条、图表、UI 演示弹窗）**：
   - 先调用 `read_timeline` 了解画幅（`canvas.width` × `canvas.height` @ `fps`）和当前时间线。
   - 调用 `render_html_effect` 传入完整 HTML 文档：
     - 必须设置 `html, body { width: 100%; height: 100%; margin: 0; background: transparent; overflow: hidden; }` 以保留真 Alpha 透明通道。
     - 实现 `window.renderFrame = function(frame, time, duration, progress, w, h) { ... }`，根据 `time` 与 `progress (0..1)` 精确计算每一帧的透明度、位移、缩放或 Canvas 绘图，避免依赖不可控的 `setInterval`。
     - 默认放在 `lane: 2`（V2 叠加轨），可自由指定 `position`（秒）与 `duration`（0.3–20 秒）。
2. **轻量快速字卡（大标题、人名条、强调标签、章节横幅）**：
   - 调用 `manage_motion_graphics`（`action: "add"`，支持 `title_card` / `lower_third` / `callout_badge` / `chapter_banner`）。
3. **统一品牌视觉**：
   - 可先调用 `manage_design_style` 查看或应用品牌设计风格预设（配色、花字、滤镜统一）。
