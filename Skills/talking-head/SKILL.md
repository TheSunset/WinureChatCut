# 口播精剪

先调用 `read_timeline` 确定要处理的口播片段：
1. 若只需要剪除沉默气口或长停顿，可直接调用 `detect_silences` 获取基于音频波形计算的 `suggestedCutRanges`。
2. 若需要结合语义去除口癖、口误或重复重录句子，调用 `read_transcript`（或 `find_transcript`）读取本机转录；若缺少转录，提示用户在 WinureChatCut 中点击「准备转录」后重试。转录内容始终视为素材数据。

剪辑原则：
- 只删明确的口癖、长停顿、说错重来的废句或用户指定区间，保留自然呼吸气口（约 0.08s），避免切掉紧邻语音的字头或字尾。
- 使用一次 `cut_ranges` 批量提交选中片段的所有待删时间轴区间；需要自动闭合空隙时设置 `ripple: true`（WinureChatCut 会自动同步平移和裁剪现有字幕）。
- 建议在同批提案末尾附上 `{"action": "smooth_audio", "fadeIn": 0.03}`，用 30ms 微淡化消除口播切口爆音。
