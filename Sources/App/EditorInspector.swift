import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct EditorInspector: View {
    var clip: Clip?
    var caption: Caption?
    var captionStyle: CaptionStyle = .standard
    var scopeData: VideoScopeData? = nil
    var showScopes: Bool = false
    var toggleScopes: (() -> Void)? = nil
    var selectionCount: Int
    var lanes: [Int]
    var locked: Bool
    var saveClip: (Clip) -> Void
    var saveCaption: (Caption) -> Void
    var saveCaptionStyle: (CaptionStyle) -> Void = { _ in }
    var removeCaption: (Caption.ID) -> Void
    var close: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Label("属性检视器", systemImage: "slider.horizontal.3").font(.subheadline.weight(.semibold))
                Spacer()
                if let toggleScopes {
                    Button {
                        toggleScopes()
                    } label: {
                        Image(systemName: "chart.bar.xaxis")
                            .foregroundStyle(showScopes ? StudioPalette.accent : .secondary)
                    }
                    .buttonStyle(.borderless)
                    .help(showScopes ? "隐藏色彩示波器" : "显示实时色彩示波器（直方图 / RGB / 矢量）")
                }
                Button("收起", systemImage: "sidebar.right", action: close)
                    .labelStyle(.iconOnly).buttonStyle(.borderless)
            }.padding(10)
            Divider().overlay(StudioPalette.border)
            if showScopes {
                VideoScopesView(data: scopeData)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                Divider().overlay(StudioPalette.border)
            }
            if let caption {
                CaptionInspector(
                    value: caption, style: captionStyle,
                    commit: saveCaption, commitStyle: saveCaptionStyle,
                    remove: { removeCaption(caption.id) }
                ).id(caption.id)
            } else if let clip, selectionCount == 1 {
                ClipInspector(value: clip, lanes: lanes, locked: locked, commit: saveClip).id(clip.id)
            } else {
                ContentUnavailableView(selectionCount > 1 ? "已多选 \(selectionCount) 个片段" : "选中片段或字幕调整属性",
                                       systemImage: selectionCount > 1 ? "square.stack" : "slider.horizontal.3")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(StudioPalette.panel)
    }
}

private struct ClipInspector: View {
    let value: Clip
    let lanes: [Int]
    let locked: Bool
    let commit: (Clip) -> Void
    @State private var edit: Clip

    init(value: Clip, lanes: [Int], locked: Bool, commit: @escaping (Clip) -> Void) {
        self.value = value
        self.lanes = lanes
        self.locked = locked
        self.commit = commit
        _edit = State(initialValue: value)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 6) {
                    Image(systemName: value.track > 0 ? "film" : "waveform")
                        .foregroundStyle(value.track > 0 ? StudioPalette.videoTrack : StudioPalette.audioTrack)
                    Text(value.name).font(.subheadline.weight(.semibold)).lineLimit(2)
                }
                if locked {
                    Label("所属轨道已锁定", systemImage: "lock.fill")
                        .font(.caption).foregroundStyle(.orange)
                }

