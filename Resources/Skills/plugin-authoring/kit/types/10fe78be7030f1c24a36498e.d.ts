import type { ProcessingOperationEvent } from "./processing-command.js";
import type { RenderProjectModel } from "./models.js";
import type { ScopedTaskCommand } from "./task-command.js";
import type { Frame, Microseconds, FluxError } from "./primitives.js";
/**
 * Whether a native export session ran. Failure detail belongs in error.code;
 * the native side maps its internal ExportSessionStatus to this outcome.
 */
export type ExportSessionStatus = "completed" | "failed" | "not_started";
export type FrameSequenceExportResult = {
    durationFrames?: number;
    exportedFrames: number;
    frameRate?: {
        denominator: number;
        numerator: number;
    };
    ok: true;
    outputDir: string;
    outputType: "png_sequence";
    queuedFrames: number;
    status: ExportSessionStatus;
    timedOut: boolean;
} | {
    durationFrames?: number;
    error: FluxError;
    exportedFrames: number;
    frameRate?: {
        denominator: number;
        numerator: number;
    };
    ok: false;
    outputDir?: string;
    outputType: "png_sequence";
    queuedFrames: number;
    status?: ExportSessionStatus;
    timedOut: boolean;
};
export type FrameCaptureOptions = {
    filePrefix?: string;
    frames: number[];
    outputDir: string;
};
export type ColorSampleOptions = {
    frame: number;
    /** Normalized composition coordinates, excluding Viewer padding. */
    point: {
        x: number;
        y: number;
    };
    target: {
        correctionId: string;
        id: string;
        kind: "item-color";
    } | {
        id: string;
        kind: "effect-input";
    };
};
export type ColorSampleResult = {
    hueDegrees: number | null;
    neutral: boolean;
    ok: true;
    /** Straight encoded Rec.709 RGB entering Color selection. */
    rgba: [number, number, number, number];
    weights: [number, number, number, number, number, number, number, number];
} | {
    error: FluxError;
    ok: false;
};
export type FrameCaptureResult = {
    capturedFrames: number;
    durationFrames: Frame;
    frameRate: {
        denominator: number;
        numerator: number;
    };
    frames: Array<{
        frame: number;
        path: string;
        timestamp: Microseconds;
    }>;
    ok: true;
    outputDir: string;
    outputType: "png_frames";
    revision: number;
    status: CaptureStatus;
    timedOut: boolean;
} | {
    capturedFrames: number;
    durationFrames?: number;
    error: FluxError;
    frameRate?: {
        denominator: number;
        numerator: number;
    };
    frames: Array<{
        frame: number;
        path: string;
        timestamp: Microseconds;
    }>;
    ok: false;
    outputDir: string;
    outputType: "png_frames";
    revision?: number;
    status: CaptureStatus;
    timedOut: boolean;
};
export type VideoExportFormat = "mov_prores_4444" | "mp4_h264" | "mp4_rec2100_hlg";
export { supportsLinuxVideoFormat } from "../export/linux-video-formats.js";
export type VideoBitrateMode = "lower" | "recommended" | "higher" | "custom";
export type VideoExportOptions = {
    /** Allow exporting offline video clips from their proxy when explicitly confirmed. */
    allowProxyFallback?: boolean;
    /** Output channel count. The native default is stereo. */
    audioChannels?: number;
    endFrameExclusive?: number;
    format?: VideoExportFormat;
    height?: number;
    outputFile: string;
    startFrame?: number;
    /** Target bits per second, required only for custom mode (100,000–1,000,000,000). */
    videoBitrate?: number;
    videoBitrateMode?: VideoBitrateMode;
    width?: number;
    writeAudioTrack: boolean;
};
export type GraphicsSupportResult = {
    supported: true;
} | {
    error: FluxError;
    supported: false;
};
export type ExportFileInfo = {
    deviceId?: string;
    errorMessage?: string;
    errorNumber?: number;
    fileId?: string;
    kind: "file" | "directory" | "symlink" | "other" | "missing" | "unreadable";
    sizeBytes?: number;
};
export type ExportOutputInfo = {
    afterFinalize?: ExportFileInfo;
    afterReplaceTarget?: ExportFileInfo;
    audioAppendFailures?: number;
    audioFramesAppended?: number;
    audioMarkedFinished?: boolean;
    beforeFinalize?: ExportFileInfo;
    beforeReplaceSource?: ExportFileInfo;
    beforeReplaceTarget?: ExportFileInfo;
    expectedInputCount?: number;
    finalizationDurationMs?: number;
    finishToFinalizationStartMs?: number;
    lastAppendErrorCode?: number;
    lastAppendErrorDomain?: string;
    lastAppendErrorMessage?: string;
    markedInputCount?: number;
    replaceError?: string;
    replaceSucceeded?: boolean;
    videoAppendFailures?: number;
    videoFramesAppended?: number;
    videoMarkedFinished?: boolean;
    writer: string;
    writerError?: string;
    writerErrorCode?: number;
    writerErrorDomain?: string;
    writerStatus?: number;
    writerStatusName?: string;
};
export type VideoExportResult = {
    audioCodec: "aac" | "none" | "pcm_s16le";
    channels?: number;
    colorSpace: "bt709" | "rec2100_hlg";
    exportedFrames: number;
    format: VideoExportFormat;
    frameRate: number;
    hasAlpha: boolean;
    height: number;
    ok: true;
    outputFile: string;
    outputFileInfo?: ExportOutputInfo;
    outputType: "mov" | "mp4";
    pixelFormat: "yuva444p12le" | "yuv420p" | "yuv420p10le";
    queuedFrames: number;
    status: ExportSessionStatus;
    timedOut: boolean;
    videoCodec: "h264" | "hevc" | "prores";
    videoProfile: "4444" | "high" | "main10";
    width: number;
} | {
    audioCodec?: "aac" | "none" | "pcm_s16le";
    channels?: number;
    colorSpace?: "bt709" | "rec2100_hlg";
    error: FluxError;
    exportedFrames: number;
    format: VideoExportFormat;
    frameRate?: number;
    hasAlpha?: boolean;
    height?: number;
    ok: false;
    outputFile?: string;
    outputFileInfo?: ExportOutputInfo;
    outputType: "mov" | "mp4";
    pixelFormat?: "yuva444p12le" | "yuv420p" | "yuv420p10le";
    queuedFrames: number;
    status?: ExportSessionStatus;
    timedOut: boolean;
    videoCodec?: "h264" | "hevc" | "prores";
    videoProfile?: "4444" | "high" | "main10";
    width?: number;
};
export type AudioExportFormat = "aac" | "flac" | "mp3" | "wav";
/** Channel counts available when the selected writer format is supported. */
export declare function getExportAudioChannelCounts(format: AudioExportFormat | VideoExportFormat, platform: string, _arch?: string): readonly number[];
export type AudioExportOptions = {
    audioBitrate?: number;
    /** Output channel count. Defaults to stereo. WAV counts above two use discrete slots. */
    audioChannels?: number;
    endFrameExclusive?: number;
    format: AudioExportFormat;
    outputFile: string;
    startFrame?: number;
};
export type ExportOperation = "queued" | "preparing" | "initializing" | "exporting" | "finalizing" | "releasing";
export type ExportInputWait = "none" | "source" | "render-result" | "output";
export type ExportEncoderState = {
    flushCompleted?: boolean;
    /** Buffered encoders only; omitted for synchronous image encoding. */
    flushRequested?: boolean;
    operation: "idle" | "encode" | "flush";
    /** Present when the encoder separately reports asynchronous input ownership release. */
    pendingInputReleases?: number;
    /** Buffered encoders only: submitted inputs that have not produced encoded output. */
    pendingInputs?: number;
};
/** Current owner-reported export state, delivered independently of progress counters. */
export type ExportState = {
    encoders: {
        audio?: ExportEncoderState;
        pixel?: ExportEncoderState;
    };
    file?: {
        operation: "idle" | "write" | "flush" | "publish";
    };
    inputs: {
        audio?: {
            /** Input production terminated, including errors; does not certify natural EOS. */
            ended: boolean;
            /** Sample frames per channel, not interleaved scalar samples. */
            submittedSamples: number;
            waitingFor: ExportInputWait;
        };
        pixel?: {
            ended: boolean;
            submittedFrames: number;
            waitingFor: ExportInputWait;
        };
    };
    muxer?: {
        operation: "idle" | "write-packet" | "write-trailer";
    };
    operation: ExportOperation;
    progressRevision: number;
    reason: "state-change" | "stalled" | "finished";
    timing: {
        elapsedMs: number;
        inactiveMs: number;
        /** UNIX wall-clock milliseconds; elapsed and inactive durations use a monotonic clock. */
        observedAtMs: number;
    };
};
export type ExportProgressEvent = {
    /** Encoded output accepted by the writer, not necessarily written to disk. */
    encodedFrames?: number;
    exportedFrames: number;
    /** Advances only when native input samples or encoded output advance. */
    progressRevision?: number;
    /** Picture frames submitted to the writer, independent of encoder delay. */
    renderedFrames?: number;
    slowExport: boolean;
    status: "exporting" | "finalizing";
    totalFrames: number;
};
export type AudioExportResult = {
    audioBitrate: number;
    audioCodec: "aac";
    channels: number;
    exportedFrames: number;
    format: "aac";
    ok: true;
    outputFile: string;
    outputFileInfo?: ExportOutputInfo;
    outputType: "m4a";
    sampleRate: number;
    status: ExportSessionStatus;
    timedOut: boolean;
} | {
    audioBitrate?: number;
    audioCodec?: "aac";
    channels?: number;
    error: FluxError;
    exportedFrames: number;
    format: "aac";
    ok: false;
    outputFile?: string;
    outputFileInfo?: ExportOutputInfo;
    outputType: "m4a";
    sampleRate?: number;
    status?: ExportSessionStatus;
    timedOut: boolean;
} | {
    audioCodec: "flac";
    channels: number;
    exportedFrames: number;
    format: "flac";
    ok: true;
    outputFile: string;
    outputFileInfo?: ExportOutputInfo;
    outputType: "flac";
    sampleRate: number;
    status: ExportSessionStatus;
    timedOut: boolean;
} | {
    audioCodec?: "flac";
    channels?: number;
    error: FluxError;
    exportedFrames: number;
    format: "flac";
    ok: false;
    outputFile?: string;
    outputFileInfo?: ExportOutputInfo;
    outputType: "flac";
    sampleRate?: number;
    status?: ExportSessionStatus;
    timedOut: boolean;
} | {
    audioBitrate: number;
    audioCodec: "mp3";
    channels: number;
    exportedFrames: number;
    format: "mp3";
    ok: true;
    outputFile: string;
    outputFileInfo?: ExportOutputInfo;
    outputType: "mp3";
    sampleRate: number;
    status: ExportSessionStatus;
    timedOut: boolean;
} | {
    audioBitrate?: number;
    audioCodec?: "mp3";
    channels?: number;
    error: FluxError;
    exportedFrames: number;
    format: "mp3";
    ok: false;
    outputFile?: string;
    outputFileInfo?: ExportOutputInfo;
    outputType: "mp3";
    sampleRate?: number;
    status?: ExportSessionStatus;
    timedOut: boolean;
} | {
    audioChannelLayout?: "discrete";
    audioCodec: "pcm_s16le";
    bitsPerSample: 16;
    channels: number;
    exportedFrames: number;
    format: "wav";
    ok: true;
    outputFile: string;
    outputFileInfo?: ExportOutputInfo;
    outputType: "wav";
    sampleRate: 48000;
    status: ExportSessionStatus;
    timedOut: boolean;
} | {
    audioCodec?: "pcm_s16le";
    bitsPerSample?: 16;
    channels?: number;
    error: FluxError;
    exportedFrames: number;
    format: "wav";
    ok: false;
    outputFile?: string;
    outputFileInfo?: ExportOutputInfo;
    outputType: "wav";
    sampleRate?: 48000;
    status?: ExportSessionStatus;
    timedOut: boolean;
};
export type CaptureCommand = {
    command: "create";
} | {
    command: "close";
    owner: string;
} | {
    command: "cancel";
    id: string;
    owner: string;
} | {
    command: "capture";
    id: string;
    model: RenderProjectModel;
    options: FrameCaptureOptions;
    owner: string;
};
export type ScopedCaptureCommand = ScopedTaskCommand<CaptureCommand>;
export type CaptureStatus = "ok" | "busy" | "invalid-request" | "pipeline-unavailable" | "decode-failed" | "capture-failed" | "preparation-failed" | "canceled" | "closed" | "timed-out";
export type ExportCommand = {
    command: "create";
} | {
    command: "close";
    owner: string;
} | {
    command: "cancel";
    id: string;
    owner: string;
} | {
    command: "video";
    id: string;
    model: RenderProjectModel;
    options: VideoExportOptions;
    owner: string;
} | {
    command: "audio";
    id: string;
    model: RenderProjectModel;
    options: AudioExportOptions;
    owner: string;
} | {
    command: "frame-sequence";
    id: string;
    model: RenderProjectModel;
    options: {
        outputDir: string;
    };
    owner: string;
};
export type ScopedExportCommand = ScopedTaskCommand<ExportCommand>;
export type ExportEvent = ProcessingOperationEvent | (ExportState & {
    kind: "state";
}) | (ExportProgressEvent & {
    exportDurationSeconds: number;
    kind: "progress";
    slowThresholdSeconds: number;
    timeoutThresholdSeconds: number;
});
