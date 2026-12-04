import AppKit
import AVFoundation
import CoreVideo
import ImageIO
import WebKit

enum StillImage {
    static func makeClip(from source: URL, seconds: Int = 5, mediaRoot: URL? = nil) async throws -> Clip {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 1920
        ]
        guard let decoder = CGImageSourceCreateWithURL(source as CFURL, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(decoder, 0, options as CFDictionary),
              let space = CGColorSpace(name: CGColorSpace.sRGB) else {
            throw EditError.invalidClip(source.lastPathComponent)
        }
        let width = image.width + image.width % 2
        let height = image.height + image.height % 2
        let files = FileManager.default
        let support = try mediaRoot ?? StoragePaths.root()
        let directory = support.appendingPathComponent("Still Media", isDirectory: true)
        try files.createDirectory(at: directory, withIntermediateDirectories: true)
        let destination = directory.appendingPathComponent("\(UUID()).mov")
        let writer = try AVAssetWriter(outputURL: destination, fileType: .mov)
        let video = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: width, AVVideoHeightKey: height
        ])
        let adapter = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: video, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
            kCVPixelBufferWidthKey as String: width, kCVPixelBufferHeightKey as String: height,
            kCVPixelBufferCGImageCompatibilityKey as String: true,
            kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
        ])
        var finished = false
        defer {
            if !finished {
                if writer.status == .writing { writer.cancelWriting() }
                try? files.removeItem(at: destination)
            }
        }
        guard writer.canAdd(video) else { throw EditError.cannotExport }
        writer.add(video)
        guard writer.startWriting() else { throw writer.error ?? EditError.cannotExport }
        writer.startSession(atSourceTime: .zero)
        guard let pool = adapter.pixelBufferPool else { throw EditError.cannotExport }
        var frame: CVPixelBuffer?
        guard CVPixelBufferPoolCreatePixelBuffer(nil, pool, &frame) == kCVReturnSuccess, let frame else {
            throw EditError.cannotExport
        }
        CVPixelBufferLockBaseAddress(frame, [])
        let context = CGContext(data: CVPixelBufferGetBaseAddress(frame), width: width, height: height,
                                bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(frame),
                                space: space, bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)
        let bounds = CGRect(x: 0, y: 0, width: width, height: height)
        context?.setFillColor(CGColor(gray: 0, alpha: 1))
        context?.fill(bounds)
        context?.draw(image, in: bounds)
        CVPixelBufferUnlockBaseAddress(frame, [])
        guard context != nil else { throw EditError.cannotExport }
        let count = max(1, min(30, seconds)) * 30
        for index in 0..<count {
            while !video.isReadyForMoreMediaData {
                guard writer.status == .writing else { throw writer.error ?? EditError.cannotExport }
                try await Task.sleep(for: .milliseconds(5))
            }
            try Task.checkCancellation()
            guard adapter.append(frame, withPresentationTime: CMTime(value: Int64(index), timescale: 30)) else {
                throw writer.error ?? EditError.cannotExport
            }
        }
        writer.endSession(atSourceTime: CMTime(value: Int64(count), timescale: 30))
        video.markAsFinished()
        await writer.finishWriting()
        guard writer.status == .completed else { throw writer.error ?? EditError.cannotExport }
        var clip = try await Timeline.inspect(destination)
        clip.title = source.lastPathComponent
        clip.originalURL = source
        finished = true
        return clip
    }
}

/// Native macOS WebKit (`WKWebView`) transparent HTML/CSS/JS/Canvas Motion Graphic baker.
/// Mirrors ChatCut's `motion-graphic-html-runtime.js` without bundling Electron/Chromium:
/// drives `window.renderFrame(frame, time, duration, progress, width, height)` per frame and bakes
/// a ProRes 4444 + Alpha transparent `.mov` clip ready to place on any video track (V1/V2/V3...).
@MainActor
enum HTMLMotionRenderer {
    struct Template: Identifiable, Hashable {
        let id: String
        let name: String
        let summary: String
        let defaultDuration: Double
        let html: String
    }