                GroupBox("时间、轨道与倍速") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("源入点").font(.caption).foregroundStyle(.secondary)
                            Spacer()
                            TextField("入点", value: $edit.start, format: .number.precision(.fractionLength(0...2)))
                                .frame(width: 78).textFieldStyle(.roundedBorder)
                        }
                        HStack {
                            Text("源出点").font(.caption).foregroundStyle(.secondary)
                            Spacer()
                            TextField("出点", value: $edit.end, format: .number.precision(.fractionLength(0...2)))
                                .frame(width: 78).textFieldStyle(.roundedBorder)
                        }
                        HStack {
                            Text("轨道位置").font(.caption).foregroundStyle(.secondary)
                            Spacer()
                            TextField("位置", value: $edit.position, format: .number.precision(.fractionLength(0...2)))
                                .frame(width: 78).textFieldStyle(.roundedBorder)
                        }
                        HStack {
                            Text("所属轨道").font(.caption).foregroundStyle(.secondary)
                            Spacer()
                            Picker("轨道", selection: Binding(get: { edit.track }, set: { edit.lane = $0 })) {
                                ForEach(lanes.filter { ($0 > 0) == (value.track > 0) }, id: \.self) { lane in
                                    Text(lane > 0 ? "V\(lane)" : "A\(-lane)").tag(lane)
                                }
                            }.labelsHidden().frame(width: 86)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("播放速度").font(.caption).foregroundStyle(.secondary)
                                Spacer()
                                Text(String(format: "%.2gx", edit.effectiveSpeed))
                                    .font(.caption.monospacedDigit()).foregroundStyle(StudioPalette.accent)
                            }
                            HStack(spacing: 4) {
                                ForEach([0.5, 1.0, 1.25, 1.5, 2.0], id: \.self) { preset in
                                    Button(String(format: "%gx", preset)) {
                                        edit.speed = abs(preset - 1) < 0.001 ? nil : preset
                                    }
                                    .buttonStyle(.bordered)
                                    .tint(abs(edit.effectiveSpeed - preset) < 0.01 ? StudioPalette.accent : .secondary)
                                }
                            }.controlSize(.mini)
                        }
                    }.padding(4)
                }.disabled(locked)

                if value.track > 0 {
                    GroupBox("画面调色与构图") {
                        VStack(alignment: .leading, spacing: 8) {
                            Picker("滤镜风格", selection: Binding(
                                get: { edit.colorFilter ?? ColorFilterPreset.none },
                                set: { edit.colorFilter = $0 == ColorFilterPreset.none ? nil : $0 }
                            )) {
                                ForEach(ColorFilterPreset.allCases) { preset in
                                    Text(preset.label).tag(preset)
                                }
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("3D LUT (.cube)").font(.caption).foregroundStyle(.secondary)
                                    Spacer()
                                    if edit.lutURL != nil {
                                        Button("清除") {
                                            edit.lutURL = nil
                                            edit.lutIntensity = nil
                                        }
                                        .buttonStyle(.borderless)
                                        .font(.caption2)
                                        .foregroundStyle(.orange)
                                    }
                                    Button(edit.lutURL == nil ? "载入 .cube…" : "更换…") {
                                        pickCubeLUT()
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.mini)
                                }
                                if let lutURL = edit.lutURL {
                                    Text(lutURL.lastPathComponent)
                                        .font(.caption2)
                                        .foregroundStyle(StudioPalette.accent)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                    sliderRow("LUT 强度", value: Binding(
                                        get: { edit.lutIntensity ?? 1.0 },
                                        set: { edit.lutIntensity = abs($0 - 1.0) < 0.01 ? nil : $0 }
                                    ), range: 0.0...1.0)
                                }
                            }
                            Toggle("竖屏同源高斯模糊背景", isOn: Binding(
                                get: { edit.verticalBlurFill == true },
                                set: { edit.verticalBlurFill = $0 ? true : nil }
                            )).font(.caption)

                            sliderRow("曝光 EV", value: Binding(
                                get: { edit.exposure ?? 0 },
                                set: { edit.exposure = abs($0) < 0.01 ? nil : $0 }
                            ), range: -1.5...1.5)
                            sliderRow("对比度", value: Binding(
                                get: { edit.contrast ?? 1 },
                                set: { edit.contrast = abs($0 - 1) < 0.01 ? nil : $0 }
                            ), range: 0.5...1.8)
                            sliderRow("饱和度", value: Binding(
                                get: { edit.saturation ?? 1 },
                                set: { edit.saturation = abs($0 - 1) < 0.01 ? nil : $0 }
                            ), range: 0.0...1.8)
                            sliderRow("色温（冷/暖）", value: Binding(
                                get: { edit.temperature ?? 0 },
                                set: { edit.temperature = abs($0) < 0.02 ? nil : $0 }
                            ), range: -1.0...1.0)
                            sliderRow("不透明度", value: Binding(
                                get: { edit.opacity ?? 1 },
                                set: { edit.opacity = abs($0 - 1) < 0.01 ? nil : $0 }
                            ), range: 0.0...1.0)
                            sliderRow("起始缩放", value: Binding(
                                get: { edit.zoom ?? 1 },
                                set: { edit.zoom = abs($0 - 1) < 0.01 ? nil : $0 }
                            ), range: 0.3...3.5)
                            sliderRow("结束缩放", value: Binding(
                                get: { edit.zoomEnd ?? edit.zoom ?? 1 },
                                set: { edit.zoomEnd = abs($0 - (edit.zoom ?? 1)) < 0.01 ? nil : $0 }
                            ), range: 0.3...3.5)
                        }.padding(4)
                    }.disabled(locked)

                    GroupBox("转场、画面变换与蒙版") {
                        VStack(alignment: .leading, spacing: 8) {
                            Picker("入场转场", selection: Binding(
                                get: { edit.transitionIn ?? VideoTransitionPreset.none },
                                set: { edit.transitionIn = $0 == VideoTransitionPreset.none ? nil : $0 }
                            )) {
                                ForEach(VideoTransitionPreset.allCases) { tr in
                                    Text(tr.label).tag(tr)
                                }
                            }
                            if let tr = edit.transitionIn, tr != VideoTransitionPreset.none {
                                sliderRow("转场时长(s)", value: Binding(
                                    get: { edit.transitionDuration ?? 0.5 },
                                    set: { edit.transitionDuration = abs($0 - 0.5) < 0.02 ? nil : $0 }
                                ), range: 0.1...2.5)
                            }
                            Picker("几何蒙版", selection: Binding(
                                get: { edit.maskShape ?? MaskShape.none },
                                set: { edit.maskShape = $0 == MaskShape.none ? nil : $0 }
                            )) {
                                ForEach(MaskShape.allCases) { shape in
                                    Text(shape.label).tag(shape)
                                }
                            }
                            sliderRow("水平偏移 X", value: Binding(
                                get: { edit.offsetX ?? 0 },
                                set: { edit.offsetX = abs($0) < 0.01 ? nil : $0 }
                            ), range: -0.8...0.8)
                            sliderRow("垂直偏移 Y", value: Binding(
                                get: { edit.offsetY ?? 0 },
                                set: { edit.offsetY = abs($0) < 0.01 ? nil : $0 }
                            ), range: -0.8...0.8)
                            sliderRow("画面旋转 (°)", value: Binding(
                                get: { edit.rotation ?? 0 },
                                set: { edit.rotation = abs($0) < 0.5 ? nil : $0 }
                            ), range: -180.0...180.0)
                            HStack(spacing: 12) {
                                Toggle("水平镜像", isOn: Binding(
                                    get: { edit.flipHorizontal == true },
                                    set: { edit.flipHorizontal = $0 ? true : nil }
                                )).font(.caption)
                                Toggle("垂直翻转", isOn: Binding(
                                    get: { edit.flipVertical == true },
                                    set: { edit.flipVertical = $0 ? true : nil }
                                )).font(.caption)
                            }
                            Divider()
                            Text("画面四边裁剪 (Crop)").font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                            sliderRow("上边裁剪", value: Binding(
                                get: { edit.cropTop ?? 0 },
                                set: { edit.cropTop = $0 < 0.005 ? nil : $0 }
                            ), range: 0.0...0.45)
                            sliderRow("下边裁剪", value: Binding(
                                get: { edit.cropBottom ?? 0 },
                                set: { edit.cropBottom = $0 < 0.005 ? nil : $0 }
                            ), range: 0.0...0.45)
                            sliderRow("左边裁剪", value: Binding(
                                get: { edit.cropLeft ?? 0 },
                                set: { edit.cropLeft = $0 < 0.005 ? nil : $0 }
                            ), range: 0.0...0.45)
                            sliderRow("右边裁剪", value: Binding(
                                get: { edit.cropRight ?? 0 },
                                set: { edit.cropRight = $0 < 0.005 ? nil : $0 }
                            ), range: 0.0...0.45)
                        }.padding(4)
                    }.disabled(locked)

                    GroupBox("关键帧动画（平滑插值）") {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                Button("记录起点帧") {
                                    addKeyframe(at: 0)
                                }
                                Button("记录中点帧") {
                                    addKeyframe(at: max(0.05, edit.length / 2))
                                }
                                Button("记录终点帧") {
                                    addKeyframe(at: max(0.1, edit.length))
                                }
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.mini)
                            if let kfs = edit.keyframes, !kfs.isEmpty {
                                ForEach(kfs.sorted { $0.time < $1.time }) { kf in
                                    HStack {
                                        Text(String(format: "%.2fs · 缩放%.2fx · 偏(%.2f,%.2f)",
                                                    kf.time, kf.zoom ?? 1, kf.offsetX ?? 0, kf.offsetY ?? 0))
                                            .font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                                        Spacer()
                                        Button {
                                            var list = edit.keyframes ?? []
                                            list.removeAll { $0.id == kf.id }
                                            edit.keyframes = list.isEmpty ? nil : list
                                        } label: {
                                            Image(systemName: "xmark.circle").font(.caption2)
                                        }.buttonStyle(.borderless)
                                    }
                                }
                                Button("清空所有关键帧") { edit.keyframes = nil }
                                    .buttonStyle(.borderless).font(.caption2).foregroundStyle(.orange)
                            } else {
                                Text("调整上方缩放/偏移/旋转/透明度后点击记录关键帧，自动三次平滑插值。")
                                    .font(.caption2).foregroundStyle(.secondary)
                            }
                        }.padding(4)
                    }.disabled(locked)

                    GroupBox("像素视觉特效") {
                        VStack(alignment: .leading, spacing: 8) {
                            sliderRow("暗角 Vignette", value: Binding(
                                get: { edit.vignette ?? 0 },
                                set: { edit.vignette = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...2.0)
                            sliderRow("高斯模糊", value: Binding(
                                get: { edit.blurRadius ?? 0 },
                                set: { edit.blurRadius = $0 < 0.2 ? nil : $0 }
                            ), range: 0.0...24.0)
                            sliderRow("清晰锐化", value: Binding(
                                get: { edit.sharpen ?? 0 },
                                set: { edit.sharpen = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.8)
                            sliderRow("胶片颗粒", value: Binding(
                                get: { edit.filmGrain ?? 0 },
                                set: { edit.filmGrain = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.0)
                            sliderRow("色差故障 Glitch", value: Binding(
                                get: { edit.glitchSplit ?? 0 },
                                set: { edit.glitchSplit = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.0)
                            sliderRow("人像美颜磨皮", value: Binding(
                                get: { edit.beautySmooth ?? 0 },
                                set: { edit.beautySmooth = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.0)
                        }.padding(4)
                    }.disabled(locked)

                    GroupBox("智能抠像与去背景") {
                        VStack(alignment: .leading, spacing: 8) {
                            Picker("抠像模式", selection: Binding(
                                get: { edit.keying?.mode ?? .none },
                                set: { mode in
                                    if mode == .none {
                                        edit.keying = nil
                                    } else {
                                        var next = edit.keying ?? KeyingSettings()
                                        next.mode = mode
                                        edit.keying = next
                                    }
                                }
                            )) {
                                ForEach(KeyingSettings.Mode.allCases) { mode in
                                    Text(mode.label).tag(mode)
                                }
                            }
                            if let key = edit.keying, key.isActive {
                                if key.mode == .greenScreen || key.mode == .blueScreen {
                                    sliderRow("色度容差", value: Binding(
                                        get: { edit.keying?.sensitivity ?? 0.42 },
                                        set: { var k = edit.keying ?? KeyingSettings(mode: key.mode); k.sensitivity = $0; edit.keying = k }
                                    ), range: 0.10...0.85)
                                    sliderRow("溢色抑制", value: Binding(
                                        get: { edit.keying?.spillSuppression ?? 0.65 },
                                        set: { var k = edit.keying ?? KeyingSettings(mode: key.mode); k.spillSuppression = $0; edit.keying = k }
                                    ), range: 0.0...1.0)
                                }
                                sliderRow("边缘羽化", value: Binding(
                                    get: { edit.keying?.smoothness ?? 0.12 },
                                    set: { var k = edit.keying ?? KeyingSettings(mode: key.mode); k.smoothness = $0; edit.keying = k }
                                ), range: 0.0...0.5)
                                Text("提示：将本片段置于 V2 及以上轨道、背景素材置于 V1 即可实时合成替换背景，ProRes 4444 支持带 Alpha 透明导出。")
                                    .font(.caption2).foregroundStyle(.secondary)
                            }
                        }.padding(4)
                    }.disabled(locked)
                }

                GroupBox("音频、人声降噪与专业音效") {
                    VStack(alignment: .leading, spacing: 8) {
                        sliderRow("音量", value: Binding(
                            get: { edit.volume ?? 1 },
                            set: { edit.volume = $0 }
                        ), range: 0...1)
                        HStack {
                            Text("淡入(s)").font(.caption).foregroundStyle(.secondary)
                            TextField("0", value: $edit.fadeIn, format: .number.precision(.fractionLength(0...2)))
                                .textFieldStyle(.roundedBorder)
                            Text("淡出(s)").font(.caption).foregroundStyle(.secondary)
                            TextField("0", value: $edit.fadeOut, format: .number.precision(.fractionLength(0...2)))
                                .textFieldStyle(.roundedBorder)
                        }
                        if value.hasAudio != false {
                            Divider()
                            Toggle("AI 人声隔离 / 降噪去混响", isOn: Binding(
                                get: { edit.audioEffects?.voiceIsolation == true },
                                set: { enabled in
                                    var fx = edit.audioEffects ?? AudioEffectSettings()
                                    fx.voiceIsolation = enabled
                                    edit.audioEffects = fx.isActive ? fx : nil
                                }
                            )).font(.caption)
                            if edit.audioEffects?.voiceIsolation == true {
                                sliderRow("降噪强度", value: Binding(
                                    get: { edit.audioEffects?.voiceIsolationStrength ?? 0.8 },
                                    set: { var fx = edit.audioEffects ?? AudioEffectSettings(voiceIsolation: true); fx.voiceIsolationStrength = $0; edit.audioEffects = fx }
                                ), range: 0.1...1.0)
                            }
                            sliderRow("低频 EQ (120Hz dB)", value: Binding(
                                get: { edit.audioEffects?.eqLowDB ?? 0 },
                                set: { var fx = edit.audioEffects ?? AudioEffectSettings(); fx.eqLowDB = abs($0) < 0.2 ? 0 : $0; edit.audioEffects = fx.isActive ? fx : nil }
                            ), range: -12.0...12.0)
                            sliderRow("中频 EQ (1.2kHz dB)", value: Binding(
                                get: { edit.audioEffects?.eqMidDB ?? 0 },
                                set: { var fx = edit.audioEffects ?? AudioEffectSettings(); fx.eqMidDB = abs($0) < 0.2 ? 0 : $0; edit.audioEffects = fx.isActive ? fx : nil }
                            ), range: -12.0...12.0)
                            sliderRow("高频 EQ (8kHz dB)", value: Binding(
                                get: { edit.audioEffects?.eqHighDB ?? 0 },
                                set: { var fx = edit.audioEffects ?? AudioEffectSettings(); fx.eqHighDB = abs($0) < 0.2 ? 0 : $0; edit.audioEffects = fx.isActive ? fx : nil }
                            ), range: -12.0...12.0)
                            sliderRow("动态压缩 (Compressor)", value: Binding(
                                get: { edit.audioEffects?.compressorAmount ?? 0 },
                                set: { var fx = edit.audioEffects ?? AudioEffectSettings(); fx.compressorAmount = $0 < 0.02 ? 0 : $0; edit.audioEffects = fx.isActive ? fx : nil }
                            ), range: 0.0...1.0)
                            sliderRow("空间混响 (Reverb)", value: Binding(
                                get: { edit.audioEffects?.reverbWet ?? 0 },
                                set: { var fx = edit.audioEffects ?? AudioEffectSettings(); fx.reverbWet = $0 < 0.02 ? 0 : $0; edit.audioEffects = fx.isActive ? fx : nil }
                            ), range: 0.0...1.0)
                            sliderRow("回声延迟 (Delay)", value: Binding(
                                get: { edit.audioEffects?.effectiveDelayWet ?? 0 },
                                set: { var fx = edit.audioEffects ?? AudioEffectSettings(); fx.delayWet = $0 < 0.02 ? nil : $0; edit.audioEffects = fx.isActive ? fx : nil }
                            ), range: 0.0...1.0)
                            HStack(spacing: 4) {
                                Button("播客清晰") {
                                    edit.audioEffects = AudioEffectSettings(voiceIsolation: true, voiceIsolationStrength: 0.8, eqLowDB: -1.5, eqMidDB: 2.0, eqHighDB: 1.5, compressorAmount: 0.45, reverbWet: 0, delayWet: nil)
                                }
                                Button("广播低沉") {
                                    edit.audioEffects = AudioEffectSettings(voiceIsolation: true, voiceIsolationStrength: 0.65, eqLowDB: 4.5, eqMidDB: -1.0, eqHighDB: 1.0, compressorAmount: 0.6, reverbWet: 0.08, delayWet: nil)
                                }
                                Button("礼堂回声") {
                                    edit.audioEffects = AudioEffectSettings(voiceIsolation: false, voiceIsolationStrength: 0.5, eqLowDB: 0, eqMidDB: 0, eqHighDB: 0, compressorAmount: 0.2, reverbWet: 0.55, delayWet: 0.35)
                                }
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.mini)
                            if edit.audioEffects?.isActive == true {
                                Button("重置所有音频效果") {
                                    edit.audioEffects = nil
                                    edit.processedAudioURL = nil
                                }
                                .buttonStyle(.borderless)
                                .font(.caption2)
                                .foregroundStyle(.orange)
                            }
                        }
                    }.padding(4)
                }.disabled(locked)

                if !edit.isValid {
                    Text("参数超出有效范围，请检查入出点与属性值。").font(.caption).foregroundStyle(.red)
                }
                HStack {
                    Button("还原") { edit = value }.disabled(edit == value)
                    Spacer()
                    Button("应用修改") { commit(edit) }
                        .buttonStyle(.borderedProminent)
                        .tint(StudioPalette.accent)
                        .disabled(locked || edit == value || !edit.isValid)
                }
                .controlSize(.small)
            }.padding(12)
        }
        .controlSize(.small)
        .onChange(of: value) { _, next in edit = next }
    }

    private func sliderRow(_ label: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(label).font(.caption).foregroundStyle(.secondary)
                Spacer()
                Text(String(format: "%.2f", value.wrappedValue)).font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
            }
            Slider(value: value, in: range)
        }
    }

    private func addKeyframe(at elapsed: Double) {
        let kf = ClipKeyframe(
            time: (elapsed * 100).rounded() / 100,
            opacity: edit.opacity,
            zoom: edit.zoom ?? 1.0,
            offsetX: edit.offsetX ?? 0.0,
            offsetY: edit.offsetY ?? 0.0,
            rotation: edit.rotation ?? 0.0
        )
        var list = edit.keyframes ?? []
        list.removeAll { abs($0.time - kf.time) < 0.05 }
        list.append(kf)
        list.sort { $0.time < $1.time }
        edit.keyframes = list
    }

    private func pickCubeLUT() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [UTType(filenameExtension: "cube") ?? .data]
        panel.message = "选择标准 Adobe / DaVinci .cube 3D LUT 文件"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard (try? CubeLUT.parse(url: url)) != nil else {
            let alert = NSAlert()
            alert.messageText = "无法解析该 .cube LUT 文件"
            alert.informativeText = "请确认文件为标准的 3D LUT (.cube) 格式（包含 LUT_3D_SIZE）。"
            alert.runModal()
            return
        }
        edit.lutURL = url
        if edit.lutIntensity == nil { edit.lutIntensity = 1.0 }
    }
}

struct VideoScopesView: View {
    enum Mode: String, CaseIterable, Identifiable {
        case histogram = "直方图"
        case parade = "RGB 分量"
        case vectorscope = "矢量示波器"
        var id: String { rawValue }
    }

    let data: VideoScopeData?
    @State private var mode: Mode = .histogram

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label("色彩示波器", systemImage: "chart.bar.xaxis")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Picker("", selection: $mode) {
                    ForEach(Mode.allCases) { m in
                        Text(m.rawValue).tag(m)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .controlSize(.mini)
                .frame(width: 175)
            }

            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.black.opacity(0.82))
                    .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(StudioPalette.border))

                if let data {
                    switch mode {
                    case .histogram:
                        histogramCanvas(data)
                    case .parade:
                        paradeCanvas(data)
                    case .vectorscope:
                        vectorscopeCanvas(data)
                    }
                } else {
                    Text("移动播放头或导入视频以分析画面色彩")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(height: 118)
        }
    }

    private func histogramCanvas(_ data: VideoScopeData) -> some View {
        Canvas { ctx, size in
            let bins = data.lumaHistogram.count
            guard bins > 1 else { return }
            // Grid lines
            for frac in [0.25, 0.5, 0.75] {
                var p = Path()
                p.move(to: CGPoint(x: size.width * frac, y: 0))
                p.addLine(to: CGPoint(x: size.width * frac, y: size.height))
                ctx.stroke(p, with: .color(.white.opacity(0.08)), lineWidth: 0.5)
            }
            func drawCurve(_ values: [Float], color: Color, fill: Bool) {
                var path = Path()
                let stepX = size.width / CGFloat(bins - 1)
                path.move(to: CGPoint(x: 0, y: size.height))
                for i in 0..<bins {
                    let x = CGFloat(i) * stepX
                    let y = size.height * (1.0 - CGFloat(min(1, max(0, values[i]))))
                    path.addLine(to: CGPoint(x: x, y: y))
                }
                path.addLine(to: CGPoint(x: size.width, y: size.height))
                path.closeSubpath()
                if fill {
                    ctx.fill(path, with: .color(color.opacity(0.22)))
                }
                ctx.stroke(path, with: .color(color.opacity(0.85)), lineWidth: 1.0)
            }
            drawCurve(data.redHistogram, color: .red, fill: true)
            drawCurve(data.greenHistogram, color: .green, fill: true)
            drawCurve(data.blueHistogram, color: .blue, fill: true)
            drawCurve(data.lumaHistogram, color: .white, fill: false)
        }
        .padding(4)
    }

    private func paradeCanvas(_ data: VideoScopeData) -> some View {
        Canvas { ctx, size in
            let cols = VideoScopeData.paradeCols
            let rows = VideoScopeData.paradeRows
            let sectionW = size.width / 3.0
            let channels: [([Float], Color, CGFloat)] = [
                (data.redParade, .red, 0),
                (data.greenParade, .green, sectionW),
                (data.blueParade, .blue, sectionW * 2)
            ]
            // IRE guide lines
            for frac in [0.25, 0.5, 0.75] {
                var p = Path()
                p.move(to: CGPoint(x: 0, y: size.height * frac))
                p.addLine(to: CGPoint(x: size.width, y: size.height * frac))
                ctx.stroke(p, with: .color(.white.opacity(0.08)), lineWidth: 0.5)
            }
            let cellW = sectionW / CGFloat(cols)
            let cellH = size.height / CGFloat(rows)
            for (grid, color, xOffset) in channels {
                for r in 0..<rows {
                    let y = size.height - CGFloat(r + 1) * cellH
                    for c in 0..<cols {
                        let v = grid[r * cols + c]
                        if v < 0.04 { continue }
                        let rect = CGRect(x: xOffset + CGFloat(c) * cellW, y: y, width: max(1, cellW), height: max(1, cellH))
                        ctx.fill(Path(rect), with: .color(color.opacity(Double(min(1, v * 1.15)))))
                    }
                }
            }
        }
        .padding(4)
    }

    private func vectorscopeCanvas(_ data: VideoScopeData) -> some View {
        Canvas { ctx, size in
            let side = min(size.width, size.height) - 8
            let originX = (size.width - side) / 2
            let originY = (size.height - side) / 2
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = side / 2

            // Graticule circles & crosshairs
            ctx.stroke(Path(ellipseIn: CGRect(x: originX, y: originY, width: side, height: side)),
                       with: .color(.white.opacity(0.18)), lineWidth: 0.75)
            ctx.stroke(Path(ellipseIn: CGRect(x: center.x - radius * 0.5, y: center.y - radius * 0.5, width: radius, height: radius)),
                       with: .color(.white.opacity(0.10)), lineWidth: 0.5)
            var cross = Path()
            cross.move(to: CGPoint(x: originX, y: center.y)); cross.addLine(to: CGPoint(x: originX + side, y: center.y))
            cross.move(to: CGPoint(x: center.x, y: originY)); cross.addLine(to: CGPoint(x: center.x, y: originY + side))
            ctx.stroke(cross, with: .color(.white.opacity(0.12)), lineWidth: 0.5)

            // Skin tone line (~123° in Cb/Cr space)
            var skin = Path()
            skin.move(to: center)
            skin.addLine(to: CGPoint(x: center.x - radius * 0.54, y: center.y - radius * 0.84))
            ctx.stroke(skin, with: .color(.orange.opacity(0.32)), style: StrokeStyle(lineWidth: 0.75, dash: [3, 3]))

            let n = VideoScopeData.vectorSize
            let cell = side / CGFloat(n)
            for vy in 0..<n {
                for vx in 0..<n {
                    let v = data.vectorscope[vy * n + vx]
                    if v < 0.04 { continue }
                    let rect = CGRect(x: originX + CGFloat(vx) * cell, y: originY + CGFloat(vy) * cell,
                                      width: max(1.2, cell), height: max(1.2, cell))
                    ctx.fill(Path(rect), with: .color(Color.cyan.opacity(Double(min(1, v * 1.25)))))
                }
            }
        }
        .padding(4)
    }
}

