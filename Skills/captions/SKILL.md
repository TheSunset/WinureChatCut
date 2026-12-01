# 字幕整理与花字动效

读取时间轴现有字幕。当用户要求为视频自动加字幕、根据语音生成字幕或整理口播字幕时：
1. 如果目标片段还没有转写稿，**直接调用 `transcribe_clip` 工具**（内置 Whisper C++ 离线引擎会自动转写、智能断句生成字幕并可一步应用花字和动画），**不要**让用户自己去手动点击转写按钮。
2. 字幕样式与动效可通过 `caption_style` 操作（或在 `transcribe_clip` 参数中直接指定）：
   - `stylePreset`：`classic_stroke`（经典白字描边）、`variety_yellow`（综艺醒目黄字）、`pill_box`（圆角黑底字卡）、`minimal_shadow`（极简电影柔影）、`neon_glow`（霓虹潮酷发光）、`highlight_banner`（活力橙底标题）
   - `animation`：`none`、`fade`（淡入淡出）、`pop`（Q 弹缩放弹出）、`slide_up`（底部上滑浮现）、`typewriter`（逐字打字机）、`karaoke`（逐字高亮扫过）
   - `textColor`：`auto`、`white`、`yellow`、`orange`、`cyan`、`pink`、`green`
3. 手动微调或新增单条字幕用 `caption`；修改或删除已有字幕用 `caption_update` 或 `caption_remove`（需携带 `captionID`）。
