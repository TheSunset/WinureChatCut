# WinureChatCut for macOS

用 SwiftUI / AppKit 实现编辑器，用 AVFoundation 实现播放、合成和导出。剪辑和文档保存可在离线状态下使用。

[从一句话到时间线：原版 ChatCut 分析与本项目的 AI 剪辑流程](docs/ChatCut-Agent.md)

[AI 剪辑 Agent 进展、后续计划与验收标准](docs/Agent-Roadmap.md)

## 从源码快速开始

需要 Apple Silicon Mac、macOS 15 或更新版和 Xcode 26 或更新版。你可以直接用 Xcode 打开 `WinureChatCut.xcodeproj` 按 `⌘R` 运行调试，或在项目根目录执行命令行构建：

```bash
# 构建 Apple Silicon 发布包（调用 xcodebuild）
bash build.sh
open build/WinureChatCut.app
```

Whisper 离线转写模型（约 574 MB）不随应用包分发，以保持安装包轻量。启动应用后，可在「模型设置」或「听写文稿」面板中一键点击 **「下载默认模型」**（自动校验 SHA-256），或点击 **「导入 GGML 模型…」** 导入本地 `.bin` 文件。详见[安装离线 Whisper 模型](#安装离线-whisper-模型)。

## 使用

在运行 macOS 15 或更新版的 Apple Silicon Mac 上打开 `build/WinureChatCut.app`。

1. 启动后，在「我的工程」新建、搜索及管理本机工程。「导入工程…」可将 WinureChatCut 工程或原版 OpenChatCut 工程加入工程库。「打开工程…」可直接打开外部 `.winurecut`。进入编辑器后，从工具栏导入视频、音频或图片。
2. 在底部时间线选中片段，用「片段属性」设置轨道、位置、源素材入点和出点。正数为视频轨，较大的轨号在上层；负数为音频轨。省略位置时，素材在同一轨道内顺序追加。
3. 可水平拖动片段并向剪切点吸附。播放头位于片段中间时可以切分，相邻视频片段可以叠化。片段操作提供本轨波纹删除与素材重链。片段支持音量、透明度、淡入淡出和从起点到终点的缩放动画。
4. 可导入 SRT、自行编辑字幕，或按选中片段进行普通话/英语转写。转写可选择 Whisper 或 Apple 本机语音识别；Whisper 需要安装模型，Apple 语音识别需要系统授权和受支持的本机语言模型。
5. 用 ⌘S 保存工程。新工程采用 `.winurecut` 文件包。导出支持 MP4、带透明通道的 ProRes 4444 MOV、混音 M4A、SRT，以及基础 FCPXML 剪切和素材引用。视频可选工程分辨率或本地 4K（保持画幅与帧率，长边 3840 像素）。「MOV（透明字幕动画）」只渲染字幕动画叠层，可用于其他剪辑软件。素材使用本机文件路径，移动工程时需确保媒体仍可访问。

原版工程导入支持 `openchatcut-project@1` 和 `@2`，恢复包内媒体并导入活动时间线的音视频位置和可表示的基础属性。导入报告会列出跳过或简化的内容。媒体存放在用户的 Application Support 目录下。FCPXML 输出只包含轨道位置、剪切范围和本地素材引用，字幕及特效请用 MP4/SRT 交付。

移动素材后，可从媒体库右键选择「重新链接媒体…」。替换会同步到素材库和同一工程的所有时间线，保留片段 ID、剪切范围和时间线位置，并支持撤销。「导出」支持将整条时间线或指定区间导出为 MP4、MOV 或 M4A。选择「仅导出指定的音视频区间」后可以输入起止秒数，或使用当前选中片段的范围。SRT 和 FCPXML 导出整条时间线。

使用外部服务生成或处理媒体后，可通过「导入 → 从媒体链接导入…」粘贴 HTTPS 文件直链。Winure 会下载视频、音频或图片并加入媒体库，也可立即追加到当前时间线。素材存为本地文件，后续剪辑和导出无需重新连接原服务。单个文件最大 2 GB。需要浏览器登录的分享页请先在相应服务下载文件，再从本地导入。

## 编辑助手和 MCP

聊天输入框支持多行输入。按回车发送，Shift+回车换行；中文输入法选词时，回车会先确认候选字词。可拖动时间线上方的分隔条调整高度。

工程打开后，左侧「AI 剪辑」可直接输入自然语言。可在输入框下或「模型设置」中选择 **Google · Antigravity**、**OpenAI · Codex** 或已配置的兼容模型：
- **Google · Antigravity**：支持双向连接——既可点击「一键接入 Antigravity MCP」将内置实时工具集写入 `~/.gemini/config/mcp_config.json`，直接在 Antigravity 桌面版 / IDE / CLI 中对话读取并修改当前打开的工程；也可连接本机 `agy` CLI（通过 `agy acp` 标准协议）在左侧面板内原生流式对话。
- **OpenAI · Codex**：自动查找 ChatGPT 桌面版或独立 Codex CLI，通过 `codex app-server --listen stdio://` 通信。
- **实时提案与对话持久化**：生成的编辑默认显示为可审阅提案，点击「应用到时间线」提交（或勾选「自动应用」并通过撤销恢复）。对话历史随 `.winurecut` 工程保存在 `Chats/conversation.json` 中。

聊天面板内置 5 套剪辑 Skill（时间线精剪、口播精剪、字幕整理、竖屏短视频改版、镜头拆解与混剪），并支持从 `~/Library/Application Support/WinureChatCut/Skills/<名称>/SKILL.md` 自动发现用户自定义工作流。工具层内置本机音频波形静音检测（`detect_silences`）、Vision 硬切镜头检测（`detect_scene_cuts`）、多帧宫格抽帧与人脸安全区识别（`inspect_frames`）、多画幅切换（16:9 / 9:16 竖屏 / 1:1 / 4:3）、片段变速（0.25x–4x）、微淡化音频平滑（`smooth_audio`）以及波纹剪辑自动同步字幕。

处理口播或按原声生成字幕时，先选中片段，再用「准备转录」选择普通话或英语。转录由 macOS 在本机执行，文字及时间戳保存到工程，使用转录工作流时会将所需文字提供给已连接的模型。时间线剪切走与手动操作共用的原生规则。对于已有字幕或目标轨道有重叠片段的工程，保留空隙或先处理同步再波纹剪切。

在「模型设置」切换到「OpenAI · Codex」，连接本机 Codex 并在编辑器的「编辑助手」里聊天。原生版优先查找随 ChatGPT 桌面版安装的 Codex，也支持单独安装的官方 Codex CLI。它用 `codex app-server --listen stdio://` 启动独立进程，使用标准输入输出通信。

桌面 Agent 统一使用 `~/Library/Application Support/WinureChatCut/Agents/Providers/<提供商>/home`，按提供商隔离运行数据。Codex 使用 `Agents/Providers/codex/home`，已有的顶层 `Codex` 目录会在新版首次连接时迁入。首次连接时，若本机存在 `$CODEX_HOME/auth.json` 或默认的 `~/.codex/auth.json`，会创建指向它的符号链接。应用内单独登录或退出登录时会解除链接。可选择账号返回的模型或使用默认模型。

账号检查和所有打开的工程共用同一个 Codex App Server，每个工程窗口有独立会话。Codex 可通过工程工具读取时间线摘要、提交剪辑提案，回复实时显示。停止只取消当前会话的请求，其他工程可继续聊天。支持的提案操作包括修剪、移动、音量、移除时间线片段和添加字幕。

退出 WinureChatCut 时，随应用提供的监护进程会关闭本应用启动的 Codex App Server。正常退出会主动关闭监护管道，强制退出或崩溃由系统关闭管道并触发同样的清理。

编辑助手可接入返回文本 JSON 的 Chat Completions API。在首页模型设置或编辑助手中填入完整端点、模型和密钥。密钥仅在本次应用运行期间保留。自然语言指令会携带文件名、剪辑时码、音量和字幕送至配置的服务。提案支持修剪、移动、音量、移除时间线片段和添加字幕，确认后整批应用。工程变化会令旧提案失效。

首页工程保存在 `~/Library/Application Support/WinureChatCut/Projects`。在访达中选择「显示包内容」可查看工程清单 `project.json`、`Timeline/timeline.json` 和 `Media/catalog.json`。目录记录时间轴、字幕、素材引用和素材箱。应用管理的新生成媒体位于同一应用数据目录下，外部原始素材保留原位置。

外部 MCP 客户端可通过 stdio 启动 `WinureChatCut.app/Contents/Helpers/winurechatcut-mcp`，唯一参数为已保存的 `.winurecut` 工程的绝对路径。应用包内保留旧的 MCP 入口作为兼容链接。

```json
{
  "mcpServers": {
    "winurechatcut": {
      "command": "/absolute/path/WinureChatCut.app/Contents/Helpers/winurechatcut-mcp",
      "args": ["/absolute/path/project.winurecut"]
    }
  }
}
```

`read_timeline` 读取磁盘上的工程快照，`propose_edit` 返回经过校验的提案 JSON。可在原生编辑助手里粘贴并确认。应用使用 MCP 标准的 [stdio 传输](https://modelcontextprotocol.io/specification/2025-11-25/basic/transports#stdio)。

## 构建与验证

安装 Xcode 26 或更新版后执行：

```bash
bash build.sh
xcrun lipo -archs 'build/WinureChatCut.app/Contents/MacOS/WinureChatCut'
codesign --verify --deep --strict 'build/WinureChatCut.app'
```

### 从 Xcode 打包 DMG

选择 **WinureChatCut** Scheme 和 **Any Mac** 目标，点击 **Product → Archive**。Xcode 归档 Release 后自动生成 `dist/WinureChatCut-<版本>-arm64.dmg`。打开 DMG 后，将应用拖进 Applications。

DMG 包含 Apple Silicon（arm64）应用及 Whisper 引擎。用户可在转录设置中导入已下载的 GGML `.bin` 模型。默认的临时签名适合本地测试；公开下载版可使用 Developer ID 签名与 Apple 公证。

### 安装离线 Whisper 模型

模型文件体积较大，不会打进 Git 仓库或 `.app` 安装包。仓库内置 `whisper-cli` 引擎，首次使用本地 Whisper 转写时，可通过以下任一方式安装模型：

1. **应用内一键下载（推荐）**：打开「模型设置」或编辑器左上角「听写文稿」面板，点击 **「下载默认模型（约 574 MB）」**，应用会自动下载 `ggml-large-v3-turbo-q5_0.bin`，校验 GGML 文件头与 SHA-256，并保存到 `~/Library/Application Support/WinureChatCut/Models/`。
2. **应用内导入本地模型**：在「模型设置」或「听写文稿」面板点击 **「导入 GGML 模型…」**，选择已下载的任意 whisper.cpp GGML `.bin` 文件（如 `large-v3-turbo`、`small`、`medium` 等），应用会校验文件格式后复制到用户数据目录，支持多模型并存切换。

本地构建采用临时签名；外部分发需要 Developer ID 签名与公证。可用下面的命令验证合成、导出、提案和两种旧工程包读取流程。测试所需的 FFmpeg 只用于生成样例。

```bash
mkdir -p build/smoke
ffmpeg -y -f lavfi -i color=red:s=320x240:r=30:d=2 -f lavfi -i sine=duration=2 \
  -c:v libx264 -c:a aac -shortest build/smoke/red.mp4
ffmpeg -y -f lavfi -i color=blue:s=240x320:r=30:d=2 -c:v libx264 build/smoke/blue.mp4
ffmpeg -y -i build/smoke/blue.mp4 -frames:v 1 build/smoke/still.png
xcrun swiftc -target arm64-apple-macos15.0 \
  Sources/Core/Timeline.swift Sources/Core/ProjectMedia.swift Sources/Core/StoragePaths.swift \
  Sources/Core/ProjectDocument.swift Sources/Core/TimelineEditing.swift Sources/Core/EditProposal.swift \
  Sources/Core/AgentSkills.swift Sources/Core/MediaAnalysis.swift Sources/Core/FinalCutExport.swift \
  Sources/Core/StillImage.swift SmokeTests/Smoke.swift -o build/smoke/check
build/smoke/check build/smoke/red.mp4 build/smoke/blue.mp4 build/smoke/results build/smoke/still.png
```

## 工作台与商用能力概览（v1.0）

- **暗色影院级四象限工作区**：左侧全高 AI 剪辑对话面板（支持 `@` 同时引用素材池与时间线多个片段、快捷场景卡片、工具调用轨迹、按步骤勾选局部应用提案）；左上区切换「媒体网格 / 听写文稿（删字即删片） / 调色特效库 / 字幕」；右上区支持多时间线序列切换、画幅安全区参考线、全屏检视；右侧常驻属性检查器；底部专业多轨时间线。
- **GPU 实时合成与所见即所得字幕**：基于自定义 `AVVideoCompositing` + Metal `CIContext` 实现单遍合成，预览与 MP4 导出 100% 一致——支持 6 套电影级调色滤镜、曝光/对比度/饱和度调节、9:16 竖屏高斯模糊背景填充（自动居中原片）、4 套花字字幕样式（经典白字黑边 / 综艺黄字 / 半透胶囊底框 / 极简电影阴影）以及背景音乐智能闪避人声（Auto-Ducking）。
- **多时间线与帧级精准剪辑**：单个 `.winurecut` 工程支持多条独立时间线序列（如 16:9 完整横版 + 9:16 竖屏高光切片）共享素材池与转写缓存；时间尺支持帧率感知步进（24/25/30/60fps）、可视化琥珀色标记针、跨轨联动波纹剪辑、0.5x–2x 倍速预览以及原生麦克风画外音（Voiceover）直录上轨。
- **13 项实时 MCP 工具集**：内置 Unix Domain Socket 实时桥接与离线回退，涵盖 `list_projects`、`get_active_project`、`create_project`、`read_timeline`、`manage_timelines`、`load_skill`、`read_transcript`、`find_transcript`、`detect_silences`、`detect_scene_cuts`、`inspect_frames`、`import_media` 与 `propose_edit`（支持 18 种剪辑动作，含直接将素材池媒体上轨 `place_media`）。

可独立运行时间线规则测试：

```bash
mkdir -p build/smoke
xcrun swiftc -target arm64-apple-macos15.0 -module-cache-path build/smoke/modules \
  Sources/Core/Timeline.swift Sources/Core/ProjectMedia.swift \
  Sources/Core/StoragePaths.swift Sources/Core/TimelineEditing.swift SmokeTests/TimelineDragSmoke.swift \
  -o build/smoke/timeline
build/smoke/timeline
```

当前定位为纯本机原生剪辑与 AI 协同工作站，暂未内置云端算力计费、云端生成式视频/配音模型、LUT/色度键与社交平台账号直发。