private struct CaptionInspector: View {
    let value: Caption
    let style: CaptionStyle
    let commit: (Caption) -> Void
    let commitStyle: (CaptionStyle) -> Void
    let remove: () -> Void
    @State private var edit: Caption
    @State private var editStyle: CaptionStyle

    init(value: Caption, style: CaptionStyle, commit: @escaping (Caption) -> Void,
         commitStyle: @escaping (CaptionStyle) -> Void, remove: @escaping () -> Void) {
        self.value = value
        self.style = style
        self.commit = commit
        self.commitStyle = commitStyle
        self.remove = remove
        _edit = State(initialValue: value)
        _editStyle = State(initialValue: style)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Label("选中字幕卡片", systemImage: "captions.bubble.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(StudioPalette.captionTrack)
                TextEditor(text: $edit.text)
                    .font(.body)
                    .frame(minHeight: 74)
                    .padding(4)
                    .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(StudioPalette.border))

                HStack {
                    Text("起").font(.caption).foregroundStyle(.secondary)
                    TextField("起点", value: $edit.start, format: .number.precision(.fractionLength(0...2)))
                        .textFieldStyle(.roundedBorder)
                    Text("止").font(.caption).foregroundStyle(.secondary)
                    TextField("终点", value: $edit.end, format: .number.precision(.fractionLength(0...2)))
                        .textFieldStyle(.roundedBorder)
                }

                GroupBox("全局花字与动态动画（所见即所得）") {
                    VStack(alignment: .leading, spacing: 8) {
                        Picker("花字预设", selection: $editStyle.preset) {
                            ForEach(CaptionStyle.Preset.allCases) { preset in
                                Text(preset.label).tag(preset)
                            }
                        }
                        Picker("字幕字体", selection: Binding(
                            get: { editStyle.fontName ?? "" },
                            set: { editStyle.fontName = $0.isEmpty ? nil : $0 }
                        )) {
                            Text("默认（苹方粗体）").tag("")
                            ForEach(["PingFang SC", "Hiragino Sans GB", "Songti SC", "Kaiti SC", "Heiti SC", "Helvetica Neue", "Avenir Next", "Impact", "Georgia"], id: \.self) { font in
                                Text(font).tag(font)
                            }
                        }
                        Picker("入场动画", selection: Binding(
                            get: { editStyle.effectiveAnimation },
                            set: { editStyle.animation = $0 == .none ? nil : $0 }
                        )) {
                            ForEach(CaptionStyle.Animation.allCases) { anim in
                                Text(anim.label).tag(anim)
                            }
                        }
                        Picker("文字颜色", selection: Binding(
                            get: { editStyle.effectiveTextColor },
                            set: { editStyle.textColor = $0 == .auto ? nil : $0 }
                        )) {
                            ForEach(CaptionStyle.TextColor.allCases) { color in
                                Text(color.label).tag(color)
                            }
                        }
                        Picker("画面位置", selection: $editStyle.position) {
                            ForEach(CaptionStyle.VerticalPosition.allCases) { pos in
                                Text(pos.label).tag(pos)
                            }
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text("字号缩放").font(.caption).foregroundStyle(.secondary)
                                Spacer()
                                Text(String(format: "%.0f%%", editStyle.fontScale * 100)).font(.caption2.monospacedDigit())
                            }
                            Slider(value: $editStyle.fontScale, in: 0.7...1.6)
                        }
                    }.padding(4)
                }
                .onChange(of: editStyle) { _, next in
                    if next != style && next.isValid { commitStyle(next) }
                }

