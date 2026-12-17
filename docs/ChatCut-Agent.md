# 从一句话到时间线：ChatCut 原版分析与 WinureChatCut 实现

用户输入「删掉第二句，保留原声，做成竖屏」后，模型需要知道第二句在哪个素材、哪个时间区间，原声与画面是否关联，以及项目当前的画幅。编辑器负责提供这些事实，执行有边界的修改，返回可检查的结果。模型据此决定下一步。**时间线上的变更、预览画面和最终导出文件是三个独立的结果。**

项目进度见 [AI 剪辑 Agent 进展与路线图](Agent-Roadmap.md)。

## 分析依据

基于 macOS ChatCut 0.11.11 安装包的 `Contents/Resources/app.asar`、应用支持目录的 `mcp-tools-cache.json`、`logs/agent.log` 和 `mcp-effective-context.log`。缓存中观察到 70 个工具定义，具体会话可用范围取决于运行环境和连接状态。下列文件名及压缩符号随版本变化。分析覆盖客户端可见行为，无法据此还原云端提示词、模型内部决策或每次请求的固定调用顺序。

| 位置 | 可以确认的行为 |
| --- | --- |
| `out/renderer/assets/editor-CZZ9-2U0.js` 的 `JZn` | 生成 requestId，组织 prompt、projectId、timelineId、editorState、references、hiddenContextMessages 和 promptOptions。选项含执行目标、模型、推理配置、计划模式和场景。 |
| `out/main/application-Ck7oQmUf.js` | Electron IPC 负责创建会话并发送首条消息、订阅、续发、引导、取消和回答提问。seq / latestSeq 用于追踪和补发事件。 |
| `out/main/chunks/project-runtime-uRmHfY-1.js` | 选择 Agent，准备工程指令、技能与 MCP 上下文，处理 ACP 会话更新和工具状态，执行本地工程操作。 |

## 原版如何执行

1. **确定对象。** 输入框把文字和编辑器上下文一起送到主进程。引用的素材、选中片段和当前时间线让「这一段」有了具体对象。主进程通过 `agent:create-session-with-initial-prompt` 或已有会话的 `agent:send` 发起任务。
2. **初始化运行环境。** 根据执行目标准备共享提示、工程指令和技能。可见实现包括 AGENTS.md、CLAUDE.md 和 systemPrompt.append 等不同注入方式。Antigravity 路径可见 `agy`、`--gemini-dir` 与 GEMINI_HOME，也存在 Codex、Claude 适配。ACP 负责与 Agent 交换消息，MCP 让 Agent 调用编辑器功能。
3. **读取和规划。** 按需调用 get_active_project、read_project、browse_assets、inspect_asset、inspect_item。素材不足时管理媒体池，口播可先 trigger_transcript / find_transcript。镜头切点、人物、节拍、多机位分析为具体决策提供依据。技能主要提供工作方法。
4. **执行并接收结果。** 模型提交工具名和参数，客户端校验工程、时间线、素材和操作，提交编辑并回传结构化结果。模型可以根据返回的 ID 继续剪辑，遇到失败则重新读取、修正参数或请求用户选择。生成图片、视频、音乐或配音也需要等实际资源可用后才能编排到时间线。
5. **检查和交付。** preview_timeline 可用于检查层级、空隙、关联关系和视听结果。必要时修复或通过 edit_history 回退。只有需要成片时才执行 export。聊天中的自然语言总结应反映实际执行状态。

会话期间，`session/update` 传递消息、思考片段、tool_call 和 tool_call_update。用户可通过 steer、cancel、ask-response 介入。loadSession 取决于提供方能力。客户端存在约五分钟静默告警的观察逻辑，不能据此推断存在强制结束任务的期限。恢复事件流也不能代替核对已写入的编辑。

### 两条关键执行路径

- **直接编辑。** 原版 edit_item 处理函数（可见符号 wxr / qxr）准备素材并校验批量操作，再通过 `update({commit:true,edit})` 提交。可添加、更新、删除片段及附属效果。时间线用 startFrame 和 durationFrames，源入点 sourceIn 使用微秒。视频和原声默认可落在同编号 V1 / A1 并关联，也可指定媒体类型和 includeLinked。另有 split_item、edit_track、edit_clip_links、edit_captions、smooth_audio 等工具。历史操作可见 editId、外部凭据归属、generation 和连续历史栈冲突检查。
- **文稿剪辑。** read_script 把有时间戳的文字投影到 timeline.md。模型通过删除线标出待删内容，apply_script 比较版本和差异，依据词级时间映射生成剪切并统一提交。clean_script 可处理机械性口癖和停顿。转写本身只提供时间依据，真正改变视频的是后续剪切。

