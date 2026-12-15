import type { ProxyPlaybackMode, RenderProjectModel } from "./models.js";
import type { RenderTrackModel, RenderAudioTransitionItemModel, RenderPixelTransitionItemModel } from "./items.js";
import type { RenderAudioEffectItemModel } from "./effects.js";
import type { ListPropertyValue } from "./assets.js";
import type { KeyframeTrack } from "./animation.js";
import type { Frame, JsonValue, Microseconds } from "./primitives.js";
import { MotionGraphicAttributeOverrides } from "./motion-graphics-schema.js";
import type { RenderCaptionCard, RenderCaptionModel, RenderCaptionTrack, TimelineCaptionTextStyleSegment } from "./captions.js";
import type { PixelEffectElementOverrides, RenderPixelEffectItemModel } from "./effects.js";
import type { AudioDucking } from "./items.js";
export type TimelinePropertyNamespace = "audioEffect.props" | "audioTransition.props" | "pixelEffect.props" | "motionGraphic.props" | "presentation" | "text.props" | "solid.props" | "colorGrade" | "appearance" | "pixelTransition.props";
export type RenderItemPropertiesSetOperation = {
    itemId: string;
    namespace: TimelinePropertyNamespace;
    /** Replaces normalized source bindings alongside pixelEffect.props. */
    resolvedCapabilities?: RenderPixelEffectItemModel["resolvedCapabilities"];
    set?: Record<string, JsonValue | undefined>;
    type: "item.properties.set";
    unset?: string[];
};
export type RenderPixelEffectsMaskEditingSetOperation = {
    ownerId: string;
    projectId: string;
    state: {
        bypass: boolean;
    } | null;
    type: "pixelEffects.maskEditing.set";
};
export type RenderPixelEffectElementOverridesSetOperation = {
    elementOverrides: PixelEffectElementOverrides | null;
    itemId: string;
    type: "pixelEffect.elementOverrides.set";
};
export type RenderMotionGraphicAttributeOverridesSetOperation = {
    attributeOverrides: MotionGraphicAttributeOverrides | null;
    itemId: string;
    type: "motionGraphic.attributeOverrides.set";
};
export type RenderPixelEffectTextEditingSetOperation = {
    itemId: string;
    state: RenderMotionGraphicTextEditingSetOperation["state"];
    type: "pixelEffect.textEditing.set";
};
export type RenderMotionGraphicPreviewOverridesSetOperation = Omit<RenderMotionGraphicAttributeOverridesSetOperation, "type"> & {
    type: "motionGraphic.previewOverrides.set";
};
export type RenderMotionGraphicTextEditingSetOperation = {
    itemId: string;
    state: {
        address: string;
        selectionEnd: number;
        selectionStart: number;
        sourceVersion: string;
    } | null;
    type: "motionGraphic.textEditing.set";
};
export declare const RENDER_ASSET_COLLECTIONS: readonly ["audioAssets", "audioEffectAssets", "audioTransitionAssets", "captionsAssets", "gifAssets", "imageAssets", "lutAssets", "motionGraphicAssets", "pixelEffectAssets", "pixelTransitionAssets", "svgAssets", "videoAssets"];
export type RenderAssetDefinition = RenderProjectModel[(typeof RENDER_ASSET_COLLECTIONS)[number]][number];
export type RenderAssetRemoveOperation = {
    assetId: string;
    type: "asset.remove";
};
type RenderAssetUpdateFields<T = RenderAssetDefinition> = T extends unknown ? Partial<Omit<T, "id" | "type">> : never;
export type RenderAssetUpdateOperation = {
    assetId: string;
    assetType: RenderAssetDefinition["type"];
    set: RenderAssetUpdateFields;
    type: "asset.update";
    unset?: string[];
};
export type RenderAssetInsertOperation = {
    asset: RenderAssetDefinition;
    type: "asset.insert";
};
export declare const RENDER_ITEM_COLLECTIONS: readonly ["audioItems", "captionsItems", "gifItems", "imageItems", "motionGraphicItems", "solidItems", "svgItems", "textItems", "videoItems"];
export type RenderItemDefinition = import("./models.js").RenderTimelineAssetModel[(typeof RENDER_ITEM_COLLECTIONS)[number]][number];
type RenderItemUpdateFields<T = RenderItemDefinition> = T extends unknown ? Partial<Omit<T, "id" | "type" | "enabled">> : never;
export type RenderItemMutationOperation = {
    item: RenderItemDefinition;
    type: "item.insert";
} | {
    itemId: string;
    type: "item.remove";
} | {
    itemId: string;
    itemType: RenderItemDefinition["type"];
    set: RenderItemUpdateFields;
    type: "item.update";
    unset?: string[];
};
export type RenderTimelineDurationSetOperation = {
    durationFrames: Frame;
    type: "timeline.duration.set";
};
export type RenderAudioEffectMutationOperation = {
    effect: RenderAudioEffectItemModel;
    type: "audioEffect.insert";
} | {
    itemId: string;
    type: "audioEffect.remove";
} | {
    itemId: string;
    set: Partial<Omit<RenderAudioEffectItemModel, "id" | "type">>;
    type: "audioEffect.update";
    unset?: (keyof Omit<RenderAudioEffectItemModel, "id" | "type">)[];
};
export type RenderAudioTransitionMutationOperation = {
    transition: RenderAudioTransitionItemModel;
    type: "audioTransition.insert";
} | {
    itemId: string;
    type: "audioTransition.remove";
} | {
    itemId: string;
    set: Partial<Omit<RenderAudioTransitionItemModel, "id" | "type">>;
    type: "audioTransition.update";
    unset?: (keyof Omit<RenderAudioTransitionItemModel, "id" | "type">)[];
};
export type RenderPixelTransitionMutationOperation = {
    transition: RenderPixelTransitionItemModel;
    type: "pixelTransition.insert";
} | {
    itemId: string;
    type: "pixelTransition.remove";
};
export type RenderPixelEffectMutationOperation = {
    effect: RenderPixelEffectItemModel;
    type: "pixelEffect.insert";
} | {
    itemId: string;
    type: "pixelEffect.remove";
} | {
    itemId: string;
    set: Partial<Omit<RenderPixelEffectItemModel, "id" | "type" | "enabled" | "propertyOverrides" | "elementOverrides">>;
    type: "pixelEffect.update";
    unset?: ("animation" | "mask" | "resolvedCapabilities" | "capabilities")[];
};
export type RenderPixelTransitionUpdateOperation = {
    itemId: string;
    set: Partial<{
        animation: RenderPixelTransitionItemModel["animation"];
        assetId: string;
        durationFrames: Frame;
        incomingItemId: string;
        outgoingItemId: string;
        propertyOverrides: RenderPixelTransitionItemModel["propertyOverrides"];
        trackId: string;
    }>;
    type: "pixelTransition.update";
    unset?: "animation"[];
};
export type RenderTrackMutationOperation = {
    track: RenderTrackModel;
    type: "track.insert";
} | {
    trackId: string;
    type: "track.remove";
};
export type RenderTrackPropertiesSetOperation = {
    set: {
        /** Whole-object replacement; null disables ducking for the track. */
        audioDucking?: AudioDucking | null;
        hidden?: boolean;
        locked?: boolean;
        muted?: boolean;
        order?: number;
    };
    trackId: string;
    type: "track.properties.set";
};
export type RenderCaptionsEditingSetOperation = {
    itemId: string;
    state: {
        card: RenderCaptionCard;
        cardId: string;
        selectionEnd: number;
        selectionStart: number;
        text: string;
        textStyleSegments?: TimelineCaptionTextStyleSegment[];
        trackId: string;
    } | null;
    type: "captions.editing.set";
};
export type RenderCaptionsCardPropertiesSetOperation = {
    cardId: string;
    itemId: string;
    set?: Record<string, JsonValue | undefined>;
    trackId: string;
    type: "captions.card.properties.set";
    unset?: string[];
};
export type RenderCaptionsCardTimingSetOperation = {
    cardId: string;
    end: Microseconds;
    itemId: string;
    start: Microseconds;
    trackId: string;
    type: "captions.card.timing.set";
};
export type RenderClipTimingSetOperation = {
    items: {
        durationFrames: Frame;
        itemId: string;
        sourceIn: Microseconds;
        startFrame: Frame;
    }[];
    timelineDurationFrames: Frame;
    type: "clip.timing.set";
};
export type RenderCaptionsItemPropertiesSetOperation = {
    itemId: string;
    set?: Record<string, JsonValue | undefined>;
    type: "captions.item.properties.set";
    unset?: string[];
};
export type RenderCaptionsTrackPropertiesSetOperation = {
    itemId: string;
    set?: Record<string, JsonValue | undefined>;
    trackId: string;
    type: "captions.track.properties.set";
    unset?: string[];
};
export type CaptionCardSplice = {
    cards: RenderCaptionCard[];
    deleteCount: number;
    index: number;
};
export type RenderCaptionsModelPatchOperation = {
    itemId: string;
    /** Final track order, including additions and removals. */
    order?: string[];
    tracks: {
        fields?: Omit<RenderCaptionTrack, "id" | "cards">;
        /** Disjoint splices in ascending order, addressed to the accepted track. */
        splices: CaptionCardSplice[];
        trackId: string;
    }[];
    type: "captions.model.patch";
};
export type RenderCaptionsModelSetOperation = {
    itemId: string;
    model: RenderCaptionModel | null;
    type: "captions.model.set";
};
export type RenderTextEditingSetOperation = {
    itemId: string;
    state: {
        selectionEnd: number;
        selectionStart: number;
        text: string;
    } | null;
    type: "text.editing.set";
};
export type RenderAnimationTrackSetOperation = {
    itemId: string;
    path: string;
    track: KeyframeTrack | null;
    type: "animation.track.set";
};
export type RenderEditingStateOperation = RenderCaptionsEditingSetOperation | RenderTextEditingSetOperation | RenderPixelEffectsMaskEditingSetOperation | RenderPixelEffectTextEditingSetOperation | RenderMotionGraphicPreviewOverridesSetOperation | RenderMotionGraphicTextEditingSetOperation;
export declare function isRenderEditingStateOperation(operation: RenderOperation): operation is RenderEditingStateOperation;
export type RenderProxyPlaybackModeSetOperation = {
    mode: ProxyPlaybackMode;
    type: "project.proxyPlaybackMode.set";
};
export type RenderOperation = RenderEditingStateOperation | RenderAnimationTrackSetOperation | RenderCaptionsCardPropertiesSetOperation | RenderCaptionsCardTimingSetOperation | RenderClipTimingSetOperation | RenderCaptionsItemPropertiesSetOperation | RenderCaptionsModelSetOperation | RenderCaptionsModelPatchOperation | RenderCaptionsTrackPropertiesSetOperation | RenderItemPropertiesSetOperation | RenderPixelEffectElementOverridesSetOperation | RenderMotionGraphicAttributeOverridesSetOperation | RenderTrackPropertiesSetOperation | RenderPixelTransitionUpdateOperation | RenderPixelEffectMutationOperation | RenderAssetInsertOperation | RenderAssetUpdateOperation | RenderAssetRemoveOperation | RenderProxyPlaybackModeSetOperation | RenderTrackMutationOperation | RenderItemMutationOperation | RenderTimelineDurationSetOperation | RenderAudioEffectMutationOperation | RenderAudioTransitionMutationOperation | RenderPixelTransitionMutationOperation;
export type RenderOperationRequest = {
    compositionHeight?: number;
    compositionWidth?: number;
    /** Authored Project revision from which a transient preview was derived. */
    expectedProjectRevision?: number;
    operations?: RenderOperation[];
    timelineId: string;
    watermark: number;
};
export type PropertyPath = readonly ({
    property: string;
} | {
    elementId: string;
})[];
export type PropertyOperation = {
    operation: "set";
    path: PropertyPath;
    value: JsonValue;
} | {
    operation: "unset";
    path: PropertyPath;
} | {
    beforeId: string | null;
    element: ListPropertyValue;
    operation: "list.insert";
    path: PropertyPath;
} | {
    elementId: string;
    operation: "list.remove";
    path: PropertyPath;
} | {
    beforeId: string | null;
    elementId: string;
    operation: "list.move";
    path: PropertyPath;
};
export type PropertyEdit = {
    changes: readonly PropertyOperation[];
    namespace: "properties";
    target: {
        id: string;
        kind: "motionGraphic" | "pixelEffect" | "pixelTransition" | "audioEffect" | "audioTransition";
    };
};
export {};