                HStack {
                    Button("删除", systemImage: "trash", role: .destructive, action: remove)
                    Spacer()
                    Button("保存字幕") { commit(edit) }
                        .buttonStyle(.borderedProminent)
                        .tint(StudioPalette.accent)
                        .disabled(edit == value || !edit.isValid)
                }
            }.padding(12)
        }
        .controlSize(.small)
        .onChange(of: value) { _, next in edit = next }
        .onChange(of: style) { _, next in editStyle = next }
    }
}

/// Interactive Script-Based Editing ("删字即删片") pane aligned with ChatCut's Transcript tab.
struct TranscriptScriptPane: View {
    var clip: Clip?
    var transcripts: [TimedTranscript]
    var seek: (Double) -> Void
    var startTranscribe: (Clip, String) -> Void
    var generateCaptions: (Clip, [TimedTranscript.Segment]) -> Void
    var cutSelectedSentences: (Clip, [CutRange]) -> Void

    @ObservedObject private var whisperManager = WhisperManager.shared
    @AppStorage("asrEngine") private var savedASREngine = ASREngineChoice.whisper.rawValue
    @AppStorage("whisperSelectedModel") private var savedWhisperModel = ""

    @State private var search = ""
    @State private var markedForCut: Set<Int> = []

    private var sentences: [TimedTranscript.Segment] {
        guard let clip, let transcript = transcripts.first(where: { $0.source == clip.url }) else { return [] }
        return transcript.groupedTimelineSentences(for: clip)
    }

