import type { Frame, Microseconds, Milliseconds, FluxError } from "./primitives.js";
import type { AudioEffectTargetModel } from "./effects.js";
export type PlaybackTimingSummary = {
    /** Non-cumulative buckets: <=1,2,4,8,16,33,66,125,250,500,1000ms, then overflow. */
    buckets: number[];
    canceled: number;
    maximumMs: Milliseconds;
    pending: number;
    samples: number;
    slowest: {
        capabilityId?: string;
        frameId?: number;
        itemId?: string;
        pending: boolean;
        sourceContentSha256?: string;
        sourceTimestamp?: Microseconds;
        timestamp?: Microseconds;
    };
    totalMs: Milliseconds;
};
/** Aggregated native output observations; submission is not display scanout. */
export type PlaybackQosWindow = {
    expectedFrameIntervalMs: Milliseconds;
    output: {
        attempts: number;
        backpressurePolls: number;
        durationMs: Milliseconds;
        emptyPolls: number;
        glitchMs: Milliseconds;
        jitterSumMs: Milliseconds;
        lateSkips: number;
        maximumSubmissionGapMs: Milliseconds;
        peakJitterMs: Milliseconds;
        presentationFailures: number;
        processingDeadlineSkips: number;
        processingMs: Milliseconds;
        processingPendingPolls: number;
        processingWaitMs: Milliseconds;
        samples: number;
        sourceGapFrames: number;
        sourceOverlapFrames: number;
        submissionStallMs: Milliseconds;
        surfaceAttachedPlayingMs?: Milliseconds;
        surfaceSamples?: number;
        systemGlitches: number;
        underrunMs: Milliseconds;
        underruns: number;
    };
    playbackId: number;
    playingMs: Milliseconds;
    sequence: number;
    startingMs: Milliseconds;
    stream: "audio" | "pixel";
    timestamp: Microseconds;
    timing?: {
        decoder?: Partial<Record<"demux" | "decode", PlaybackTimingSummary>>;
        frameQueues?: Partial<Record<"decoded" | "composed", PlaybackTimingSummary>>;
        pixelRenderer?: Partial<Record<"appearance" | "composition" | "effects" | "processingInputs", PlaybackTimingSummary>>;
        presenter?: Partial<Record<"feedbackInterval" | "submit", PlaybackTimingSummary>>;
        sourceReader?: Partial<Record<"dispatch" | "read", PlaybackTimingSummary>>;
    };
    watermark: number;
    windowMs: Milliseconds;
};
export type PlaybackSessionLoadResult = {
    accepted: true;
    presentationRequestId: number;
} | {
    accepted: false;
    error?: FluxError;
};
export type PlaybackCurrentFrameRefreshResult = {
    ok: true;
    status: "applied" | "deferred" | "no-current-frame";
} | {
    code: "playback-session-not-loaded" | "playback-session-unsupported" | "current-frame-refresh-rejected";
    ok: false;
};
export type PlaybackCommandAction = "seek_once" | "set_playback_rate" | "start_play" | "start_scrub" | "stop_play" | "stop_scrub" | "scrub_to";
type PlaybackCommandCompletionBase = {
    action: PlaybackCommandAction;
    sequence: number;
};
export type PlaybackCommandCompletion = PlaybackCommandCompletionBase & ({
    status: "applied" | "idempotent" | "superseded";
} | {
    error: {
        code: "closed" | "invalid-action-for-state" | "pipeline-failure" | "unsupported-rate";
        state: "idle" | "invalid" | "playing" | "scrubbing_after_idle" | "scrubbing_after_playing" | "starting";
    };
    status: "rejected";
});
export interface PlaybackPresentationCompletion {
    commandCompletion: PlaybackCommandCompletion;
    presentationRequestId: number;
}
export interface PlaybackSessionState {
    clockAdvancing: boolean;
    clockFrame: number;
    clockPositionFrames: number;
    commandCompletions: PlaybackCommandCompletion[];
    completedCommandSequence: number;
    durationFrames: Frame;
    frameRate: {
        denominator: number;
        numerator: number;
    };
    loaded: boolean;
    playbackRate: number;
    processingPending: boolean;
    rateCommandActive: boolean;
    reason?: string;
    requestedFrame: number;
    resumeAfterScrub: boolean;
    status: "error" | "idle" | "paused" | "playing" | "scrubbing" | "starting";
}
export interface PlaybackAudioLevels {
    inputPeakDbfs: Array<number | null>;
    peakDbfs: Array<number | null>;
    rmsDbfs: Array<number | null>;
}
export interface PlaybackAudioLevelsEvent {
    levels: PlaybackAudioLevels;
    timestamp: Microseconds;
}
export interface PlaybackAudioEffectObservationRequest {
    effectId: string;
    spectrum?: boolean;
}
export interface PlaybackAudioEffectObservation {
    duration: Microseconds;
    effectId: string;
    input: Pick<PlaybackAudioLevels, "peakDbfs" | "rmsDbfs"> | null;
    output: Pick<PlaybackAudioLevels, "peakDbfs" | "rmsDbfs"> | null;
    /** Output's source timeline time; differs for a delayed effect. */
    outputTimestamp: Microseconds | null;
    /** Compressor detector attenuation, signed dB, without make-up gain. */
    reductionDb: number | null;
    sampleRate: number;
    spectrum: {
        binWidthHz: number;
        fftSize: number;
        magnitudesDbfs: number[];
    } | null;
    status: "waiting" | "active" | "unavailable" | "error";
    target: AudioEffectTargetModel | null;
    /** Source timeline time of the measured input window. */
    timestamp: Microseconds | null;
}
export interface PlaybackCommandReceipt {
    accepted: boolean;
    error?: FluxError;
    presentationRequestId?: number;
    sequence: number;
}
export {};