## WinureChatCut 的对应实现

入口见 [AntigravityAgent](../Sources/App/AntigravityAgent.swift)、[ClaudeAgent](../Sources/App/ClaudeAgent.swift)。两者共用 [editingWorkflow](../Sources/Core/ExpandedMCPTools.swift)。这是对模型的调用指引，工具内部独立执行版本、参数和锁轨校验。Codex 内置动态工具走独立的提案路径，复用 [EditProposal](../Sources/Core/EditProposal.swift)；完整 MCP 工作流适用于连接本地 MCP 的 Agent。

| 步骤 | 工具与行为 |
| --- | --- |
| 读取 | read_project 获取工程概况。inspect_item 返回活动序列、revision、媒体池、片段、字幕、特效、锁轨和关联 ID。时间单位为秒，正轨用于视频，负轨用于音频。 |
| 试剪 | edit_item 传入 revision 和 operations。默认只在副本上执行，返回 simulated 和预计时间线。保留原 revision，新增 ID 仅供试剪查看。 |
| 提交 | 需要审核时将原 revision 和相同 operations 交给 propose_edit，等待编辑器确认。获准直接修改时可用 edit_item 加 commit=true。两条路径择一。旧客户端的 propose_edit 可省略 revision。 |
| 验证 | 提交后重新 inspect_item 获取真实 ID，调用 validate_project，并在剪点附近用 preview_timeline 检查合成帧。实时窗口支持 edit_history 撤销和重做。离线可用快照。 |

[LiveMCPBridge](../Sources/Core/LiveMCPBridge.swift) 对在线窗口和离线工程复用同一工具实现。实时修改先在草稿执行，成功后进入编辑器 change。离线写回前比较原工程。revision 覆盖活动序列、素材、片段、字幕、画布、标记、字幕样式、自动闪避、轨道状态、文档和转写，外部媒体文件内容不在哈希内。中断后先重新读取，避免重复提交。

### 示例：删掉第二句并改成竖屏

先 read_script 获取目标 clipID 和索引 1 的精确时间。假设该句位于时间线 3.2 到 5.1 秒，以下为 edit_item 试剪参数模板，调用时替换版本和片段 ID。

```json
{
  "revision": "<inspect_item 返回的 revision>",
  "operations": [
    {"action":"cut_ranges","clipID":"<视频片段 UUID>","ranges":[{"start":3.2,"end":5.1}],"ripple":true},
    {"action":"canvas","width":1080,"height":1920,"fps":30}
  ]
}
```

检查关联音频和画面是否同时减少 1.9 秒，字幕是否跟随移动。其他轨道可能延伸更长，所以项目总时长未必减少 1.9 秒。确认后按上表提交。若只需直接删句，也可用 apply_script 传回 clipID、maxCharacters、scriptRevision 和 `deleteSentenceIndices: [1]`，无需手算时间。两种剪法不可重复执行。

[TimelineEditing.cut](../Sources/Core/TimelineEditing.swift) 对起点和时长一致的关联片段同步剪切，每段保留独立的关联组。锁轨或未对齐时拒绝。移动、修剪、删除需要显式列出要处理的每个 ID。放置素材按自动分轨设置和空闲音轨选择落点。effect 操作按 inspect_item 的 effectNames 指定 text，amount 为 0 可移除该效果。

### 当前差距与验证

本地按句索引或时间范围剪辑，尚无原版完整的 Markdown 词级差异协议。试剪返回结构数据，预览工具渲染当前工程帧。原版云端生成服务、外部凭据级撤销归属和多提供方会话恢复语义未全部对齐。自动调用顺序仍由所选模型决定。

运行 `bash scripts/run-smoke-tests.sh`。其中 [CodexSmoke](../SmokeTests/CodexSmoke.swift) 检查试剪不写入、批量失败不留半成品、提交后旧版本失效、关联剪切、锁轨与文稿版本。模拟会话测试覆盖本地协议，不验证真实云端模型的决策质量。