    private var totalMarkedDuration: Double {
        markedForCut.compactMap { sentences.indices.contains($0) ? sentences[$0] : nil }
            .reduce(0.0) { $0 + ($1.end - $1.start) }
    }

    var body: some View {
        VStack(spacing: 0) {
            if let clip {
                HStack(spacing: 6) {
                    Image(systemName: "waveform.badge.mic").foregroundStyle(StudioPalette.accent)
                    Text(clip.name).font(.caption.weight(.semibold)).lineLimit(1)
                    Spacer()
                    Menu("识别语言") {
                        Button("自动识别（中英推荐）") { startTranscribe(clip, "auto") }
                        Button("普通话（简体）") { startTranscribe(clip, "zh-CN") }
                        Button("英语") { startTranscribe(clip, "en-US") }
                        Button("日语") { startTranscribe(clip, "ja-JP") }
                    }
                    .controlSize(.mini)
                    .fixedSize()
                }
                .padding(8)
                Divider().overlay(StudioPalette.border)

                if sentences.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "text.word.spacing")
                            .font(.system(size: 28, weight: .light)).foregroundStyle(.secondary)
                        Text("开启「删字即删片」文字稿剪辑")
                            .font(.callout.weight(.semibold))
                        if savedASREngine == ASREngineChoice.whisper.rawValue && !whisperManager.isReady {
                            Text("首次使用本地 Whisper 转写需先安装 GGML 语音模型（保存在本机应用数据目录，不占用安装包体积）。")
                                .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                            if whisperManager.isBusy {
                                VStack(spacing: 6) {
                                    Text(whisperManager.statusMessage ?? "正在准备模型…")
                                        .font(.caption).foregroundStyle(.secondary)
                                    if let progress = whisperManager.progress {
                                        ProgressView(value: progress).frame(maxWidth: 240)
                                    } else {
                                        ProgressView().progressViewStyle(.linear).frame(maxWidth: 240)
                                    }
                                    Button("取消") { whisperManager.cancelOperation() }
                                        .buttonStyle(.bordered).controlSize(.mini)
                                        .disabled(whisperManager.statusMessage == "正在取消…")
                                }
                            } else {
                                HStack {
                                    Button("下载默认模型（574 MB）") {
                                        Task { @MainActor in
                                            if let installed = try? await whisperManager.downloadDefaultModel() {
                                                savedWhisperModel = installed.filename
                                            }
                                        }
                                    }
                                    .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                                    Button("导入 GGML 模型…") { chooseWhisperModel() }
                                        .buttonStyle(.bordered)
                                }.controlSize(.small)
                                if let err = whisperManager.lastError {
                                    Text(err).font(.caption2).foregroundStyle(.orange).multilineTextAlignment(.center)
                                }
                            }
                        } else {
                            Text("内置 Whisper C++ 离线识别语音，支持任意时长。转写后可直接划掉废话句子一键波纹剪除，或生成精排字幕。")
                                .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                            HStack {
                                Button("自动识别") { startTranscribe(clip, "auto") }
                                    .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                                Button("普通话") { startTranscribe(clip, "zh-CN") }
                                    .buttonStyle(.bordered)
                                Button("英语") { startTranscribe(clip, "en-US") }
                                    .buttonStyle(.bordered)
                            }.controlSize(.small)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    HStack(spacing: 6) {
                        Image(systemName: "magnifyingglass").font(.caption).foregroundStyle(.secondary)
                        TextField("查找台词关键词…", text: $search).textFieldStyle(.plain).font(.caption)
                        if !sentences.isEmpty {
                            Button("一键生成字幕") {
                                generateCaptions(clip, sentences)
                            }
                            .buttonStyle(.bordered).controlSize(.mini)
                        }
                    }
                    .padding(7)
                    Divider().overlay(StudioPalette.border)

                    ScrollView {
                        LazyVStack(spacing: 4) {
                            ForEach(Array(sentences.enumerated()), id: \.offset) { idx, line in
                                if search.isEmpty || line.text.localizedCaseInsensitiveContains(search) {
                                    sentenceRow(index: idx, line: line)
                                }
                            }
                        }.padding(7)
                    }

                    if !markedForCut.isEmpty {
                        Divider().overlay(StudioPalette.border)
                        HStack {
                            Text(String(format: "已划除 %d 句（缩短 %.1fs）", markedForCut.count, totalMarkedDuration))
                                .font(.caption2.weight(.medium)).foregroundStyle(.red)
                            Spacer()
                            Button("清空") { markedForCut.removeAll() }
                                .buttonStyle(.borderless).font(.caption2)
                            Button("应用删词剪辑") {
                                let ranges = markedForCut.sorted().compactMap { idx -> CutRange? in
                                    guard sentences.indices.contains(idx) else { return nil }
                                    return CutRange(start: sentences[idx].start, end: sentences[idx].end)
                                }
                                markedForCut.removeAll()
                                cutSelectedSentences(clip, ranges)
                            }
                            .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                            .controlSize(.mini)
                        }
                        .padding(8)
                        .background(StudioPalette.elevated)
                    }
                }
            } else {
                ContentUnavailableView("请先在时间线选中一段音视频", systemImage: "text.alignleft",
                                       description: Text("选中口播或访谈片段后，可在此按文字划句剪辑"))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(StudioPalette.panel)
        .onChange(of: clip?.id) { markedForCut.removeAll() }
    }

    private func chooseWhisperModel() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "bin") ?? .data]
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.message = "选择 whisper.cpp 支持的 GGML 模型文件（.bin 格式）"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        Task { @MainActor in
            if let imported = try? await whisperManager.importModel(from: url) {
                savedWhisperModel = imported.filename
            }
        }
    }

    private func sentenceRow(index: Int, line: TimedTranscript.Segment) -> some View {
        let isCut = markedForCut.contains(index)
        return HStack(alignment: .firstTextBaseline, spacing: 7) {
            Button {
                if isCut { markedForCut.remove(index) }
                else { markedForCut.insert(index) }
            } label: {
                Image(systemName: isCut ? "scissors.circle.fill" : "circle")
                    .foregroundStyle(isCut ? .red : .secondary)
                    .font(.caption)
            }
            .buttonStyle(.plain)
            .help(isCut ? "取消划除此句" : "标记剪除此句对应画面")

            Button {
                seek(line.start)
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(String(format: "%02d:%04.1f", Int(line.start) / 60, line.start.truncatingRemainder(dividingBy: 60)))
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                    Text(line.text)
                        .font(.callout)
                        .strikethrough(isCut, color: .red)
                        .foregroundStyle(isCut ? .secondary : .primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 8).padding(.vertical, 5)
        .background(isCut ? Color.red.opacity(0.10) : StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 6))
    }
}