    static let builtInTemplates: [Template] = [
        Template(
            id: "glass-title",
            name: "玻璃拟态片头标题卡",
            summary: "透明背景 + 磨砂卡片 + 动态光扫与弹性入场",
            defaultDuration: 3.0,
            html: """
            <!doctype html>
            <html><head><meta charset="utf-8"><style>
              * { box-sizing: border-box; margin: 0; padding: 0; }
              html, body { width: 100%; height: 100%; background: transparent; overflow: hidden;
                display: flex; align-items: center; justify-content: center;
                font-family: -apple-system, "PingFang SC", sans-serif; }
              #card {
                position: relative; padding: 40px 68px; border-radius: 26px;
                background: rgba(15, 18, 28, 0.78);
                border: 1.5px solid rgba(255, 255, 255, 0.22);
                box-shadow: 0 24px 64px rgba(0,0,0,0.45);
                text-align: center; overflow: hidden;
              }
              #accent { height: 5px; width: 96px; margin: 0 auto 20px; border-radius: 3px;
                background: linear-gradient(90deg, #f59e0b, #fb7185); }
              h1 { color: #fff; font-size: 56px; font-weight: 700; letter-spacing: 1px; }
              p { color: rgba(226, 232, 240, 0.88); font-size: 26px; margin-top: 12px; }
              #sheen {
                position: absolute; top: 0; left: -60%; width: 40%; height: 100%;
                background: linear-gradient(120deg, transparent, rgba(255,255,255,0.22), transparent);
                transform: skewX(-20deg);
              }
            </style></head>
            <body>
              <div id="card">
                <div id="sheen"></div>
                <div id="accent"></div>
                <h1>WinureChatCut</h1>
                <p>原生 HTML 透明动效轨道</p>
              </div>
              <script>
                window.renderFrame = function(frame, time, duration, p) {
                  const enter = Math.min(1, time / 0.45);
                  const exit = Math.min(1, Math.max(0, (duration - time) / 0.40));
                  const ease = 1 - Math.pow(1 - enter, 3);
                  const alpha = Math.min(ease, exit);
                  const card = document.getElementById('card');
                  card.style.opacity = alpha.toFixed(3);
                  card.style.transform = `translateY(${((1 - ease) * 36).toFixed(1)}px) scale(${(0.92 + 0.08 * ease).toFixed(4)})`;
                  const sheen = document.getElementById('sheen');
                  sheen.style.left = `${(-60 + p * 220).toFixed(1)}%`;
                };
              </script>
            </body></html>
            """
        ),
        Template(
            id: "cyber-metric",
            name: "赛博数据增长看板",
            summary: "Canvas/CSS 实时数字滚动 + 发光进度条",
            defaultDuration: 3.5,
            html: """
            <!doctype html>
            <html><head><meta charset="utf-8"><style>
              * { box-sizing: border-box; margin: 0; padding: 0; }
              html, body { width: 100%; height: 100%; background: transparent; overflow: hidden;
                display: flex; align-items: flex-end; justify-content: flex-start; padding: 72px;
                font-family: -apple-system, "PingFang SC", monospace; }
              #box {
                width: 460px; padding: 26px 30px; border-radius: 20px;
                background: rgba(9, 13, 24, 0.84);
                border: 1.5px solid rgba(56, 189, 248, 0.45);
                box-shadow: 0 18px 48px rgba(0,0,0,0.45);
              }
              .label { color: #38bdf8; font-size: 20px; font-weight: 600; letter-spacing: 1px; }
              .num { color: #fff; font-size: 62px; font-weight: 800; margin: 6px 0 14px; }
              .track { height: 12px; border-radius: 6px; background: rgba(255,255,255,0.12); overflow: hidden; }
              #fill { height: 100%; width: 0%; border-radius: 6px;
                background: linear-gradient(90deg, #38bdf8, #818cf8, #f472b6); }
            </style></head>
            <body>
              <div id="box">
                <div class="label">性能提升 / SPEEDUP</div>
                <div class="num" id="val">0%</div>
                <div class="track"><div id="fill"></div></div>
              </div>
              <script>
                window.renderFrame = function(frame, time, duration, p) {
                  const enter = Math.min(1, time / 0.35);
                  const exit = Math.min(1, Math.max(0, (duration - time) / 0.35));
                  const ease = 1 - Math.pow(1 - enter, 3);
                  const box = document.getElementById('box');
                  box.style.opacity = Math.min(ease, exit).toFixed(3);
                  box.style.transform = `translateX(${((1 - ease) * -42).toFixed(1)}px)`;
                  const grow = 1 - Math.pow(1 - Math.min(1, time / Math.max(0.5, duration * 0.65)), 3);
                  const pct = Math.round(grow * 320);
                  document.getElementById('val').textContent = '+' + pct + '%';
                  document.getElementById('fill').style.width = (grow * 100).toFixed(1) + '%';
                };
              </script>
            </body></html>
            """
        ),
        Template(
            id: "audio-spectrum",
            name: "播客动态声波频谱",
            summary: "Canvas 律动频谱条，适合叠放在播客或音乐画面底部",
            defaultDuration: 4.0,
            html: """
            <!doctype html>
            <html><head><meta charset="utf-8"><style>
              html, body { margin: 0; width: 100%; height: 100%; background: transparent; overflow: hidden; }
              canvas { width: 100%; height: 100%; display: block; }
            </style></head>
            <body>
              <canvas id="c"></canvas>
              <script>
                window.renderFrame = function(frame, time, duration, p, w, h) {
                  const c = document.getElementById('c');
                  if (c.width !== w || c.height !== h) { c.width = w; c.height = h; }
                  const ctx = c.getContext('2d');
                  ctx.clearRect(0, 0, w, h);
                  const bars = 42, pad = w * 0.14, span = w - pad * 2;
                  const step = span / bars, barW = step * 0.56, baseY = h * 0.88;
                  const fade = Math.min(1, time / 0.3, Math.max(0, (duration - time) / 0.3));
                  ctx.globalAlpha = fade;
                  for (let i = 0; i < bars; i++) {
                    const wave = 0.5 + 0.5 * Math.sin(time * 7.5 + i * 0.45) * Math.cos(time * 3.2 - i * 0.21);
                    const bh = Math.max(12, wave * h * 0.22);
                    const x = pad + i * step;
                    const grad = ctx.createLinearGradient(x, baseY - bh, x, baseY);
                    grad.addColorStop(0, '#fbbf24');
                    grad.addColorStop(1, '#f97316');
                    ctx.fillStyle = grad;
                    ctx.beginPath();
                    ctx.roundRect(x, baseY - bh, barW, bh, barW / 2);
                    ctx.fill();
                  }
                };
              </script>
            </body></html>
            """
        ),
        Template(
            id: "callout-badge",
            name: "重点提示弹出徽章",
            summary: "右上角高亮强调标签，适合教程/产品演示",
            defaultDuration: 2.8,
            html: """
            <!doctype html>
            <html><head><meta charset="utf-8"><style>
              * { box-sizing: border-box; margin: 0; padding: 0; }
              html, body { width: 100%; height: 100%; background: transparent; overflow: hidden;
                display: flex; align-items: flex-start; justify-content: flex-end; padding: 64px;
                font-family: -apple-system, "PingFang SC", sans-serif; }
              #pill {
                display: inline-flex; align-items: center; gap: 14px;
                padding: 18px 32px; border-radius: 999px;
                background: linear-gradient(135deg, #f59e0b, #ef4444);
                color: #fff; font-size: 32px; font-weight: 700;
                box-shadow: 0 14px 36px rgba(239, 68, 68, 0.38);
              }
              .dot { width: 14px; height: 14px; border-radius: 50%; background: #fff; }
            </style></head>
            <body>
              <div id="pill"><span class="dot"></span><span>核心亮点 · 零门槛</span></div>
              <script>
                window.renderFrame = function(frame, time, duration) {
                  const enter = Math.min(1, time / 0.28);
                  const exit = Math.min(1, Math.max(0, (duration - time) / 0.28));
                  const pop = enter < 1 ? 1 + Math.sin(enter * Math.PI) * 0.14 : 1;
                  const el = document.getElementById('pill');
                  el.style.opacity = Math.min(enter, exit).toFixed(3);
                  el.style.transform = `scale(${(0.75 + 0.25 * enter) * pop})`;
                };
              </script>
            </body></html>
            """
        )
    ]