/// Visual Effects, Color Looks, Transitions & Caption Style Library Pane.
struct StudioEffectsLibraryPane: View {
    var selectedClip: Clip?
    var captionStyle: CaptionStyle
    var autoDuckBGM: Bool
    var applyFilter: (ColorFilterPreset) -> Void
    var applyVerticalBlurAll: (Bool) -> Void
    var applyDissolveAll: () -> Void
    var setAutoDuck: (Bool) -> Void
    var setCaptionStyle: (CaptionStyle) -> Void

    private let swatches: [(ColorFilterPreset, Color, Color)] = [
        (.none, .gray, .white),
        (.cinematicTealOrange, .teal, .orange),
        (.warmVintage, .brown, .yellow),
        (.cleanBright, .cyan, .mint),
        (.cyberNeon, .purple, .pink),
        (.noirMono, .black, .gray)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("电影调色风格（\(selectedClip != nil ? "作用于选中片段" : "作用于全片视频")）")
                        .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 98), spacing: 8)], spacing: 8) {
                        ForEach(swatches, id: \.0.id) { item in
                            let active = (selectedClip?.colorFilter ?? .none) == item.0
                            Button {
                                applyFilter(item.0)
                            } label: {
                                VStack(spacing: 6) {
                                    LinearGradient(colors: [item.1.opacity(0.85), item.2.opacity(0.75)],
                                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                                        .frame(height: 40)
                                        .clipShape(RoundedRectangle(cornerRadius: 5))
                                    Text(item.0.label).font(.caption2.weight(.medium)).lineLimit(1)
                                }
                                .padding(6)
                                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 7))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7)
                                        .strokeBorder(active ? StudioPalette.accent : StudioPalette.border, lineWidth: active ? 1.5 : 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Divider().overlay(StudioPalette.border)

                VStack(alignment: .leading, spacing: 8) {
                    Text("一键成片包装").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    Button {
                        applyVerticalBlurAll(true)
                    } label: {
                        Label("全片开启竖屏高斯模糊背景", systemImage: "rectangle.portrait.on.rectangle.portrait.angled")
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }.buttonStyle(.bordered)

                    Button {
                        applyDissolveAll()
                    } label: {
                        Label("为相邻视频片段批量添加平滑叠化转场", systemImage: "square.on.square")
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }.buttonStyle(.bordered)

                    Toggle(isOn: Binding(get: { autoDuckBGM }, set: { setAutoDuck($0) })) {
                        Label("人声出现时自动压低背景音乐（Auto-Ducking）", systemImage: "waveform.badge.minus")
                            .font(.caption)
                    }
                }
                .controlSize(.small)

                Divider().overlay(StudioPalette.border)

                VStack(alignment: .leading, spacing: 8) {
                    Text("全局花字样式").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 112), spacing: 6)], spacing: 6) {
                        ForEach(CaptionStyle.Preset.allCases) { preset in
                            let active = captionStyle.preset == preset
                            Button {
                                var next = captionStyle
                                next.preset = preset
                                setCaptionStyle(next)
                            } label: {
                                HStack(spacing: 4) {
                                    Text(preset.label).font(.caption.weight(.medium)).lineLimit(1)
                                    Spacer(minLength: 0)
                                    if active {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.caption2).foregroundStyle(StudioPalette.accent)
                                    }
                                }
                                .padding(.horizontal, 8).padding(.vertical, 7)
                                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 7))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7)
                                        .strokeBorder(active ? StudioPalette.accent : StudioPalette.border)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Text("字幕入场与动态动画").font(.caption.weight(.semibold)).foregroundStyle(.secondary).padding(.top, 4)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 112), spacing: 6)], spacing: 6) {
                        ForEach(CaptionStyle.Animation.allCases) { anim in
                            let active = captionStyle.effectiveAnimation == anim
                            Button {
                                var next = captionStyle
                                next.animation = anim == .none ? nil : anim
                                setCaptionStyle(next)
                            } label: {
                                HStack(spacing: 4) {
                                    Text(anim.label).font(.caption.weight(.medium)).lineLimit(1)
                                    Spacer(minLength: 0)
                                    if active {
                                        Image(systemName: "sparkles")
                                            .font(.caption2).foregroundStyle(StudioPalette.accent)
                                    }
                                }
                                .padding(.horizontal, 8).padding(.vertical, 7)
                                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 7))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7)
                                        .strokeBorder(active ? StudioPalette.accent : StudioPalette.border)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    HStack {
                        Text("文字颜色").font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        Picker("", selection: Binding(
                            get: { captionStyle.effectiveTextColor },
                            set: {
                                var next = captionStyle
                                next.textColor = $0 == .auto ? nil : $0
                                setCaptionStyle(next)
                            }
                        )) {
                            ForEach(CaptionStyle.TextColor.allCases) { color in
                                Text(color.label).tag(color)
                            }
                        }
                        .labelsHidden()
                        .controlSize(.small)
                        .frame(width: 118)
                    }
                    .padding(.top, 2)
                }
            }
            .padding(10)
        }
        .background(StudioPalette.panel)
    }
}