    static func renderToClip(html: String, title: String = "HTML 动效", duration: Double = 3.0,
                             width: Int = 1280, height: Int = 720, fps: Int = 30,
                             baseURL: URL? = nil, mediaRoot: URL? = nil,
                             onProgress: ((Double) -> Void)? = nil) async throws -> Clip {
        let clampedDuration = min(20.0, max(0.3, duration))
        let clampedFPS = [24, 25, 30, 60].contains(fps) ? fps : 30
        let evenW = max(160, min(1920, width - (width % 2)))
        let evenH = max(160, min(1920, height - (height % 2)))
        let totalFrames = max(1, Int((clampedDuration * Double(clampedFPS)).rounded()))

        // 1. Configure transparent offscreen WKWebView
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        let webView = WKWebView(frame: CGRect(x: 0, y: 0, width: evenW, height: evenH), configuration: config)
        webView.setValue(false, forKey: "drawsBackground")

        let navDelegate = NavigationWaiter()
        webView.navigationDelegate = navDelegate
        try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
            navDelegate.continuation = cont
            webView.loadHTMLString(html, baseURL: baseURL)
        }
        // Allow initial layout & fonts to settle
        try await Task.sleep(for: .milliseconds(80))

        // 2. Prepare ProRes 4444 + Alpha AVAssetWriter
        let files = FileManager.default
        let support = try mediaRoot ?? StoragePaths.root()
        let dir = support.appendingPathComponent("HTML Motion", isDirectory: true)
        try files.createDirectory(at: dir, withIntermediateDirectories: true)
        let destination = dir.appendingPathComponent("html-\(UUID().uuidString.prefix(8)).mov")

        let writer = try AVAssetWriter(outputURL: destination, fileType: .mov)
        let video = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.proRes4444,
            AVVideoWidthKey: evenW,
            AVVideoHeightKey: evenH
        ])
        let adapter = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: video, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
            kCVPixelBufferWidthKey as String: evenW,
            kCVPixelBufferHeightKey as String: evenH,
            kCVPixelBufferCGImageCompatibilityKey as String: true,
            kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
        ])

        var finished = false
        defer {
            webView.navigationDelegate = nil
            if !finished {
                if writer.status == .writing { writer.cancelWriting() }
                try? files.removeItem(at: destination)
            }
        }
        guard writer.canAdd(video) else { throw EditError.cannotExport }
        writer.add(video)
        guard writer.startWriting() else { throw writer.error ?? EditError.cannotExport }
        writer.startSession(atSourceTime: .zero)
        guard let pool = adapter.pixelBufferPool,
              let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else {
            throw EditError.cannotExport
        }

        let snapConfig = WKSnapshotConfiguration()
        snapConfig.rect = CGRect(x: 0, y: 0, width: evenW, height: evenH)
        snapConfig.snapshotWidth = NSNumber(value: evenW)

        // 3. Drive frame callback & capture alpha-transparent frames
        for frameIdx in 0..<totalFrames {
            try Task.checkCancellation()
            let t = Double(frameIdx) / Double(clampedFPS)
            let progress = totalFrames > 1 ? Double(frameIdx) / Double(totalFrames - 1) : 1.0
            let js = "if (typeof window.renderFrame === 'function') { window.renderFrame(\(frameIdx), \(t), \(clampedDuration), \(progress), \(evenW), \(evenH)); } true;"
            _ = try? await webView.evaluateJavaScript(js)

            let image = try await webView.takeSnapshot(configuration: snapConfig)
            guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
                throw EditError.cannotExport
            }

            var pixelBuffer: CVPixelBuffer?
            guard CVPixelBufferPoolCreatePixelBuffer(nil, pool, &pixelBuffer) == kCVReturnSuccess,
                  let buffer = pixelBuffer else {
                throw EditError.cannotExport
            }
            CVPixelBufferLockBaseAddress(buffer, [])
            if let ctx = CGContext(
                data: CVPixelBufferGetBaseAddress(buffer),
                width: evenW, height: evenH, bitsPerComponent: 8,
                bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue
            ) {
                let bounds = CGRect(x: 0, y: 0, width: evenW, height: evenH)
                ctx.clear(bounds)
                ctx.draw(cgImage, in: bounds)
            }
            CVPixelBufferUnlockBaseAddress(buffer, [])

            while !video.isReadyForMoreMediaData {
                guard writer.status == .writing else { throw writer.error ?? EditError.cannotExport }
                try await Task.sleep(for: .milliseconds(4))
            }
            let pts = CMTime(value: Int64(frameIdx), timescale: CMTimeScale(clampedFPS))
            guard adapter.append(buffer, withPresentationTime: pts) else {
                throw writer.error ?? EditError.cannotExport
            }
            onProgress?(Double(frameIdx + 1) / Double(totalFrames))
        }

        writer.endSession(atSourceTime: CMTime(value: Int64(totalFrames), timescale: CMTimeScale(clampedFPS)))
        video.markAsFinished()
        await writer.finishWriting()
        guard writer.status == .completed else { throw writer.error ?? EditError.cannotExport }

        var clip = try await Timeline.inspect(destination)
        clip.title = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "HTML 动效" : title
        clip.lane = 2
        finished = true
        return clip
    }

    private final class NavigationWaiter: NSObject, WKNavigationDelegate {
        var continuation: CheckedContinuation<Void, Error>?

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            continuation?.resume()
            continuation = nil
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            continuation?.resume(throwing: error)
            continuation = nil
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            continuation?.resume(throwing: error)
            continuation = nil
        }
    }
}
