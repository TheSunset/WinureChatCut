import { z } from "zod/v4";
export declare const timelineGroupMemberSchema: z.ZodDiscriminatedUnion<[z.ZodObject<{
    id: z.ZodString;
    kind: z.ZodLiteral<"group">;
}, z.core.$strip>, z.ZodObject<{
    id: z.ZodString;
    kind: z.ZodLiteral<"item">;
}, z.core.$strip>], "kind">;
export declare const timelineRelationsSchema: z.ZodArray<z.ZodDiscriminatedUnion<[z.ZodObject<{
    id: z.ZodString;
    kind: z.ZodLiteral<"group">;
    members: z.ZodArray<z.ZodDiscriminatedUnion<[z.ZodObject<{
        id: z.ZodString;
        kind: z.ZodLiteral<"group">;
    }, z.core.$strip>, z.ZodObject<{
        id: z.ZodString;
        kind: z.ZodLiteral<"item">;
    }, z.core.$strip>], "kind">>;
}, z.core.$strip>, z.ZodObject<{
    id: z.ZodString;
    kind: z.ZodLiteral<"media-link">;
    itemIds: z.ZodArray<z.ZodString>;
}, z.core.$strip>, z.ZodObject<{
    childItemId: z.ZodString;
    childOffsetFrames: z.ZodPipe<z.ZodNumber, z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>;
    id: z.ZodString;
    kind: z.ZodLiteral<"connection">;
    parentItemId: z.ZodString;
    parentOffsetFrames: z.ZodPipe<z.ZodNumber, z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>;
}, z.core.$strip>], "kind">>;
export type TimelineGroupMember = z.infer<typeof timelineGroupMemberSchema>;
export type TimelineRelation = z.infer<typeof timelineRelationsSchema>[number];
export type TimelineGroupRecord = Extract<TimelineRelation, {
    kind: "group";
}>;
export type TimelineClipLinkRecord = Extract<TimelineRelation, {
    kind: "media-link";
}>;
export type TimelineConnectionRecord = Extract<TimelineRelation, {
    kind: "connection";
}>;
export declare const baseTimelineAssetSchema: z.ZodObject<{
    compositionHeight: z.ZodNumber;
    compositionWidth: z.ZodNumber;
    id: z.ZodString;
}, z.core.$strip>;
export type BaseTimelineAssetModel = z.infer<typeof baseTimelineAssetSchema>;
export declare const storedCaptionsItemSchema: z.ZodObject<{
    type: z.ZodLiteral<"captions">;
    composite: z.ZodOptional<z.ZodObject<{
        enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
        opacity: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        blendingMode: z.ZodCodec<z.ZodOptional<z.ZodEnum<{
            normal: "normal";
            color: "color";
            "color-burn": "color-burn";
            "color-dodge": "color-dodge";
            darken: "darken";
            difference: "difference";
            exclusion: "exclusion";
            "hard-light": "hard-light";
            hue: "hue";
            lighten: "lighten";
            luminosity: "luminosity";
            multiply: "multiply";
            overlay: "overlay";
            saturation: "saturation";
            screen: "screen";
            "soft-light": "soft-light";
        }>>, z.ZodEnum<{
            normal: "normal";
            color: "color";
            "color-burn": "color-burn";
            "color-dodge": "color-dodge";
            darken: "darken";
            difference: "difference";
            exclusion: "exclusion";
            "hard-light": "hard-light";
            hue: "hue";
            lighten: "lighten";
            luminosity: "luminosity";
            multiply: "multiply";
            overlay: "overlay";
            saturation: "saturation";
            screen: "screen";
            "soft-light": "soft-light";
        }>>;
        borderRadius: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
    }, z.core.$strict>>;
    id: z.ZodString;
    height: z.ZodNumber;
    width: z.ZodNumber;
    left: z.ZodNumber;
    top: z.ZodNumber;
    backgroundColor: z.ZodOptional<z.ZodString>;
    color: z.ZodOptional<z.ZodString>;
    direction: z.ZodOptional<z.ZodEnum<{
        auto: "auto";
        ltr: "ltr";
        rtl: "rtl";
    }>>;
    fontFamily: z.ZodOptional<z.ZodString>;
    fontSize: z.ZodOptional<z.ZodNumber>;
    fontStyle: z.ZodOptional<z.ZodUnion<readonly [z.ZodString, z.ZodObject<{
        italic: z.ZodOptional<z.ZodBoolean>;
        variant: z.ZodOptional<z.ZodString>;
        weight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
    }, z.core.$strip>]>>;
    fontWeight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
    letterSpacing: z.ZodOptional<z.ZodNumber>;
    lineHeight: z.ZodOptional<z.ZodNumber>;
    mask: z.ZodOptional<z.ZodObject<{
        enabled: z.ZodBoolean;
        transparency: z.ZodNumber;
        alphaProcessing: z.ZodEnum<{
            none: "none";
            premultiply: "premultiply";
            unpremultiply: "unpremultiply";
        }>;
        stroke: z.ZodObject<{
            style: z.ZodEnum<{
                none: "none";
                solid: "solid";
                dashed: "dashed";
            }>;
            color: z.ZodString;
            width: z.ZodNumber;
            placement: z.ZodNumber;
            dashLength: z.ZodNumber;
            dashGap: z.ZodNumber;
            dashOffset: z.ZodNumber;
        }, z.core.$strict>;
        animation: z.ZodOptional<z.ZodObject<{
            tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                timing: z.ZodEnum<{
                    progress: "progress";
                    microseconds: "microseconds";
                }>;
                points: z.ZodArray<z.ZodObject<{
                    time: z.ZodNumber;
                    value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                    easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                        linear: "linear";
                        "ease-in-sine": "ease-in-sine";
                        "ease-in-quad": "ease-in-quad";
                        "ease-in-cubic": "ease-in-cubic";
                        "ease-in-quart": "ease-in-quart";
                        "ease-in-quint": "ease-in-quint";
                        "ease-in-expo": "ease-in-expo";
                        "ease-in-circ": "ease-in-circ";
                        "ease-in-back": "ease-in-back";
                        "ease-in-elastic": "ease-in-elastic";
                        "ease-in-bounce": "ease-in-bounce";
                        "ease-out-sine": "ease-out-sine";
                        "ease-out-quad": "ease-out-quad";
                        "ease-out-cubic": "ease-out-cubic";
                        "ease-out-quart": "ease-out-quart";
                        "ease-out-quint": "ease-out-quint";
                        "ease-out-expo": "ease-out-expo";
                        "ease-out-circ": "ease-out-circ";
                        "ease-out-back": "ease-out-back";
                        "ease-out-elastic": "ease-out-elastic";
                        "ease-out-bounce": "ease-out-bounce";
                        "ease-in-out-sine": "ease-in-out-sine";
                        "ease-in-out-quad": "ease-in-out-quad";
                        "ease-in-out-cubic": "ease-in-out-cubic";
                        "ease-in-out-quart": "ease-in-out-quart";
                        "ease-in-out-quint": "ease-in-out-quint";
                        "ease-in-out-expo": "ease-in-out-expo";
                        "ease-in-out-circ": "ease-in-out-circ";
                        "ease-in-out-back": "ease-in-out-back";
                        "ease-in-out-elastic": "ease-in-out-elastic";
                        "ease-in-out-bounce": "ease-in-out-bounce";
                        ease: "ease";
                        "ease-in": "ease-in";
                        "ease-out": "ease-out";
                        "ease-in-out": "ease-in-out";
                    }>, z.ZodLiteral<"step">, z.ZodObject<{
                        type: z.ZodLiteral<"cubic-bezier">;
                        x1: z.ZodNumber;
                        y1: z.ZodNumber;
                        x2: z.ZodNumber;
                        y2: z.ZodNumber;
                    }, z.core.$strict>]>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        mode: z.ZodEnum<{
            set: "set";
            coverage: "coverage";
        }>;
        nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
        corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
    }, z.core.$strict>>;
    opacity: z.ZodOptional<z.ZodNumber>;
    padding: z.ZodOptional<z.ZodNumber>;
    strokeOpacity: z.ZodOptional<z.ZodNumber>;
    strokeWidth: z.ZodOptional<z.ZodNumber>;
    textShadow: z.ZodOptional<z.ZodString>;
    textTransform: z.ZodOptional<z.ZodEnum<{
        none: "none";
        uppercase: "uppercase";
    }>>;
    verticalAlign: z.ZodOptional<z.ZodEnum<{
        center: "center";
        "flex-end": "flex-end";
        "flex-start": "flex-start";
    }>>;
    template: z.ZodOptional<z.ZodNullable<z.ZodObject<{
        path: z.ZodString;
        runtime: z.ZodEnum<{
            html: "html";
            remotion: "remotion";
        }>;
        properties: z.ZodOptional<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>;
        capabilities: z.ZodOptional<z.ZodArray<z.ZodType<{
            id: string;
            type: import("./processing-capabilities.ts").ProcessingCapabilityFor<"motion-graphic">;
            enabled?: boolean | undefined;
            trackId?: string | null | undefined;
            selection?: import("./processing-capabilities.ts").ProcessingSelection;
        }, unknown, z.core.$ZodTypeInternals<{
            id: string;
            type: import("./processing-capabilities.ts").ProcessingCapabilityFor<"motion-graphic">;
            enabled?: boolean | undefined;
            trackId?: string | null | undefined;
            selection?: import("./processing-capabilities.ts").ProcessingSelection;
        }, unknown>>>>;
    }, z.core.$strip>>>;
    preset: z.ZodOptional<z.ZodString>;
    rotation: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
    assetId: z.ZodString;
    align: z.ZodOptional<z.ZodEnum<{
        center: "center";
        left: "left";
        right: "right";
    }>>;
    token: z.ZodOptional<z.ZodObject<{
        animation: z.ZodOptional<z.ZodNullable<z.ZodCodec<z.ZodUnknown, z.ZodObject<{
            enter: z.ZodOptional<z.ZodObject<{
                durationMs: z.ZodNumber;
                easing: z.ZodOptional<z.ZodString>;
                keyframes: z.ZodArray<z.ZodObject<{
                    clipPath: z.ZodOptional<z.ZodString>;
                    offset: z.ZodNumber;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    transform: z.ZodOptional<z.ZodObject<{
                        rotate: z.ZodOptional<z.ZodNumber>;
                        scale: z.ZodOptional<z.ZodNumber>;
                        translateX: z.ZodOptional<z.ZodString>;
                        translateY: z.ZodOptional<z.ZodString>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
            exit: z.ZodOptional<z.ZodObject<{
                durationMs: z.ZodNumber;
                easing: z.ZodOptional<z.ZodString>;
                keyframes: z.ZodArray<z.ZodObject<{
                    clipPath: z.ZodOptional<z.ZodString>;
                    offset: z.ZodNumber;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    transform: z.ZodOptional<z.ZodObject<{
                        rotate: z.ZodOptional<z.ZodNumber>;
                        scale: z.ZodOptional<z.ZodNumber>;
                        translateX: z.ZodOptional<z.ZodString>;
                        translateY: z.ZodOptional<z.ZodString>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>>>;
    }, z.core.$strict>>;
    activeToken: z.ZodOptional<z.ZodObject<{
        animation: z.ZodOptional<z.ZodNullable<z.ZodCodec<z.ZodUnknown, z.ZodObject<{
            enter: z.ZodOptional<z.ZodObject<{
                durationMs: z.ZodNumber;
                easing: z.ZodOptional<z.ZodString>;
                keyframes: z.ZodArray<z.ZodObject<{
                    clipPath: z.ZodOptional<z.ZodString>;
                    offset: z.ZodNumber;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    transform: z.ZodOptional<z.ZodObject<{
                        rotate: z.ZodOptional<z.ZodNumber>;
                        scale: z.ZodOptional<z.ZodNumber>;
                        translateX: z.ZodOptional<z.ZodString>;
                        translateY: z.ZodOptional<z.ZodString>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
            exit: z.ZodOptional<z.ZodObject<{
                durationMs: z.ZodNumber;
                easing: z.ZodOptional<z.ZodString>;
                keyframes: z.ZodArray<z.ZodObject<{
                    clipPath: z.ZodOptional<z.ZodString>;
                    offset: z.ZodNumber;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    transform: z.ZodOptional<z.ZodObject<{
                        rotate: z.ZodOptional<z.ZodNumber>;
                        scale: z.ZodOptional<z.ZodNumber>;
                        translateX: z.ZodOptional<z.ZodString>;
                        translateY: z.ZodOptional<z.ZodString>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>>>;
        color: z.ZodOptional<z.ZodString>;
        background: z.ZodOptional<z.ZodNullable<z.ZodObject<{
            animation: z.ZodOptional<z.ZodNullable<z.ZodEnum<{
                none: "none";
                bounce: "bounce";
                fade: "fade";
                slide: "slide";
            }>>>;
            borderRadius: z.ZodOptional<z.ZodNumber>;
            color: z.ZodString;
            opacity: z.ZodOptional<z.ZodNumber>;
            paddingX: z.ZodOptional<z.ZodNumber>;
            paddingY: z.ZodOptional<z.ZodNumber>;
            radius: z.ZodOptional<z.ZodNumber>;
            shadow: z.ZodOptional<z.ZodNullable<z.ZodString>>;
        }, z.core.$strip>>>;
    }, z.core.$strict>>;
    stackedActiveStyle: z.ZodOptional<z.ZodObject<{
        background: z.ZodOptional<z.ZodNullable<z.ZodObject<{
            animation: z.ZodOptional<z.ZodNullable<z.ZodEnum<{
                none: "none";
                bounce: "bounce";
                fade: "fade";
                slide: "slide";
            }>>>;
            borderRadius: z.ZodOptional<z.ZodNumber>;
            color: z.ZodString;
            opacity: z.ZodOptional<z.ZodNumber>;
            paddingX: z.ZodOptional<z.ZodNumber>;
            paddingY: z.ZodOptional<z.ZodNumber>;
            radius: z.ZodOptional<z.ZodNumber>;
            shadow: z.ZodOptional<z.ZodNullable<z.ZodString>>;
        }, z.core.$strip>>>;
        color: z.ZodOptional<z.ZodString>;
    }, z.core.$strict>>;
    reveal: z.ZodOptional<z.ZodObject<{
        mode: z.ZodEnum<{
            all: "all";
            progressive: "progressive";
        }>;
        unit: z.ZodLiteral<"word">;
    }, z.core.$strict>>;
    backgroundOpacity: z.ZodOptional<z.ZodNumber>;
    backgroundRadius: z.ZodOptional<z.ZodNumber>;
    decorationSlot: z.ZodOptional<z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>>;
    displayMode: z.ZodOptional<z.ZodNullable<z.ZodEnum<{
        single: "single";
        stacked: "stacked";
    }>>>;
    fontFallbacks: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
    highlightColors: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
    highlightUnit: z.ZodOptional<z.ZodEnum<{
        off: "off";
        line: "line";
        word: "word";
    }>>;
    maxCharactersPerLine: z.ZodNullable<z.ZodOptional<z.ZodNumber>>;
    maxLines: z.ZodOptional<z.ZodNumber>;
    normalBackground: z.ZodOptional<z.ZodNullable<z.ZodObject<{
        animation: z.ZodOptional<z.ZodNullable<z.ZodEnum<{
            none: "none";
            bounce: "bounce";
            fade: "fade";
            slide: "slide";
        }>>>;
        borderRadius: z.ZodOptional<z.ZodNumber>;
        color: z.ZodString;
        opacity: z.ZodOptional<z.ZodNumber>;
        paddingX: z.ZodOptional<z.ZodNumber>;
        paddingY: z.ZodOptional<z.ZodNumber>;
        radius: z.ZodOptional<z.ZodNumber>;
        shadow: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    }, z.core.$strip>>>;
    pacing: z.ZodOptional<z.ZodEnum<{
        auto: "auto";
        word: "word";
        phrase: "phrase";
    }>>;
    punctuationMode: z.ZodEnum<{
        all: "all";
        none: "none";
        default: "default";
    }>;
    chineseScript: z.ZodOptional<z.ZodEnum<{
        original: "original";
        simplified: "simplified";
        traditional: "traditional";
    }>>;
    shadowStrength: z.ZodOptional<z.ZodNumber>;
    stackedActiveOnTop: z.ZodOptional<z.ZodNullable<z.ZodBoolean>>;
    stackedGap: z.ZodOptional<z.ZodNullable<z.ZodNumber>>;
    stackedLineTiltDeg: z.ZodOptional<z.ZodNullable<z.ZodObject<{
        active: z.ZodNumber;
        normal: z.ZodNumber;
    }, z.core.$strip>>>;
    strokeColor: z.ZodOptional<z.ZodString>;
    wordGlow: z.ZodOptional<z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>>;
    wordsPerPage: z.ZodOptional<z.ZodNullable<z.ZodNumber>>;
    captionModelPath: z.ZodString;
}, z.core.$strip>;
export declare const storedTimelineSchema: z.ZodObject<{
    compositionHeight: z.ZodNumber;
    compositionWidth: z.ZodNumber;
    id: z.ZodString;
    audioEffectItems: z.ZodArray<z.ZodObject<{
        capabilities: z.ZodOptional<z.ZodType<import("./processing-capabilities.ts").ProcessingCapabilityItem[], unknown, z.core.$ZodTypeInternals<import("./processing-capabilities.ts").ProcessingCapabilityItem[], unknown>>>;
        assetId: z.ZodString;
        enabled: z.ZodOptional<z.ZodBoolean>;
        id: z.ZodString;
        propertyOverrides: z.ZodOptional<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>;
        sortOrder: z.ZodOptional<z.ZodNumber>;
        target: z.ZodDiscriminatedUnion<[z.ZodObject<{
            itemId: z.ZodString;
            kind: z.ZodLiteral<"item">;
        }, z.core.$strip>, z.ZodObject<{
            kind: z.ZodLiteral<"master">;
        }, z.core.$strip>, z.ZodObject<{
            kind: z.ZodLiteral<"track">;
            trackId: z.ZodString;
        }, z.core.$strip>], "kind">;
        type: z.ZodLiteral<"audio-effect">;
    }, z.core.$strip>>;
    audioTransitionItems: z.ZodArray<z.ZodObject<{
        type: z.ZodLiteral<"audio-transition">;
        assetId: z.ZodString;
        durationFrames: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        enabled: z.ZodBoolean;
        id: z.ZodString;
        incomingItemId: z.ZodString;
        outgoingItemId: z.ZodString;
        propertyOverrides: z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>;
        trackId: z.ZodCodec<z.ZodOptional<z.ZodNullable<z.ZodString>>, z.ZodNullable<z.ZodString>>;
    }, z.core.$strip>>;
    audioItems: z.ZodArray<z.ZodObject<{
        audioStreamIndexes: z.ZodOptional<z.ZodArray<z.ZodNumber>>;
        processing: z.ZodOptional<z.ZodType<import("./items.ts").MediaProcessingConfiguration, unknown, z.core.$ZodTypeInternals<import("./items.ts").MediaProcessingConfiguration, unknown>>>;
        enabled: z.ZodOptional<z.ZodBoolean>;
        view: z.ZodOptional<z.ZodObject<{
            beats: z.ZodOptional<z.ZodEnum<{
                all: "all";
                off: "off";
                downbeats: "downbeats";
            }>>;
        }, z.core.$strip>>;
        animation: z.ZodOptional<z.ZodObject<{
            tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                timing: z.ZodEnum<{
                    progress: "progress";
                    microseconds: "microseconds";
                }>;
                points: z.ZodArray<z.ZodObject<{
                    time: z.ZodNumber;
                    value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                    easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                        linear: "linear";
                        "ease-in-sine": "ease-in-sine";
                        "ease-in-quad": "ease-in-quad";
                        "ease-in-cubic": "ease-in-cubic";
                        "ease-in-quart": "ease-in-quart";
                        "ease-in-quint": "ease-in-quint";
                        "ease-in-expo": "ease-in-expo";
                        "ease-in-circ": "ease-in-circ";
                        "ease-in-back": "ease-in-back";
                        "ease-in-elastic": "ease-in-elastic";
                        "ease-in-bounce": "ease-in-bounce";
                        "ease-out-sine": "ease-out-sine";
                        "ease-out-quad": "ease-out-quad";
                        "ease-out-cubic": "ease-out-cubic";
                        "ease-out-quart": "ease-out-quart";
                        "ease-out-quint": "ease-out-quint";
                        "ease-out-expo": "ease-out-expo";
                        "ease-out-circ": "ease-out-circ";
                        "ease-out-back": "ease-out-back";
                        "ease-out-elastic": "ease-out-elastic";
                        "ease-out-bounce": "ease-out-bounce";
                        "ease-in-out-sine": "ease-in-out-sine";
                        "ease-in-out-quad": "ease-in-out-quad";
                        "ease-in-out-cubic": "ease-in-out-cubic";
                        "ease-in-out-quart": "ease-in-out-quart";
                        "ease-in-out-quint": "ease-in-out-quint";
                        "ease-in-out-expo": "ease-in-out-expo";
                        "ease-in-out-circ": "ease-in-out-circ";
                        "ease-in-out-back": "ease-in-out-back";
                        "ease-in-out-elastic": "ease-in-out-elastic";
                        "ease-in-out-bounce": "ease-in-out-bounce";
                        ease: "ease";
                        "ease-in": "ease-in";
                        "ease-out": "ease-out";
                        "ease-in-out": "ease-in-out";
                    }>, z.ZodLiteral<"step">, z.ZodObject<{
                        type: z.ZodLiteral<"cubic-bezier">;
                        x1: z.ZodNumber;
                        y1: z.ZodNumber;
                        x2: z.ZodNumber;
                        y2: z.ZodNumber;
                    }, z.core.$strict>]>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        direction: z.ZodOptional<z.ZodEnum<{
            reverse: "reverse";
            forward: "forward";
        }>>;
        speed: z.ZodOptional<z.ZodDiscriminatedUnion<[z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            mode: z.ZodLiteral<"constant">;
            rate: z.ZodNumber;
        }, z.core.$strict>, z.ZodObject<{
            mode: z.ZodLiteral<"curve">;
            interpolation: z.ZodEnum<{
                linear: "linear";
                smooth: "smooth";
            }>;
            points: z.ZodArray<z.ZodObject<{
                sourceTimestamp: z.ZodNumber;
                rate: z.ZodNumber;
            }, z.core.$strict>>;
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
        }, z.core.$strict>], "mode">>;
        playbackRate: z.ZodOptional<z.ZodNever>;
        speedCurve: z.ZodOptional<z.ZodNever>;
        assetId: z.ZodString;
        audioPitchMode: z.ZodCodec<z.ZodOptional<z.ZodEnum<{
            changePitch: "changePitch";
            preservePitch: "preservePitch";
        }>>, z.ZodEnum<{
            changePitch: "changePitch";
            preservePitch: "preservePitch";
        }>>;
        pan: z.ZodOptional<z.ZodNumber>;
        tone: z.ZodOptional<z.ZodObject<{
            equalizer: z.ZodOptional<z.ZodObject<{
                enabled: z.ZodBoolean;
                high: z.ZodObject<{
                    enabled: z.ZodBoolean;
                    frequency: z.ZodNumber;
                    gain: z.ZodNumber;
                    q: z.ZodNumber;
                }, z.core.$strip>;
                highMid: z.ZodObject<{
                    enabled: z.ZodBoolean;
                    frequency: z.ZodNumber;
                    gain: z.ZodNumber;
                    q: z.ZodNumber;
                }, z.core.$strip>;
                low: z.ZodObject<{
                    enabled: z.ZodBoolean;
                    frequency: z.ZodNumber;
                    gain: z.ZodNumber;
                    q: z.ZodNumber;
                }, z.core.$strip>;
                lowMid: z.ZodObject<{
                    enabled: z.ZodBoolean;
                    frequency: z.ZodNumber;
                    gain: z.ZodNumber;
                    q: z.ZodNumber;
                }, z.core.$strip>;
            }, z.core.$strip>>;
            highPass: z.ZodOptional<z.ZodObject<{
                frequency: z.ZodNumber;
                q: z.ZodNumber;
            }, z.core.$strip>>;
            lowPass: z.ZodOptional<z.ZodObject<{
                frequency: z.ZodNumber;
                q: z.ZodNumber;
            }, z.core.$strip>>;
        }, z.core.$strip>>;
        volume: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            level: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        }, z.core.$strict>>;
        durationFrames: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        fadeInDurationFrames: z.ZodDefault<z.ZodOptional<z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>>;
        fadeOutDurationFrames: z.ZodDefault<z.ZodOptional<z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>>;
        id: z.ZodString;
        sourceIn: z.ZodNumber;
        startFrame: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        trackId: z.ZodString;
        type: z.ZodLiteral<"audio">;
    }, z.core.$strip>>;
    captions: z.ZodOptional<z.ZodNullable<z.ZodObject<{
        type: z.ZodLiteral<"captions">;
        composite: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            opacity: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            blendingMode: z.ZodCodec<z.ZodOptional<z.ZodEnum<{
                normal: "normal";
                color: "color";
                "color-burn": "color-burn";
                "color-dodge": "color-dodge";
                darken: "darken";
                difference: "difference";
                exclusion: "exclusion";
                "hard-light": "hard-light";
                hue: "hue";
                lighten: "lighten";
                luminosity: "luminosity";
                multiply: "multiply";
                overlay: "overlay";
                saturation: "saturation";
                screen: "screen";
                "soft-light": "soft-light";
            }>>, z.ZodEnum<{
                normal: "normal";
                color: "color";
                "color-burn": "color-burn";
                "color-dodge": "color-dodge";
                darken: "darken";
                difference: "difference";
                exclusion: "exclusion";
                "hard-light": "hard-light";
                hue: "hue";
                lighten: "lighten";
                luminosity: "luminosity";
                multiply: "multiply";
                overlay: "overlay";
                saturation: "saturation";
                screen: "screen";
                "soft-light": "soft-light";
            }>>;
            borderRadius: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        }, z.core.$strict>>;
        id: z.ZodString;
        height: z.ZodNumber;
        width: z.ZodNumber;
        left: z.ZodNumber;
        top: z.ZodNumber;
        backgroundColor: z.ZodOptional<z.ZodString>;
        color: z.ZodOptional<z.ZodString>;
        direction: z.ZodOptional<z.ZodEnum<{
            auto: "auto";
            ltr: "ltr";
            rtl: "rtl";
        }>>;
        fontFamily: z.ZodOptional<z.ZodString>;
        fontSize: z.ZodOptional<z.ZodNumber>;
        fontStyle: z.ZodOptional<z.ZodUnion<readonly [z.ZodString, z.ZodObject<{
            italic: z.ZodOptional<z.ZodBoolean>;
            variant: z.ZodOptional<z.ZodString>;
            weight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
        }, z.core.$strip>]>>;
        fontWeight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
        letterSpacing: z.ZodOptional<z.ZodNumber>;
        lineHeight: z.ZodOptional<z.ZodNumber>;
        mask: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodBoolean;
            transparency: z.ZodNumber;
            alphaProcessing: z.ZodEnum<{
                none: "none";
                premultiply: "premultiply";
                unpremultiply: "unpremultiply";
            }>;
            stroke: z.ZodObject<{
                style: z.ZodEnum<{
                    none: "none";
                    solid: "solid";
                    dashed: "dashed";
                }>;
                color: z.ZodString;
                width: z.ZodNumber;
                placement: z.ZodNumber;
                dashLength: z.ZodNumber;
                dashGap: z.ZodNumber;
                dashOffset: z.ZodNumber;
            }, z.core.$strict>;
            animation: z.ZodOptional<z.ZodObject<{
                tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                    timing: z.ZodEnum<{
                        progress: "progress";
                        microseconds: "microseconds";
                    }>;
                    points: z.ZodArray<z.ZodObject<{
                        time: z.ZodNumber;
                        value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                        easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                            linear: "linear";
                            "ease-in-sine": "ease-in-sine";
                            "ease-in-quad": "ease-in-quad";
                            "ease-in-cubic": "ease-in-cubic";
                            "ease-in-quart": "ease-in-quart";
                            "ease-in-quint": "ease-in-quint";
                            "ease-in-expo": "ease-in-expo";
                            "ease-in-circ": "ease-in-circ";
                            "ease-in-back": "ease-in-back";
                            "ease-in-elastic": "ease-in-elastic";
                            "ease-in-bounce": "ease-in-bounce";
                            "ease-out-sine": "ease-out-sine";
                            "ease-out-quad": "ease-out-quad";
                            "ease-out-cubic": "ease-out-cubic";
                            "ease-out-quart": "ease-out-quart";
                            "ease-out-quint": "ease-out-quint";
                            "ease-out-expo": "ease-out-expo";
                            "ease-out-circ": "ease-out-circ";
                            "ease-out-back": "ease-out-back";
                            "ease-out-elastic": "ease-out-elastic";
                            "ease-out-bounce": "ease-out-bounce";
                            "ease-in-out-sine": "ease-in-out-sine";
                            "ease-in-out-quad": "ease-in-out-quad";
                            "ease-in-out-cubic": "ease-in-out-cubic";
                            "ease-in-out-quart": "ease-in-out-quart";
                            "ease-in-out-quint": "ease-in-out-quint";
                            "ease-in-out-expo": "ease-in-out-expo";
                            "ease-in-out-circ": "ease-in-out-circ";
                            "ease-in-out-back": "ease-in-out-back";
                            "ease-in-out-elastic": "ease-in-out-elastic";
                            "ease-in-out-bounce": "ease-in-out-bounce";
                            ease: "ease";
                            "ease-in": "ease-in";
                            "ease-out": "ease-out";
                            "ease-in-out": "ease-in-out";
                        }>, z.ZodLiteral<"step">, z.ZodObject<{
                            type: z.ZodLiteral<"cubic-bezier">;
                            x1: z.ZodNumber;
                            y1: z.ZodNumber;
                            x2: z.ZodNumber;
                            y2: z.ZodNumber;
                        }, z.core.$strict>]>>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
            mode: z.ZodEnum<{
                set: "set";
                coverage: "coverage";
            }>;
            nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
            corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
        }, z.core.$strict>>;
        opacity: z.ZodOptional<z.ZodNumber>;
        padding: z.ZodOptional<z.ZodNumber>;
        strokeOpacity: z.ZodOptional<z.ZodNumber>;
        strokeWidth: z.ZodOptional<z.ZodNumber>;
        textShadow: z.ZodOptional<z.ZodString>;
        textTransform: z.ZodOptional<z.ZodEnum<{
            none: "none";
            uppercase: "uppercase";
        }>>;
        verticalAlign: z.ZodOptional<z.ZodEnum<{
            center: "center";
            "flex-end": "flex-end";
            "flex-start": "flex-start";
        }>>;
        template: z.ZodOptional<z.ZodNullable<z.ZodObject<{
            path: z.ZodString;
            runtime: z.ZodEnum<{
                html: "html";
                remotion: "remotion";
            }>;
            properties: z.ZodOptional<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>;
            capabilities: z.ZodOptional<z.ZodArray<z.ZodType<{
                id: string;
                type: import("./processing-capabilities.ts").ProcessingCapabilityFor<"motion-graphic">;
                enabled?: boolean | undefined;
                trackId?: string | null | undefined;
                selection?: import("./processing-capabilities.ts").ProcessingSelection;
            }, unknown, z.core.$ZodTypeInternals<{
                id: string;
                type: import("./processing-capabilities.ts").ProcessingCapabilityFor<"motion-graphic">;
                enabled?: boolean | undefined;
                trackId?: string | null | undefined;
                selection?: import("./processing-capabilities.ts").ProcessingSelection;
            }, unknown>>>>;
        }, z.core.$strip>>>;
        preset: z.ZodOptional<z.ZodString>;
        rotation: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        assetId: z.ZodString;
        align: z.ZodOptional<z.ZodEnum<{
            center: "center";
            left: "left";
            right: "right";
        }>>;
        token: z.ZodOptional<z.ZodObject<{
            animation: z.ZodOptional<z.ZodNullable<z.ZodCodec<z.ZodUnknown, z.ZodObject<{
                enter: z.ZodOptional<z.ZodObject<{
                    durationMs: z.ZodNumber;
                    easing: z.ZodOptional<z.ZodString>;
                    keyframes: z.ZodArray<z.ZodObject<{
                        clipPath: z.ZodOptional<z.ZodString>;
                        offset: z.ZodNumber;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        transform: z.ZodOptional<z.ZodObject<{
                            rotate: z.ZodOptional<z.ZodNumber>;
                            scale: z.ZodOptional<z.ZodNumber>;
                            translateX: z.ZodOptional<z.ZodString>;
                            translateY: z.ZodOptional<z.ZodString>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
                exit: z.ZodOptional<z.ZodObject<{
                    durationMs: z.ZodNumber;
                    easing: z.ZodOptional<z.ZodString>;
                    keyframes: z.ZodArray<z.ZodObject<{
                        clipPath: z.ZodOptional<z.ZodString>;
                        offset: z.ZodNumber;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        transform: z.ZodOptional<z.ZodObject<{
                            rotate: z.ZodOptional<z.ZodNumber>;
                            scale: z.ZodOptional<z.ZodNumber>;
                            translateX: z.ZodOptional<z.ZodString>;
                            translateY: z.ZodOptional<z.ZodString>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>>>;
        }, z.core.$strict>>;
        activeToken: z.ZodOptional<z.ZodObject<{
            animation: z.ZodOptional<z.ZodNullable<z.ZodCodec<z.ZodUnknown, z.ZodObject<{
                enter: z.ZodOptional<z.ZodObject<{
                    durationMs: z.ZodNumber;
                    easing: z.ZodOptional<z.ZodString>;
                    keyframes: z.ZodArray<z.ZodObject<{
                        clipPath: z.ZodOptional<z.ZodString>;
                        offset: z.ZodNumber;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        transform: z.ZodOptional<z.ZodObject<{
                            rotate: z.ZodOptional<z.ZodNumber>;
                            scale: z.ZodOptional<z.ZodNumber>;
                            translateX: z.ZodOptional<z.ZodString>;
                            translateY: z.ZodOptional<z.ZodString>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
                exit: z.ZodOptional<z.ZodObject<{
                    durationMs: z.ZodNumber;
                    easing: z.ZodOptional<z.ZodString>;
                    keyframes: z.ZodArray<z.ZodObject<{
                        clipPath: z.ZodOptional<z.ZodString>;
                        offset: z.ZodNumber;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        transform: z.ZodOptional<z.ZodObject<{
                            rotate: z.ZodOptional<z.ZodNumber>;
                            scale: z.ZodOptional<z.ZodNumber>;
                            translateX: z.ZodOptional<z.ZodString>;
                            translateY: z.ZodOptional<z.ZodString>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>>>;
            color: z.ZodOptional<z.ZodString>;
            background: z.ZodOptional<z.ZodNullable<z.ZodObject<{
                animation: z.ZodOptional<z.ZodNullable<z.ZodEnum<{
                    none: "none";
                    bounce: "bounce";
                    fade: "fade";
                    slide: "slide";
                }>>>;
                borderRadius: z.ZodOptional<z.ZodNumber>;
                color: z.ZodString;
                opacity: z.ZodOptional<z.ZodNumber>;
                paddingX: z.ZodOptional<z.ZodNumber>;
                paddingY: z.ZodOptional<z.ZodNumber>;
                radius: z.ZodOptional<z.ZodNumber>;
                shadow: z.ZodOptional<z.ZodNullable<z.ZodString>>;
            }, z.core.$strip>>>;
        }, z.core.$strict>>;
        stackedActiveStyle: z.ZodOptional<z.ZodObject<{
            background: z.ZodOptional<z.ZodNullable<z.ZodObject<{
                animation: z.ZodOptional<z.ZodNullable<z.ZodEnum<{
                    none: "none";
                    bounce: "bounce";
                    fade: "fade";
                    slide: "slide";
                }>>>;
                borderRadius: z.ZodOptional<z.ZodNumber>;
                color: z.ZodString;
                opacity: z.ZodOptional<z.ZodNumber>;
                paddingX: z.ZodOptional<z.ZodNumber>;
                paddingY: z.ZodOptional<z.ZodNumber>;
                radius: z.ZodOptional<z.ZodNumber>;
                shadow: z.ZodOptional<z.ZodNullable<z.ZodString>>;
            }, z.core.$strip>>>;
            color: z.ZodOptional<z.ZodString>;
        }, z.core.$strict>>;
        reveal: z.ZodOptional<z.ZodObject<{
            mode: z.ZodEnum<{
                all: "all";
                progressive: "progressive";
            }>;
            unit: z.ZodLiteral<"word">;
        }, z.core.$strict>>;
        backgroundOpacity: z.ZodOptional<z.ZodNumber>;
        backgroundRadius: z.ZodOptional<z.ZodNumber>;
        decorationSlot: z.ZodOptional<z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>>;
        displayMode: z.ZodOptional<z.ZodNullable<z.ZodEnum<{
            single: "single";
            stacked: "stacked";
        }>>>;
        fontFallbacks: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
        highlightColors: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
        highlightUnit: z.ZodOptional<z.ZodEnum<{
            off: "off";
            line: "line";
            word: "word";
        }>>;
        maxCharactersPerLine: z.ZodNullable<z.ZodOptional<z.ZodNumber>>;
        maxLines: z.ZodOptional<z.ZodNumber>;
        normalBackground: z.ZodOptional<z.ZodNullable<z.ZodObject<{
            animation: z.ZodOptional<z.ZodNullable<z.ZodEnum<{
                none: "none";
                bounce: "bounce";
                fade: "fade";
                slide: "slide";
            }>>>;
            borderRadius: z.ZodOptional<z.ZodNumber>;
            color: z.ZodString;
            opacity: z.ZodOptional<z.ZodNumber>;
            paddingX: z.ZodOptional<z.ZodNumber>;
            paddingY: z.ZodOptional<z.ZodNumber>;
            radius: z.ZodOptional<z.ZodNumber>;
            shadow: z.ZodOptional<z.ZodNullable<z.ZodString>>;
        }, z.core.$strip>>>;
        pacing: z.ZodOptional<z.ZodEnum<{
            auto: "auto";
            word: "word";
            phrase: "phrase";
        }>>;
        punctuationMode: z.ZodEnum<{
            all: "all";
            none: "none";
            default: "default";
        }>;
        chineseScript: z.ZodOptional<z.ZodEnum<{
            original: "original";
            simplified: "simplified";
            traditional: "traditional";
        }>>;
        shadowStrength: z.ZodOptional<z.ZodNumber>;
        stackedActiveOnTop: z.ZodOptional<z.ZodNullable<z.ZodBoolean>>;
        stackedGap: z.ZodOptional<z.ZodNullable<z.ZodNumber>>;
        stackedLineTiltDeg: z.ZodOptional<z.ZodNullable<z.ZodObject<{
            active: z.ZodNumber;
            normal: z.ZodNumber;
        }, z.core.$strip>>>;
        strokeColor: z.ZodOptional<z.ZodString>;
        wordGlow: z.ZodOptional<z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>>;
        wordsPerPage: z.ZodOptional<z.ZodNullable<z.ZodNumber>>;
        captionModelPath: z.ZodString;
    }, z.core.$strip>>>;
    captionTracks: z.ZodOptional<z.ZodArray<z.ZodRecord<z.ZodString, z.ZodUnknown>>>;
    captionSettings: z.ZodOptional<z.ZodObject<{
        enabled: z.ZodOptional<z.ZodBoolean>;
        mask: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodBoolean;
            transparency: z.ZodNumber;
            alphaProcessing: z.ZodEnum<{
                none: "none";
                premultiply: "premultiply";
                unpremultiply: "unpremultiply";
            }>;
            stroke: z.ZodObject<{
                style: z.ZodEnum<{
                    none: "none";
                    solid: "solid";
                    dashed: "dashed";
                }>;
                color: z.ZodString;
                width: z.ZodNumber;
                placement: z.ZodNumber;
                dashLength: z.ZodNumber;
                dashGap: z.ZodNumber;
                dashOffset: z.ZodNumber;
            }, z.core.$strict>;
            animation: z.ZodOptional<z.ZodObject<{
                tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                    timing: z.ZodEnum<{
                        progress: "progress";
                        microseconds: "microseconds";
                    }>;
                    points: z.ZodArray<z.ZodObject<{
                        time: z.ZodNumber;
                        value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                        easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                            linear: "linear";
                            "ease-in-sine": "ease-in-sine";
                            "ease-in-quad": "ease-in-quad";
                            "ease-in-cubic": "ease-in-cubic";
                            "ease-in-quart": "ease-in-quart";
                            "ease-in-quint": "ease-in-quint";
                            "ease-in-expo": "ease-in-expo";
                            "ease-in-circ": "ease-in-circ";
                            "ease-in-back": "ease-in-back";
                            "ease-in-elastic": "ease-in-elastic";
                            "ease-in-bounce": "ease-in-bounce";
                            "ease-out-sine": "ease-out-sine";
                            "ease-out-quad": "ease-out-quad";
                            "ease-out-cubic": "ease-out-cubic";
                            "ease-out-quart": "ease-out-quart";
                            "ease-out-quint": "ease-out-quint";
                            "ease-out-expo": "ease-out-expo";
                            "ease-out-circ": "ease-out-circ";
                            "ease-out-back": "ease-out-back";
                            "ease-out-elastic": "ease-out-elastic";
                            "ease-out-bounce": "ease-out-bounce";
                            "ease-in-out-sine": "ease-in-out-sine";
                            "ease-in-out-quad": "ease-in-out-quad";
                            "ease-in-out-cubic": "ease-in-out-cubic";
                            "ease-in-out-quart": "ease-in-out-quart";
                            "ease-in-out-quint": "ease-in-out-quint";
                            "ease-in-out-expo": "ease-in-out-expo";
                            "ease-in-out-circ": "ease-in-out-circ";
                            "ease-in-out-back": "ease-in-out-back";
                            "ease-in-out-elastic": "ease-in-out-elastic";
                            "ease-in-out-bounce": "ease-in-out-bounce";
                            ease: "ease";
                            "ease-in": "ease-in";
                            "ease-out": "ease-out";
                            "ease-in-out": "ease-in-out";
                        }>, z.ZodLiteral<"step">, z.ZodObject<{
                            type: z.ZodLiteral<"cubic-bezier">;
                            x1: z.ZodNumber;
                            y1: z.ZodNumber;
                            x2: z.ZodNumber;
                            y2: z.ZodNumber;
                        }, z.core.$strict>]>>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
            mode: z.ZodEnum<{
                set: "set";
                coverage: "coverage";
            }>;
            nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
            corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
        }, z.core.$strict>>;
    }, z.core.$loose>>;
    durationFrames: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
    gifItems: z.ZodArray<z.ZodObject<{
        assetId: z.ZodString;
        sourceIn: z.ZodNumber;
        trackId: z.ZodString;
        type: z.ZodLiteral<"gif">;
        crop: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            top: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            right: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            bottom: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            left: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        }, z.core.$strict>>;
        keepAspectRatio: z.ZodBoolean;
        enabled: z.ZodOptional<z.ZodBoolean>;
        colorGrade: z.ZodOptional<z.ZodObject<{
            inputProfile: z.ZodOptional<z.ZodCustom<"auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5", "auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5">>;
            sourceLut: z.ZodOptional<z.ZodString>;
            enabled: z.ZodBoolean;
            corrections: z.ZodArray<z.ZodObject<{
                saturation: z.ZodOptional<z.ZodNumber>;
                fade: z.ZodOptional<z.ZodNumber>;
                temperature: z.ZodOptional<z.ZodNumber>;
                shadows: z.ZodOptional<z.ZodNumber>;
                brightness: z.ZodOptional<z.ZodNumber>;
                contrast: z.ZodOptional<z.ZodNumber>;
                highlights: z.ZodOptional<z.ZodNumber>;
                tint: z.ZodOptional<z.ZodNumber>;
                automaticColor: z.ZodOptional<z.ZodNullable<z.ZodObject<{
                    source: z.ZodObject<{
                        bands: z.ZodTuple<[z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>, z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>, z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>], null>;
                        estimates: z.ZodObject<{
                            brightness: z.ZodNumber;
                            contrast: z.ZodNumber;
                            highlights: z.ZodNumber;
                            shadows: z.ZodNumber;
                            saturation: z.ZodNumber;
                            tint: z.ZodNumber;
                            temperature: z.ZodNumber;
                            whites: z.ZodNumber;
                            blacks: z.ZodNumber;
                        }, z.core.$strict>;
                        mean: z.ZodNumber;
                        black: z.ZodNumber;
                        white: z.ZodNumber;
                    }, z.core.$strict>;
                    correction: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        strength: z.ZodNumber;
                    }, z.core.$strict>;
                    match: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        strength: z.ZodNumber;
                        reference: z.ZodOptional<z.ZodObject<{
                            name: z.ZodString;
                            timestamp: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
                            bands: z.ZodTuple<[z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>, z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>, z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>], null>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>;
                    smart: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        mode: z.ZodEnum<{
                            general: "general";
                            degray: "degray";
                        }>;
                        generalStrength: z.ZodNumber;
                        degrayStrength: z.ZodNumber;
                    }, z.core.$strict>;
                }, z.core.$strict>>>;
                basicEnabled: z.ZodOptional<z.ZodBoolean>;
                bleachBypass: z.ZodOptional<z.ZodNumber>;
                blueCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                clarity: z.ZodOptional<z.ZodNumber>;
                colorBlend: z.ZodOptional<z.ZodNumber>;
                coreLook: z.ZodOptional<z.ZodCustom<"cinematic" | "neutral", "cinematic" | "neutral">>;
                creativeEnabled: z.ZodOptional<z.ZodBoolean>;
                curvesEnabled: z.ZodOptional<z.ZodBoolean>;
                damageDustCount: z.ZodOptional<z.ZodNumber>;
                damageDustDiameter: z.ZodOptional<z.ZodNumber>;
                damageEnabled: z.ZodOptional<z.ZodBoolean>;
                damageScratchCount: z.ZodOptional<z.ZodNumber>;
                damageScratchDarkening: z.ZodOptional<z.ZodNumber>;
                damageScratchLightening: z.ZodOptional<z.ZodNumber>;
                damageScratchWidth: z.ZodOptional<z.ZodNumber>;
                damageSeed: z.ZodOptional<z.ZodNumber>;
                effectsBlend: z.ZodOptional<z.ZodNumber>;
                exposure: z.ZodOptional<z.ZodNumber>;
                fadeRolloff: z.ZodOptional<z.ZodNumber>;
                filmEffectsEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGateCurvature: z.ZodOptional<z.ZodNumber>;
                filmGateCurvatureEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGateEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGatePadding: z.ZodOptional<z.ZodNumber>;
                filmGateRatio: z.ZodOptional<z.ZodNumber>;
                filmGateSoftness: z.ZodOptional<z.ZodNumber>;
                filmLookBlend: z.ZodOptional<z.ZodNumber>;
                flickerDown: z.ZodOptional<z.ZodNumber>;
                flickerEnabled: z.ZodOptional<z.ZodBoolean>;
                flickerFrames: z.ZodOptional<z.ZodNumber>;
                flickerSeed: z.ZodOptional<z.ZodNumber>;
                flickerUp: z.ZodOptional<z.ZodNumber>;
                gain_b: z.ZodOptional<z.ZodNumber>;
                gain_g: z.ZodOptional<z.ZodNumber>;
                gain_r: z.ZodOptional<z.ZodNumber>;
                gamma_b: z.ZodOptional<z.ZodNumber>;
                gamma_g: z.ZodOptional<z.ZodNumber>;
                gamma_r: z.ZodOptional<z.ZodNumber>;
                grainAmount: z.ZodOptional<z.ZodNumber>;
                grainApplyToBlack: z.ZodOptional<z.ZodBoolean>;
                grainEnabled: z.ZodOptional<z.ZodBoolean>;
                grainImageDefocus: z.ZodOptional<z.ZodNumber>;
                grainSaturation: z.ZodOptional<z.ZodNumber>;
                grainSize: z.ZodOptional<z.ZodNumber>;
                grainSoftness: z.ZodOptional<z.ZodNumber>;
                greenCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hslEnabled: z.ZodOptional<z.ZodBoolean>;
                hslHueAqua: z.ZodOptional<z.ZodNumber>;
                hslHueBlue: z.ZodOptional<z.ZodNumber>;
                hslHueGreen: z.ZodOptional<z.ZodNumber>;
                hslHueMagenta: z.ZodOptional<z.ZodNumber>;
                hslHueOrange: z.ZodOptional<z.ZodNumber>;
                hslHuePurple: z.ZodOptional<z.ZodNumber>;
                hslHueRed: z.ZodOptional<z.ZodNumber>;
                hslHueYellow: z.ZodOptional<z.ZodNumber>;
                hslLuminanceAqua: z.ZodOptional<z.ZodNumber>;
                hslLuminanceBlue: z.ZodOptional<z.ZodNumber>;
                hslLuminanceGreen: z.ZodOptional<z.ZodNumber>;
                hslLuminanceMagenta: z.ZodOptional<z.ZodNumber>;
                hslLuminanceOrange: z.ZodOptional<z.ZodNumber>;
                hslLuminancePurple: z.ZodOptional<z.ZodNumber>;
                hslLuminanceRed: z.ZodOptional<z.ZodNumber>;
                hslLuminanceYellow: z.ZodOptional<z.ZodNumber>;
                hslSaturationAqua: z.ZodOptional<z.ZodNumber>;
                hslSaturationBlue: z.ZodOptional<z.ZodNumber>;
                hslSaturationGreen: z.ZodOptional<z.ZodNumber>;
                hslSaturationMagenta: z.ZodOptional<z.ZodNumber>;
                hslSaturationOrange: z.ZodOptional<z.ZodNumber>;
                hslSaturationPurple: z.ZodOptional<z.ZodNumber>;
                hslSaturationRed: z.ZodOptional<z.ZodNumber>;
                hslSaturationYellow: z.ZodOptional<z.ZodNumber>;
                hueVsHueCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hueVsLuminanceCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hueVsSaturationCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                lift_b: z.ZodOptional<z.ZodNumber>;
                lift_g: z.ZodOptional<z.ZodNumber>;
                lift_r: z.ZodOptional<z.ZodNumber>;
                lookLut: z.ZodOptional<z.ZodString>;
                lookLutIntensity: z.ZodOptional<z.ZodNumber>;
                luminanceCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                redCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                rgbCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                richness: z.ZodOptional<z.ZodNumber>;
                skinBias: z.ZodOptional<z.ZodNumber>;
                splitAmount: z.ZodOptional<z.ZodNumber>;
                splitEnabled: z.ZodOptional<z.ZodBoolean>;
                splitHue: z.ZodOptional<z.ZodNumber>;
                splitMode: z.ZodOptional<z.ZodCustom<"strong" | "natural", "strong" | "natural">>;
                splitPivot: z.ZodOptional<z.ZodNumber>;
                subtractiveSat: z.ZodOptional<z.ZodNumber>;
                vignetteAmount: z.ZodOptional<z.ZodNumber>;
                vignetteEnabled: z.ZodOptional<z.ZodBoolean>;
                vignetteSize: z.ZodOptional<z.ZodNumber>;
                vignetteSoftness: z.ZodOptional<z.ZodNumber>;
                wheelsEnabled: z.ZodOptional<z.ZodBoolean>;
                id: z.ZodString;
                name: z.ZodOptional<z.ZodString>;
                enabled: z.ZodBoolean;
                mask: z.ZodOptional<z.ZodObject<{
                    enabled: z.ZodBoolean;
                    transparency: z.ZodNumber;
                    alphaProcessing: z.ZodEnum<{
                        none: "none";
                        premultiply: "premultiply";
                        unpremultiply: "unpremultiply";
                    }>;
                    stroke: z.ZodObject<{
                        style: z.ZodEnum<{
                            none: "none";
                            solid: "solid";
                            dashed: "dashed";
                        }>;
                        color: z.ZodString;
                        width: z.ZodNumber;
                        placement: z.ZodNumber;
                        dashLength: z.ZodNumber;
                        dashGap: z.ZodNumber;
                        dashOffset: z.ZodNumber;
                    }, z.core.$strict>;
                    animation: z.ZodOptional<z.ZodObject<{
                        tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                            timing: z.ZodEnum<{
                                progress: "progress";
                                microseconds: "microseconds";
                            }>;
                            points: z.ZodArray<z.ZodObject<{
                                time: z.ZodNumber;
                                value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                                easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                                    linear: "linear";
                                    "ease-in-sine": "ease-in-sine";
                                    "ease-in-quad": "ease-in-quad";
                                    "ease-in-cubic": "ease-in-cubic";
                                    "ease-in-quart": "ease-in-quart";
                                    "ease-in-quint": "ease-in-quint";
                                    "ease-in-expo": "ease-in-expo";
                                    "ease-in-circ": "ease-in-circ";
                                    "ease-in-back": "ease-in-back";
                                    "ease-in-elastic": "ease-in-elastic";
                                    "ease-in-bounce": "ease-in-bounce";
                                    "ease-out-sine": "ease-out-sine";
                                    "ease-out-quad": "ease-out-quad";
                                    "ease-out-cubic": "ease-out-cubic";
                                    "ease-out-quart": "ease-out-quart";
                                    "ease-out-quint": "ease-out-quint";
                                    "ease-out-expo": "ease-out-expo";
                                    "ease-out-circ": "ease-out-circ";
                                    "ease-out-back": "ease-out-back";
                                    "ease-out-elastic": "ease-out-elastic";
                                    "ease-out-bounce": "ease-out-bounce";
                                    "ease-in-out-sine": "ease-in-out-sine";
                                    "ease-in-out-quad": "ease-in-out-quad";
                                    "ease-in-out-cubic": "ease-in-out-cubic";
                                    "ease-in-out-quart": "ease-in-out-quart";
                                    "ease-in-out-quint": "ease-in-out-quint";
                                    "ease-in-out-expo": "ease-in-out-expo";
                                    "ease-in-out-circ": "ease-in-out-circ";
                                    "ease-in-out-back": "ease-in-out-back";
                                    "ease-in-out-elastic": "ease-in-out-elastic";
                                    "ease-in-out-bounce": "ease-in-out-bounce";
                                    ease: "ease";
                                    "ease-in": "ease-in";
                                    "ease-out": "ease-out";
                                    "ease-in-out": "ease-in-out";
                                }>, z.ZodLiteral<"step">, z.ZodObject<{
                                    type: z.ZodLiteral<"cubic-bezier">;
                                    x1: z.ZodNumber;
                                    y1: z.ZodNumber;
                                    x2: z.ZodNumber;
                                    y2: z.ZodNumber;
                                }, z.core.$strict>]>>;
                            }, z.core.$strict>>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>>;
                    mode: z.ZodEnum<{
                        set: "set";
                        coverage: "coverage";
                    }>;
                    nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
                    corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        mask: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodBoolean;
            transparency: z.ZodNumber;
            alphaProcessing: z.ZodEnum<{
                none: "none";
                premultiply: "premultiply";
                unpremultiply: "unpremultiply";
            }>;
            stroke: z.ZodObject<{
                style: z.ZodEnum<{
                    none: "none";
                    solid: "solid";
                    dashed: "dashed";
                }>;
                color: z.ZodString;
                width: z.ZodNumber;
                placement: z.ZodNumber;
                dashLength: z.ZodNumber;
                dashGap: z.ZodNumber;
                dashOffset: z.ZodNumber;
            }, z.core.$strict>;
            animation: z.ZodOptional<z.ZodObject<{
                tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                    timing: z.ZodEnum<{
                        progress: "progress";
                        microseconds: "microseconds";
                    }>;
                    points: z.ZodArray<z.ZodObject<{
                        time: z.ZodNumber;
                        value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                        easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                            linear: "linear";
                            "ease-in-sine": "ease-in-sine";
                            "ease-in-quad": "ease-in-quad";
                            "ease-in-cubic": "ease-in-cubic";
                            "ease-in-quart": "ease-in-quart";
                            "ease-in-quint": "ease-in-quint";
                            "ease-in-expo": "ease-in-expo";
                            "ease-in-circ": "ease-in-circ";
                            "ease-in-back": "ease-in-back";
                            "ease-in-elastic": "ease-in-elastic";
                            "ease-in-bounce": "ease-in-bounce";
                            "ease-out-sine": "ease-out-sine";
                            "ease-out-quad": "ease-out-quad";
                            "ease-out-cubic": "ease-out-cubic";
                            "ease-out-quart": "ease-out-quart";
                            "ease-out-quint": "ease-out-quint";
                            "ease-out-expo": "ease-out-expo";
                            "ease-out-circ": "ease-out-circ";
                            "ease-out-back": "ease-out-back";
                            "ease-out-elastic": "ease-out-elastic";
                            "ease-out-bounce": "ease-out-bounce";
                            "ease-in-out-sine": "ease-in-out-sine";
                            "ease-in-out-quad": "ease-in-out-quad";
                            "ease-in-out-cubic": "ease-in-out-cubic";
                            "ease-in-out-quart": "ease-in-out-quart";
                            "ease-in-out-quint": "ease-in-out-quint";
                            "ease-in-out-expo": "ease-in-out-expo";
                            "ease-in-out-circ": "ease-in-out-circ";
                            "ease-in-out-back": "ease-in-out-back";
                            "ease-in-out-elastic": "ease-in-out-elastic";
                            "ease-in-out-bounce": "ease-in-out-bounce";
                            ease: "ease";
                            "ease-in": "ease-in";
                            "ease-out": "ease-out";
                            "ease-in-out": "ease-in-out";
                        }>, z.ZodLiteral<"step">, z.ZodObject<{
                            type: z.ZodLiteral<"cubic-bezier">;
                            x1: z.ZodNumber;
                            y1: z.ZodNumber;
                            x2: z.ZodNumber;
                            y2: z.ZodNumber;
                        }, z.core.$strict>]>>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
            mode: z.ZodEnum<{
                set: "set";
                coverage: "coverage";
            }>;
            nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
            corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
        }, z.core.$strict>>;
        animation: z.ZodOptional<z.ZodObject<{
            tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                timing: z.ZodEnum<{
                    progress: "progress";
                    microseconds: "microseconds";
                }>;
                points: z.ZodArray<z.ZodObject<{
                    time: z.ZodNumber;
                    value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                    easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                        linear: "linear";
                        "ease-in-sine": "ease-in-sine";
                        "ease-in-quad": "ease-in-quad";
                        "ease-in-cubic": "ease-in-cubic";
                        "ease-in-quart": "ease-in-quart";
                        "ease-in-quint": "ease-in-quint";
                        "ease-in-expo": "ease-in-expo";
                        "ease-in-circ": "ease-in-circ";
                        "ease-in-back": "ease-in-back";
                        "ease-in-elastic": "ease-in-elastic";
                        "ease-in-bounce": "ease-in-bounce";
                        "ease-out-sine": "ease-out-sine";
                        "ease-out-quad": "ease-out-quad";
                        "ease-out-cubic": "ease-out-cubic";
                        "ease-out-quart": "ease-out-quart";
                        "ease-out-quint": "ease-out-quint";
                        "ease-out-expo": "ease-out-expo";
                        "ease-out-circ": "ease-out-circ";
                        "ease-out-back": "ease-out-back";
                        "ease-out-elastic": "ease-out-elastic";
                        "ease-out-bounce": "ease-out-bounce";
                        "ease-in-out-sine": "ease-in-out-sine";
                        "ease-in-out-quad": "ease-in-out-quad";
                        "ease-in-out-cubic": "ease-in-out-cubic";
                        "ease-in-out-quart": "ease-in-out-quart";
                        "ease-in-out-quint": "ease-in-out-quint";
                        "ease-in-out-expo": "ease-in-out-expo";
                        "ease-in-out-circ": "ease-in-out-circ";
                        "ease-in-out-back": "ease-in-out-back";
                        "ease-in-out-elastic": "ease-in-out-elastic";
                        "ease-in-out-bounce": "ease-in-out-bounce";
                        ease: "ease";
                        "ease-in": "ease-in";
                        "ease-out": "ease-out";
                        "ease-in-out": "ease-in-out";
                    }>, z.ZodLiteral<"step">, z.ZodObject<{
                        type: z.ZodLiteral<"cubic-bezier">;
                        x1: z.ZodNumber;
                        y1: z.ZodNumber;
                        x2: z.ZodNumber;
                        y2: z.ZodNumber;
                    }, z.core.$strict>]>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        composite: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            opacity: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            blendingMode: z.ZodCodec<z.ZodOptional<z.ZodEnum<{
                normal: "normal";
                color: "color";
                "color-burn": "color-burn";
                "color-dodge": "color-dodge";
                darken: "darken";
                difference: "difference";
                exclusion: "exclusion";
                "hard-light": "hard-light";
                hue: "hue";
                lighten: "lighten";
                luminosity: "luminosity";
                multiply: "multiply";
                overlay: "overlay";
                saturation: "saturation";
                screen: "screen";
                "soft-light": "soft-light";
            }>>, z.ZodEnum<{
                normal: "normal";
                color: "color";
                "color-burn": "color-burn";
                "color-dodge": "color-dodge";
                darken: "darken";
                difference: "difference";
                exclusion: "exclusion";
                "hard-light": "hard-light";
                hue: "hue";
                lighten: "lighten";
                luminosity: "luminosity";
                multiply: "multiply";
                overlay: "overlay";
                saturation: "saturation";
                screen: "screen";
                "soft-light": "soft-light";
            }>>;
            borderRadius: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        }, z.core.$strict>>;
        transform: z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            flipHorizontal: z.ZodOptional<z.ZodBoolean>;
            flipVertical: z.ZodOptional<z.ZodBoolean>;
            height: z.ZodNumber;
            left: z.ZodNumber;
            rotation: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            top: z.ZodNumber;
            width: z.ZodNumber;
        }, z.core.$strict>;
        durationFrames: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        fadeInDurationFrames: z.ZodDefault<z.ZodOptional<z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>>;
        fadeOutDurationFrames: z.ZodDefault<z.ZodOptional<z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>>;
        id: z.ZodString;
        startFrame: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        stabilization: z.ZodOptional<z.ZodObject<{
            cropPolicy: z.ZodDefault<z.ZodEnum<{
                transparent: "transparent";
                auto: "auto";
            }>>;
            enabled: z.ZodBoolean;
            smoothingDurationSeconds: z.ZodDefault<z.ZodNumber>;
            strength: z.ZodDefault<z.ZodNumber>;
        }, z.core.$strict>>;
        appearance: z.ZodOptional<z.ZodObject<{
            beauty: z.ZodOptional<z.ZodObject<{
                enabled: z.ZodBoolean;
                settings: z.ZodObject<{
                    mode: z.ZodEnum<{
                        individual: "individual";
                        unified: "unified";
                    }>;
                    groups: z.ZodRecord<z.ZodString, z.ZodBoolean>;
                    global: z.ZodRecord<z.ZodString, z.ZodNumber>;
                    people: z.ZodRecord<z.ZodString, z.ZodRecord<z.ZodString, z.ZodNumber>>;
                    skinTone: z.ZodObject<{
                        id: z.ZodNullable<z.ZodString>;
                        temperature: z.ZodNumber;
                        amount: z.ZodNumber;
                    }, z.core.$strict>;
                    makeup: z.ZodRecord<z.ZodString, z.ZodObject<{
                        selected: z.ZodRecord<z.ZodString, z.ZodObject<{
                            id: z.ZodString;
                            amount: z.ZodNumber;
                        }, z.core.$strict>>;
                        disabledParts: z.ZodArray<z.ZodString>;
                    }, z.core.$strict>>;
                    preset: z.ZodNullable<z.ZodObject<{
                        id: z.ZodString;
                        amount: z.ZodNumber;
                    }, z.core.$strict>>;
                    manual: z.ZodObject<{
                        tool: z.ZodEnum<{
                            smooth: "smooth";
                            liquify: "liquify";
                            blemish: "blemish";
                        }>;
                        size: z.ZodNumber;
                        strength: z.ZodNumber;
                        erase: z.ZodBoolean;
                        protectFeatures: z.ZodBoolean;
                        strokes: z.ZodArray<z.ZodObject<{
                            id: z.ZodString;
                            personId: z.ZodString;
                            space: z.ZodDefault<z.ZodEnum<{
                                source: "source";
                                "face-uv": "face-uv";
                            }>>;
                            tool: z.ZodEnum<{
                                smooth: "smooth";
                                liquify: "liquify";
                                blemish: "blemish";
                            }>;
                            points: z.ZodArray<z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>>;
                            size: z.ZodNumber;
                            strength: z.ZodNumber;
                            erase: z.ZodBoolean;
                        }, z.core.$strict>>;
                    }, z.core.$strict>;
                    bodyRegions: z.ZodArray<z.ZodObject<{
                        id: z.ZodString;
                        tool: z.ZodEnum<{
                            scale: "scale";
                            stretch: "stretch";
                            slim: "slim";
                        }>;
                        center: z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>;
                        size: z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>;
                        rotation: z.ZodNumber;
                        amount: z.ZodNumber;
                    }, z.core.$strict>>;
                }, z.core.$strict>;
            }, z.core.$strict>>;
            body: z.ZodOptional<z.ZodObject<{
                enabled: z.ZodBoolean;
                settings: z.ZodObject<{
                    mode: z.ZodEnum<{
                        individual: "individual";
                        unified: "unified";
                    }>;
                    groups: z.ZodRecord<z.ZodString, z.ZodBoolean>;
                    global: z.ZodRecord<z.ZodString, z.ZodNumber>;
                    people: z.ZodRecord<z.ZodString, z.ZodRecord<z.ZodString, z.ZodNumber>>;
                    skinTone: z.ZodObject<{
                        id: z.ZodNullable<z.ZodString>;
                        temperature: z.ZodNumber;
                        amount: z.ZodNumber;
                    }, z.core.$strict>;
                    makeup: z.ZodRecord<z.ZodString, z.ZodObject<{
                        selected: z.ZodRecord<z.ZodString, z.ZodObject<{
                            id: z.ZodString;
                            amount: z.ZodNumber;
                        }, z.core.$strict>>;
                        disabledParts: z.ZodArray<z.ZodString>;
                    }, z.core.$strict>>;
                    preset: z.ZodNullable<z.ZodObject<{
                        id: z.ZodString;
                        amount: z.ZodNumber;
                    }, z.core.$strict>>;
                    manual: z.ZodObject<{
                        tool: z.ZodEnum<{
                            smooth: "smooth";
                            liquify: "liquify";
                            blemish: "blemish";
                        }>;
                        size: z.ZodNumber;
                        strength: z.ZodNumber;
                        erase: z.ZodBoolean;
                        protectFeatures: z.ZodBoolean;
                        strokes: z.ZodArray<z.ZodObject<{
                            id: z.ZodString;
                            personId: z.ZodString;
                            space: z.ZodDefault<z.ZodEnum<{
                                source: "source";
                                "face-uv": "face-uv";
                            }>>;
                            tool: z.ZodEnum<{
                                smooth: "smooth";
                                liquify: "liquify";
                                blemish: "blemish";
                            }>;
                            points: z.ZodArray<z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>>;
                            size: z.ZodNumber;
                            strength: z.ZodNumber;
                            erase: z.ZodBoolean;
                        }, z.core.$strict>>;
                    }, z.core.$strict>;
                    bodyRegions: z.ZodArray<z.ZodObject<{
                        id: z.ZodString;
                        tool: z.ZodEnum<{
                            scale: "scale";
                            stretch: "stretch";
                            slim: "slim";
                        }>;
                        center: z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>;
                        size: z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>;
                        rotation: z.ZodNumber;
                        amount: z.ZodNumber;
                    }, z.core.$strict>>;
                }, z.core.$strict>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        speed: z.ZodOptional<z.ZodDiscriminatedUnion<[z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            mode: z.ZodLiteral<"constant">;
            rate: z.ZodNumber;
        }, z.core.$strict>, z.ZodObject<{
            mode: z.ZodLiteral<"curve">;
            interpolation: z.ZodEnum<{
                linear: "linear";
                smooth: "smooth";
            }>;
            points: z.ZodArray<z.ZodObject<{
                sourceTimestamp: z.ZodNumber;
                rate: z.ZodNumber;
            }, z.core.$strict>>;
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
        }, z.core.$strict>], "mode">>;
        playbackRate: z.ZodOptional<z.ZodNever>;
        speedCurve: z.ZodOptional<z.ZodNever>;
    }, z.core.$strip>>;
    relations: z.ZodOptional<z.ZodArray<z.ZodDiscriminatedUnion<[z.ZodObject<{
        id: z.ZodString;
        kind: z.ZodLiteral<"group">;
        members: z.ZodArray<z.ZodDiscriminatedUnion<[z.ZodObject<{
            id: z.ZodString;
            kind: z.ZodLiteral<"group">;
        }, z.core.$strip>, z.ZodObject<{
            id: z.ZodString;
            kind: z.ZodLiteral<"item">;
        }, z.core.$strip>], "kind">>;
    }, z.core.$strip>, z.ZodObject<{
        id: z.ZodString;
        kind: z.ZodLiteral<"media-link">;
        itemIds: z.ZodArray<z.ZodString>;
    }, z.core.$strip>, z.ZodObject<{
        childItemId: z.ZodString;
        childOffsetFrames: z.ZodPipe<z.ZodNumber, z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>;
        id: z.ZodString;
        kind: z.ZodLiteral<"connection">;
        parentItemId: z.ZodString;
        parentOffsetFrames: z.ZodPipe<z.ZodNumber, z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>;
    }, z.core.$strip>], "kind">>>;
    primaryTrackId: z.ZodOptional<z.ZodString>;
    hidden: z.ZodOptional<z.ZodBoolean>;
    imageItems: z.ZodArray<z.ZodObject<{
        assetId: z.ZodString;
        trackId: z.ZodString;
        type: z.ZodLiteral<"image">;
        crop: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            top: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            right: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            bottom: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            left: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        }, z.core.$strict>>;
        keepAspectRatio: z.ZodBoolean;
        enabled: z.ZodOptional<z.ZodBoolean>;
        colorGrade: z.ZodOptional<z.ZodObject<{
            inputProfile: z.ZodOptional<z.ZodCustom<"auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5", "auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5">>;
            sourceLut: z.ZodOptional<z.ZodString>;
            enabled: z.ZodBoolean;
            corrections: z.ZodArray<z.ZodObject<{
                saturation: z.ZodOptional<z.ZodNumber>;
                fade: z.ZodOptional<z.ZodNumber>;
                temperature: z.ZodOptional<z.ZodNumber>;
                shadows: z.ZodOptional<z.ZodNumber>;
                brightness: z.ZodOptional<z.ZodNumber>;
                contrast: z.ZodOptional<z.ZodNumber>;
                highlights: z.ZodOptional<z.ZodNumber>;
                tint: z.ZodOptional<z.ZodNumber>;
                automaticColor: z.ZodOptional<z.ZodNullable<z.ZodObject<{
                    source: z.ZodObject<{
                        bands: z.ZodTuple<[z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>, z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>, z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>], null>;
                        estimates: z.ZodObject<{
                            brightness: z.ZodNumber;
                            contrast: z.ZodNumber;
                            highlights: z.ZodNumber;
                            shadows: z.ZodNumber;
                            saturation: z.ZodNumber;
                            tint: z.ZodNumber;
                            temperature: z.ZodNumber;
                            whites: z.ZodNumber;
                            blacks: z.ZodNumber;
                        }, z.core.$strict>;
                        mean: z.ZodNumber;
                        black: z.ZodNumber;
                        white: z.ZodNumber;
                    }, z.core.$strict>;
                    correction: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        strength: z.ZodNumber;
                    }, z.core.$strict>;
                    match: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        strength: z.ZodNumber;
                        reference: z.ZodOptional<z.ZodObject<{
                            name: z.ZodString;
                            timestamp: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
                            bands: z.ZodTuple<[z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>, z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>, z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>], null>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>;
                    smart: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        mode: z.ZodEnum<{
                            general: "general";
                            degray: "degray";
                        }>;
                        generalStrength: z.ZodNumber;
                        degrayStrength: z.ZodNumber;
                    }, z.core.$strict>;
                }, z.core.$strict>>>;
                basicEnabled: z.ZodOptional<z.ZodBoolean>;
                bleachBypass: z.ZodOptional<z.ZodNumber>;
                blueCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                clarity: z.ZodOptional<z.ZodNumber>;
                colorBlend: z.ZodOptional<z.ZodNumber>;
                coreLook: z.ZodOptional<z.ZodCustom<"cinematic" | "neutral", "cinematic" | "neutral">>;
                creativeEnabled: z.ZodOptional<z.ZodBoolean>;
                curvesEnabled: z.ZodOptional<z.ZodBoolean>;
                damageDustCount: z.ZodOptional<z.ZodNumber>;
                damageDustDiameter: z.ZodOptional<z.ZodNumber>;
                damageEnabled: z.ZodOptional<z.ZodBoolean>;
                damageScratchCount: z.ZodOptional<z.ZodNumber>;
                damageScratchDarkening: z.ZodOptional<z.ZodNumber>;
                damageScratchLightening: z.ZodOptional<z.ZodNumber>;
                damageScratchWidth: z.ZodOptional<z.ZodNumber>;
                damageSeed: z.ZodOptional<z.ZodNumber>;
                effectsBlend: z.ZodOptional<z.ZodNumber>;
                exposure: z.ZodOptional<z.ZodNumber>;
                fadeRolloff: z.ZodOptional<z.ZodNumber>;
                filmEffectsEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGateCurvature: z.ZodOptional<z.ZodNumber>;
                filmGateCurvatureEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGateEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGatePadding: z.ZodOptional<z.ZodNumber>;
                filmGateRatio: z.ZodOptional<z.ZodNumber>;
                filmGateSoftness: z.ZodOptional<z.ZodNumber>;
                filmLookBlend: z.ZodOptional<z.ZodNumber>;
                flickerDown: z.ZodOptional<z.ZodNumber>;
                flickerEnabled: z.ZodOptional<z.ZodBoolean>;
                flickerFrames: z.ZodOptional<z.ZodNumber>;
                flickerSeed: z.ZodOptional<z.ZodNumber>;
                flickerUp: z.ZodOptional<z.ZodNumber>;
                gain_b: z.ZodOptional<z.ZodNumber>;
                gain_g: z.ZodOptional<z.ZodNumber>;
                gain_r: z.ZodOptional<z.ZodNumber>;
                gamma_b: z.ZodOptional<z.ZodNumber>;
                gamma_g: z.ZodOptional<z.ZodNumber>;
                gamma_r: z.ZodOptional<z.ZodNumber>;
                grainAmount: z.ZodOptional<z.ZodNumber>;
                grainApplyToBlack: z.ZodOptional<z.ZodBoolean>;
                grainEnabled: z.ZodOptional<z.ZodBoolean>;
                grainImageDefocus: z.ZodOptional<z.ZodNumber>;
                grainSaturation: z.ZodOptional<z.ZodNumber>;
                grainSize: z.ZodOptional<z.ZodNumber>;
                grainSoftness: z.ZodOptional<z.ZodNumber>;
                greenCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hslEnabled: z.ZodOptional<z.ZodBoolean>;
                hslHueAqua: z.ZodOptional<z.ZodNumber>;
                hslHueBlue: z.ZodOptional<z.ZodNumber>;
                hslHueGreen: z.ZodOptional<z.ZodNumber>;
                hslHueMagenta: z.ZodOptional<z.ZodNumber>;
                hslHueOrange: z.ZodOptional<z.ZodNumber>;
                hslHuePurple: z.ZodOptional<z.ZodNumber>;
                hslHueRed: z.ZodOptional<z.ZodNumber>;
                hslHueYellow: z.ZodOptional<z.ZodNumber>;
                hslLuminanceAqua: z.ZodOptional<z.ZodNumber>;
                hslLuminanceBlue: z.ZodOptional<z.ZodNumber>;
                hslLuminanceGreen: z.ZodOptional<z.ZodNumber>;
                hslLuminanceMagenta: z.ZodOptional<z.ZodNumber>;
                hslLuminanceOrange: z.ZodOptional<z.ZodNumber>;
                hslLuminancePurple: z.ZodOptional<z.ZodNumber>;
                hslLuminanceRed: z.ZodOptional<z.ZodNumber>;
                hslLuminanceYellow: z.ZodOptional<z.ZodNumber>;
                hslSaturationAqua: z.ZodOptional<z.ZodNumber>;
                hslSaturationBlue: z.ZodOptional<z.ZodNumber>;
                hslSaturationGreen: z.ZodOptional<z.ZodNumber>;
                hslSaturationMagenta: z.ZodOptional<z.ZodNumber>;
                hslSaturationOrange: z.ZodOptional<z.ZodNumber>;
                hslSaturationPurple: z.ZodOptional<z.ZodNumber>;
                hslSaturationRed: z.ZodOptional<z.ZodNumber>;
                hslSaturationYellow: z.ZodOptional<z.ZodNumber>;
                hueVsHueCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hueVsLuminanceCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hueVsSaturationCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                lift_b: z.ZodOptional<z.ZodNumber>;
                lift_g: z.ZodOptional<z.ZodNumber>;
                lift_r: z.ZodOptional<z.ZodNumber>;
                lookLut: z.ZodOptional<z.ZodString>;
                lookLutIntensity: z.ZodOptional<z.ZodNumber>;
                luminanceCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                redCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                rgbCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                richness: z.ZodOptional<z.ZodNumber>;
                skinBias: z.ZodOptional<z.ZodNumber>;
                splitAmount: z.ZodOptional<z.ZodNumber>;
                splitEnabled: z.ZodOptional<z.ZodBoolean>;
                splitHue: z.ZodOptional<z.ZodNumber>;
                splitMode: z.ZodOptional<z.ZodCustom<"strong" | "natural", "strong" | "natural">>;
                splitPivot: z.ZodOptional<z.ZodNumber>;
                subtractiveSat: z.ZodOptional<z.ZodNumber>;
                vignetteAmount: z.ZodOptional<z.ZodNumber>;
                vignetteEnabled: z.ZodOptional<z.ZodBoolean>;
                vignetteSize: z.ZodOptional<z.ZodNumber>;
                vignetteSoftness: z.ZodOptional<z.ZodNumber>;
                wheelsEnabled: z.ZodOptional<z.ZodBoolean>;
                id: z.ZodString;
                name: z.ZodOptional<z.ZodString>;
                enabled: z.ZodBoolean;
                mask: z.ZodOptional<z.ZodObject<{
                    enabled: z.ZodBoolean;
                    transparency: z.ZodNumber;
                    alphaProcessing: z.ZodEnum<{
                        none: "none";
                        premultiply: "premultiply";
                        unpremultiply: "unpremultiply";
                    }>;
                    stroke: z.ZodObject<{
                        style: z.ZodEnum<{
                            none: "none";
                            solid: "solid";
                            dashed: "dashed";
                        }>;
                        color: z.ZodString;
                        width: z.ZodNumber;
                        placement: z.ZodNumber;
                        dashLength: z.ZodNumber;
                        dashGap: z.ZodNumber;
                        dashOffset: z.ZodNumber;
                    }, z.core.$strict>;
                    animation: z.ZodOptional<z.ZodObject<{
                        tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                            timing: z.ZodEnum<{
                                progress: "progress";
                                microseconds: "microseconds";
                            }>;
                            points: z.ZodArray<z.ZodObject<{
                                time: z.ZodNumber;
                                value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                                easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                                    linear: "linear";
                                    "ease-in-sine": "ease-in-sine";
                                    "ease-in-quad": "ease-in-quad";
                                    "ease-in-cubic": "ease-in-cubic";
                                    "ease-in-quart": "ease-in-quart";
                                    "ease-in-quint": "ease-in-quint";
                                    "ease-in-expo": "ease-in-expo";
                                    "ease-in-circ": "ease-in-circ";
                                    "ease-in-back": "ease-in-back";
                                    "ease-in-elastic": "ease-in-elastic";
                                    "ease-in-bounce": "ease-in-bounce";
                                    "ease-out-sine": "ease-out-sine";
                                    "ease-out-quad": "ease-out-quad";
                                    "ease-out-cubic": "ease-out-cubic";
                                    "ease-out-quart": "ease-out-quart";
                                    "ease-out-quint": "ease-out-quint";
                                    "ease-out-expo": "ease-out-expo";
                                    "ease-out-circ": "ease-out-circ";
                                    "ease-out-back": "ease-out-back";
                                    "ease-out-elastic": "ease-out-elastic";
                                    "ease-out-bounce": "ease-out-bounce";
                                    "ease-in-out-sine": "ease-in-out-sine";
                                    "ease-in-out-quad": "ease-in-out-quad";
                                    "ease-in-out-cubic": "ease-in-out-cubic";
                                    "ease-in-out-quart": "ease-in-out-quart";
                                    "ease-in-out-quint": "ease-in-out-quint";
                                    "ease-in-out-expo": "ease-in-out-expo";
                                    "ease-in-out-circ": "ease-in-out-circ";
                                    "ease-in-out-back": "ease-in-out-back";
                                    "ease-in-out-elastic": "ease-in-out-elastic";
                                    "ease-in-out-bounce": "ease-in-out-bounce";
                                    ease: "ease";
                                    "ease-in": "ease-in";
                                    "ease-out": "ease-out";
                                    "ease-in-out": "ease-in-out";
                                }>, z.ZodLiteral<"step">, z.ZodObject<{
                                    type: z.ZodLiteral<"cubic-bezier">;
                                    x1: z.ZodNumber;
                                    y1: z.ZodNumber;
                                    x2: z.ZodNumber;
                                    y2: z.ZodNumber;
                                }, z.core.$strict>]>>;
                            }, z.core.$strict>>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>>;
                    mode: z.ZodEnum<{
                        set: "set";
                        coverage: "coverage";
                    }>;
                    nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
                    corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        mask: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodBoolean;
            transparency: z.ZodNumber;
            alphaProcessing: z.ZodEnum<{
                none: "none";
                premultiply: "premultiply";
                unpremultiply: "unpremultiply";
            }>;
            stroke: z.ZodObject<{
                style: z.ZodEnum<{
                    none: "none";
                    solid: "solid";
                    dashed: "dashed";
                }>;
                color: z.ZodString;
                width: z.ZodNumber;
                placement: z.ZodNumber;
                dashLength: z.ZodNumber;
                dashGap: z.ZodNumber;
                dashOffset: z.ZodNumber;
            }, z.core.$strict>;
            animation: z.ZodOptional<z.ZodObject<{
                tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                    timing: z.ZodEnum<{
                        progress: "progress";
                        microseconds: "microseconds";
                    }>;
                    points: z.ZodArray<z.ZodObject<{
                        time: z.ZodNumber;
                        value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                        easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                            linear: "linear";
                            "ease-in-sine": "ease-in-sine";
                            "ease-in-quad": "ease-in-quad";
                            "ease-in-cubic": "ease-in-cubic";
                            "ease-in-quart": "ease-in-quart";
                            "ease-in-quint": "ease-in-quint";
                            "ease-in-expo": "ease-in-expo";
                            "ease-in-circ": "ease-in-circ";
                            "ease-in-back": "ease-in-back";
                            "ease-in-elastic": "ease-in-elastic";
                            "ease-in-bounce": "ease-in-bounce";
                            "ease-out-sine": "ease-out-sine";
                            "ease-out-quad": "ease-out-quad";
                            "ease-out-cubic": "ease-out-cubic";
                            "ease-out-quart": "ease-out-quart";
                            "ease-out-quint": "ease-out-quint";
                            "ease-out-expo": "ease-out-expo";
                            "ease-out-circ": "ease-out-circ";
                            "ease-out-back": "ease-out-back";
                            "ease-out-elastic": "ease-out-elastic";
                            "ease-out-bounce": "ease-out-bounce";
                            "ease-in-out-sine": "ease-in-out-sine";
                            "ease-in-out-quad": "ease-in-out-quad";
                            "ease-in-out-cubic": "ease-in-out-cubic";
                            "ease-in-out-quart": "ease-in-out-quart";
                            "ease-in-out-quint": "ease-in-out-quint";
                            "ease-in-out-expo": "ease-in-out-expo";
                            "ease-in-out-circ": "ease-in-out-circ";
                            "ease-in-out-back": "ease-in-out-back";
                            "ease-in-out-elastic": "ease-in-out-elastic";
                            "ease-in-out-bounce": "ease-in-out-bounce";
                            ease: "ease";
                            "ease-in": "ease-in";
                            "ease-out": "ease-out";
                            "ease-in-out": "ease-in-out";
                        }>, z.ZodLiteral<"step">, z.ZodObject<{
                            type: z.ZodLiteral<"cubic-bezier">;
                            x1: z.ZodNumber;
                            y1: z.ZodNumber;
                            x2: z.ZodNumber;
                            y2: z.ZodNumber;
                        }, z.core.$strict>]>>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
            mode: z.ZodEnum<{
                set: "set";
                coverage: "coverage";
            }>;
            nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
            corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
        }, z.core.$strict>>;
        animation: z.ZodOptional<z.ZodObject<{
            tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                timing: z.ZodEnum<{
                    progress: "progress";
                    microseconds: "microseconds";
                }>;
                points: z.ZodArray<z.ZodObject<{
                    time: z.ZodNumber;
                    value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                    easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                        linear: "linear";
                        "ease-in-sine": "ease-in-sine";
                        "ease-in-quad": "ease-in-quad";
                        "ease-in-cubic": "ease-in-cubic";
                        "ease-in-quart": "ease-in-quart";
                        "ease-in-quint": "ease-in-quint";
                        "ease-in-expo": "ease-in-expo";
                        "ease-in-circ": "ease-in-circ";
                        "ease-in-back": "ease-in-back";
                        "ease-in-elastic": "ease-in-elastic";
                        "ease-in-bounce": "ease-in-bounce";
                        "ease-out-sine": "ease-out-sine";
                        "ease-out-quad": "ease-out-quad";
                        "ease-out-cubic": "ease-out-cubic";
                        "ease-out-quart": "ease-out-quart";
                        "ease-out-quint": "ease-out-quint";
                        "ease-out-expo": "ease-out-expo";
                        "ease-out-circ": "ease-out-circ";
                        "ease-out-back": "ease-out-back";
                        "ease-out-elastic": "ease-out-elastic";
                        "ease-out-bounce": "ease-out-bounce";
                        "ease-in-out-sine": "ease-in-out-sine";
                        "ease-in-out-quad": "ease-in-out-quad";
                        "ease-in-out-cubic": "ease-in-out-cubic";
                        "ease-in-out-quart": "ease-in-out-quart";
                        "ease-in-out-quint": "ease-in-out-quint";
                        "ease-in-out-expo": "ease-in-out-expo";
                        "ease-in-out-circ": "ease-in-out-circ";
                        "ease-in-out-back": "ease-in-out-back";
                        "ease-in-out-elastic": "ease-in-out-elastic";
                        "ease-in-out-bounce": "ease-in-out-bounce";
                        ease: "ease";
                        "ease-in": "ease-in";
                        "ease-out": "ease-out";
                        "ease-in-out": "ease-in-out";
                    }>, z.ZodLiteral<"step">, z.ZodObject<{
                        type: z.ZodLiteral<"cubic-bezier">;
                        x1: z.ZodNumber;
                        y1: z.ZodNumber;
                        x2: z.ZodNumber;
                        y2: z.ZodNumber;
                    }, z.core.$strict>]>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        composite: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            opacity: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            blendingMode: z.ZodCodec<z.ZodOptional<z.ZodEnum<{
                normal: "normal";
                color: "color";
                "color-burn": "color-burn";
                "color-dodge": "color-dodge";
                darken: "darken";
                difference: "difference";
                exclusion: "exclusion";
                "hard-light": "hard-light";
                hue: "hue";
                lighten: "lighten";
                luminosity: "luminosity";
                multiply: "multiply";
                overlay: "overlay";
                saturation: "saturation";
                screen: "screen";
                "soft-light": "soft-light";
            }>>, z.ZodEnum<{
                normal: "normal";
                color: "color";
                "color-burn": "color-burn";
                "color-dodge": "color-dodge";
                darken: "darken";
                difference: "difference";
                exclusion: "exclusion";
                "hard-light": "hard-light";
                hue: "hue";
                lighten: "lighten";
                luminosity: "luminosity";
                multiply: "multiply";
                overlay: "overlay";
                saturation: "saturation";
                screen: "screen";
                "soft-light": "soft-light";
            }>>;
            borderRadius: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        }, z.core.$strict>>;
        transform: z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            flipHorizontal: z.ZodOptional<z.ZodBoolean>;
            flipVertical: z.ZodOptional<z.ZodBoolean>;
            height: z.ZodNumber;
            left: z.ZodNumber;
            rotation: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            top: z.ZodNumber;
            width: z.ZodNumber;
        }, z.core.$strict>;
        durationFrames: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        fadeInDurationFrames: z.ZodDefault<z.ZodOptional<z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>>;
        fadeOutDurationFrames: z.ZodDefault<z.ZodOptional<z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>>;
        id: z.ZodString;
        startFrame: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        appearance: z.ZodOptional<z.ZodObject<{
            beauty: z.ZodOptional<z.ZodObject<{
                enabled: z.ZodBoolean;
                settings: z.ZodObject<{
                    mode: z.ZodEnum<{
                        individual: "individual";
                        unified: "unified";
                    }>;
                    groups: z.ZodRecord<z.ZodString, z.ZodBoolean>;
                    global: z.ZodRecord<z.ZodString, z.ZodNumber>;
                    people: z.ZodRecord<z.ZodString, z.ZodRecord<z.ZodString, z.ZodNumber>>;
                    skinTone: z.ZodObject<{
                        id: z.ZodNullable<z.ZodString>;
                        temperature: z.ZodNumber;
                        amount: z.ZodNumber;
                    }, z.core.$strict>;
                    makeup: z.ZodRecord<z.ZodString, z.ZodObject<{
                        selected: z.ZodRecord<z.ZodString, z.ZodObject<{
                            id: z.ZodString;
                            amount: z.ZodNumber;
                        }, z.core.$strict>>;
                        disabledParts: z.ZodArray<z.ZodString>;
                    }, z.core.$strict>>;
                    preset: z.ZodNullable<z.ZodObject<{
                        id: z.ZodString;
                        amount: z.ZodNumber;
                    }, z.core.$strict>>;
                    manual: z.ZodObject<{
                        tool: z.ZodEnum<{
                            smooth: "smooth";
                            liquify: "liquify";
                            blemish: "blemish";
                        }>;
                        size: z.ZodNumber;
                        strength: z.ZodNumber;
                        erase: z.ZodBoolean;
                        protectFeatures: z.ZodBoolean;
                        strokes: z.ZodArray<z.ZodObject<{
                            id: z.ZodString;
                            personId: z.ZodString;
                            space: z.ZodDefault<z.ZodEnum<{
                                source: "source";
                                "face-uv": "face-uv";
                            }>>;
                            tool: z.ZodEnum<{
                                smooth: "smooth";
                                liquify: "liquify";
                                blemish: "blemish";
                            }>;
                            points: z.ZodArray<z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>>;
                            size: z.ZodNumber;
                            strength: z.ZodNumber;
                            erase: z.ZodBoolean;
                        }, z.core.$strict>>;
                    }, z.core.$strict>;
                    bodyRegions: z.ZodArray<z.ZodObject<{
                        id: z.ZodString;
                        tool: z.ZodEnum<{
                            scale: "scale";
                            stretch: "stretch";
                            slim: "slim";
                        }>;
                        center: z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>;
                        size: z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>;
                        rotation: z.ZodNumber;
                        amount: z.ZodNumber;
                    }, z.core.$strict>>;
                }, z.core.$strict>;
            }, z.core.$strict>>;
            body: z.ZodOptional<z.ZodObject<{
                enabled: z.ZodBoolean;
                settings: z.ZodObject<{
                    mode: z.ZodEnum<{
                        individual: "individual";
                        unified: "unified";
                    }>;
                    groups: z.ZodRecord<z.ZodString, z.ZodBoolean>;
                    global: z.ZodRecord<z.ZodString, z.ZodNumber>;
                    people: z.ZodRecord<z.ZodString, z.ZodRecord<z.ZodString, z.ZodNumber>>;
                    skinTone: z.ZodObject<{
                        id: z.ZodNullable<z.ZodString>;
                        temperature: z.ZodNumber;
                        amount: z.ZodNumber;
                    }, z.core.$strict>;
                    makeup: z.ZodRecord<z.ZodString, z.ZodObject<{
                        selected: z.ZodRecord<z.ZodString, z.ZodObject<{
                            id: z.ZodString;
                            amount: z.ZodNumber;
                        }, z.core.$strict>>;
                        disabledParts: z.ZodArray<z.ZodString>;
                    }, z.core.$strict>>;
                    preset: z.ZodNullable<z.ZodObject<{
                        id: z.ZodString;
                        amount: z.ZodNumber;
                    }, z.core.$strict>>;
                    manual: z.ZodObject<{
                        tool: z.ZodEnum<{
                            smooth: "smooth";
                            liquify: "liquify";
                            blemish: "blemish";
                        }>;
                        size: z.ZodNumber;
                        strength: z.ZodNumber;
                        erase: z.ZodBoolean;
                        protectFeatures: z.ZodBoolean;
                        strokes: z.ZodArray<z.ZodObject<{
                            id: z.ZodString;
                            personId: z.ZodString;
                            space: z.ZodDefault<z.ZodEnum<{
                                source: "source";
                                "face-uv": "face-uv";
                            }>>;
                            tool: z.ZodEnum<{
                                smooth: "smooth";
                                liquify: "liquify";
                                blemish: "blemish";
                            }>;
                            points: z.ZodArray<z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>>;
                            size: z.ZodNumber;
                            strength: z.ZodNumber;
                            erase: z.ZodBoolean;
                        }, z.core.$strict>>;
                    }, z.core.$strict>;
                    bodyRegions: z.ZodArray<z.ZodObject<{
                        id: z.ZodString;
                        tool: z.ZodEnum<{
                            scale: "scale";
                            stretch: "stretch";
                            slim: "slim";
                        }>;
                        center: z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>;
                        size: z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>;
                        rotation: z.ZodNumber;
                        amount: z.ZodNumber;
                    }, z.core.$strict>>;
                }, z.core.$strict>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
    }, z.core.$strip>>;
    markers: z.ZodArray<z.ZodObject<{
        color: z.ZodEnum<{
            red: "red";
            green: "green";
            blue: "blue";
            cyan: "cyan";
            fuchsia: "fuchsia";
            pink: "pink";
            purple: "purple";
            yellow: "yellow";
        }>;
        durationFrames: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        id: z.ZodString;
        name: z.ZodNullable<z.ZodString>;
        note: z.ZodNullable<z.ZodString>;
        startFrame: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        target: z.ZodDiscriminatedUnion<[z.ZodObject<{
            assetId: z.ZodString;
            kind: z.ZodLiteral<"asset">;
        }, z.core.$strip>, z.ZodObject<{
            itemId: z.ZodString;
            kind: z.ZodLiteral<"item">;
        }, z.core.$strip>, z.ZodObject<{
            kind: z.ZodLiteral<"timeline">;
        }, z.core.$strip>, z.ZodObject<{
            kind: z.ZodLiteral<"track">;
            trackId: z.ZodString;
        }, z.core.$strip>], "kind">;
    }, z.core.$strip>>;
    motionGraphicItems: z.ZodArray<z.ZodObject<{
        assetId: z.ZodString;
        attributeOverrides: z.ZodNullable<z.ZodObject<{
            sourceVersion: z.ZodString;
            targets: z.ZodRecord<z.ZodString, z.ZodObject<{
                text: z.ZodOptional<z.ZodString>;
                style: z.ZodOptional<z.ZodObject<{
                    backgroundColor: z.ZodOptional<z.ZodString>;
                    color: z.ZodOptional<z.ZodString>;
                    fill: z.ZodOptional<z.ZodString>;
                    fontFamily: z.ZodOptional<z.ZodString>;
                    fontSize: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
                    fontWeight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
                    letterSpacing: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
                    lineHeight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    stroke: z.ZodOptional<z.ZodString>;
                    strokeWidth: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
                    textAlign: z.ZodOptional<z.ZodString>;
                }, z.core.$strip>>;
                transform: z.ZodOptional<z.ZodObject<{
                    rotate: z.ZodOptional<z.ZodNumber>;
                    scale: z.ZodOptional<z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>>;
                    translate: z.ZodOptional<z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>>;
                }, z.core.$strip>>;
                camera: z.ZodOptional<z.ZodObject<{
                    position: z.ZodObject<{
                        x: z.ZodNumber;
                        y: z.ZodNumber;
                        z: z.ZodNumber;
                    }, z.core.$strip>;
                    target: z.ZodObject<{
                        x: z.ZodNumber;
                        y: z.ZodNumber;
                        z: z.ZodNumber;
                    }, z.core.$strip>;
                }, z.core.$strip>>;
                objectTransform: z.ZodOptional<z.ZodObject<{
                    position: z.ZodOptional<z.ZodObject<{
                        x: z.ZodOptional<z.ZodNumber>;
                        y: z.ZodOptional<z.ZodNumber>;
                        z: z.ZodOptional<z.ZodNumber>;
                    }, z.core.$strip>>;
                    rotation: z.ZodOptional<z.ZodObject<{
                        x: z.ZodOptional<z.ZodNumber>;
                        y: z.ZodOptional<z.ZodNumber>;
                        z: z.ZodOptional<z.ZodNumber>;
                    }, z.core.$strip>>;
                    scale: z.ZodOptional<z.ZodObject<{
                        x: z.ZodOptional<z.ZodNumber>;
                        y: z.ZodOptional<z.ZodNumber>;
                        z: z.ZodOptional<z.ZodNumber>;
                    }, z.core.$strip>>;
                }, z.core.$strip>>;
            }, z.core.$strip>>;
        }, z.core.$strip>>;
        playbackRate: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        propertyOverrides: z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>;
        trackId: z.ZodString;
        type: z.ZodLiteral<"motion-graphic">;
        crop: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            top: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            right: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            bottom: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            left: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        }, z.core.$strict>>;
        keepAspectRatio: z.ZodBoolean;
        enabled: z.ZodOptional<z.ZodBoolean>;
        colorGrade: z.ZodOptional<z.ZodObject<{
            inputProfile: z.ZodOptional<z.ZodCustom<"auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5", "auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5">>;
            sourceLut: z.ZodOptional<z.ZodString>;
            enabled: z.ZodBoolean;
            corrections: z.ZodArray<z.ZodObject<{
                saturation: z.ZodOptional<z.ZodNumber>;
                fade: z.ZodOptional<z.ZodNumber>;
                temperature: z.ZodOptional<z.ZodNumber>;
                shadows: z.ZodOptional<z.ZodNumber>;
                brightness: z.ZodOptional<z.ZodNumber>;
                contrast: z.ZodOptional<z.ZodNumber>;
                highlights: z.ZodOptional<z.ZodNumber>;
                tint: z.ZodOptional<z.ZodNumber>;
                automaticColor: z.ZodOptional<z.ZodNullable<z.ZodObject<{
                    source: z.ZodObject<{
                        bands: z.ZodTuple<[z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>, z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>, z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>], null>;
                        estimates: z.ZodObject<{
                            brightness: z.ZodNumber;
                            contrast: z.ZodNumber;
                            highlights: z.ZodNumber;
                            shadows: z.ZodNumber;
                            saturation: z.ZodNumber;
                            tint: z.ZodNumber;
                            temperature: z.ZodNumber;
                            whites: z.ZodNumber;
                            blacks: z.ZodNumber;
                        }, z.core.$strict>;
                        mean: z.ZodNumber;
                        black: z.ZodNumber;
                        white: z.ZodNumber;
                    }, z.core.$strict>;
                    correction: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        strength: z.ZodNumber;
                    }, z.core.$strict>;
                    match: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        strength: z.ZodNumber;
                        reference: z.ZodOptional<z.ZodObject<{
                            name: z.ZodString;
                            timestamp: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
                            bands: z.ZodTuple<[z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>, z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>, z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>], null>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>;
                    smart: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        mode: z.ZodEnum<{
                            general: "general";
                            degray: "degray";
                        }>;
                        generalStrength: z.ZodNumber;
                        degrayStrength: z.ZodNumber;
                    }, z.core.$strict>;
                }, z.core.$strict>>>;
                basicEnabled: z.ZodOptional<z.ZodBoolean>;
                bleachBypass: z.ZodOptional<z.ZodNumber>;
                blueCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                clarity: z.ZodOptional<z.ZodNumber>;
                colorBlend: z.ZodOptional<z.ZodNumber>;
                coreLook: z.ZodOptional<z.ZodCustom<"cinematic" | "neutral", "cinematic" | "neutral">>;
                creativeEnabled: z.ZodOptional<z.ZodBoolean>;
                curvesEnabled: z.ZodOptional<z.ZodBoolean>;
                damageDustCount: z.ZodOptional<z.ZodNumber>;
                damageDustDiameter: z.ZodOptional<z.ZodNumber>;
                damageEnabled: z.ZodOptional<z.ZodBoolean>;
                damageScratchCount: z.ZodOptional<z.ZodNumber>;
                damageScratchDarkening: z.ZodOptional<z.ZodNumber>;
                damageScratchLightening: z.ZodOptional<z.ZodNumber>;
                damageScratchWidth: z.ZodOptional<z.ZodNumber>;
                damageSeed: z.ZodOptional<z.ZodNumber>;
                effectsBlend: z.ZodOptional<z.ZodNumber>;
                exposure: z.ZodOptional<z.ZodNumber>;
                fadeRolloff: z.ZodOptional<z.ZodNumber>;
                filmEffectsEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGateCurvature: z.ZodOptional<z.ZodNumber>;
                filmGateCurvatureEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGateEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGatePadding: z.ZodOptional<z.ZodNumber>;
                filmGateRatio: z.ZodOptional<z.ZodNumber>;
                filmGateSoftness: z.ZodOptional<z.ZodNumber>;
                filmLookBlend: z.ZodOptional<z.ZodNumber>;
                flickerDown: z.ZodOptional<z.ZodNumber>;
                flickerEnabled: z.ZodOptional<z.ZodBoolean>;
                flickerFrames: z.ZodOptional<z.ZodNumber>;
                flickerSeed: z.ZodOptional<z.ZodNumber>;
                flickerUp: z.ZodOptional<z.ZodNumber>;
                gain_b: z.ZodOptional<z.ZodNumber>;
                gain_g: z.ZodOptional<z.ZodNumber>;
                gain_r: z.ZodOptional<z.ZodNumber>;
                gamma_b: z.ZodOptional<z.ZodNumber>;
                gamma_g: z.ZodOptional<z.ZodNumber>;
                gamma_r: z.ZodOptional<z.ZodNumber>;
                grainAmount: z.ZodOptional<z.ZodNumber>;
                grainApplyToBlack: z.ZodOptional<z.ZodBoolean>;
                grainEnabled: z.ZodOptional<z.ZodBoolean>;
                grainImageDefocus: z.ZodOptional<z.ZodNumber>;
                grainSaturation: z.ZodOptional<z.ZodNumber>;
                grainSize: z.ZodOptional<z.ZodNumber>;
                grainSoftness: z.ZodOptional<z.ZodNumber>;
                greenCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hslEnabled: z.ZodOptional<z.ZodBoolean>;
                hslHueAqua: z.ZodOptional<z.ZodNumber>;
                hslHueBlue: z.ZodOptional<z.ZodNumber>;
                hslHueGreen: z.ZodOptional<z.ZodNumber>;
                hslHueMagenta: z.ZodOptional<z.ZodNumber>;
                hslHueOrange: z.ZodOptional<z.ZodNumber>;
                hslHuePurple: z.ZodOptional<z.ZodNumber>;
                hslHueRed: z.ZodOptional<z.ZodNumber>;
                hslHueYellow: z.ZodOptional<z.ZodNumber>;
                hslLuminanceAqua: z.ZodOptional<z.ZodNumber>;
                hslLuminanceBlue: z.ZodOptional<z.ZodNumber>;
                hslLuminanceGreen: z.ZodOptional<z.ZodNumber>;
                hslLuminanceMagenta: z.ZodOptional<z.ZodNumber>;
                hslLuminanceOrange: z.ZodOptional<z.ZodNumber>;
                hslLuminancePurple: z.ZodOptional<z.ZodNumber>;
                hslLuminanceRed: z.ZodOptional<z.ZodNumber>;
                hslLuminanceYellow: z.ZodOptional<z.ZodNumber>;
                hslSaturationAqua: z.ZodOptional<z.ZodNumber>;
                hslSaturationBlue: z.ZodOptional<z.ZodNumber>;
                hslSaturationGreen: z.ZodOptional<z.ZodNumber>;
                hslSaturationMagenta: z.ZodOptional<z.ZodNumber>;
                hslSaturationOrange: z.ZodOptional<z.ZodNumber>;
                hslSaturationPurple: z.ZodOptional<z.ZodNumber>;
                hslSaturationRed: z.ZodOptional<z.ZodNumber>;
                hslSaturationYellow: z.ZodOptional<z.ZodNumber>;
                hueVsHueCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hueVsLuminanceCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hueVsSaturationCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                lift_b: z.ZodOptional<z.ZodNumber>;
                lift_g: z.ZodOptional<z.ZodNumber>;
                lift_r: z.ZodOptional<z.ZodNumber>;
                lookLut: z.ZodOptional<z.ZodString>;
                lookLutIntensity: z.ZodOptional<z.ZodNumber>;
                luminanceCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                redCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                rgbCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                richness: z.ZodOptional<z.ZodNumber>;
                skinBias: z.ZodOptional<z.ZodNumber>;
                splitAmount: z.ZodOptional<z.ZodNumber>;
                splitEnabled: z.ZodOptional<z.ZodBoolean>;
                splitHue: z.ZodOptional<z.ZodNumber>;
                splitMode: z.ZodOptional<z.ZodCustom<"strong" | "natural", "strong" | "natural">>;
                splitPivot: z.ZodOptional<z.ZodNumber>;
                subtractiveSat: z.ZodOptional<z.ZodNumber>;
                vignetteAmount: z.ZodOptional<z.ZodNumber>;
                vignetteEnabled: z.ZodOptional<z.ZodBoolean>;
                vignetteSize: z.ZodOptional<z.ZodNumber>;
                vignetteSoftness: z.ZodOptional<z.ZodNumber>;
                wheelsEnabled: z.ZodOptional<z.ZodBoolean>;
                id: z.ZodString;
                name: z.ZodOptional<z.ZodString>;
                enabled: z.ZodBoolean;
                mask: z.ZodOptional<z.ZodObject<{
                    enabled: z.ZodBoolean;
                    transparency: z.ZodNumber;
                    alphaProcessing: z.ZodEnum<{
                        none: "none";
                        premultiply: "premultiply";
                        unpremultiply: "unpremultiply";
                    }>;
                    stroke: z.ZodObject<{
                        style: z.ZodEnum<{
                            none: "none";
                            solid: "solid";
                            dashed: "dashed";
                        }>;
                        color: z.ZodString;
                        width: z.ZodNumber;
                        placement: z.ZodNumber;
                        dashLength: z.ZodNumber;
                        dashGap: z.ZodNumber;
                        dashOffset: z.ZodNumber;
                    }, z.core.$strict>;
                    animation: z.ZodOptional<z.ZodObject<{
                        tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                            timing: z.ZodEnum<{
                                progress: "progress";
                                microseconds: "microseconds";
                            }>;
                            points: z.ZodArray<z.ZodObject<{
                                time: z.ZodNumber;
                                value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                                easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                                    linear: "linear";
                                    "ease-in-sine": "ease-in-sine";
                                    "ease-in-quad": "ease-in-quad";
                                    "ease-in-cubic": "ease-in-cubic";
                                    "ease-in-quart": "ease-in-quart";
                                    "ease-in-quint": "ease-in-quint";
                                    "ease-in-expo": "ease-in-expo";
                                    "ease-in-circ": "ease-in-circ";
                                    "ease-in-back": "ease-in-back";
                                    "ease-in-elastic": "ease-in-elastic";
                                    "ease-in-bounce": "ease-in-bounce";
                                    "ease-out-sine": "ease-out-sine";
                                    "ease-out-quad": "ease-out-quad";
                                    "ease-out-cubic": "ease-out-cubic";
                                    "ease-out-quart": "ease-out-quart";
                                    "ease-out-quint": "ease-out-quint";
                                    "ease-out-expo": "ease-out-expo";
                                    "ease-out-circ": "ease-out-circ";
                                    "ease-out-back": "ease-out-back";
                                    "ease-out-elastic": "ease-out-elastic";
                                    "ease-out-bounce": "ease-out-bounce";
                                    "ease-in-out-sine": "ease-in-out-sine";
                                    "ease-in-out-quad": "ease-in-out-quad";
                                    "ease-in-out-cubic": "ease-in-out-cubic";
                                    "ease-in-out-quart": "ease-in-out-quart";
                                    "ease-in-out-quint": "ease-in-out-quint";
                                    "ease-in-out-expo": "ease-in-out-expo";
                                    "ease-in-out-circ": "ease-in-out-circ";
                                    "ease-in-out-back": "ease-in-out-back";
                                    "ease-in-out-elastic": "ease-in-out-elastic";
                                    "ease-in-out-bounce": "ease-in-out-bounce";
                                    ease: "ease";
                                    "ease-in": "ease-in";
                                    "ease-out": "ease-out";
                                    "ease-in-out": "ease-in-out";
                                }>, z.ZodLiteral<"step">, z.ZodObject<{
                                    type: z.ZodLiteral<"cubic-bezier">;
                                    x1: z.ZodNumber;
                                    y1: z.ZodNumber;
                                    x2: z.ZodNumber;
                                    y2: z.ZodNumber;
                                }, z.core.$strict>]>>;
                            }, z.core.$strict>>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>>;
                    mode: z.ZodEnum<{
                        set: "set";
                        coverage: "coverage";
                    }>;
                    nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
                    corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        mask: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodBoolean;
            transparency: z.ZodNumber;
            alphaProcessing: z.ZodEnum<{
                none: "none";
                premultiply: "premultiply";
                unpremultiply: "unpremultiply";
            }>;
            stroke: z.ZodObject<{
                style: z.ZodEnum<{
                    none: "none";
                    solid: "solid";
                    dashed: "dashed";
                }>;
                color: z.ZodString;
                width: z.ZodNumber;
                placement: z.ZodNumber;
                dashLength: z.ZodNumber;
                dashGap: z.ZodNumber;
                dashOffset: z.ZodNumber;
            }, z.core.$strict>;
            animation: z.ZodOptional<z.ZodObject<{
                tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                    timing: z.ZodEnum<{
                        progress: "progress";
                        microseconds: "microseconds";
                    }>;
                    points: z.ZodArray<z.ZodObject<{
                        time: z.ZodNumber;
                        value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                        easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                            linear: "linear";
                            "ease-in-sine": "ease-in-sine";
                            "ease-in-quad": "ease-in-quad";
                            "ease-in-cubic": "ease-in-cubic";
                            "ease-in-quart": "ease-in-quart";
                            "ease-in-quint": "ease-in-quint";
                            "ease-in-expo": "ease-in-expo";
                            "ease-in-circ": "ease-in-circ";
                            "ease-in-back": "ease-in-back";
                            "ease-in-elastic": "ease-in-elastic";
                            "ease-in-bounce": "ease-in-bounce";
                            "ease-out-sine": "ease-out-sine";
                            "ease-out-quad": "ease-out-quad";
                            "ease-out-cubic": "ease-out-cubic";
                            "ease-out-quart": "ease-out-quart";
                            "ease-out-quint": "ease-out-quint";
                            "ease-out-expo": "ease-out-expo";
                            "ease-out-circ": "ease-out-circ";
                            "ease-out-back": "ease-out-back";
                            "ease-out-elastic": "ease-out-elastic";
                            "ease-out-bounce": "ease-out-bounce";
                            "ease-in-out-sine": "ease-in-out-sine";
                            "ease-in-out-quad": "ease-in-out-quad";
                            "ease-in-out-cubic": "ease-in-out-cubic";
                            "ease-in-out-quart": "ease-in-out-quart";
                            "ease-in-out-quint": "ease-in-out-quint";
                            "ease-in-out-expo": "ease-in-out-expo";
                            "ease-in-out-circ": "ease-in-out-circ";
                            "ease-in-out-back": "ease-in-out-back";
                            "ease-in-out-elastic": "ease-in-out-elastic";
                            "ease-in-out-bounce": "ease-in-out-bounce";
                            ease: "ease";
                            "ease-in": "ease-in";
                            "ease-out": "ease-out";
                            "ease-in-out": "ease-in-out";
                        }>, z.ZodLiteral<"step">, z.ZodObject<{
                            type: z.ZodLiteral<"cubic-bezier">;
                            x1: z.ZodNumber;
                            y1: z.ZodNumber;
                            x2: z.ZodNumber;
                            y2: z.ZodNumber;
                        }, z.core.$strict>]>>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
            mode: z.ZodEnum<{
                set: "set";
                coverage: "coverage";
            }>;
            nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
            corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
        }, z.core.$strict>>;
        animation: z.ZodOptional<z.ZodObject<{
            tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                timing: z.ZodEnum<{
                    progress: "progress";
                    microseconds: "microseconds";
                }>;
                points: z.ZodArray<z.ZodObject<{
                    time: z.ZodNumber;
                    value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                    easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                        linear: "linear";
                        "ease-in-sine": "ease-in-sine";
                        "ease-in-quad": "ease-in-quad";
                        "ease-in-cubic": "ease-in-cubic";
                        "ease-in-quart": "ease-in-quart";
                        "ease-in-quint": "ease-in-quint";
                        "ease-in-expo": "ease-in-expo";
                        "ease-in-circ": "ease-in-circ";
                        "ease-in-back": "ease-in-back";
                        "ease-in-elastic": "ease-in-elastic";
                        "ease-in-bounce": "ease-in-bounce";
                        "ease-out-sine": "ease-out-sine";
                        "ease-out-quad": "ease-out-quad";
                        "ease-out-cubic": "ease-out-cubic";
                        "ease-out-quart": "ease-out-quart";
                        "ease-out-quint": "ease-out-quint";
                        "ease-out-expo": "ease-out-expo";
                        "ease-out-circ": "ease-out-circ";
                        "ease-out-back": "ease-out-back";
                        "ease-out-elastic": "ease-out-elastic";
                        "ease-out-bounce": "ease-out-bounce";
                        "ease-in-out-sine": "ease-in-out-sine";
                        "ease-in-out-quad": "ease-in-out-quad";
                        "ease-in-out-cubic": "ease-in-out-cubic";
                        "ease-in-out-quart": "ease-in-out-quart";
                        "ease-in-out-quint": "ease-in-out-quint";
                        "ease-in-out-expo": "ease-in-out-expo";
                        "ease-in-out-circ": "ease-in-out-circ";
                        "ease-in-out-back": "ease-in-out-back";
                        "ease-in-out-elastic": "ease-in-out-elastic";
                        "ease-in-out-bounce": "ease-in-out-bounce";
                        ease: "ease";
                        "ease-in": "ease-in";
                        "ease-out": "ease-out";
                        "ease-in-out": "ease-in-out";
                    }>, z.ZodLiteral<"step">, z.ZodObject<{
                        type: z.ZodLiteral<"cubic-bezier">;
                        x1: z.ZodNumber;
                        y1: z.ZodNumber;
                        x2: z.ZodNumber;
                        y2: z.ZodNumber;
                    }, z.core.$strict>]>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        composite: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            opacity: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            blendingMode: z.ZodCodec<z.ZodOptional<z.ZodEnum<{
                normal: "normal";
                color: "color";
                "color-burn": "color-burn";
                "color-dodge": "color-dodge";
                darken: "darken";
                difference: "difference";
                exclusion: "exclusion";
                "hard-light": "hard-light";
                hue: "hue";
                lighten: "lighten";
                luminosity: "luminosity";
                multiply: "multiply";
                overlay: "overlay";
                saturation: "saturation";
                screen: "screen";
                "soft-light": "soft-light";
            }>>, z.ZodEnum<{
                normal: "normal";
                color: "color";
                "color-burn": "color-burn";
                "color-dodge": "color-dodge";
                darken: "darken";
                difference: "difference";
                exclusion: "exclusion";
                "hard-light": "hard-light";
                hue: "hue";
                lighten: "lighten";
                luminosity: "luminosity";
                multiply: "multiply";
                overlay: "overlay";
                saturation: "saturation";
                screen: "screen";
                "soft-light": "soft-light";
            }>>;
            borderRadius: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        }, z.core.$strict>>;
        transform: z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            flipHorizontal: z.ZodOptional<z.ZodBoolean>;
            flipVertical: z.ZodOptional<z.ZodBoolean>;
            height: z.ZodNumber;
            left: z.ZodNumber;
            rotation: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            top: z.ZodNumber;
            width: z.ZodNumber;
        }, z.core.$strict>;
        durationFrames: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        fadeInDurationFrames: z.ZodDefault<z.ZodOptional<z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>>;
        fadeOutDurationFrames: z.ZodDefault<z.ZodOptional<z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>>;
        id: z.ZodString;
        startFrame: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        capabilities: z.ZodOptional<z.ZodType<import("./processing-capabilities.ts").ProcessingCapabilityItem[], unknown, z.core.$ZodTypeInternals<import("./processing-capabilities.ts").ProcessingCapabilityItem[], unknown>>>;
    }, z.core.$strip>>;
    name: z.ZodString;
    originalAspectRatio: z.ZodOptional<z.ZodNullable<z.ZodNumber>>;
    pixelEffectItems: z.ZodArray<z.ZodObject<{
        mask: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodBoolean;
            transparency: z.ZodNumber;
            alphaProcessing: z.ZodEnum<{
                none: "none";
                premultiply: "premultiply";
                unpremultiply: "unpremultiply";
            }>;
            stroke: z.ZodObject<{
                style: z.ZodEnum<{
                    none: "none";
                    solid: "solid";
                    dashed: "dashed";
                }>;
                color: z.ZodString;
                width: z.ZodNumber;
                placement: z.ZodNumber;
                dashLength: z.ZodNumber;
                dashGap: z.ZodNumber;
                dashOffset: z.ZodNumber;
            }, z.core.$strict>;
            animation: z.ZodOptional<z.ZodObject<{
                tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                    timing: z.ZodEnum<{
                        progress: "progress";
                        microseconds: "microseconds";
                    }>;
                    points: z.ZodArray<z.ZodObject<{
                        time: z.ZodNumber;
                        value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                        easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                            linear: "linear";
                            "ease-in-sine": "ease-in-sine";
                            "ease-in-quad": "ease-in-quad";
                            "ease-in-cubic": "ease-in-cubic";
                            "ease-in-quart": "ease-in-quart";
                            "ease-in-quint": "ease-in-quint";
                            "ease-in-expo": "ease-in-expo";
                            "ease-in-circ": "ease-in-circ";
                            "ease-in-back": "ease-in-back";
                            "ease-in-elastic": "ease-in-elastic";
                            "ease-in-bounce": "ease-in-bounce";
                            "ease-out-sine": "ease-out-sine";
                            "ease-out-quad": "ease-out-quad";
                            "ease-out-cubic": "ease-out-cubic";
                            "ease-out-quart": "ease-out-quart";
                            "ease-out-quint": "ease-out-quint";
                            "ease-out-expo": "ease-out-expo";
                            "ease-out-circ": "ease-out-circ";
                            "ease-out-back": "ease-out-back";
                            "ease-out-elastic": "ease-out-elastic";
                            "ease-out-bounce": "ease-out-bounce";
                            "ease-in-out-sine": "ease-in-out-sine";
                            "ease-in-out-quad": "ease-in-out-quad";
                            "ease-in-out-cubic": "ease-in-out-cubic";
                            "ease-in-out-quart": "ease-in-out-quart";
                            "ease-in-out-quint": "ease-in-out-quint";
                            "ease-in-out-expo": "ease-in-out-expo";
                            "ease-in-out-circ": "ease-in-out-circ";
                            "ease-in-out-back": "ease-in-out-back";
                            "ease-in-out-elastic": "ease-in-out-elastic";
                            "ease-in-out-bounce": "ease-in-out-bounce";
                            ease: "ease";
                            "ease-in": "ease-in";
                            "ease-out": "ease-out";
                            "ease-in-out": "ease-in-out";
                        }>, z.ZodLiteral<"step">, z.ZodObject<{
                            type: z.ZodLiteral<"cubic-bezier">;
                            x1: z.ZodNumber;
                            y1: z.ZodNumber;
                            x2: z.ZodNumber;
                            y2: z.ZodNumber;
                        }, z.core.$strict>]>>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
            mode: z.ZodEnum<{
                set: "set";
                coverage: "coverage";
            }>;
            nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
            corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
        }, z.core.$strict>>;
        elementOverrides: z.ZodOptional<z.ZodNullable<z.ZodObject<{
            sourceVersion: z.ZodString;
            targets: z.ZodRecord<z.ZodString, z.ZodObject<{
                text: z.ZodOptional<z.ZodString>;
                style: z.ZodOptional<z.ZodObject<{
                    backgroundColor: z.ZodOptional<z.ZodString>;
                    color: z.ZodOptional<z.ZodString>;
                    fill: z.ZodOptional<z.ZodString>;
                    fontFamily: z.ZodOptional<z.ZodString>;
                    fontSize: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
                    fontWeight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
                    letterSpacing: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
                    lineHeight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    stroke: z.ZodOptional<z.ZodString>;
                    strokeWidth: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
                    textAlign: z.ZodOptional<z.ZodString>;
                }, z.core.$strip>>;
                transform: z.ZodOptional<z.ZodObject<{
                    rotate: z.ZodOptional<z.ZodNumber>;
                    scale: z.ZodOptional<z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>>;
                    translate: z.ZodOptional<z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>>;
                }, z.core.$strip>>;
            }, z.core.$strip>>;
        }, z.core.$strip>>>;
        animation: z.ZodOptional<z.ZodObject<{
            tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                timing: z.ZodEnum<{
                    progress: "progress";
                    microseconds: "microseconds";
                }>;
                points: z.ZodArray<z.ZodObject<{
                    time: z.ZodNumber;
                    value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                    easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                        linear: "linear";
                        "ease-in-sine": "ease-in-sine";
                        "ease-in-quad": "ease-in-quad";
                        "ease-in-cubic": "ease-in-cubic";
                        "ease-in-quart": "ease-in-quart";
                        "ease-in-quint": "ease-in-quint";
                        "ease-in-expo": "ease-in-expo";
                        "ease-in-circ": "ease-in-circ";
                        "ease-in-back": "ease-in-back";
                        "ease-in-elastic": "ease-in-elastic";
                        "ease-in-bounce": "ease-in-bounce";
                        "ease-out-sine": "ease-out-sine";
                        "ease-out-quad": "ease-out-quad";
                        "ease-out-cubic": "ease-out-cubic";
                        "ease-out-quart": "ease-out-quart";
                        "ease-out-quint": "ease-out-quint";
                        "ease-out-expo": "ease-out-expo";
                        "ease-out-circ": "ease-out-circ";
                        "ease-out-back": "ease-out-back";
                        "ease-out-elastic": "ease-out-elastic";
                        "ease-out-bounce": "ease-out-bounce";
                        "ease-in-out-sine": "ease-in-out-sine";
                        "ease-in-out-quad": "ease-in-out-quad";
                        "ease-in-out-cubic": "ease-in-out-cubic";
                        "ease-in-out-quart": "ease-in-out-quart";
                        "ease-in-out-quint": "ease-in-out-quint";
                        "ease-in-out-expo": "ease-in-out-expo";
                        "ease-in-out-circ": "ease-in-out-circ";
                        "ease-in-out-back": "ease-in-out-back";
                        "ease-in-out-elastic": "ease-in-out-elastic";
                        "ease-in-out-bounce": "ease-in-out-bounce";
                        ease: "ease";
                        "ease-in": "ease-in";
                        "ease-out": "ease-out";
                        "ease-in-out": "ease-in-out";
                    }>, z.ZodLiteral<"step">, z.ZodObject<{
                        type: z.ZodLiteral<"cubic-bezier">;
                        x1: z.ZodNumber;
                        y1: z.ZodNumber;
                        x2: z.ZodNumber;
                        y2: z.ZodNumber;
                    }, z.core.$strict>]>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        assetId: z.ZodString;
        durationFrames: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        enabled: z.ZodOptional<z.ZodBoolean>;
        id: z.ZodString;
        processing: z.ZodOptional<z.ZodNever>;
        capabilities: z.ZodOptional<z.ZodType<import("./processing-capabilities.ts").ProcessingCapabilityItem[], unknown, z.core.$ZodTypeInternals<import("./processing-capabilities.ts").ProcessingCapabilityItem[], unknown>>>;
        propertyOverrides: z.ZodOptional<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>;
        sortOrder: z.ZodOptional<z.ZodNumber>;
        startFrame: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        target: z.ZodDiscriminatedUnion<[z.ZodObject<{
            kind: z.ZodLiteral<"track">;
            trackId: z.ZodString;
        }, z.core.$strip>, z.ZodObject<{
            kind: z.ZodLiteral<"item">;
            itemId: z.ZodString;
        }, z.core.$strip>], "kind">;
        type: z.ZodLiteral<"pixel-effect">;
    }, z.core.$strip>>;
    pixelTransitionItems: z.ZodArray<z.ZodObject<{
        type: z.ZodLiteral<"pixel-transition">;
        animation: z.ZodOptional<z.ZodObject<{
            tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                timing: z.ZodEnum<{
                    progress: "progress";
                    microseconds: "microseconds";
                }>;
                points: z.ZodArray<z.ZodObject<{
                    time: z.ZodNumber;
                    value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                    easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                        linear: "linear";
                        "ease-in-sine": "ease-in-sine";
                        "ease-in-quad": "ease-in-quad";
                        "ease-in-cubic": "ease-in-cubic";
                        "ease-in-quart": "ease-in-quart";
                        "ease-in-quint": "ease-in-quint";
                        "ease-in-expo": "ease-in-expo";
                        "ease-in-circ": "ease-in-circ";
                        "ease-in-back": "ease-in-back";
                        "ease-in-elastic": "ease-in-elastic";
                        "ease-in-bounce": "ease-in-bounce";
                        "ease-out-sine": "ease-out-sine";
                        "ease-out-quad": "ease-out-quad";
                        "ease-out-cubic": "ease-out-cubic";
                        "ease-out-quart": "ease-out-quart";
                        "ease-out-quint": "ease-out-quint";
                        "ease-out-expo": "ease-out-expo";
                        "ease-out-circ": "ease-out-circ";
                        "ease-out-back": "ease-out-back";
                        "ease-out-elastic": "ease-out-elastic";
                        "ease-out-bounce": "ease-out-bounce";
                        "ease-in-out-sine": "ease-in-out-sine";
                        "ease-in-out-quad": "ease-in-out-quad";
                        "ease-in-out-cubic": "ease-in-out-cubic";
                        "ease-in-out-quart": "ease-in-out-quart";
                        "ease-in-out-quint": "ease-in-out-quint";
                        "ease-in-out-expo": "ease-in-out-expo";
                        "ease-in-out-circ": "ease-in-out-circ";
                        "ease-in-out-back": "ease-in-out-back";
                        "ease-in-out-elastic": "ease-in-out-elastic";
                        "ease-in-out-bounce": "ease-in-out-bounce";
                        ease: "ease";
                        "ease-in": "ease-in";
                        "ease-out": "ease-out";
                        "ease-in-out": "ease-in-out";
                    }>, z.ZodLiteral<"step">, z.ZodObject<{
                        type: z.ZodLiteral<"cubic-bezier">;
                        x1: z.ZodNumber;
                        y1: z.ZodNumber;
                        x2: z.ZodNumber;
                        y2: z.ZodNumber;
                    }, z.core.$strict>]>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        assetId: z.ZodString;
        durationFrames: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        enabled: z.ZodBoolean;
        id: z.ZodString;
        incomingItemId: z.ZodString;
        outgoingItemId: z.ZodString;
        propertyOverrides: z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>;
        trackId: z.ZodCodec<z.ZodOptional<z.ZodNullable<z.ZodString>>, z.ZodNullable<z.ZodString>>;
    }, z.core.$strip>>;
    solidItems: z.ZodArray<z.ZodObject<{
        color: z.ZodString;
        keepAspectRatio: z.ZodBoolean;
        type: z.ZodLiteral<"solid">;
        trackId: z.ZodString;
        enabled: z.ZodOptional<z.ZodBoolean>;
        colorGrade: z.ZodOptional<z.ZodObject<{
            inputProfile: z.ZodOptional<z.ZodCustom<"auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5", "auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5">>;
            sourceLut: z.ZodOptional<z.ZodString>;
            enabled: z.ZodBoolean;
            corrections: z.ZodArray<z.ZodObject<{
                saturation: z.ZodOptional<z.ZodNumber>;
                fade: z.ZodOptional<z.ZodNumber>;
                temperature: z.ZodOptional<z.ZodNumber>;
                shadows: z.ZodOptional<z.ZodNumber>;
                brightness: z.ZodOptional<z.ZodNumber>;
                contrast: z.ZodOptional<z.ZodNumber>;
                highlights: z.ZodOptional<z.ZodNumber>;
                tint: z.ZodOptional<z.ZodNumber>;
                automaticColor: z.ZodOptional<z.ZodNullable<z.ZodObject<{
                    source: z.ZodObject<{
                        bands: z.ZodTuple<[z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>, z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>, z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>], null>;
                        estimates: z.ZodObject<{
                            brightness: z.ZodNumber;
                            contrast: z.ZodNumber;
                            highlights: z.ZodNumber;
                            shadows: z.ZodNumber;
                            saturation: z.ZodNumber;
                            tint: z.ZodNumber;
                            temperature: z.ZodNumber;
                            whites: z.ZodNumber;
                            blacks: z.ZodNumber;
                        }, z.core.$strict>;
                        mean: z.ZodNumber;
                        black: z.ZodNumber;
                        white: z.ZodNumber;
                    }, z.core.$strict>;
                    correction: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        strength: z.ZodNumber;
                    }, z.core.$strict>;
                    match: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        strength: z.ZodNumber;
                        reference: z.ZodOptional<z.ZodObject<{
                            name: z.ZodString;
                            timestamp: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
                            bands: z.ZodTuple<[z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>, z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>, z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>], null>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>;
                    smart: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        mode: z.ZodEnum<{
                            general: "general";
                            degray: "degray";
                        }>;
                        generalStrength: z.ZodNumber;
                        degrayStrength: z.ZodNumber;
                    }, z.core.$strict>;
                }, z.core.$strict>>>;
                basicEnabled: z.ZodOptional<z.ZodBoolean>;
                bleachBypass: z.ZodOptional<z.ZodNumber>;
                blueCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                clarity: z.ZodOptional<z.ZodNumber>;
                colorBlend: z.ZodOptional<z.ZodNumber>;
                coreLook: z.ZodOptional<z.ZodCustom<"cinematic" | "neutral", "cinematic" | "neutral">>;
                creativeEnabled: z.ZodOptional<z.ZodBoolean>;
                curvesEnabled: z.ZodOptional<z.ZodBoolean>;
                damageDustCount: z.ZodOptional<z.ZodNumber>;
                damageDustDiameter: z.ZodOptional<z.ZodNumber>;
                damageEnabled: z.ZodOptional<z.ZodBoolean>;
                damageScratchCount: z.ZodOptional<z.ZodNumber>;
                damageScratchDarkening: z.ZodOptional<z.ZodNumber>;
                damageScratchLightening: z.ZodOptional<z.ZodNumber>;
                damageScratchWidth: z.ZodOptional<z.ZodNumber>;
                damageSeed: z.ZodOptional<z.ZodNumber>;
                effectsBlend: z.ZodOptional<z.ZodNumber>;
                exposure: z.ZodOptional<z.ZodNumber>;
                fadeRolloff: z.ZodOptional<z.ZodNumber>;
                filmEffectsEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGateCurvature: z.ZodOptional<z.ZodNumber>;
                filmGateCurvatureEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGateEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGatePadding: z.ZodOptional<z.ZodNumber>;
                filmGateRatio: z.ZodOptional<z.ZodNumber>;
                filmGateSoftness: z.ZodOptional<z.ZodNumber>;
                filmLookBlend: z.ZodOptional<z.ZodNumber>;
                flickerDown: z.ZodOptional<z.ZodNumber>;
                flickerEnabled: z.ZodOptional<z.ZodBoolean>;
                flickerFrames: z.ZodOptional<z.ZodNumber>;
                flickerSeed: z.ZodOptional<z.ZodNumber>;
                flickerUp: z.ZodOptional<z.ZodNumber>;
                gain_b: z.ZodOptional<z.ZodNumber>;
                gain_g: z.ZodOptional<z.ZodNumber>;
                gain_r: z.ZodOptional<z.ZodNumber>;
                gamma_b: z.ZodOptional<z.ZodNumber>;
                gamma_g: z.ZodOptional<z.ZodNumber>;
                gamma_r: z.ZodOptional<z.ZodNumber>;
                grainAmount: z.ZodOptional<z.ZodNumber>;
                grainApplyToBlack: z.ZodOptional<z.ZodBoolean>;
                grainEnabled: z.ZodOptional<z.ZodBoolean>;
                grainImageDefocus: z.ZodOptional<z.ZodNumber>;
                grainSaturation: z.ZodOptional<z.ZodNumber>;
                grainSize: z.ZodOptional<z.ZodNumber>;
                grainSoftness: z.ZodOptional<z.ZodNumber>;
                greenCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hslEnabled: z.ZodOptional<z.ZodBoolean>;
                hslHueAqua: z.ZodOptional<z.ZodNumber>;
                hslHueBlue: z.ZodOptional<z.ZodNumber>;
                hslHueGreen: z.ZodOptional<z.ZodNumber>;
                hslHueMagenta: z.ZodOptional<z.ZodNumber>;
                hslHueOrange: z.ZodOptional<z.ZodNumber>;
                hslHuePurple: z.ZodOptional<z.ZodNumber>;
                hslHueRed: z.ZodOptional<z.ZodNumber>;
                hslHueYellow: z.ZodOptional<z.ZodNumber>;
                hslLuminanceAqua: z.ZodOptional<z.ZodNumber>;
                hslLuminanceBlue: z.ZodOptional<z.ZodNumber>;
                hslLuminanceGreen: z.ZodOptional<z.ZodNumber>;
                hslLuminanceMagenta: z.ZodOptional<z.ZodNumber>;
                hslLuminanceOrange: z.ZodOptional<z.ZodNumber>;
                hslLuminancePurple: z.ZodOptional<z.ZodNumber>;
                hslLuminanceRed: z.ZodOptional<z.ZodNumber>;
                hslLuminanceYellow: z.ZodOptional<z.ZodNumber>;
                hslSaturationAqua: z.ZodOptional<z.ZodNumber>;
                hslSaturationBlue: z.ZodOptional<z.ZodNumber>;
                hslSaturationGreen: z.ZodOptional<z.ZodNumber>;
                hslSaturationMagenta: z.ZodOptional<z.ZodNumber>;
                hslSaturationOrange: z.ZodOptional<z.ZodNumber>;
                hslSaturationPurple: z.ZodOptional<z.ZodNumber>;
                hslSaturationRed: z.ZodOptional<z.ZodNumber>;
                hslSaturationYellow: z.ZodOptional<z.ZodNumber>;
                hueVsHueCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hueVsLuminanceCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hueVsSaturationCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                lift_b: z.ZodOptional<z.ZodNumber>;
                lift_g: z.ZodOptional<z.ZodNumber>;
                lift_r: z.ZodOptional<z.ZodNumber>;
                lookLut: z.ZodOptional<z.ZodString>;
                lookLutIntensity: z.ZodOptional<z.ZodNumber>;
                luminanceCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                redCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                rgbCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                richness: z.ZodOptional<z.ZodNumber>;
                skinBias: z.ZodOptional<z.ZodNumber>;
                splitAmount: z.ZodOptional<z.ZodNumber>;
                splitEnabled: z.ZodOptional<z.ZodBoolean>;
                splitHue: z.ZodOptional<z.ZodNumber>;
                splitMode: z.ZodOptional<z.ZodCustom<"strong" | "natural", "strong" | "natural">>;
                splitPivot: z.ZodOptional<z.ZodNumber>;
                subtractiveSat: z.ZodOptional<z.ZodNumber>;
                vignetteAmount: z.ZodOptional<z.ZodNumber>;
                vignetteEnabled: z.ZodOptional<z.ZodBoolean>;
                vignetteSize: z.ZodOptional<z.ZodNumber>;
                vignetteSoftness: z.ZodOptional<z.ZodNumber>;
                wheelsEnabled: z.ZodOptional<z.ZodBoolean>;
                id: z.ZodString;
                name: z.ZodOptional<z.ZodString>;
                enabled: z.ZodBoolean;
                mask: z.ZodOptional<z.ZodObject<{
                    enabled: z.ZodBoolean;
                    transparency: z.ZodNumber;
                    alphaProcessing: z.ZodEnum<{
                        none: "none";
                        premultiply: "premultiply";
                        unpremultiply: "unpremultiply";
                    }>;
                    stroke: z.ZodObject<{
                        style: z.ZodEnum<{
                            none: "none";
                            solid: "solid";
                            dashed: "dashed";
                        }>;
                        color: z.ZodString;
                        width: z.ZodNumber;
                        placement: z.ZodNumber;
                        dashLength: z.ZodNumber;
                        dashGap: z.ZodNumber;
                        dashOffset: z.ZodNumber;
                    }, z.core.$strict>;
                    animation: z.ZodOptional<z.ZodObject<{
                        tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                            timing: z.ZodEnum<{
                                progress: "progress";
                                microseconds: "microseconds";
                            }>;
                            points: z.ZodArray<z.ZodObject<{
                                time: z.ZodNumber;
                                value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                                easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                                    linear: "linear";
                                    "ease-in-sine": "ease-in-sine";
                                    "ease-in-quad": "ease-in-quad";
                                    "ease-in-cubic": "ease-in-cubic";
                                    "ease-in-quart": "ease-in-quart";
                                    "ease-in-quint": "ease-in-quint";
                                    "ease-in-expo": "ease-in-expo";
                                    "ease-in-circ": "ease-in-circ";
                                    "ease-in-back": "ease-in-back";
                                    "ease-in-elastic": "ease-in-elastic";
                                    "ease-in-bounce": "ease-in-bounce";
                                    "ease-out-sine": "ease-out-sine";
                                    "ease-out-quad": "ease-out-quad";
                                    "ease-out-cubic": "ease-out-cubic";
                                    "ease-out-quart": "ease-out-quart";
                                    "ease-out-quint": "ease-out-quint";
                                    "ease-out-expo": "ease-out-expo";
                                    "ease-out-circ": "ease-out-circ";
                                    "ease-out-back": "ease-out-back";
                                    "ease-out-elastic": "ease-out-elastic";
                                    "ease-out-bounce": "ease-out-bounce";
                                    "ease-in-out-sine": "ease-in-out-sine";
                                    "ease-in-out-quad": "ease-in-out-quad";
                                    "ease-in-out-cubic": "ease-in-out-cubic";
                                    "ease-in-out-quart": "ease-in-out-quart";
                                    "ease-in-out-quint": "ease-in-out-quint";
                                    "ease-in-out-expo": "ease-in-out-expo";
                                    "ease-in-out-circ": "ease-in-out-circ";
                                    "ease-in-out-back": "ease-in-out-back";
                                    "ease-in-out-elastic": "ease-in-out-elastic";
                                    "ease-in-out-bounce": "ease-in-out-bounce";
                                    ease: "ease";
                                    "ease-in": "ease-in";
                                    "ease-out": "ease-out";
                                    "ease-in-out": "ease-in-out";
                                }>, z.ZodLiteral<"step">, z.ZodObject<{
                                    type: z.ZodLiteral<"cubic-bezier">;
                                    x1: z.ZodNumber;
                                    y1: z.ZodNumber;
                                    x2: z.ZodNumber;
                                    y2: z.ZodNumber;
                                }, z.core.$strict>]>>;
                            }, z.core.$strict>>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>>;
                    mode: z.ZodEnum<{
                        set: "set";
                        coverage: "coverage";
                    }>;
                    nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
                    corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        mask: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodBoolean;
            transparency: z.ZodNumber;
            alphaProcessing: z.ZodEnum<{
                none: "none";
                premultiply: "premultiply";
                unpremultiply: "unpremultiply";
            }>;
            stroke: z.ZodObject<{
                style: z.ZodEnum<{
                    none: "none";
                    solid: "solid";
                    dashed: "dashed";
                }>;
                color: z.ZodString;
                width: z.ZodNumber;
                placement: z.ZodNumber;
                dashLength: z.ZodNumber;
                dashGap: z.ZodNumber;
                dashOffset: z.ZodNumber;
            }, z.core.$strict>;
            animation: z.ZodOptional<z.ZodObject<{
                tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                    timing: z.ZodEnum<{
                        progress: "progress";
                        microseconds: "microseconds";
                    }>;
                    points: z.ZodArray<z.ZodObject<{
                        time: z.ZodNumber;
                        value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                        easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                            linear: "linear";
                            "ease-in-sine": "ease-in-sine";
                            "ease-in-quad": "ease-in-quad";
                            "ease-in-cubic": "ease-in-cubic";
                            "ease-in-quart": "ease-in-quart";
                            "ease-in-quint": "ease-in-quint";
                            "ease-in-expo": "ease-in-expo";
                            "ease-in-circ": "ease-in-circ";
                            "ease-in-back": "ease-in-back";
                            "ease-in-elastic": "ease-in-elastic";
                            "ease-in-bounce": "ease-in-bounce";
                            "ease-out-sine": "ease-out-sine";
                            "ease-out-quad": "ease-out-quad";
                            "ease-out-cubic": "ease-out-cubic";
                            "ease-out-quart": "ease-out-quart";
                            "ease-out-quint": "ease-out-quint";
                            "ease-out-expo": "ease-out-expo";
                            "ease-out-circ": "ease-out-circ";
                            "ease-out-back": "ease-out-back";
                            "ease-out-elastic": "ease-out-elastic";
                            "ease-out-bounce": "ease-out-bounce";
                            "ease-in-out-sine": "ease-in-out-sine";
                            "ease-in-out-quad": "ease-in-out-quad";
                            "ease-in-out-cubic": "ease-in-out-cubic";
                            "ease-in-out-quart": "ease-in-out-quart";
                            "ease-in-out-quint": "ease-in-out-quint";
                            "ease-in-out-expo": "ease-in-out-expo";
                            "ease-in-out-circ": "ease-in-out-circ";
                            "ease-in-out-back": "ease-in-out-back";
                            "ease-in-out-elastic": "ease-in-out-elastic";
                            "ease-in-out-bounce": "ease-in-out-bounce";
                            ease: "ease";
                            "ease-in": "ease-in";
                            "ease-out": "ease-out";
                            "ease-in-out": "ease-in-out";
                        }>, z.ZodLiteral<"step">, z.ZodObject<{
                            type: z.ZodLiteral<"cubic-bezier">;
                            x1: z.ZodNumber;
                            y1: z.ZodNumber;
                            x2: z.ZodNumber;
                            y2: z.ZodNumber;
                        }, z.core.$strict>]>>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
            mode: z.ZodEnum<{
                set: "set";
                coverage: "coverage";
            }>;
            nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
            corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
        }, z.core.$strict>>;
        animation: z.ZodOptional<z.ZodObject<{
            tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                timing: z.ZodEnum<{
                    progress: "progress";
                    microseconds: "microseconds";
                }>;
                points: z.ZodArray<z.ZodObject<{
                    time: z.ZodNumber;
                    value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                    easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                        linear: "linear";
                        "ease-in-sine": "ease-in-sine";
                        "ease-in-quad": "ease-in-quad";
                        "ease-in-cubic": "ease-in-cubic";
                        "ease-in-quart": "ease-in-quart";
                        "ease-in-quint": "ease-in-quint";
                        "ease-in-expo": "ease-in-expo";
                        "ease-in-circ": "ease-in-circ";
                        "ease-in-back": "ease-in-back";
                        "ease-in-elastic": "ease-in-elastic";
                        "ease-in-bounce": "ease-in-bounce";
                        "ease-out-sine": "ease-out-sine";
                        "ease-out-quad": "ease-out-quad";
                        "ease-out-cubic": "ease-out-cubic";
                        "ease-out-quart": "ease-out-quart";
                        "ease-out-quint": "ease-out-quint";
                        "ease-out-expo": "ease-out-expo";
                        "ease-out-circ": "ease-out-circ";
                        "ease-out-back": "ease-out-back";
                        "ease-out-elastic": "ease-out-elastic";
                        "ease-out-bounce": "ease-out-bounce";
                        "ease-in-out-sine": "ease-in-out-sine";
                        "ease-in-out-quad": "ease-in-out-quad";
                        "ease-in-out-cubic": "ease-in-out-cubic";
                        "ease-in-out-quart": "ease-in-out-quart";
                        "ease-in-out-quint": "ease-in-out-quint";
                        "ease-in-out-expo": "ease-in-out-expo";
                        "ease-in-out-circ": "ease-in-out-circ";
                        "ease-in-out-back": "ease-in-out-back";
                        "ease-in-out-elastic": "ease-in-out-elastic";
                        "ease-in-out-bounce": "ease-in-out-bounce";
                        ease: "ease";
                        "ease-in": "ease-in";
                        "ease-out": "ease-out";
                        "ease-in-out": "ease-in-out";
                    }>, z.ZodLiteral<"step">, z.ZodObject<{
                        type: z.ZodLiteral<"cubic-bezier">;
                        x1: z.ZodNumber;
                        y1: z.ZodNumber;
                        x2: z.ZodNumber;
                        y2: z.ZodNumber;
                    }, z.core.$strict>]>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        composite: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            opacity: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            blendingMode: z.ZodCodec<z.ZodOptional<z.ZodEnum<{
                normal: "normal";
                color: "color";
                "color-burn": "color-burn";
                "color-dodge": "color-dodge";
                darken: "darken";
                difference: "difference";
                exclusion: "exclusion";
                "hard-light": "hard-light";
                hue: "hue";
                lighten: "lighten";
                luminosity: "luminosity";
                multiply: "multiply";
                overlay: "overlay";
                saturation: "saturation";
                screen: "screen";
                "soft-light": "soft-light";
            }>>, z.ZodEnum<{
                normal: "normal";
                color: "color";
                "color-burn": "color-burn";
                "color-dodge": "color-dodge";
                darken: "darken";
                difference: "difference";
                exclusion: "exclusion";
                "hard-light": "hard-light";
                hue: "hue";
                lighten: "lighten";
                luminosity: "luminosity";
                multiply: "multiply";
                overlay: "overlay";
                saturation: "saturation";
                screen: "screen";
                "soft-light": "soft-light";
            }>>;
            borderRadius: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        }, z.core.$strict>>;
        transform: z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            flipHorizontal: z.ZodOptional<z.ZodBoolean>;
            flipVertical: z.ZodOptional<z.ZodBoolean>;
            height: z.ZodNumber;
            left: z.ZodNumber;
            rotation: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            top: z.ZodNumber;
            width: z.ZodNumber;
        }, z.core.$strict>;
        durationFrames: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        fadeInDurationFrames: z.ZodDefault<z.ZodOptional<z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>>;
        fadeOutDurationFrames: z.ZodDefault<z.ZodOptional<z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>>;
        id: z.ZodString;
        startFrame: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
    }, z.core.$strip>>;
    smoothAudioCuts: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
    svgItems: z.ZodArray<z.ZodObject<{
        assetId: z.ZodString;
        trackId: z.ZodString;
        type: z.ZodLiteral<"svg">;
        crop: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            top: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            right: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            bottom: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            left: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        }, z.core.$strict>>;
        keepAspectRatio: z.ZodBoolean;
        enabled: z.ZodOptional<z.ZodBoolean>;
        colorGrade: z.ZodOptional<z.ZodObject<{
            inputProfile: z.ZodOptional<z.ZodCustom<"auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5", "auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5">>;
            sourceLut: z.ZodOptional<z.ZodString>;
            enabled: z.ZodBoolean;
            corrections: z.ZodArray<z.ZodObject<{
                saturation: z.ZodOptional<z.ZodNumber>;
                fade: z.ZodOptional<z.ZodNumber>;
                temperature: z.ZodOptional<z.ZodNumber>;
                shadows: z.ZodOptional<z.ZodNumber>;
                brightness: z.ZodOptional<z.ZodNumber>;
                contrast: z.ZodOptional<z.ZodNumber>;
                highlights: z.ZodOptional<z.ZodNumber>;
                tint: z.ZodOptional<z.ZodNumber>;
                automaticColor: z.ZodOptional<z.ZodNullable<z.ZodObject<{
                    source: z.ZodObject<{
                        bands: z.ZodTuple<[z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>, z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>, z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>], null>;
                        estimates: z.ZodObject<{
                            brightness: z.ZodNumber;
                            contrast: z.ZodNumber;
                            highlights: z.ZodNumber;
                            shadows: z.ZodNumber;
                            saturation: z.ZodNumber;
                            tint: z.ZodNumber;
                            temperature: z.ZodNumber;
                            whites: z.ZodNumber;
                            blacks: z.ZodNumber;
                        }, z.core.$strict>;
                        mean: z.ZodNumber;
                        black: z.ZodNumber;
                        white: z.ZodNumber;
                    }, z.core.$strict>;
                    correction: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        strength: z.ZodNumber;
                    }, z.core.$strict>;
                    match: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        strength: z.ZodNumber;
                        reference: z.ZodOptional<z.ZodObject<{
                            name: z.ZodString;
                            timestamp: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
                            bands: z.ZodTuple<[z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>, z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>, z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>], null>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>;
                    smart: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        mode: z.ZodEnum<{
                            general: "general";
                            degray: "degray";
                        }>;
                        generalStrength: z.ZodNumber;
                        degrayStrength: z.ZodNumber;
                    }, z.core.$strict>;
                }, z.core.$strict>>>;
                basicEnabled: z.ZodOptional<z.ZodBoolean>;
                bleachBypass: z.ZodOptional<z.ZodNumber>;
                blueCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                clarity: z.ZodOptional<z.ZodNumber>;
                colorBlend: z.ZodOptional<z.ZodNumber>;
                coreLook: z.ZodOptional<z.ZodCustom<"cinematic" | "neutral", "cinematic" | "neutral">>;
                creativeEnabled: z.ZodOptional<z.ZodBoolean>;
                curvesEnabled: z.ZodOptional<z.ZodBoolean>;
                damageDustCount: z.ZodOptional<z.ZodNumber>;
                damageDustDiameter: z.ZodOptional<z.ZodNumber>;
                damageEnabled: z.ZodOptional<z.ZodBoolean>;
                damageScratchCount: z.ZodOptional<z.ZodNumber>;
                damageScratchDarkening: z.ZodOptional<z.ZodNumber>;
                damageScratchLightening: z.ZodOptional<z.ZodNumber>;
                damageScratchWidth: z.ZodOptional<z.ZodNumber>;
                damageSeed: z.ZodOptional<z.ZodNumber>;
                effectsBlend: z.ZodOptional<z.ZodNumber>;
                exposure: z.ZodOptional<z.ZodNumber>;
                fadeRolloff: z.ZodOptional<z.ZodNumber>;
                filmEffectsEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGateCurvature: z.ZodOptional<z.ZodNumber>;
                filmGateCurvatureEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGateEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGatePadding: z.ZodOptional<z.ZodNumber>;
                filmGateRatio: z.ZodOptional<z.ZodNumber>;
                filmGateSoftness: z.ZodOptional<z.ZodNumber>;
                filmLookBlend: z.ZodOptional<z.ZodNumber>;
                flickerDown: z.ZodOptional<z.ZodNumber>;
                flickerEnabled: z.ZodOptional<z.ZodBoolean>;
                flickerFrames: z.ZodOptional<z.ZodNumber>;
                flickerSeed: z.ZodOptional<z.ZodNumber>;
                flickerUp: z.ZodOptional<z.ZodNumber>;
                gain_b: z.ZodOptional<z.ZodNumber>;
                gain_g: z.ZodOptional<z.ZodNumber>;
                gain_r: z.ZodOptional<z.ZodNumber>;
                gamma_b: z.ZodOptional<z.ZodNumber>;
                gamma_g: z.ZodOptional<z.ZodNumber>;
                gamma_r: z.ZodOptional<z.ZodNumber>;
                grainAmount: z.ZodOptional<z.ZodNumber>;
                grainApplyToBlack: z.ZodOptional<z.ZodBoolean>;
                grainEnabled: z.ZodOptional<z.ZodBoolean>;
                grainImageDefocus: z.ZodOptional<z.ZodNumber>;
                grainSaturation: z.ZodOptional<z.ZodNumber>;
                grainSize: z.ZodOptional<z.ZodNumber>;
                grainSoftness: z.ZodOptional<z.ZodNumber>;
                greenCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hslEnabled: z.ZodOptional<z.ZodBoolean>;
                hslHueAqua: z.ZodOptional<z.ZodNumber>;
                hslHueBlue: z.ZodOptional<z.ZodNumber>;
                hslHueGreen: z.ZodOptional<z.ZodNumber>;
                hslHueMagenta: z.ZodOptional<z.ZodNumber>;
                hslHueOrange: z.ZodOptional<z.ZodNumber>;
                hslHuePurple: z.ZodOptional<z.ZodNumber>;
                hslHueRed: z.ZodOptional<z.ZodNumber>;
                hslHueYellow: z.ZodOptional<z.ZodNumber>;
                hslLuminanceAqua: z.ZodOptional<z.ZodNumber>;
                hslLuminanceBlue: z.ZodOptional<z.ZodNumber>;
                hslLuminanceGreen: z.ZodOptional<z.ZodNumber>;
                hslLuminanceMagenta: z.ZodOptional<z.ZodNumber>;
                hslLuminanceOrange: z.ZodOptional<z.ZodNumber>;
                hslLuminancePurple: z.ZodOptional<z.ZodNumber>;
                hslLuminanceRed: z.ZodOptional<z.ZodNumber>;
                hslLuminanceYellow: z.ZodOptional<z.ZodNumber>;
                hslSaturationAqua: z.ZodOptional<z.ZodNumber>;
                hslSaturationBlue: z.ZodOptional<z.ZodNumber>;
                hslSaturationGreen: z.ZodOptional<z.ZodNumber>;
                hslSaturationMagenta: z.ZodOptional<z.ZodNumber>;
                hslSaturationOrange: z.ZodOptional<z.ZodNumber>;
                hslSaturationPurple: z.ZodOptional<z.ZodNumber>;
                hslSaturationRed: z.ZodOptional<z.ZodNumber>;
                hslSaturationYellow: z.ZodOptional<z.ZodNumber>;
                hueVsHueCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hueVsLuminanceCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hueVsSaturationCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                lift_b: z.ZodOptional<z.ZodNumber>;
                lift_g: z.ZodOptional<z.ZodNumber>;
                lift_r: z.ZodOptional<z.ZodNumber>;
                lookLut: z.ZodOptional<z.ZodString>;
                lookLutIntensity: z.ZodOptional<z.ZodNumber>;
                luminanceCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                redCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                rgbCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                richness: z.ZodOptional<z.ZodNumber>;
                skinBias: z.ZodOptional<z.ZodNumber>;
                splitAmount: z.ZodOptional<z.ZodNumber>;
                splitEnabled: z.ZodOptional<z.ZodBoolean>;
                splitHue: z.ZodOptional<z.ZodNumber>;
                splitMode: z.ZodOptional<z.ZodCustom<"strong" | "natural", "strong" | "natural">>;
                splitPivot: z.ZodOptional<z.ZodNumber>;
                subtractiveSat: z.ZodOptional<z.ZodNumber>;
                vignetteAmount: z.ZodOptional<z.ZodNumber>;
                vignetteEnabled: z.ZodOptional<z.ZodBoolean>;
                vignetteSize: z.ZodOptional<z.ZodNumber>;
                vignetteSoftness: z.ZodOptional<z.ZodNumber>;
                wheelsEnabled: z.ZodOptional<z.ZodBoolean>;
                id: z.ZodString;
                name: z.ZodOptional<z.ZodString>;
                enabled: z.ZodBoolean;
                mask: z.ZodOptional<z.ZodObject<{
                    enabled: z.ZodBoolean;
                    transparency: z.ZodNumber;
                    alphaProcessing: z.ZodEnum<{
                        none: "none";
                        premultiply: "premultiply";
                        unpremultiply: "unpremultiply";
                    }>;
                    stroke: z.ZodObject<{
                        style: z.ZodEnum<{
                            none: "none";
                            solid: "solid";
                            dashed: "dashed";
                        }>;
                        color: z.ZodString;
                        width: z.ZodNumber;
                        placement: z.ZodNumber;
                        dashLength: z.ZodNumber;
                        dashGap: z.ZodNumber;
                        dashOffset: z.ZodNumber;
                    }, z.core.$strict>;
                    animation: z.ZodOptional<z.ZodObject<{
                        tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                            timing: z.ZodEnum<{
                                progress: "progress";
                                microseconds: "microseconds";
                            }>;
                            points: z.ZodArray<z.ZodObject<{
                                time: z.ZodNumber;
                                value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                                easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                                    linear: "linear";
                                    "ease-in-sine": "ease-in-sine";
                                    "ease-in-quad": "ease-in-quad";
                                    "ease-in-cubic": "ease-in-cubic";
                                    "ease-in-quart": "ease-in-quart";
                                    "ease-in-quint": "ease-in-quint";
                                    "ease-in-expo": "ease-in-expo";
                                    "ease-in-circ": "ease-in-circ";
                                    "ease-in-back": "ease-in-back";
                                    "ease-in-elastic": "ease-in-elastic";
                                    "ease-in-bounce": "ease-in-bounce";
                                    "ease-out-sine": "ease-out-sine";
                                    "ease-out-quad": "ease-out-quad";
                                    "ease-out-cubic": "ease-out-cubic";
                                    "ease-out-quart": "ease-out-quart";
                                    "ease-out-quint": "ease-out-quint";
                                    "ease-out-expo": "ease-out-expo";
                                    "ease-out-circ": "ease-out-circ";
                                    "ease-out-back": "ease-out-back";
                                    "ease-out-elastic": "ease-out-elastic";
                                    "ease-out-bounce": "ease-out-bounce";
                                    "ease-in-out-sine": "ease-in-out-sine";
                                    "ease-in-out-quad": "ease-in-out-quad";
                                    "ease-in-out-cubic": "ease-in-out-cubic";
                                    "ease-in-out-quart": "ease-in-out-quart";
                                    "ease-in-out-quint": "ease-in-out-quint";
                                    "ease-in-out-expo": "ease-in-out-expo";
                                    "ease-in-out-circ": "ease-in-out-circ";
                                    "ease-in-out-back": "ease-in-out-back";
                                    "ease-in-out-elastic": "ease-in-out-elastic";
                                    "ease-in-out-bounce": "ease-in-out-bounce";
                                    ease: "ease";
                                    "ease-in": "ease-in";
                                    "ease-out": "ease-out";
                                    "ease-in-out": "ease-in-out";
                                }>, z.ZodLiteral<"step">, z.ZodObject<{
                                    type: z.ZodLiteral<"cubic-bezier">;
                                    x1: z.ZodNumber;
                                    y1: z.ZodNumber;
                                    x2: z.ZodNumber;
                                    y2: z.ZodNumber;
                                }, z.core.$strict>]>>;
                            }, z.core.$strict>>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>>;
                    mode: z.ZodEnum<{
                        set: "set";
                        coverage: "coverage";
                    }>;
                    nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
                    corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        mask: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodBoolean;
            transparency: z.ZodNumber;
            alphaProcessing: z.ZodEnum<{
                none: "none";
                premultiply: "premultiply";
                unpremultiply: "unpremultiply";
            }>;
            stroke: z.ZodObject<{
                style: z.ZodEnum<{
                    none: "none";
                    solid: "solid";
                    dashed: "dashed";
                }>;
                color: z.ZodString;
                width: z.ZodNumber;
                placement: z.ZodNumber;
                dashLength: z.ZodNumber;
                dashGap: z.ZodNumber;
                dashOffset: z.ZodNumber;
            }, z.core.$strict>;
            animation: z.ZodOptional<z.ZodObject<{
                tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                    timing: z.ZodEnum<{
                        progress: "progress";
                        microseconds: "microseconds";
                    }>;
                    points: z.ZodArray<z.ZodObject<{
                        time: z.ZodNumber;
                        value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                        easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                            linear: "linear";
                            "ease-in-sine": "ease-in-sine";
                            "ease-in-quad": "ease-in-quad";
                            "ease-in-cubic": "ease-in-cubic";
                            "ease-in-quart": "ease-in-quart";
                            "ease-in-quint": "ease-in-quint";
                            "ease-in-expo": "ease-in-expo";
                            "ease-in-circ": "ease-in-circ";
                            "ease-in-back": "ease-in-back";
                            "ease-in-elastic": "ease-in-elastic";
                            "ease-in-bounce": "ease-in-bounce";
                            "ease-out-sine": "ease-out-sine";
                            "ease-out-quad": "ease-out-quad";
                            "ease-out-cubic": "ease-out-cubic";
                            "ease-out-quart": "ease-out-quart";
                            "ease-out-quint": "ease-out-quint";
                            "ease-out-expo": "ease-out-expo";
                            "ease-out-circ": "ease-out-circ";
                            "ease-out-back": "ease-out-back";
                            "ease-out-elastic": "ease-out-elastic";
                            "ease-out-bounce": "ease-out-bounce";
                            "ease-in-out-sine": "ease-in-out-sine";
                            "ease-in-out-quad": "ease-in-out-quad";
                            "ease-in-out-cubic": "ease-in-out-cubic";
                            "ease-in-out-quart": "ease-in-out-quart";
                            "ease-in-out-quint": "ease-in-out-quint";
                            "ease-in-out-expo": "ease-in-out-expo";
                            "ease-in-out-circ": "ease-in-out-circ";
                            "ease-in-out-back": "ease-in-out-back";
                            "ease-in-out-elastic": "ease-in-out-elastic";
                            "ease-in-out-bounce": "ease-in-out-bounce";
                            ease: "ease";
                            "ease-in": "ease-in";
                            "ease-out": "ease-out";
                            "ease-in-out": "ease-in-out";
                        }>, z.ZodLiteral<"step">, z.ZodObject<{
                            type: z.ZodLiteral<"cubic-bezier">;
                            x1: z.ZodNumber;
                            y1: z.ZodNumber;
                            x2: z.ZodNumber;
                            y2: z.ZodNumber;
                        }, z.core.$strict>]>>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
            mode: z.ZodEnum<{
                set: "set";
                coverage: "coverage";
            }>;
            nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
            corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
        }, z.core.$strict>>;
        animation: z.ZodOptional<z.ZodObject<{
            tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                timing: z.ZodEnum<{
                    progress: "progress";
                    microseconds: "microseconds";
                }>;
                points: z.ZodArray<z.ZodObject<{
                    time: z.ZodNumber;
                    value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                    easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                        linear: "linear";
                        "ease-in-sine": "ease-in-sine";
                        "ease-in-quad": "ease-in-quad";
                        "ease-in-cubic": "ease-in-cubic";
                        "ease-in-quart": "ease-in-quart";
                        "ease-in-quint": "ease-in-quint";
                        "ease-in-expo": "ease-in-expo";
                        "ease-in-circ": "ease-in-circ";
                        "ease-in-back": "ease-in-back";
                        "ease-in-elastic": "ease-in-elastic";
                        "ease-in-bounce": "ease-in-bounce";
                        "ease-out-sine": "ease-out-sine";
                        "ease-out-quad": "ease-out-quad";
                        "ease-out-cubic": "ease-out-cubic";
                        "ease-out-quart": "ease-out-quart";
                        "ease-out-quint": "ease-out-quint";
                        "ease-out-expo": "ease-out-expo";
                        "ease-out-circ": "ease-out-circ";
                        "ease-out-back": "ease-out-back";
                        "ease-out-elastic": "ease-out-elastic";
                        "ease-out-bounce": "ease-out-bounce";
                        "ease-in-out-sine": "ease-in-out-sine";
                        "ease-in-out-quad": "ease-in-out-quad";
                        "ease-in-out-cubic": "ease-in-out-cubic";
                        "ease-in-out-quart": "ease-in-out-quart";
                        "ease-in-out-quint": "ease-in-out-quint";
                        "ease-in-out-expo": "ease-in-out-expo";
                        "ease-in-out-circ": "ease-in-out-circ";
                        "ease-in-out-back": "ease-in-out-back";
                        "ease-in-out-elastic": "ease-in-out-elastic";
                        "ease-in-out-bounce": "ease-in-out-bounce";
                        ease: "ease";
                        "ease-in": "ease-in";
                        "ease-out": "ease-out";
                        "ease-in-out": "ease-in-out";
                    }>, z.ZodLiteral<"step">, z.ZodObject<{
                        type: z.ZodLiteral<"cubic-bezier">;
                        x1: z.ZodNumber;
                        y1: z.ZodNumber;
                        x2: z.ZodNumber;
                        y2: z.ZodNumber;
                    }, z.core.$strict>]>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        composite: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            opacity: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            blendingMode: z.ZodCodec<z.ZodOptional<z.ZodEnum<{
                normal: "normal";
                color: "color";
                "color-burn": "color-burn";
                "color-dodge": "color-dodge";
                darken: "darken";
                difference: "difference";
                exclusion: "exclusion";
                "hard-light": "hard-light";
                hue: "hue";
                lighten: "lighten";
                luminosity: "luminosity";
                multiply: "multiply";
                overlay: "overlay";
                saturation: "saturation";
                screen: "screen";
                "soft-light": "soft-light";
            }>>, z.ZodEnum<{
                normal: "normal";
                color: "color";
                "color-burn": "color-burn";
                "color-dodge": "color-dodge";
                darken: "darken";
                difference: "difference";
                exclusion: "exclusion";
                "hard-light": "hard-light";
                hue: "hue";
                lighten: "lighten";
                luminosity: "luminosity";
                multiply: "multiply";
                overlay: "overlay";
                saturation: "saturation";
                screen: "screen";
                "soft-light": "soft-light";
            }>>;
            borderRadius: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        }, z.core.$strict>>;
        transform: z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            flipHorizontal: z.ZodOptional<z.ZodBoolean>;
            flipVertical: z.ZodOptional<z.ZodBoolean>;
            height: z.ZodNumber;
            left: z.ZodNumber;
            rotation: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            top: z.ZodNumber;
            width: z.ZodNumber;
        }, z.core.$strict>;
        durationFrames: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        fadeInDurationFrames: z.ZodDefault<z.ZodOptional<z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>>;
        fadeOutDurationFrames: z.ZodDefault<z.ZodOptional<z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>>;
        id: z.ZodString;
        startFrame: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
    }, z.core.$strip>>;
    textItems: z.ZodArray<z.ZodObject<{
        align: z.ZodEnum<{
            center: "center";
            left: "left";
            right: "right";
        }>;
        background: z.ZodNullable<z.ZodObject<{
            borderRadius: z.ZodNumber;
            color: z.ZodString;
            horizontalPadding: z.ZodNumber;
        }, z.core.$strip>>;
        color: z.ZodString;
        decor: z.ZodOptional<z.ZodNullable<z.ZodObject<{
            background: z.ZodOptional<z.ZodNullable<z.ZodObject<{
                backdropBlur: z.ZodOptional<z.ZodNumber>;
                border: z.ZodOptional<z.ZodObject<{
                    color: z.ZodString;
                    style: z.ZodOptional<z.ZodEnum<{
                        solid: "solid";
                        dashed: "dashed";
                    }>>;
                    width: z.ZodNumber;
                }, z.core.$strict>>;
                borderRadius: z.ZodOptional<z.ZodNumber>;
                boxShadow: z.ZodOptional<z.ZodString>;
                paddingX: z.ZodNumber;
                paddingY: z.ZodNumber;
                paint: z.ZodDiscriminatedUnion<[z.ZodObject<{
                    color: z.ZodString;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"solid">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    kind: z.ZodEnum<{
                        linear: "linear";
                        radial: "radial";
                    }>;
                    scope: z.ZodOptional<z.ZodEnum<{
                        block: "block";
                        line: "line";
                        char: "char";
                    }>>;
                    stops: z.ZodArray<z.ZodObject<{
                        color: z.ZodString;
                        offset: z.ZodNumber;
                        opacity: z.ZodOptional<z.ZodNumber>;
                    }, z.core.$strict>>;
                    type: z.ZodLiteral<"gradient">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    backgroundColor: z.ZodOptional<z.ZodString>;
                    color: z.ZodString;
                    kind: z.ZodEnum<{
                        brushed: "brushed";
                        dots: "dots";
                        gingham: "gingham";
                        grain: "grain";
                        stripes: "stripes";
                    }>;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    scale: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"pattern">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    blend: z.ZodOptional<z.ZodEnum<{
                        normal: "normal";
                        multiply: "multiply";
                        overlay: "overlay";
                        screen: "screen";
                    }>>;
                    presetId: z.ZodString;
                    scale: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"texture">;
                }, z.core.$strict>], "type">;
                shape: z.ZodEnum<{
                    none: "none";
                    rect: "rect";
                    bubble: "bubble";
                    pill: "pill";
                    ribbon: "ribbon";
                    "rounded-lines": "rounded-lines";
                    slash: "slash";
                    tape: "tape";
                }>;
                skewDeg: z.ZodOptional<z.ZodNumber>;
                tailPosition: z.ZodOptional<z.ZodEnum<{
                    "bottom-center": "bottom-center";
                    "bottom-left": "bottom-left";
                    "bottom-right": "bottom-right";
                }>>;
            }, z.core.$strict>>>;
            effects: z.ZodOptional<z.ZodArray<z.ZodDiscriminatedUnion<[z.ZodObject<{
                color: z.ZodOptional<z.ZodString>;
                intensity: z.ZodNumber;
                radius: z.ZodNumber;
                threshold: z.ZodOptional<z.ZodNumber>;
                type: z.ZodLiteral<"bloom">;
            }, z.core.$strict>, z.ZodObject<{
                angleDeg: z.ZodNumber;
                bevel: z.ZodOptional<z.ZodNumber>;
                depth: z.ZodNumber;
                paint: z.ZodDiscriminatedUnion<[z.ZodObject<{
                    color: z.ZodString;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"solid">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    kind: z.ZodEnum<{
                        linear: "linear";
                        radial: "radial";
                    }>;
                    scope: z.ZodOptional<z.ZodEnum<{
                        block: "block";
                        line: "line";
                        char: "char";
                    }>>;
                    stops: z.ZodArray<z.ZodObject<{
                        color: z.ZodString;
                        offset: z.ZodNumber;
                        opacity: z.ZodOptional<z.ZodNumber>;
                    }, z.core.$strict>>;
                    type: z.ZodLiteral<"gradient">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    backgroundColor: z.ZodOptional<z.ZodString>;
                    color: z.ZodString;
                    kind: z.ZodEnum<{
                        brushed: "brushed";
                        dots: "dots";
                        gingham: "gingham";
                        grain: "grain";
                        stripes: "stripes";
                    }>;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    scale: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"pattern">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    blend: z.ZodOptional<z.ZodEnum<{
                        normal: "normal";
                        multiply: "multiply";
                        overlay: "overlay";
                        screen: "screen";
                    }>>;
                    presetId: z.ZodString;
                    scale: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"texture">;
                }, z.core.$strict>], "type">;
                type: z.ZodLiteral<"extrude3d">;
            }, z.core.$strict>, z.ZodObject<{
                depth: z.ZodNumber;
                highlight: z.ZodString;
                lightAngleDeg: z.ZodNumber;
                shadow: z.ZodString;
                type: z.ZodLiteral<"bevel">;
            }, z.core.$strict>, z.ZodObject<{
                angleDeg: z.ZodNumber;
                color: z.ZodString;
                intensity: z.ZodNumber;
                speed: z.ZodNumber;
                type: z.ZodLiteral<"shimmer">;
                width: z.ZodNumber;
            }, z.core.$strict>, z.ZodObject<{
                intensity: z.ZodNumber;
                rgbSplitPx: z.ZodNumber;
                scanlines: z.ZodOptional<z.ZodBoolean>;
                speed: z.ZodNumber;
                type: z.ZodLiteral<"glitch">;
            }, z.core.$strict>, z.ZodObject<{
                amplitude: z.ZodNumber;
                frequency: z.ZodOptional<z.ZodNumber>;
                kind: z.ZodEnum<{
                    arc: "arc";
                    bulge: "bulge";
                    flag: "flag";
                    wave: "wave";
                }>;
                speed: z.ZodOptional<z.ZodNumber>;
                type: z.ZodLiteral<"warp">;
            }, z.core.$strict>, z.ZodObject<{
                amount: z.ZodNumber;
                kind: z.ZodEnum<{
                    grain: "grain";
                    halftone: "halftone";
                    paper: "paper";
                }>;
                seed: z.ZodOptional<z.ZodNumber>;
                type: z.ZodLiteral<"distress">;
            }, z.core.$strict>], "type">>>;
            fill: z.ZodOptional<z.ZodDiscriminatedUnion<[z.ZodObject<{
                color: z.ZodString;
                opacity: z.ZodOptional<z.ZodNumber>;
                type: z.ZodLiteral<"solid">;
            }, z.core.$strict>, z.ZodObject<{
                angleDeg: z.ZodOptional<z.ZodNumber>;
                kind: z.ZodEnum<{
                    linear: "linear";
                    radial: "radial";
                }>;
                scope: z.ZodOptional<z.ZodEnum<{
                    block: "block";
                    line: "line";
                    char: "char";
                }>>;
                stops: z.ZodArray<z.ZodObject<{
                    color: z.ZodString;
                    offset: z.ZodNumber;
                    opacity: z.ZodOptional<z.ZodNumber>;
                }, z.core.$strict>>;
                type: z.ZodLiteral<"gradient">;
            }, z.core.$strict>, z.ZodObject<{
                angleDeg: z.ZodOptional<z.ZodNumber>;
                backgroundColor: z.ZodOptional<z.ZodString>;
                color: z.ZodString;
                kind: z.ZodEnum<{
                    brushed: "brushed";
                    dots: "dots";
                    gingham: "gingham";
                    grain: "grain";
                    stripes: "stripes";
                }>;
                opacity: z.ZodOptional<z.ZodNumber>;
                scale: z.ZodOptional<z.ZodNumber>;
                type: z.ZodLiteral<"pattern">;
            }, z.core.$strict>, z.ZodObject<{
                angleDeg: z.ZodOptional<z.ZodNumber>;
                blend: z.ZodOptional<z.ZodEnum<{
                    normal: "normal";
                    multiply: "multiply";
                    overlay: "overlay";
                    screen: "screen";
                }>>;
                presetId: z.ZodString;
                scale: z.ZodOptional<z.ZodNumber>;
                type: z.ZodLiteral<"texture">;
            }, z.core.$strict>], "type">>;
            innerShadows: z.ZodOptional<z.ZodArray<z.ZodObject<{
                angleDeg: z.ZodNumber;
                blur: z.ZodNumber;
                distance: z.ZodNumber;
                paint: z.ZodDiscriminatedUnion<[z.ZodObject<{
                    color: z.ZodString;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"solid">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    kind: z.ZodEnum<{
                        linear: "linear";
                        radial: "radial";
                    }>;
                    scope: z.ZodOptional<z.ZodEnum<{
                        block: "block";
                        line: "line";
                        char: "char";
                    }>>;
                    stops: z.ZodArray<z.ZodObject<{
                        color: z.ZodString;
                        offset: z.ZodNumber;
                        opacity: z.ZodOptional<z.ZodNumber>;
                    }, z.core.$strict>>;
                    type: z.ZodLiteral<"gradient">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    backgroundColor: z.ZodOptional<z.ZodString>;
                    color: z.ZodString;
                    kind: z.ZodEnum<{
                        brushed: "brushed";
                        dots: "dots";
                        gingham: "gingham";
                        grain: "grain";
                        stripes: "stripes";
                    }>;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    scale: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"pattern">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    blend: z.ZodOptional<z.ZodEnum<{
                        normal: "normal";
                        multiply: "multiply";
                        overlay: "overlay";
                        screen: "screen";
                    }>>;
                    presetId: z.ZodString;
                    scale: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"texture">;
                }, z.core.$strict>], "type">;
            }, z.core.$strict>>>;
            ornaments: z.ZodOptional<z.ZodArray<z.ZodObject<{
                animate: z.ZodOptional<z.ZodObject<{
                    intensity: z.ZodOptional<z.ZodNumber>;
                    kind: z.ZodEnum<{
                        pop: "pop";
                        flicker: "flicker";
                        sway: "sway";
                        twinkle: "twinkle";
                    }>;
                    speed: z.ZodOptional<z.ZodNumber>;
                }, z.core.$strict>>;
                cycle: z.ZodOptional<z.ZodObject<{
                    offsetYEm: z.ZodOptional<z.ZodArray<z.ZodNumber>>;
                    palette: z.ZodOptional<z.ZodArray<z.ZodArray<z.ZodString>>>;
                    rotateDeg: z.ZodOptional<z.ZodArray<z.ZodNumber>>;
                    scale: z.ZodOptional<z.ZodArray<z.ZodNumber>>;
                }, z.core.$strict>>;
                graphic: z.ZodDiscriminatedUnion<[z.ZodObject<{
                    colors: z.ZodOptional<z.ZodArray<z.ZodString>>;
                    presetId: z.ZodEnum<{
                        ribbon: "ribbon";
                        "brush-card": "brush-card";
                        burst: "burst";
                        flame: "flame";
                        keycap: "keycap";
                        "leaf-cluster": "leaf-cluster";
                        "no-entry": "no-entry";
                        sparkles: "sparkles";
                        "tape-strip": "tape-strip";
                        tianzige: "tianzige";
                    }>;
                    roughen: z.ZodOptional<z.ZodNumber>;
                    seed: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"preset">;
                }, z.core.$strict>, z.ZodObject<{
                    shapes: z.ZodArray<z.ZodDiscriminatedUnion<[z.ZodObject<{
                        d: z.ZodString;
                        fill: z.ZodOptional<z.ZodString>;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        stroke: z.ZodOptional<z.ZodString>;
                        strokeDasharray: z.ZodOptional<z.ZodString>;
                        strokeLinecap: z.ZodOptional<z.ZodEnum<{
                            square: "square";
                            butt: "butt";
                            round: "round";
                        }>>;
                        strokeLinejoin: z.ZodOptional<z.ZodEnum<{
                            round: "round";
                            bevel: "bevel";
                            miter: "miter";
                        }>>;
                        strokeWidth: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"path">;
                    }, z.core.$strict>, z.ZodObject<{
                        fill: z.ZodOptional<z.ZodString>;
                        height: z.ZodNumber;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        rx: z.ZodOptional<z.ZodNumber>;
                        stroke: z.ZodOptional<z.ZodString>;
                        strokeDasharray: z.ZodOptional<z.ZodString>;
                        strokeWidth: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"rect">;
                        width: z.ZodNumber;
                        x: z.ZodNumber;
                        y: z.ZodNumber;
                    }, z.core.$strict>, z.ZodObject<{
                        cx: z.ZodNumber;
                        cy: z.ZodNumber;
                        fill: z.ZodOptional<z.ZodString>;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        r: z.ZodNumber;
                        stroke: z.ZodOptional<z.ZodString>;
                        strokeWidth: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"circle">;
                    }, z.core.$strict>, z.ZodObject<{
                        fill: z.ZodOptional<z.ZodString>;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        points: z.ZodString;
                        stroke: z.ZodOptional<z.ZodString>;
                        strokeWidth: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"polygon">;
                    }, z.core.$strict>, z.ZodObject<{
                        opacity: z.ZodOptional<z.ZodNumber>;
                        stroke: z.ZodString;
                        strokeDasharray: z.ZodOptional<z.ZodString>;
                        strokeLinecap: z.ZodOptional<z.ZodEnum<{
                            square: "square";
                            butt: "butt";
                            round: "round";
                        }>>;
                        strokeWidth: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"line">;
                        x1: z.ZodNumber;
                        x2: z.ZodNumber;
                        y1: z.ZodNumber;
                        y2: z.ZodNumber;
                    }, z.core.$strict>], "type">>;
                    type: z.ZodLiteral<"inline">;
                    viewBox: z.ZodTuple<[z.ZodNumber, z.ZodNumber, z.ZodNumber, z.ZodNumber], null>;
                }, z.core.$strict>], "type">;
                layer: z.ZodEnum<{
                    behind: "behind";
                    front: "front";
                }>;
                layoutSpacing: z.ZodOptional<z.ZodObject<{
                    minCharAdvanceEm: z.ZodOptional<z.ZodNumber>;
                    minLetterSpacingEm: z.ZodOptional<z.ZodNumber>;
                    minLineHeight: z.ZodOptional<z.ZodNumber>;
                }, z.core.$strict>>;
                opacity: z.ZodOptional<z.ZodNumber>;
                placement: z.ZodDiscriminatedUnion<[z.ZodObject<{
                    cellAspect: z.ZodOptional<z.ZodEnum<{
                        square: "square";
                        fit: "fit";
                        "min-square": "min-square";
                    }>>;
                    fit: z.ZodOptional<z.ZodEnum<{
                        "9-slice": "9-slice";
                        stretch: "stretch";
                        "tile-x": "tile-x";
                    }>>;
                    minWidthEm: z.ZodOptional<z.ZodNumber>;
                    mode: z.ZodLiteral<"backdrop">;
                    offsetEm: z.ZodOptional<z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>>;
                    padEm: z.ZodOptional<z.ZodTuple<[z.ZodNumber, z.ZodNumber, z.ZodNumber, z.ZodNumber], null>>;
                    skewDeg: z.ZodOptional<z.ZodNumber>;
                }, z.core.$strict>, z.ZodObject<{
                    anchorBasis: z.ZodOptional<z.ZodEnum<{
                        bbox: "bbox";
                        contour: "contour";
                    }>>;
                    mode: z.ZodLiteral<"anchor">;
                    offsetEm: z.ZodOptional<z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>>;
                    rotateDeg: z.ZodOptional<z.ZodNumber>;
                    scaleX: z.ZodOptional<z.ZodNumber>;
                    scaleY: z.ZodOptional<z.ZodNumber>;
                    sizeEm: z.ZodNumber;
                    targetPoint: z.ZodEnum<{
                        center: "center";
                        "bottom-center": "bottom-center";
                        "bottom-left": "bottom-left";
                        "bottom-right": "bottom-right";
                        "middle-left": "middle-left";
                        "middle-right": "middle-right";
                        "top-center": "top-center";
                        "top-left": "top-left";
                        "top-right": "top-right";
                    }>;
                }, z.core.$strict>], "mode">;
                scope: z.ZodEnum<{
                    block: "block";
                    line: "line";
                    word: "word";
                    char: "char";
                }>;
            }, z.core.$strict>>>;
            presetId: z.ZodOptional<z.ZodNullable<z.ZodString>>;
            shadows: z.ZodOptional<z.ZodArray<z.ZodObject<{
                angleDeg: z.ZodNumber;
                blur: z.ZodNumber;
                distance: z.ZodNumber;
                paint: z.ZodDiscriminatedUnion<[z.ZodObject<{
                    color: z.ZodString;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"solid">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    kind: z.ZodEnum<{
                        linear: "linear";
                        radial: "radial";
                    }>;
                    scope: z.ZodOptional<z.ZodEnum<{
                        block: "block";
                        line: "line";
                        char: "char";
                    }>>;
                    stops: z.ZodArray<z.ZodObject<{
                        color: z.ZodString;
                        offset: z.ZodNumber;
                        opacity: z.ZodOptional<z.ZodNumber>;
                    }, z.core.$strict>>;
                    type: z.ZodLiteral<"gradient">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    backgroundColor: z.ZodOptional<z.ZodString>;
                    color: z.ZodString;
                    kind: z.ZodEnum<{
                        brushed: "brushed";
                        dots: "dots";
                        gingham: "gingham";
                        grain: "grain";
                        stripes: "stripes";
                    }>;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    scale: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"pattern">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    blend: z.ZodOptional<z.ZodEnum<{
                        normal: "normal";
                        multiply: "multiply";
                        overlay: "overlay";
                        screen: "screen";
                    }>>;
                    presetId: z.ZodString;
                    scale: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"texture">;
                }, z.core.$strict>], "type">;
                strokes: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    join: z.ZodOptional<z.ZodEnum<{
                        round: "round";
                        bevel: "bevel";
                        miter: "miter";
                    }>>;
                    paint: z.ZodDiscriminatedUnion<[z.ZodObject<{
                        color: z.ZodString;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"solid">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        kind: z.ZodEnum<{
                            linear: "linear";
                            radial: "radial";
                        }>;
                        scope: z.ZodOptional<z.ZodEnum<{
                            block: "block";
                            line: "line";
                            char: "char";
                        }>>;
                        stops: z.ZodArray<z.ZodObject<{
                            color: z.ZodString;
                            offset: z.ZodNumber;
                            opacity: z.ZodOptional<z.ZodNumber>;
                        }, z.core.$strict>>;
                        type: z.ZodLiteral<"gradient">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        backgroundColor: z.ZodOptional<z.ZodString>;
                        color: z.ZodString;
                        kind: z.ZodEnum<{
                            brushed: "brushed";
                            dots: "dots";
                            gingham: "gingham";
                            grain: "grain";
                            stripes: "stripes";
                        }>;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        scale: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"pattern">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        blend: z.ZodOptional<z.ZodEnum<{
                            normal: "normal";
                            multiply: "multiply";
                            overlay: "overlay";
                            screen: "screen";
                        }>>;
                        presetId: z.ZodString;
                        scale: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"texture">;
                    }, z.core.$strict>], "type">;
                    width: z.ZodNumber;
                }, z.core.$strict>>>;
            }, z.core.$strict>>>;
            strokes: z.ZodOptional<z.ZodArray<z.ZodObject<{
                join: z.ZodOptional<z.ZodEnum<{
                    round: "round";
                    bevel: "bevel";
                    miter: "miter";
                }>>;
                paint: z.ZodDiscriminatedUnion<[z.ZodObject<{
                    color: z.ZodString;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"solid">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    kind: z.ZodEnum<{
                        linear: "linear";
                        radial: "radial";
                    }>;
                    scope: z.ZodOptional<z.ZodEnum<{
                        block: "block";
                        line: "line";
                        char: "char";
                    }>>;
                    stops: z.ZodArray<z.ZodObject<{
                        color: z.ZodString;
                        offset: z.ZodNumber;
                        opacity: z.ZodOptional<z.ZodNumber>;
                    }, z.core.$strict>>;
                    type: z.ZodLiteral<"gradient">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    backgroundColor: z.ZodOptional<z.ZodString>;
                    color: z.ZodString;
                    kind: z.ZodEnum<{
                        brushed: "brushed";
                        dots: "dots";
                        gingham: "gingham";
                        grain: "grain";
                        stripes: "stripes";
                    }>;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    scale: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"pattern">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    blend: z.ZodOptional<z.ZodEnum<{
                        normal: "normal";
                        multiply: "multiply";
                        overlay: "overlay";
                        screen: "screen";
                    }>>;
                    presetId: z.ZodString;
                    scale: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"texture">;
                }, z.core.$strict>], "type">;
                width: z.ZodNumber;
            }, z.core.$strict>>>;
            textDecoration: z.ZodOptional<z.ZodEnum<{
                none: "none";
                "line-through": "line-through";
                underline: "underline";
            }>>;
            textTransform: z.ZodOptional<z.ZodEnum<{
                none: "none";
                lowercase: "lowercase";
                uppercase: "uppercase";
            }>>;
        }, z.core.$strict>>>;
        direction: z.ZodEnum<{
            ltr: "ltr";
            rtl: "rtl";
        }>;
        fontFamily: z.ZodString;
        fontSize: z.ZodNumber;
        fontStyle: z.ZodObject<{
            variant: z.ZodString;
            weight: z.ZodString;
        }, z.core.$strip>;
        letterSpacing: z.ZodNumber;
        lineHeight: z.ZodNumber;
        motion: z.ZodOptional<z.ZodNullable<z.ZodObject<{
            in: z.ZodOptional<z.ZodNullable<z.ZodObject<{
                cursor: z.ZodOptional<z.ZodObject<{
                    blinkHz: z.ZodOptional<z.ZodNumber>;
                    char: z.ZodOptional<z.ZodString>;
                    color: z.ZodOptional<z.ZodString>;
                    enabled: z.ZodBoolean;
                }, z.core.$strict>>;
                delaySec: z.ZodOptional<z.ZodNumber>;
                durationSec: z.ZodNumber;
                easing: z.ZodOptional<z.ZodDiscriminatedUnion<[z.ZodObject<{
                    name: z.ZodEnum<{
                        linear: "linear";
                        backOut: "backOut";
                        bounceOut: "bounceOut";
                        cubicOut: "cubicOut";
                        easeInOut: "easeInOut";
                        easeOut: "easeOut";
                        expoOut: "expoOut";
                    }>;
                    type: z.ZodLiteral<"preset">;
                }, z.core.$strict>, z.ZodObject<{
                    points: z.ZodTuple<[z.ZodNumber, z.ZodNumber, z.ZodNumber, z.ZodNumber], null>;
                    type: z.ZodLiteral<"cubicBezier">;
                }, z.core.$strict>, z.ZodObject<{
                    damping: z.ZodNumber;
                    mass: z.ZodOptional<z.ZodNumber>;
                    stiffness: z.ZodNumber;
                    type: z.ZodLiteral<"spring">;
                }, z.core.$strict>], "type">>;
                keyframes: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    blurPx: z.ZodOptional<z.ZodNumber>;
                    clipInset: z.ZodOptional<z.ZodTuple<[z.ZodNumber, z.ZodNumber, z.ZodNumber, z.ZodNumber], null>>;
                    glowIntensity: z.ZodOptional<z.ZodNumber>;
                    letterSpacingDelta: z.ZodOptional<z.ZodNumber>;
                    offset: z.ZodNumber;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    rotateDeg: z.ZodOptional<z.ZodNumber>;
                    scaleX: z.ZodOptional<z.ZodNumber>;
                    scaleY: z.ZodOptional<z.ZodNumber>;
                    skewXDeg: z.ZodOptional<z.ZodNumber>;
                    strokeDrawProgress: z.ZodOptional<z.ZodNumber>;
                    tx: z.ZodOptional<z.ZodNumber>;
                    ty: z.ZodOptional<z.ZodNumber>;
                }, z.core.$strict>>>;
                presetId: z.ZodOptional<z.ZodString>;
                revealMode: z.ZodOptional<z.ZodEnum<{
                    all: "all";
                    typewriter: "typewriter";
                }>>;
                stagger: z.ZodOptional<z.ZodObject<{
                    order: z.ZodOptional<z.ZodEnum<{
                        reverse: "reverse";
                        center: "center";
                        forward: "forward";
                        random: "random";
                    }>>;
                    stepSec: z.ZodNumber;
                    unit: z.ZodEnum<{
                        block: "block";
                        line: "line";
                        word: "word";
                        char: "char";
                    }>;
                }, z.core.$strict>>;
            }, z.core.$strict>>>;
            loop: z.ZodOptional<z.ZodNullable<z.ZodObject<{
                easing: z.ZodOptional<z.ZodDiscriminatedUnion<[z.ZodObject<{
                    name: z.ZodEnum<{
                        linear: "linear";
                        backOut: "backOut";
                        bounceOut: "bounceOut";
                        cubicOut: "cubicOut";
                        easeInOut: "easeInOut";
                        easeOut: "easeOut";
                        expoOut: "expoOut";
                    }>;
                    type: z.ZodLiteral<"preset">;
                }, z.core.$strict>, z.ZodObject<{
                    points: z.ZodTuple<[z.ZodNumber, z.ZodNumber, z.ZodNumber, z.ZodNumber], null>;
                    type: z.ZodLiteral<"cubicBezier">;
                }, z.core.$strict>, z.ZodObject<{
                    damping: z.ZodNumber;
                    mass: z.ZodOptional<z.ZodNumber>;
                    stiffness: z.ZodNumber;
                    type: z.ZodLiteral<"spring">;
                }, z.core.$strict>], "type">>;
                delaySec: z.ZodOptional<z.ZodNumber>;
                durationSec: z.ZodNumber;
                keyframes: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    blurPx: z.ZodOptional<z.ZodNumber>;
                    clipInset: z.ZodOptional<z.ZodTuple<[z.ZodNumber, z.ZodNumber, z.ZodNumber, z.ZodNumber], null>>;
                    glowIntensity: z.ZodOptional<z.ZodNumber>;
                    letterSpacingDelta: z.ZodOptional<z.ZodNumber>;
                    offset: z.ZodNumber;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    rotateDeg: z.ZodOptional<z.ZodNumber>;
                    scaleX: z.ZodOptional<z.ZodNumber>;
                    scaleY: z.ZodOptional<z.ZodNumber>;
                    skewXDeg: z.ZodOptional<z.ZodNumber>;
                    strokeDrawProgress: z.ZodOptional<z.ZodNumber>;
                    tx: z.ZodOptional<z.ZodNumber>;
                    ty: z.ZodOptional<z.ZodNumber>;
                }, z.core.$strict>>>;
                presetId: z.ZodOptional<z.ZodString>;
                stagger: z.ZodOptional<z.ZodObject<{
                    order: z.ZodOptional<z.ZodEnum<{
                        reverse: "reverse";
                        center: "center";
                        forward: "forward";
                        random: "random";
                    }>>;
                    stepSec: z.ZodNumber;
                    unit: z.ZodEnum<{
                        block: "block";
                        line: "line";
                        word: "word";
                        char: "char";
                    }>;
                }, z.core.$strict>>;
                periodSec: z.ZodNumber;
            }, z.core.$strict>>>;
            out: z.ZodOptional<z.ZodNullable<z.ZodObject<{
                cursor: z.ZodOptional<z.ZodObject<{
                    blinkHz: z.ZodOptional<z.ZodNumber>;
                    char: z.ZodOptional<z.ZodString>;
                    color: z.ZodOptional<z.ZodString>;
                    enabled: z.ZodBoolean;
                }, z.core.$strict>>;
                delaySec: z.ZodOptional<z.ZodNumber>;
                durationSec: z.ZodNumber;
                easing: z.ZodOptional<z.ZodDiscriminatedUnion<[z.ZodObject<{
                    name: z.ZodEnum<{
                        linear: "linear";
                        backOut: "backOut";
                        bounceOut: "bounceOut";
                        cubicOut: "cubicOut";
                        easeInOut: "easeInOut";
                        easeOut: "easeOut";
                        expoOut: "expoOut";
                    }>;
                    type: z.ZodLiteral<"preset">;
                }, z.core.$strict>, z.ZodObject<{
                    points: z.ZodTuple<[z.ZodNumber, z.ZodNumber, z.ZodNumber, z.ZodNumber], null>;
                    type: z.ZodLiteral<"cubicBezier">;
                }, z.core.$strict>, z.ZodObject<{
                    damping: z.ZodNumber;
                    mass: z.ZodOptional<z.ZodNumber>;
                    stiffness: z.ZodNumber;
                    type: z.ZodLiteral<"spring">;
                }, z.core.$strict>], "type">>;
                keyframes: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    blurPx: z.ZodOptional<z.ZodNumber>;
                    clipInset: z.ZodOptional<z.ZodTuple<[z.ZodNumber, z.ZodNumber, z.ZodNumber, z.ZodNumber], null>>;
                    glowIntensity: z.ZodOptional<z.ZodNumber>;
                    letterSpacingDelta: z.ZodOptional<z.ZodNumber>;
                    offset: z.ZodNumber;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    rotateDeg: z.ZodOptional<z.ZodNumber>;
                    scaleX: z.ZodOptional<z.ZodNumber>;
                    scaleY: z.ZodOptional<z.ZodNumber>;
                    skewXDeg: z.ZodOptional<z.ZodNumber>;
                    strokeDrawProgress: z.ZodOptional<z.ZodNumber>;
                    tx: z.ZodOptional<z.ZodNumber>;
                    ty: z.ZodOptional<z.ZodNumber>;
                }, z.core.$strict>>>;
                presetId: z.ZodOptional<z.ZodString>;
                revealMode: z.ZodOptional<z.ZodEnum<{
                    all: "all";
                    typewriter: "typewriter";
                }>>;
                stagger: z.ZodOptional<z.ZodObject<{
                    order: z.ZodOptional<z.ZodEnum<{
                        reverse: "reverse";
                        center: "center";
                        forward: "forward";
                        random: "random";
                    }>>;
                    stepSec: z.ZodNumber;
                    unit: z.ZodEnum<{
                        block: "block";
                        line: "line";
                        word: "word";
                        char: "char";
                    }>;
                }, z.core.$strict>>;
            }, z.core.$strict>>>;
        }, z.core.$strict>>>;
        resizeOnEdit: z.ZodBoolean;
        strokeColor: z.ZodString;
        strokeWidth: z.ZodNumber;
        styleRanges: z.ZodOptional<z.ZodArray<z.ZodObject<{
            backgroundColor: z.ZodOptional<z.ZodString>;
            color: z.ZodOptional<z.ZodString>;
            decorOverride: z.ZodOptional<z.ZodObject<{
                background: z.ZodOptional<z.ZodOptional<z.ZodNullable<z.ZodObject<{
                    backdropBlur: z.ZodOptional<z.ZodNumber>;
                    border: z.ZodOptional<z.ZodObject<{
                        color: z.ZodString;
                        style: z.ZodOptional<z.ZodEnum<{
                            solid: "solid";
                            dashed: "dashed";
                        }>>;
                        width: z.ZodNumber;
                    }, z.core.$strict>>;
                    borderRadius: z.ZodOptional<z.ZodNumber>;
                    boxShadow: z.ZodOptional<z.ZodString>;
                    paddingX: z.ZodNumber;
                    paddingY: z.ZodNumber;
                    paint: z.ZodDiscriminatedUnion<[z.ZodObject<{
                        color: z.ZodString;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"solid">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        kind: z.ZodEnum<{
                            linear: "linear";
                            radial: "radial";
                        }>;
                        scope: z.ZodOptional<z.ZodEnum<{
                            block: "block";
                            line: "line";
                            char: "char";
                        }>>;
                        stops: z.ZodArray<z.ZodObject<{
                            color: z.ZodString;
                            offset: z.ZodNumber;
                            opacity: z.ZodOptional<z.ZodNumber>;
                        }, z.core.$strict>>;
                        type: z.ZodLiteral<"gradient">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        backgroundColor: z.ZodOptional<z.ZodString>;
                        color: z.ZodString;
                        kind: z.ZodEnum<{
                            brushed: "brushed";
                            dots: "dots";
                            gingham: "gingham";
                            grain: "grain";
                            stripes: "stripes";
                        }>;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        scale: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"pattern">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        blend: z.ZodOptional<z.ZodEnum<{
                            normal: "normal";
                            multiply: "multiply";
                            overlay: "overlay";
                            screen: "screen";
                        }>>;
                        presetId: z.ZodString;
                        scale: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"texture">;
                    }, z.core.$strict>], "type">;
                    shape: z.ZodEnum<{
                        none: "none";
                        rect: "rect";
                        bubble: "bubble";
                        pill: "pill";
                        ribbon: "ribbon";
                        "rounded-lines": "rounded-lines";
                        slash: "slash";
                        tape: "tape";
                    }>;
                    skewDeg: z.ZodOptional<z.ZodNumber>;
                    tailPosition: z.ZodOptional<z.ZodEnum<{
                        "bottom-center": "bottom-center";
                        "bottom-left": "bottom-left";
                        "bottom-right": "bottom-right";
                    }>>;
                }, z.core.$strict>>>>;
                effects: z.ZodOptional<z.ZodOptional<z.ZodArray<z.ZodDiscriminatedUnion<[z.ZodObject<{
                    color: z.ZodOptional<z.ZodString>;
                    intensity: z.ZodNumber;
                    radius: z.ZodNumber;
                    threshold: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"bloom">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodNumber;
                    bevel: z.ZodOptional<z.ZodNumber>;
                    depth: z.ZodNumber;
                    paint: z.ZodDiscriminatedUnion<[z.ZodObject<{
                        color: z.ZodString;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"solid">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        kind: z.ZodEnum<{
                            linear: "linear";
                            radial: "radial";
                        }>;
                        scope: z.ZodOptional<z.ZodEnum<{
                            block: "block";
                            line: "line";
                            char: "char";
                        }>>;
                        stops: z.ZodArray<z.ZodObject<{
                            color: z.ZodString;
                            offset: z.ZodNumber;
                            opacity: z.ZodOptional<z.ZodNumber>;
                        }, z.core.$strict>>;
                        type: z.ZodLiteral<"gradient">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        backgroundColor: z.ZodOptional<z.ZodString>;
                        color: z.ZodString;
                        kind: z.ZodEnum<{
                            brushed: "brushed";
                            dots: "dots";
                            gingham: "gingham";
                            grain: "grain";
                            stripes: "stripes";
                        }>;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        scale: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"pattern">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        blend: z.ZodOptional<z.ZodEnum<{
                            normal: "normal";
                            multiply: "multiply";
                            overlay: "overlay";
                            screen: "screen";
                        }>>;
                        presetId: z.ZodString;
                        scale: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"texture">;
                    }, z.core.$strict>], "type">;
                    type: z.ZodLiteral<"extrude3d">;
                }, z.core.$strict>, z.ZodObject<{
                    depth: z.ZodNumber;
                    highlight: z.ZodString;
                    lightAngleDeg: z.ZodNumber;
                    shadow: z.ZodString;
                    type: z.ZodLiteral<"bevel">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodNumber;
                    color: z.ZodString;
                    intensity: z.ZodNumber;
                    speed: z.ZodNumber;
                    type: z.ZodLiteral<"shimmer">;
                    width: z.ZodNumber;
                }, z.core.$strict>, z.ZodObject<{
                    intensity: z.ZodNumber;
                    rgbSplitPx: z.ZodNumber;
                    scanlines: z.ZodOptional<z.ZodBoolean>;
                    speed: z.ZodNumber;
                    type: z.ZodLiteral<"glitch">;
                }, z.core.$strict>, z.ZodObject<{
                    amplitude: z.ZodNumber;
                    frequency: z.ZodOptional<z.ZodNumber>;
                    kind: z.ZodEnum<{
                        arc: "arc";
                        bulge: "bulge";
                        flag: "flag";
                        wave: "wave";
                    }>;
                    speed: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"warp">;
                }, z.core.$strict>, z.ZodObject<{
                    amount: z.ZodNumber;
                    kind: z.ZodEnum<{
                        grain: "grain";
                        halftone: "halftone";
                        paper: "paper";
                    }>;
                    seed: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"distress">;
                }, z.core.$strict>], "type">>>>;
                fill: z.ZodOptional<z.ZodOptional<z.ZodDiscriminatedUnion<[z.ZodObject<{
                    color: z.ZodString;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"solid">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    kind: z.ZodEnum<{
                        linear: "linear";
                        radial: "radial";
                    }>;
                    scope: z.ZodOptional<z.ZodEnum<{
                        block: "block";
                        line: "line";
                        char: "char";
                    }>>;
                    stops: z.ZodArray<z.ZodObject<{
                        color: z.ZodString;
                        offset: z.ZodNumber;
                        opacity: z.ZodOptional<z.ZodNumber>;
                    }, z.core.$strict>>;
                    type: z.ZodLiteral<"gradient">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    backgroundColor: z.ZodOptional<z.ZodString>;
                    color: z.ZodString;
                    kind: z.ZodEnum<{
                        brushed: "brushed";
                        dots: "dots";
                        gingham: "gingham";
                        grain: "grain";
                        stripes: "stripes";
                    }>;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    scale: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"pattern">;
                }, z.core.$strict>, z.ZodObject<{
                    angleDeg: z.ZodOptional<z.ZodNumber>;
                    blend: z.ZodOptional<z.ZodEnum<{
                        normal: "normal";
                        multiply: "multiply";
                        overlay: "overlay";
                        screen: "screen";
                    }>>;
                    presetId: z.ZodString;
                    scale: z.ZodOptional<z.ZodNumber>;
                    type: z.ZodLiteral<"texture">;
                }, z.core.$strict>], "type">>>;
                innerShadows: z.ZodOptional<z.ZodOptional<z.ZodArray<z.ZodObject<{
                    angleDeg: z.ZodNumber;
                    blur: z.ZodNumber;
                    distance: z.ZodNumber;
                    paint: z.ZodDiscriminatedUnion<[z.ZodObject<{
                        color: z.ZodString;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"solid">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        kind: z.ZodEnum<{
                            linear: "linear";
                            radial: "radial";
                        }>;
                        scope: z.ZodOptional<z.ZodEnum<{
                            block: "block";
                            line: "line";
                            char: "char";
                        }>>;
                        stops: z.ZodArray<z.ZodObject<{
                            color: z.ZodString;
                            offset: z.ZodNumber;
                            opacity: z.ZodOptional<z.ZodNumber>;
                        }, z.core.$strict>>;
                        type: z.ZodLiteral<"gradient">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        backgroundColor: z.ZodOptional<z.ZodString>;
                        color: z.ZodString;
                        kind: z.ZodEnum<{
                            brushed: "brushed";
                            dots: "dots";
                            gingham: "gingham";
                            grain: "grain";
                            stripes: "stripes";
                        }>;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        scale: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"pattern">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        blend: z.ZodOptional<z.ZodEnum<{
                            normal: "normal";
                            multiply: "multiply";
                            overlay: "overlay";
                            screen: "screen";
                        }>>;
                        presetId: z.ZodString;
                        scale: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"texture">;
                    }, z.core.$strict>], "type">;
                }, z.core.$strict>>>>;
                ornaments: z.ZodOptional<z.ZodOptional<z.ZodArray<z.ZodObject<{
                    animate: z.ZodOptional<z.ZodObject<{
                        intensity: z.ZodOptional<z.ZodNumber>;
                        kind: z.ZodEnum<{
                            pop: "pop";
                            flicker: "flicker";
                            sway: "sway";
                            twinkle: "twinkle";
                        }>;
                        speed: z.ZodOptional<z.ZodNumber>;
                    }, z.core.$strict>>;
                    cycle: z.ZodOptional<z.ZodObject<{
                        offsetYEm: z.ZodOptional<z.ZodArray<z.ZodNumber>>;
                        palette: z.ZodOptional<z.ZodArray<z.ZodArray<z.ZodString>>>;
                        rotateDeg: z.ZodOptional<z.ZodArray<z.ZodNumber>>;
                        scale: z.ZodOptional<z.ZodArray<z.ZodNumber>>;
                    }, z.core.$strict>>;
                    graphic: z.ZodDiscriminatedUnion<[z.ZodObject<{
                        colors: z.ZodOptional<z.ZodArray<z.ZodString>>;
                        presetId: z.ZodEnum<{
                            ribbon: "ribbon";
                            "brush-card": "brush-card";
                            burst: "burst";
                            flame: "flame";
                            keycap: "keycap";
                            "leaf-cluster": "leaf-cluster";
                            "no-entry": "no-entry";
                            sparkles: "sparkles";
                            "tape-strip": "tape-strip";
                            tianzige: "tianzige";
                        }>;
                        roughen: z.ZodOptional<z.ZodNumber>;
                        seed: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"preset">;
                    }, z.core.$strict>, z.ZodObject<{
                        shapes: z.ZodArray<z.ZodDiscriminatedUnion<[z.ZodObject<{
                            d: z.ZodString;
                            fill: z.ZodOptional<z.ZodString>;
                            opacity: z.ZodOptional<z.ZodNumber>;
                            stroke: z.ZodOptional<z.ZodString>;
                            strokeDasharray: z.ZodOptional<z.ZodString>;
                            strokeLinecap: z.ZodOptional<z.ZodEnum<{
                                square: "square";
                                butt: "butt";
                                round: "round";
                            }>>;
                            strokeLinejoin: z.ZodOptional<z.ZodEnum<{
                                round: "round";
                                bevel: "bevel";
                                miter: "miter";
                            }>>;
                            strokeWidth: z.ZodOptional<z.ZodNumber>;
                            type: z.ZodLiteral<"path">;
                        }, z.core.$strict>, z.ZodObject<{
                            fill: z.ZodOptional<z.ZodString>;
                            height: z.ZodNumber;
                            opacity: z.ZodOptional<z.ZodNumber>;
                            rx: z.ZodOptional<z.ZodNumber>;
                            stroke: z.ZodOptional<z.ZodString>;
                            strokeDasharray: z.ZodOptional<z.ZodString>;
                            strokeWidth: z.ZodOptional<z.ZodNumber>;
                            type: z.ZodLiteral<"rect">;
                            width: z.ZodNumber;
                            x: z.ZodNumber;
                            y: z.ZodNumber;
                        }, z.core.$strict>, z.ZodObject<{
                            cx: z.ZodNumber;
                            cy: z.ZodNumber;
                            fill: z.ZodOptional<z.ZodString>;
                            opacity: z.ZodOptional<z.ZodNumber>;
                            r: z.ZodNumber;
                            stroke: z.ZodOptional<z.ZodString>;
                            strokeWidth: z.ZodOptional<z.ZodNumber>;
                            type: z.ZodLiteral<"circle">;
                        }, z.core.$strict>, z.ZodObject<{
                            fill: z.ZodOptional<z.ZodString>;
                            opacity: z.ZodOptional<z.ZodNumber>;
                            points: z.ZodString;
                            stroke: z.ZodOptional<z.ZodString>;
                            strokeWidth: z.ZodOptional<z.ZodNumber>;
                            type: z.ZodLiteral<"polygon">;
                        }, z.core.$strict>, z.ZodObject<{
                            opacity: z.ZodOptional<z.ZodNumber>;
                            stroke: z.ZodString;
                            strokeDasharray: z.ZodOptional<z.ZodString>;
                            strokeLinecap: z.ZodOptional<z.ZodEnum<{
                                square: "square";
                                butt: "butt";
                                round: "round";
                            }>>;
                            strokeWidth: z.ZodOptional<z.ZodNumber>;
                            type: z.ZodLiteral<"line">;
                            x1: z.ZodNumber;
                            x2: z.ZodNumber;
                            y1: z.ZodNumber;
                            y2: z.ZodNumber;
                        }, z.core.$strict>], "type">>;
                        type: z.ZodLiteral<"inline">;
                        viewBox: z.ZodTuple<[z.ZodNumber, z.ZodNumber, z.ZodNumber, z.ZodNumber], null>;
                    }, z.core.$strict>], "type">;
                    layer: z.ZodEnum<{
                        behind: "behind";
                        front: "front";
                    }>;
                    layoutSpacing: z.ZodOptional<z.ZodObject<{
                        minCharAdvanceEm: z.ZodOptional<z.ZodNumber>;
                        minLetterSpacingEm: z.ZodOptional<z.ZodNumber>;
                        minLineHeight: z.ZodOptional<z.ZodNumber>;
                    }, z.core.$strict>>;
                    opacity: z.ZodOptional<z.ZodNumber>;
                    placement: z.ZodDiscriminatedUnion<[z.ZodObject<{
                        cellAspect: z.ZodOptional<z.ZodEnum<{
                            square: "square";
                            fit: "fit";
                            "min-square": "min-square";
                        }>>;
                        fit: z.ZodOptional<z.ZodEnum<{
                            "9-slice": "9-slice";
                            stretch: "stretch";
                            "tile-x": "tile-x";
                        }>>;
                        minWidthEm: z.ZodOptional<z.ZodNumber>;
                        mode: z.ZodLiteral<"backdrop">;
                        offsetEm: z.ZodOptional<z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>>;
                        padEm: z.ZodOptional<z.ZodTuple<[z.ZodNumber, z.ZodNumber, z.ZodNumber, z.ZodNumber], null>>;
                        skewDeg: z.ZodOptional<z.ZodNumber>;
                    }, z.core.$strict>, z.ZodObject<{
                        anchorBasis: z.ZodOptional<z.ZodEnum<{
                            bbox: "bbox";
                            contour: "contour";
                        }>>;
                        mode: z.ZodLiteral<"anchor">;
                        offsetEm: z.ZodOptional<z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>>;
                        rotateDeg: z.ZodOptional<z.ZodNumber>;
                        scaleX: z.ZodOptional<z.ZodNumber>;
                        scaleY: z.ZodOptional<z.ZodNumber>;
                        sizeEm: z.ZodNumber;
                        targetPoint: z.ZodEnum<{
                            center: "center";
                            "bottom-center": "bottom-center";
                            "bottom-left": "bottom-left";
                            "bottom-right": "bottom-right";
                            "middle-left": "middle-left";
                            "middle-right": "middle-right";
                            "top-center": "top-center";
                            "top-left": "top-left";
                            "top-right": "top-right";
                        }>;
                    }, z.core.$strict>], "mode">;
                    scope: z.ZodEnum<{
                        block: "block";
                        line: "line";
                        word: "word";
                        char: "char";
                    }>;
                }, z.core.$strict>>>>;
                presetId: z.ZodOptional<z.ZodOptional<z.ZodNullable<z.ZodString>>>;
                shadows: z.ZodOptional<z.ZodOptional<z.ZodArray<z.ZodObject<{
                    angleDeg: z.ZodNumber;
                    blur: z.ZodNumber;
                    distance: z.ZodNumber;
                    paint: z.ZodDiscriminatedUnion<[z.ZodObject<{
                        color: z.ZodString;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"solid">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        kind: z.ZodEnum<{
                            linear: "linear";
                            radial: "radial";
                        }>;
                        scope: z.ZodOptional<z.ZodEnum<{
                            block: "block";
                            line: "line";
                            char: "char";
                        }>>;
                        stops: z.ZodArray<z.ZodObject<{
                            color: z.ZodString;
                            offset: z.ZodNumber;
                            opacity: z.ZodOptional<z.ZodNumber>;
                        }, z.core.$strict>>;
                        type: z.ZodLiteral<"gradient">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        backgroundColor: z.ZodOptional<z.ZodString>;
                        color: z.ZodString;
                        kind: z.ZodEnum<{
                            brushed: "brushed";
                            dots: "dots";
                            gingham: "gingham";
                            grain: "grain";
                            stripes: "stripes";
                        }>;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        scale: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"pattern">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        blend: z.ZodOptional<z.ZodEnum<{
                            normal: "normal";
                            multiply: "multiply";
                            overlay: "overlay";
                            screen: "screen";
                        }>>;
                        presetId: z.ZodString;
                        scale: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"texture">;
                    }, z.core.$strict>], "type">;
                    strokes: z.ZodOptional<z.ZodArray<z.ZodObject<{
                        join: z.ZodOptional<z.ZodEnum<{
                            round: "round";
                            bevel: "bevel";
                            miter: "miter";
                        }>>;
                        paint: z.ZodDiscriminatedUnion<[z.ZodObject<{
                            color: z.ZodString;
                            opacity: z.ZodOptional<z.ZodNumber>;
                            type: z.ZodLiteral<"solid">;
                        }, z.core.$strict>, z.ZodObject<{
                            angleDeg: z.ZodOptional<z.ZodNumber>;
                            kind: z.ZodEnum<{
                                linear: "linear";
                                radial: "radial";
                            }>;
                            scope: z.ZodOptional<z.ZodEnum<{
                                block: "block";
                                line: "line";
                                char: "char";
                            }>>;
                            stops: z.ZodArray<z.ZodObject<{
                                color: z.ZodString;
                                offset: z.ZodNumber;
                                opacity: z.ZodOptional<z.ZodNumber>;
                            }, z.core.$strict>>;
                            type: z.ZodLiteral<"gradient">;
                        }, z.core.$strict>, z.ZodObject<{
                            angleDeg: z.ZodOptional<z.ZodNumber>;
                            backgroundColor: z.ZodOptional<z.ZodString>;
                            color: z.ZodString;
                            kind: z.ZodEnum<{
                                brushed: "brushed";
                                dots: "dots";
                                gingham: "gingham";
                                grain: "grain";
                                stripes: "stripes";
                            }>;
                            opacity: z.ZodOptional<z.ZodNumber>;
                            scale: z.ZodOptional<z.ZodNumber>;
                            type: z.ZodLiteral<"pattern">;
                        }, z.core.$strict>, z.ZodObject<{
                            angleDeg: z.ZodOptional<z.ZodNumber>;
                            blend: z.ZodOptional<z.ZodEnum<{
                                normal: "normal";
                                multiply: "multiply";
                                overlay: "overlay";
                                screen: "screen";
                            }>>;
                            presetId: z.ZodString;
                            scale: z.ZodOptional<z.ZodNumber>;
                            type: z.ZodLiteral<"texture">;
                        }, z.core.$strict>], "type">;
                        width: z.ZodNumber;
                    }, z.core.$strict>>>;
                }, z.core.$strict>>>>;
                strokes: z.ZodOptional<z.ZodOptional<z.ZodArray<z.ZodObject<{
                    join: z.ZodOptional<z.ZodEnum<{
                        round: "round";
                        bevel: "bevel";
                        miter: "miter";
                    }>>;
                    paint: z.ZodDiscriminatedUnion<[z.ZodObject<{
                        color: z.ZodString;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"solid">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        kind: z.ZodEnum<{
                            linear: "linear";
                            radial: "radial";
                        }>;
                        scope: z.ZodOptional<z.ZodEnum<{
                            block: "block";
                            line: "line";
                            char: "char";
                        }>>;
                        stops: z.ZodArray<z.ZodObject<{
                            color: z.ZodString;
                            offset: z.ZodNumber;
                            opacity: z.ZodOptional<z.ZodNumber>;
                        }, z.core.$strict>>;
                        type: z.ZodLiteral<"gradient">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        backgroundColor: z.ZodOptional<z.ZodString>;
                        color: z.ZodString;
                        kind: z.ZodEnum<{
                            brushed: "brushed";
                            dots: "dots";
                            gingham: "gingham";
                            grain: "grain";
                            stripes: "stripes";
                        }>;
                        opacity: z.ZodOptional<z.ZodNumber>;
                        scale: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"pattern">;
                    }, z.core.$strict>, z.ZodObject<{
                        angleDeg: z.ZodOptional<z.ZodNumber>;
                        blend: z.ZodOptional<z.ZodEnum<{
                            normal: "normal";
                            multiply: "multiply";
                            overlay: "overlay";
                            screen: "screen";
                        }>>;
                        presetId: z.ZodString;
                        scale: z.ZodOptional<z.ZodNumber>;
                        type: z.ZodLiteral<"texture">;
                    }, z.core.$strict>], "type">;
                    width: z.ZodNumber;
                }, z.core.$strict>>>>;
                textDecoration: z.ZodOptional<z.ZodOptional<z.ZodEnum<{
                    none: "none";
                    "line-through": "line-through";
                    underline: "underline";
                }>>>;
                textTransform: z.ZodOptional<z.ZodOptional<z.ZodEnum<{
                    none: "none";
                    lowercase: "lowercase";
                    uppercase: "uppercase";
                }>>>;
            }, z.core.$strict>>;
            endOffset: z.ZodNumber;
            fill: z.ZodOptional<z.ZodDiscriminatedUnion<[z.ZodObject<{
                color: z.ZodString;
                opacity: z.ZodOptional<z.ZodNumber>;
                type: z.ZodLiteral<"solid">;
            }, z.core.$strict>, z.ZodObject<{
                angleDeg: z.ZodOptional<z.ZodNumber>;
                kind: z.ZodEnum<{
                    linear: "linear";
                    radial: "radial";
                }>;
                scope: z.ZodOptional<z.ZodEnum<{
                    block: "block";
                    line: "line";
                    char: "char";
                }>>;
                stops: z.ZodArray<z.ZodObject<{
                    color: z.ZodString;
                    offset: z.ZodNumber;
                    opacity: z.ZodOptional<z.ZodNumber>;
                }, z.core.$strict>>;
                type: z.ZodLiteral<"gradient">;
            }, z.core.$strict>, z.ZodObject<{
                angleDeg: z.ZodOptional<z.ZodNumber>;
                backgroundColor: z.ZodOptional<z.ZodString>;
                color: z.ZodString;
                kind: z.ZodEnum<{
                    brushed: "brushed";
                    dots: "dots";
                    gingham: "gingham";
                    grain: "grain";
                    stripes: "stripes";
                }>;
                opacity: z.ZodOptional<z.ZodNumber>;
                scale: z.ZodOptional<z.ZodNumber>;
                type: z.ZodLiteral<"pattern">;
            }, z.core.$strict>, z.ZodObject<{
                angleDeg: z.ZodOptional<z.ZodNumber>;
                blend: z.ZodOptional<z.ZodEnum<{
                    normal: "normal";
                    multiply: "multiply";
                    overlay: "overlay";
                    screen: "screen";
                }>>;
                presetId: z.ZodString;
                scale: z.ZodOptional<z.ZodNumber>;
                type: z.ZodLiteral<"texture">;
            }, z.core.$strict>], "type">>;
            fontFamily: z.ZodOptional<z.ZodString>;
            fontSizeScale: z.ZodOptional<z.ZodNumber>;
            fontWeight: z.ZodOptional<z.ZodString>;
            italic: z.ZodOptional<z.ZodBoolean>;
            startOffset: z.ZodNumber;
        }, z.core.$strict>>>;
        template: z.ZodOptional<z.ZodNullable<z.ZodObject<{
            templateId: z.ZodString;
            propertyOverrides: z.ZodOptional<z.ZodRecord<z.ZodString, z.ZodString>>;
        }, z.core.$strict>>>;
        text: z.ZodString;
        type: z.ZodLiteral<"text">;
        trackId: z.ZodString;
        enabled: z.ZodOptional<z.ZodBoolean>;
        colorGrade: z.ZodOptional<z.ZodObject<{
            inputProfile: z.ZodOptional<z.ZodCustom<"auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5", "auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5">>;
            sourceLut: z.ZodOptional<z.ZodString>;
            enabled: z.ZodBoolean;
            corrections: z.ZodArray<z.ZodObject<{
                saturation: z.ZodOptional<z.ZodNumber>;
                fade: z.ZodOptional<z.ZodNumber>;
                temperature: z.ZodOptional<z.ZodNumber>;
                shadows: z.ZodOptional<z.ZodNumber>;
                brightness: z.ZodOptional<z.ZodNumber>;
                contrast: z.ZodOptional<z.ZodNumber>;
                highlights: z.ZodOptional<z.ZodNumber>;
                tint: z.ZodOptional<z.ZodNumber>;
                automaticColor: z.ZodOptional<z.ZodNullable<z.ZodObject<{
                    source: z.ZodObject<{
                        bands: z.ZodTuple<[z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>, z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>, z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>], null>;
                        estimates: z.ZodObject<{
                            brightness: z.ZodNumber;
                            contrast: z.ZodNumber;
                            highlights: z.ZodNumber;
                            shadows: z.ZodNumber;
                            saturation: z.ZodNumber;
                            tint: z.ZodNumber;
                            temperature: z.ZodNumber;
                            whites: z.ZodNumber;
                            blacks: z.ZodNumber;
                        }, z.core.$strict>;
                        mean: z.ZodNumber;
                        black: z.ZodNumber;
                        white: z.ZodNumber;
                    }, z.core.$strict>;
                    correction: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        strength: z.ZodNumber;
                    }, z.core.$strict>;
                    match: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        strength: z.ZodNumber;
                        reference: z.ZodOptional<z.ZodObject<{
                            name: z.ZodString;
                            timestamp: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
                            bands: z.ZodTuple<[z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>, z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>, z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>], null>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>;
                    smart: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        mode: z.ZodEnum<{
                            general: "general";
                            degray: "degray";
                        }>;
                        generalStrength: z.ZodNumber;
                        degrayStrength: z.ZodNumber;
                    }, z.core.$strict>;
                }, z.core.$strict>>>;
                basicEnabled: z.ZodOptional<z.ZodBoolean>;
                bleachBypass: z.ZodOptional<z.ZodNumber>;
                blueCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                clarity: z.ZodOptional<z.ZodNumber>;
                colorBlend: z.ZodOptional<z.ZodNumber>;
                coreLook: z.ZodOptional<z.ZodCustom<"cinematic" | "neutral", "cinematic" | "neutral">>;
                creativeEnabled: z.ZodOptional<z.ZodBoolean>;
                curvesEnabled: z.ZodOptional<z.ZodBoolean>;
                damageDustCount: z.ZodOptional<z.ZodNumber>;
                damageDustDiameter: z.ZodOptional<z.ZodNumber>;
                damageEnabled: z.ZodOptional<z.ZodBoolean>;
                damageScratchCount: z.ZodOptional<z.ZodNumber>;
                damageScratchDarkening: z.ZodOptional<z.ZodNumber>;
                damageScratchLightening: z.ZodOptional<z.ZodNumber>;
                damageScratchWidth: z.ZodOptional<z.ZodNumber>;
                damageSeed: z.ZodOptional<z.ZodNumber>;
                effectsBlend: z.ZodOptional<z.ZodNumber>;
                exposure: z.ZodOptional<z.ZodNumber>;
                fadeRolloff: z.ZodOptional<z.ZodNumber>;
                filmEffectsEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGateCurvature: z.ZodOptional<z.ZodNumber>;
                filmGateCurvatureEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGateEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGatePadding: z.ZodOptional<z.ZodNumber>;
                filmGateRatio: z.ZodOptional<z.ZodNumber>;
                filmGateSoftness: z.ZodOptional<z.ZodNumber>;
                filmLookBlend: z.ZodOptional<z.ZodNumber>;
                flickerDown: z.ZodOptional<z.ZodNumber>;
                flickerEnabled: z.ZodOptional<z.ZodBoolean>;
                flickerFrames: z.ZodOptional<z.ZodNumber>;
                flickerSeed: z.ZodOptional<z.ZodNumber>;
                flickerUp: z.ZodOptional<z.ZodNumber>;
                gain_b: z.ZodOptional<z.ZodNumber>;
                gain_g: z.ZodOptional<z.ZodNumber>;
                gain_r: z.ZodOptional<z.ZodNumber>;
                gamma_b: z.ZodOptional<z.ZodNumber>;
                gamma_g: z.ZodOptional<z.ZodNumber>;
                gamma_r: z.ZodOptional<z.ZodNumber>;
                grainAmount: z.ZodOptional<z.ZodNumber>;
                grainApplyToBlack: z.ZodOptional<z.ZodBoolean>;
                grainEnabled: z.ZodOptional<z.ZodBoolean>;
                grainImageDefocus: z.ZodOptional<z.ZodNumber>;
                grainSaturation: z.ZodOptional<z.ZodNumber>;
                grainSize: z.ZodOptional<z.ZodNumber>;
                grainSoftness: z.ZodOptional<z.ZodNumber>;
                greenCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hslEnabled: z.ZodOptional<z.ZodBoolean>;
                hslHueAqua: z.ZodOptional<z.ZodNumber>;
                hslHueBlue: z.ZodOptional<z.ZodNumber>;
                hslHueGreen: z.ZodOptional<z.ZodNumber>;
                hslHueMagenta: z.ZodOptional<z.ZodNumber>;
                hslHueOrange: z.ZodOptional<z.ZodNumber>;
                hslHuePurple: z.ZodOptional<z.ZodNumber>;
                hslHueRed: z.ZodOptional<z.ZodNumber>;
                hslHueYellow: z.ZodOptional<z.ZodNumber>;
                hslLuminanceAqua: z.ZodOptional<z.ZodNumber>;
                hslLuminanceBlue: z.ZodOptional<z.ZodNumber>;
                hslLuminanceGreen: z.ZodOptional<z.ZodNumber>;
                hslLuminanceMagenta: z.ZodOptional<z.ZodNumber>;
                hslLuminanceOrange: z.ZodOptional<z.ZodNumber>;
                hslLuminancePurple: z.ZodOptional<z.ZodNumber>;
                hslLuminanceRed: z.ZodOptional<z.ZodNumber>;
                hslLuminanceYellow: z.ZodOptional<z.ZodNumber>;
                hslSaturationAqua: z.ZodOptional<z.ZodNumber>;
                hslSaturationBlue: z.ZodOptional<z.ZodNumber>;
                hslSaturationGreen: z.ZodOptional<z.ZodNumber>;
                hslSaturationMagenta: z.ZodOptional<z.ZodNumber>;
                hslSaturationOrange: z.ZodOptional<z.ZodNumber>;
                hslSaturationPurple: z.ZodOptional<z.ZodNumber>;
                hslSaturationRed: z.ZodOptional<z.ZodNumber>;
                hslSaturationYellow: z.ZodOptional<z.ZodNumber>;
                hueVsHueCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hueVsLuminanceCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hueVsSaturationCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                lift_b: z.ZodOptional<z.ZodNumber>;
                lift_g: z.ZodOptional<z.ZodNumber>;
                lift_r: z.ZodOptional<z.ZodNumber>;
                lookLut: z.ZodOptional<z.ZodString>;
                lookLutIntensity: z.ZodOptional<z.ZodNumber>;
                luminanceCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                redCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                rgbCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                richness: z.ZodOptional<z.ZodNumber>;
                skinBias: z.ZodOptional<z.ZodNumber>;
                splitAmount: z.ZodOptional<z.ZodNumber>;
                splitEnabled: z.ZodOptional<z.ZodBoolean>;
                splitHue: z.ZodOptional<z.ZodNumber>;
                splitMode: z.ZodOptional<z.ZodCustom<"strong" | "natural", "strong" | "natural">>;
                splitPivot: z.ZodOptional<z.ZodNumber>;
                subtractiveSat: z.ZodOptional<z.ZodNumber>;
                vignetteAmount: z.ZodOptional<z.ZodNumber>;
                vignetteEnabled: z.ZodOptional<z.ZodBoolean>;
                vignetteSize: z.ZodOptional<z.ZodNumber>;
                vignetteSoftness: z.ZodOptional<z.ZodNumber>;
                wheelsEnabled: z.ZodOptional<z.ZodBoolean>;
                id: z.ZodString;
                name: z.ZodOptional<z.ZodString>;
                enabled: z.ZodBoolean;
                mask: z.ZodOptional<z.ZodObject<{
                    enabled: z.ZodBoolean;
                    transparency: z.ZodNumber;
                    alphaProcessing: z.ZodEnum<{
                        none: "none";
                        premultiply: "premultiply";
                        unpremultiply: "unpremultiply";
                    }>;
                    stroke: z.ZodObject<{
                        style: z.ZodEnum<{
                            none: "none";
                            solid: "solid";
                            dashed: "dashed";
                        }>;
                        color: z.ZodString;
                        width: z.ZodNumber;
                        placement: z.ZodNumber;
                        dashLength: z.ZodNumber;
                        dashGap: z.ZodNumber;
                        dashOffset: z.ZodNumber;
                    }, z.core.$strict>;
                    animation: z.ZodOptional<z.ZodObject<{
                        tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                            timing: z.ZodEnum<{
                                progress: "progress";
                                microseconds: "microseconds";
                            }>;
                            points: z.ZodArray<z.ZodObject<{
                                time: z.ZodNumber;
                                value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                                easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                                    linear: "linear";
                                    "ease-in-sine": "ease-in-sine";
                                    "ease-in-quad": "ease-in-quad";
                                    "ease-in-cubic": "ease-in-cubic";
                                    "ease-in-quart": "ease-in-quart";
                                    "ease-in-quint": "ease-in-quint";
                                    "ease-in-expo": "ease-in-expo";
                                    "ease-in-circ": "ease-in-circ";
                                    "ease-in-back": "ease-in-back";
                                    "ease-in-elastic": "ease-in-elastic";
                                    "ease-in-bounce": "ease-in-bounce";
                                    "ease-out-sine": "ease-out-sine";
                                    "ease-out-quad": "ease-out-quad";
                                    "ease-out-cubic": "ease-out-cubic";
                                    "ease-out-quart": "ease-out-quart";
                                    "ease-out-quint": "ease-out-quint";
                                    "ease-out-expo": "ease-out-expo";
                                    "ease-out-circ": "ease-out-circ";
                                    "ease-out-back": "ease-out-back";
                                    "ease-out-elastic": "ease-out-elastic";
                                    "ease-out-bounce": "ease-out-bounce";
                                    "ease-in-out-sine": "ease-in-out-sine";
                                    "ease-in-out-quad": "ease-in-out-quad";
                                    "ease-in-out-cubic": "ease-in-out-cubic";
                                    "ease-in-out-quart": "ease-in-out-quart";
                                    "ease-in-out-quint": "ease-in-out-quint";
                                    "ease-in-out-expo": "ease-in-out-expo";
                                    "ease-in-out-circ": "ease-in-out-circ";
                                    "ease-in-out-back": "ease-in-out-back";
                                    "ease-in-out-elastic": "ease-in-out-elastic";
                                    "ease-in-out-bounce": "ease-in-out-bounce";
                                    ease: "ease";
                                    "ease-in": "ease-in";
                                    "ease-out": "ease-out";
                                    "ease-in-out": "ease-in-out";
                                }>, z.ZodLiteral<"step">, z.ZodObject<{
                                    type: z.ZodLiteral<"cubic-bezier">;
                                    x1: z.ZodNumber;
                                    y1: z.ZodNumber;
                                    x2: z.ZodNumber;
                                    y2: z.ZodNumber;
                                }, z.core.$strict>]>>;
                            }, z.core.$strict>>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>>;
                    mode: z.ZodEnum<{
                        set: "set";
                        coverage: "coverage";
                    }>;
                    nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
                    corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        mask: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodBoolean;
            transparency: z.ZodNumber;
            alphaProcessing: z.ZodEnum<{
                none: "none";
                premultiply: "premultiply";
                unpremultiply: "unpremultiply";
            }>;
            stroke: z.ZodObject<{
                style: z.ZodEnum<{
                    none: "none";
                    solid: "solid";
                    dashed: "dashed";
                }>;
                color: z.ZodString;
                width: z.ZodNumber;
                placement: z.ZodNumber;
                dashLength: z.ZodNumber;
                dashGap: z.ZodNumber;
                dashOffset: z.ZodNumber;
            }, z.core.$strict>;
            animation: z.ZodOptional<z.ZodObject<{
                tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                    timing: z.ZodEnum<{
                        progress: "progress";
                        microseconds: "microseconds";
                    }>;
                    points: z.ZodArray<z.ZodObject<{
                        time: z.ZodNumber;
                        value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                        easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                            linear: "linear";
                            "ease-in-sine": "ease-in-sine";
                            "ease-in-quad": "ease-in-quad";
                            "ease-in-cubic": "ease-in-cubic";
                            "ease-in-quart": "ease-in-quart";
                            "ease-in-quint": "ease-in-quint";
                            "ease-in-expo": "ease-in-expo";
                            "ease-in-circ": "ease-in-circ";
                            "ease-in-back": "ease-in-back";
                            "ease-in-elastic": "ease-in-elastic";
                            "ease-in-bounce": "ease-in-bounce";
                            "ease-out-sine": "ease-out-sine";
                            "ease-out-quad": "ease-out-quad";
                            "ease-out-cubic": "ease-out-cubic";
                            "ease-out-quart": "ease-out-quart";
                            "ease-out-quint": "ease-out-quint";
                            "ease-out-expo": "ease-out-expo";
                            "ease-out-circ": "ease-out-circ";
                            "ease-out-back": "ease-out-back";
                            "ease-out-elastic": "ease-out-elastic";
                            "ease-out-bounce": "ease-out-bounce";
                            "ease-in-out-sine": "ease-in-out-sine";
                            "ease-in-out-quad": "ease-in-out-quad";
                            "ease-in-out-cubic": "ease-in-out-cubic";
                            "ease-in-out-quart": "ease-in-out-quart";
                            "ease-in-out-quint": "ease-in-out-quint";
                            "ease-in-out-expo": "ease-in-out-expo";
                            "ease-in-out-circ": "ease-in-out-circ";
                            "ease-in-out-back": "ease-in-out-back";
                            "ease-in-out-elastic": "ease-in-out-elastic";
                            "ease-in-out-bounce": "ease-in-out-bounce";
                            ease: "ease";
                            "ease-in": "ease-in";
                            "ease-out": "ease-out";
                            "ease-in-out": "ease-in-out";
                        }>, z.ZodLiteral<"step">, z.ZodObject<{
                            type: z.ZodLiteral<"cubic-bezier">;
                            x1: z.ZodNumber;
                            y1: z.ZodNumber;
                            x2: z.ZodNumber;
                            y2: z.ZodNumber;
                        }, z.core.$strict>]>>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
            mode: z.ZodEnum<{
                set: "set";
                coverage: "coverage";
            }>;
            nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
            corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
        }, z.core.$strict>>;
        animation: z.ZodOptional<z.ZodObject<{
            tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                timing: z.ZodEnum<{
                    progress: "progress";
                    microseconds: "microseconds";
                }>;
                points: z.ZodArray<z.ZodObject<{
                    time: z.ZodNumber;
                    value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                    easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                        linear: "linear";
                        "ease-in-sine": "ease-in-sine";
                        "ease-in-quad": "ease-in-quad";
                        "ease-in-cubic": "ease-in-cubic";
                        "ease-in-quart": "ease-in-quart";
                        "ease-in-quint": "ease-in-quint";
                        "ease-in-expo": "ease-in-expo";
                        "ease-in-circ": "ease-in-circ";
                        "ease-in-back": "ease-in-back";
                        "ease-in-elastic": "ease-in-elastic";
                        "ease-in-bounce": "ease-in-bounce";
                        "ease-out-sine": "ease-out-sine";
                        "ease-out-quad": "ease-out-quad";
                        "ease-out-cubic": "ease-out-cubic";
                        "ease-out-quart": "ease-out-quart";
                        "ease-out-quint": "ease-out-quint";
                        "ease-out-expo": "ease-out-expo";
                        "ease-out-circ": "ease-out-circ";
                        "ease-out-back": "ease-out-back";
                        "ease-out-elastic": "ease-out-elastic";
                        "ease-out-bounce": "ease-out-bounce";
                        "ease-in-out-sine": "ease-in-out-sine";
                        "ease-in-out-quad": "ease-in-out-quad";
                        "ease-in-out-cubic": "ease-in-out-cubic";
                        "ease-in-out-quart": "ease-in-out-quart";
                        "ease-in-out-quint": "ease-in-out-quint";
                        "ease-in-out-expo": "ease-in-out-expo";
                        "ease-in-out-circ": "ease-in-out-circ";
                        "ease-in-out-back": "ease-in-out-back";
                        "ease-in-out-elastic": "ease-in-out-elastic";
                        "ease-in-out-bounce": "ease-in-out-bounce";
                        ease: "ease";
                        "ease-in": "ease-in";
                        "ease-out": "ease-out";
                        "ease-in-out": "ease-in-out";
                    }>, z.ZodLiteral<"step">, z.ZodObject<{
                        type: z.ZodLiteral<"cubic-bezier">;
                        x1: z.ZodNumber;
                        y1: z.ZodNumber;
                        x2: z.ZodNumber;
                        y2: z.ZodNumber;
                    }, z.core.$strict>]>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        composite: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            opacity: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            blendingMode: z.ZodCodec<z.ZodOptional<z.ZodEnum<{
                normal: "normal";
                color: "color";
                "color-burn": "color-burn";
                "color-dodge": "color-dodge";
                darken: "darken";
                difference: "difference";
                exclusion: "exclusion";
                "hard-light": "hard-light";
                hue: "hue";
                lighten: "lighten";
                luminosity: "luminosity";
                multiply: "multiply";
                overlay: "overlay";
                saturation: "saturation";
                screen: "screen";
                "soft-light": "soft-light";
            }>>, z.ZodEnum<{
                normal: "normal";
                color: "color";
                "color-burn": "color-burn";
                "color-dodge": "color-dodge";
                darken: "darken";
                difference: "difference";
                exclusion: "exclusion";
                "hard-light": "hard-light";
                hue: "hue";
                lighten: "lighten";
                luminosity: "luminosity";
                multiply: "multiply";
                overlay: "overlay";
                saturation: "saturation";
                screen: "screen";
                "soft-light": "soft-light";
            }>>;
            borderRadius: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        }, z.core.$strict>>;
        transform: z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            flipHorizontal: z.ZodOptional<z.ZodBoolean>;
            flipVertical: z.ZodOptional<z.ZodBoolean>;
            height: z.ZodNumber;
            left: z.ZodNumber;
            rotation: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            top: z.ZodNumber;
            width: z.ZodNumber;
        }, z.core.$strict>;
        durationFrames: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        fadeInDurationFrames: z.ZodDefault<z.ZodOptional<z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>>;
        fadeOutDurationFrames: z.ZodDefault<z.ZodOptional<z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>>;
        id: z.ZodString;
        startFrame: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
    }, z.core.$strip>>;
    timelineItems: z.ZodOptional<z.ZodNever>;
    tracks: z.ZodArray<z.ZodObject<{
        autoSelect: z.ZodOptional<z.ZodBoolean>;
        syncLock: z.ZodOptional<z.ZodBoolean>;
        solo: z.ZodOptional<z.ZodBoolean>;
        audioDucking: z.ZodOptional<z.ZodNullable<z.ZodUnion<readonly [z.ZodObject<{
            role: z.ZodLiteral<"anchor">;
        }, z.core.$strip>, z.ZodObject<{
            attackMs: z.ZodOptional<z.ZodNumber>;
            duckDepthDb: z.ZodOptional<z.ZodNumber>;
            releaseMs: z.ZodOptional<z.ZodNumber>;
            role: z.ZodLiteral<"follower">;
        }, z.core.$strip>]>>>;
        hidden: z.ZodOptional<z.ZodBoolean>;
        id: z.ZodString;
        locked: z.ZodOptional<z.ZodBoolean>;
        muted: z.ZodOptional<z.ZodBoolean>;
        name: z.ZodNullable<z.ZodString>;
        order: z.ZodNumber;
        type: z.ZodEnum<{
            unknown: "unknown";
            audio: "audio";
            video: "video";
        }>;
    }, z.core.$strip>>;
    videoItems: z.ZodArray<z.ZodObject<{
        assetId: z.ZodString;
        sourceIn: z.ZodNumber;
        trackId: z.ZodString;
        type: z.ZodLiteral<"video">;
        crop: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            top: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            right: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            bottom: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            left: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        }, z.core.$strict>>;
        keepAspectRatio: z.ZodBoolean;
        enabled: z.ZodOptional<z.ZodBoolean>;
        colorGrade: z.ZodOptional<z.ZodObject<{
            inputProfile: z.ZodOptional<z.ZodCustom<"auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5", "auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5">>;
            sourceLut: z.ZodOptional<z.ZodString>;
            enabled: z.ZodBoolean;
            corrections: z.ZodArray<z.ZodObject<{
                saturation: z.ZodOptional<z.ZodNumber>;
                fade: z.ZodOptional<z.ZodNumber>;
                temperature: z.ZodOptional<z.ZodNumber>;
                shadows: z.ZodOptional<z.ZodNumber>;
                brightness: z.ZodOptional<z.ZodNumber>;
                contrast: z.ZodOptional<z.ZodNumber>;
                highlights: z.ZodOptional<z.ZodNumber>;
                tint: z.ZodOptional<z.ZodNumber>;
                automaticColor: z.ZodOptional<z.ZodNullable<z.ZodObject<{
                    source: z.ZodObject<{
                        bands: z.ZodTuple<[z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>, z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>, z.ZodObject<{
                            y: z.ZodNumber;
                            u: z.ZodNumber;
                            v: z.ZodNumber;
                            uu: z.ZodNumber;
                            uv: z.ZodNumber;
                            vv: z.ZodNumber;
                        }, z.core.$strict>], null>;
                        estimates: z.ZodObject<{
                            brightness: z.ZodNumber;
                            contrast: z.ZodNumber;
                            highlights: z.ZodNumber;
                            shadows: z.ZodNumber;
                            saturation: z.ZodNumber;
                            tint: z.ZodNumber;
                            temperature: z.ZodNumber;
                            whites: z.ZodNumber;
                            blacks: z.ZodNumber;
                        }, z.core.$strict>;
                        mean: z.ZodNumber;
                        black: z.ZodNumber;
                        white: z.ZodNumber;
                    }, z.core.$strict>;
                    correction: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        strength: z.ZodNumber;
                    }, z.core.$strict>;
                    match: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        strength: z.ZodNumber;
                        reference: z.ZodOptional<z.ZodObject<{
                            name: z.ZodString;
                            timestamp: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
                            bands: z.ZodTuple<[z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>, z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>, z.ZodObject<{
                                y: z.ZodNumber;
                                u: z.ZodNumber;
                                v: z.ZodNumber;
                                uu: z.ZodNumber;
                                uv: z.ZodNumber;
                                vv: z.ZodNumber;
                            }, z.core.$strict>], null>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>;
                    smart: z.ZodObject<{
                        enabled: z.ZodBoolean;
                        mode: z.ZodEnum<{
                            general: "general";
                            degray: "degray";
                        }>;
                        generalStrength: z.ZodNumber;
                        degrayStrength: z.ZodNumber;
                    }, z.core.$strict>;
                }, z.core.$strict>>>;
                basicEnabled: z.ZodOptional<z.ZodBoolean>;
                bleachBypass: z.ZodOptional<z.ZodNumber>;
                blueCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                clarity: z.ZodOptional<z.ZodNumber>;
                colorBlend: z.ZodOptional<z.ZodNumber>;
                coreLook: z.ZodOptional<z.ZodCustom<"cinematic" | "neutral", "cinematic" | "neutral">>;
                creativeEnabled: z.ZodOptional<z.ZodBoolean>;
                curvesEnabled: z.ZodOptional<z.ZodBoolean>;
                damageDustCount: z.ZodOptional<z.ZodNumber>;
                damageDustDiameter: z.ZodOptional<z.ZodNumber>;
                damageEnabled: z.ZodOptional<z.ZodBoolean>;
                damageScratchCount: z.ZodOptional<z.ZodNumber>;
                damageScratchDarkening: z.ZodOptional<z.ZodNumber>;
                damageScratchLightening: z.ZodOptional<z.ZodNumber>;
                damageScratchWidth: z.ZodOptional<z.ZodNumber>;
                damageSeed: z.ZodOptional<z.ZodNumber>;
                effectsBlend: z.ZodOptional<z.ZodNumber>;
                exposure: z.ZodOptional<z.ZodNumber>;
                fadeRolloff: z.ZodOptional<z.ZodNumber>;
                filmEffectsEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGateCurvature: z.ZodOptional<z.ZodNumber>;
                filmGateCurvatureEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGateEnabled: z.ZodOptional<z.ZodBoolean>;
                filmGatePadding: z.ZodOptional<z.ZodNumber>;
                filmGateRatio: z.ZodOptional<z.ZodNumber>;
                filmGateSoftness: z.ZodOptional<z.ZodNumber>;
                filmLookBlend: z.ZodOptional<z.ZodNumber>;
                flickerDown: z.ZodOptional<z.ZodNumber>;
                flickerEnabled: z.ZodOptional<z.ZodBoolean>;
                flickerFrames: z.ZodOptional<z.ZodNumber>;
                flickerSeed: z.ZodOptional<z.ZodNumber>;
                flickerUp: z.ZodOptional<z.ZodNumber>;
                gain_b: z.ZodOptional<z.ZodNumber>;
                gain_g: z.ZodOptional<z.ZodNumber>;
                gain_r: z.ZodOptional<z.ZodNumber>;
                gamma_b: z.ZodOptional<z.ZodNumber>;
                gamma_g: z.ZodOptional<z.ZodNumber>;
                gamma_r: z.ZodOptional<z.ZodNumber>;
                grainAmount: z.ZodOptional<z.ZodNumber>;
                grainApplyToBlack: z.ZodOptional<z.ZodBoolean>;
                grainEnabled: z.ZodOptional<z.ZodBoolean>;
                grainImageDefocus: z.ZodOptional<z.ZodNumber>;
                grainSaturation: z.ZodOptional<z.ZodNumber>;
                grainSize: z.ZodOptional<z.ZodNumber>;
                grainSoftness: z.ZodOptional<z.ZodNumber>;
                greenCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hslEnabled: z.ZodOptional<z.ZodBoolean>;
                hslHueAqua: z.ZodOptional<z.ZodNumber>;
                hslHueBlue: z.ZodOptional<z.ZodNumber>;
                hslHueGreen: z.ZodOptional<z.ZodNumber>;
                hslHueMagenta: z.ZodOptional<z.ZodNumber>;
                hslHueOrange: z.ZodOptional<z.ZodNumber>;
                hslHuePurple: z.ZodOptional<z.ZodNumber>;
                hslHueRed: z.ZodOptional<z.ZodNumber>;
                hslHueYellow: z.ZodOptional<z.ZodNumber>;
                hslLuminanceAqua: z.ZodOptional<z.ZodNumber>;
                hslLuminanceBlue: z.ZodOptional<z.ZodNumber>;
                hslLuminanceGreen: z.ZodOptional<z.ZodNumber>;
                hslLuminanceMagenta: z.ZodOptional<z.ZodNumber>;
                hslLuminanceOrange: z.ZodOptional<z.ZodNumber>;
                hslLuminancePurple: z.ZodOptional<z.ZodNumber>;
                hslLuminanceRed: z.ZodOptional<z.ZodNumber>;
                hslLuminanceYellow: z.ZodOptional<z.ZodNumber>;
                hslSaturationAqua: z.ZodOptional<z.ZodNumber>;
                hslSaturationBlue: z.ZodOptional<z.ZodNumber>;
                hslSaturationGreen: z.ZodOptional<z.ZodNumber>;
                hslSaturationMagenta: z.ZodOptional<z.ZodNumber>;
                hslSaturationOrange: z.ZodOptional<z.ZodNumber>;
                hslSaturationPurple: z.ZodOptional<z.ZodNumber>;
                hslSaturationRed: z.ZodOptional<z.ZodNumber>;
                hslSaturationYellow: z.ZodOptional<z.ZodNumber>;
                hueVsHueCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hueVsLuminanceCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                hueVsSaturationCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                lift_b: z.ZodOptional<z.ZodNumber>;
                lift_g: z.ZodOptional<z.ZodNumber>;
                lift_r: z.ZodOptional<z.ZodNumber>;
                lookLut: z.ZodOptional<z.ZodString>;
                lookLutIntensity: z.ZodOptional<z.ZodNumber>;
                luminanceCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                redCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                rgbCurve: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    x: z.ZodNumber;
                    y: z.ZodNumber;
                }, z.core.$strip>>>;
                richness: z.ZodOptional<z.ZodNumber>;
                skinBias: z.ZodOptional<z.ZodNumber>;
                splitAmount: z.ZodOptional<z.ZodNumber>;
                splitEnabled: z.ZodOptional<z.ZodBoolean>;
                splitHue: z.ZodOptional<z.ZodNumber>;
                splitMode: z.ZodOptional<z.ZodCustom<"strong" | "natural", "strong" | "natural">>;
                splitPivot: z.ZodOptional<z.ZodNumber>;
                subtractiveSat: z.ZodOptional<z.ZodNumber>;
                vignetteAmount: z.ZodOptional<z.ZodNumber>;
                vignetteEnabled: z.ZodOptional<z.ZodBoolean>;
                vignetteSize: z.ZodOptional<z.ZodNumber>;
                vignetteSoftness: z.ZodOptional<z.ZodNumber>;
                wheelsEnabled: z.ZodOptional<z.ZodBoolean>;
                id: z.ZodString;
                name: z.ZodOptional<z.ZodString>;
                enabled: z.ZodBoolean;
                mask: z.ZodOptional<z.ZodObject<{
                    enabled: z.ZodBoolean;
                    transparency: z.ZodNumber;
                    alphaProcessing: z.ZodEnum<{
                        none: "none";
                        premultiply: "premultiply";
                        unpremultiply: "unpremultiply";
                    }>;
                    stroke: z.ZodObject<{
                        style: z.ZodEnum<{
                            none: "none";
                            solid: "solid";
                            dashed: "dashed";
                        }>;
                        color: z.ZodString;
                        width: z.ZodNumber;
                        placement: z.ZodNumber;
                        dashLength: z.ZodNumber;
                        dashGap: z.ZodNumber;
                        dashOffset: z.ZodNumber;
                    }, z.core.$strict>;
                    animation: z.ZodOptional<z.ZodObject<{
                        tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                            timing: z.ZodEnum<{
                                progress: "progress";
                                microseconds: "microseconds";
                            }>;
                            points: z.ZodArray<z.ZodObject<{
                                time: z.ZodNumber;
                                value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                                easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                                    linear: "linear";
                                    "ease-in-sine": "ease-in-sine";
                                    "ease-in-quad": "ease-in-quad";
                                    "ease-in-cubic": "ease-in-cubic";
                                    "ease-in-quart": "ease-in-quart";
                                    "ease-in-quint": "ease-in-quint";
                                    "ease-in-expo": "ease-in-expo";
                                    "ease-in-circ": "ease-in-circ";
                                    "ease-in-back": "ease-in-back";
                                    "ease-in-elastic": "ease-in-elastic";
                                    "ease-in-bounce": "ease-in-bounce";
                                    "ease-out-sine": "ease-out-sine";
                                    "ease-out-quad": "ease-out-quad";
                                    "ease-out-cubic": "ease-out-cubic";
                                    "ease-out-quart": "ease-out-quart";
                                    "ease-out-quint": "ease-out-quint";
                                    "ease-out-expo": "ease-out-expo";
                                    "ease-out-circ": "ease-out-circ";
                                    "ease-out-back": "ease-out-back";
                                    "ease-out-elastic": "ease-out-elastic";
                                    "ease-out-bounce": "ease-out-bounce";
                                    "ease-in-out-sine": "ease-in-out-sine";
                                    "ease-in-out-quad": "ease-in-out-quad";
                                    "ease-in-out-cubic": "ease-in-out-cubic";
                                    "ease-in-out-quart": "ease-in-out-quart";
                                    "ease-in-out-quint": "ease-in-out-quint";
                                    "ease-in-out-expo": "ease-in-out-expo";
                                    "ease-in-out-circ": "ease-in-out-circ";
                                    "ease-in-out-back": "ease-in-out-back";
                                    "ease-in-out-elastic": "ease-in-out-elastic";
                                    "ease-in-out-bounce": "ease-in-out-bounce";
                                    ease: "ease";
                                    "ease-in": "ease-in";
                                    "ease-out": "ease-out";
                                    "ease-in-out": "ease-in-out";
                                }>, z.ZodLiteral<"step">, z.ZodObject<{
                                    type: z.ZodLiteral<"cubic-bezier">;
                                    x1: z.ZodNumber;
                                    y1: z.ZodNumber;
                                    x2: z.ZodNumber;
                                    y2: z.ZodNumber;
                                }, z.core.$strict>]>>;
                            }, z.core.$strict>>;
                        }, z.core.$strict>>;
                    }, z.core.$strict>>;
                    mode: z.ZodEnum<{
                        set: "set";
                        coverage: "coverage";
                    }>;
                    nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
                    corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        mask: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodBoolean;
            transparency: z.ZodNumber;
            alphaProcessing: z.ZodEnum<{
                none: "none";
                premultiply: "premultiply";
                unpremultiply: "unpremultiply";
            }>;
            stroke: z.ZodObject<{
                style: z.ZodEnum<{
                    none: "none";
                    solid: "solid";
                    dashed: "dashed";
                }>;
                color: z.ZodString;
                width: z.ZodNumber;
                placement: z.ZodNumber;
                dashLength: z.ZodNumber;
                dashGap: z.ZodNumber;
                dashOffset: z.ZodNumber;
            }, z.core.$strict>;
            animation: z.ZodOptional<z.ZodObject<{
                tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                    timing: z.ZodEnum<{
                        progress: "progress";
                        microseconds: "microseconds";
                    }>;
                    points: z.ZodArray<z.ZodObject<{
                        time: z.ZodNumber;
                        value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                        easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                            linear: "linear";
                            "ease-in-sine": "ease-in-sine";
                            "ease-in-quad": "ease-in-quad";
                            "ease-in-cubic": "ease-in-cubic";
                            "ease-in-quart": "ease-in-quart";
                            "ease-in-quint": "ease-in-quint";
                            "ease-in-expo": "ease-in-expo";
                            "ease-in-circ": "ease-in-circ";
                            "ease-in-back": "ease-in-back";
                            "ease-in-elastic": "ease-in-elastic";
                            "ease-in-bounce": "ease-in-bounce";
                            "ease-out-sine": "ease-out-sine";
                            "ease-out-quad": "ease-out-quad";
                            "ease-out-cubic": "ease-out-cubic";
                            "ease-out-quart": "ease-out-quart";
                            "ease-out-quint": "ease-out-quint";
                            "ease-out-expo": "ease-out-expo";
                            "ease-out-circ": "ease-out-circ";
                            "ease-out-back": "ease-out-back";
                            "ease-out-elastic": "ease-out-elastic";
                            "ease-out-bounce": "ease-out-bounce";
                            "ease-in-out-sine": "ease-in-out-sine";
                            "ease-in-out-quad": "ease-in-out-quad";
                            "ease-in-out-cubic": "ease-in-out-cubic";
                            "ease-in-out-quart": "ease-in-out-quart";
                            "ease-in-out-quint": "ease-in-out-quint";
                            "ease-in-out-expo": "ease-in-out-expo";
                            "ease-in-out-circ": "ease-in-out-circ";
                            "ease-in-out-back": "ease-in-out-back";
                            "ease-in-out-elastic": "ease-in-out-elastic";
                            "ease-in-out-bounce": "ease-in-out-bounce";
                            ease: "ease";
                            "ease-in": "ease-in";
                            "ease-out": "ease-out";
                            "ease-in-out": "ease-in-out";
                        }>, z.ZodLiteral<"step">, z.ZodObject<{
                            type: z.ZodLiteral<"cubic-bezier">;
                            x1: z.ZodNumber;
                            y1: z.ZodNumber;
                            x2: z.ZodNumber;
                            y2: z.ZodNumber;
                        }, z.core.$strict>]>>;
                    }, z.core.$strict>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
            mode: z.ZodEnum<{
                set: "set";
                coverage: "coverage";
            }>;
            nodes: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
            corrections: z.ZodArray<z.ZodType<import("./index.ts").MaskTool, unknown, z.core.$ZodTypeInternals<import("./index.ts").MaskTool, unknown>>>;
        }, z.core.$strict>>;
        animation: z.ZodOptional<z.ZodObject<{
            tracks: z.ZodRecord<z.ZodString, z.ZodObject<{
                timing: z.ZodEnum<{
                    progress: "progress";
                    microseconds: "microseconds";
                }>;
                points: z.ZodArray<z.ZodObject<{
                    time: z.ZodNumber;
                    value: z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>;
                    easing: z.ZodOptional<z.ZodUnion<readonly [z.ZodEnum<{
                        linear: "linear";
                        "ease-in-sine": "ease-in-sine";
                        "ease-in-quad": "ease-in-quad";
                        "ease-in-cubic": "ease-in-cubic";
                        "ease-in-quart": "ease-in-quart";
                        "ease-in-quint": "ease-in-quint";
                        "ease-in-expo": "ease-in-expo";
                        "ease-in-circ": "ease-in-circ";
                        "ease-in-back": "ease-in-back";
                        "ease-in-elastic": "ease-in-elastic";
                        "ease-in-bounce": "ease-in-bounce";
                        "ease-out-sine": "ease-out-sine";
                        "ease-out-quad": "ease-out-quad";
                        "ease-out-cubic": "ease-out-cubic";
                        "ease-out-quart": "ease-out-quart";
                        "ease-out-quint": "ease-out-quint";
                        "ease-out-expo": "ease-out-expo";
                        "ease-out-circ": "ease-out-circ";
                        "ease-out-back": "ease-out-back";
                        "ease-out-elastic": "ease-out-elastic";
                        "ease-out-bounce": "ease-out-bounce";
                        "ease-in-out-sine": "ease-in-out-sine";
                        "ease-in-out-quad": "ease-in-out-quad";
                        "ease-in-out-cubic": "ease-in-out-cubic";
                        "ease-in-out-quart": "ease-in-out-quart";
                        "ease-in-out-quint": "ease-in-out-quint";
                        "ease-in-out-expo": "ease-in-out-expo";
                        "ease-in-out-circ": "ease-in-out-circ";
                        "ease-in-out-back": "ease-in-out-back";
                        "ease-in-out-elastic": "ease-in-out-elastic";
                        "ease-in-out-bounce": "ease-in-out-bounce";
                        ease: "ease";
                        "ease-in": "ease-in";
                        "ease-out": "ease-out";
                        "ease-in-out": "ease-in-out";
                    }>, z.ZodLiteral<"step">, z.ZodObject<{
                        type: z.ZodLiteral<"cubic-bezier">;
                        x1: z.ZodNumber;
                        y1: z.ZodNumber;
                        x2: z.ZodNumber;
                        y2: z.ZodNumber;
                    }, z.core.$strict>]>>;
                }, z.core.$strict>>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        composite: z.ZodOptional<z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            opacity: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            blendingMode: z.ZodCodec<z.ZodOptional<z.ZodEnum<{
                normal: "normal";
                color: "color";
                "color-burn": "color-burn";
                "color-dodge": "color-dodge";
                darken: "darken";
                difference: "difference";
                exclusion: "exclusion";
                "hard-light": "hard-light";
                hue: "hue";
                lighten: "lighten";
                luminosity: "luminosity";
                multiply: "multiply";
                overlay: "overlay";
                saturation: "saturation";
                screen: "screen";
                "soft-light": "soft-light";
            }>>, z.ZodEnum<{
                normal: "normal";
                color: "color";
                "color-burn": "color-burn";
                "color-dodge": "color-dodge";
                darken: "darken";
                difference: "difference";
                exclusion: "exclusion";
                "hard-light": "hard-light";
                hue: "hue";
                lighten: "lighten";
                luminosity: "luminosity";
                multiply: "multiply";
                overlay: "overlay";
                saturation: "saturation";
                screen: "screen";
                "soft-light": "soft-light";
            }>>;
            borderRadius: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
        }, z.core.$strict>>;
        transform: z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            flipHorizontal: z.ZodOptional<z.ZodBoolean>;
            flipVertical: z.ZodOptional<z.ZodBoolean>;
            height: z.ZodNumber;
            left: z.ZodNumber;
            rotation: z.ZodCodec<z.ZodOptional<z.ZodNumber>, z.ZodNumber>;
            top: z.ZodNumber;
            width: z.ZodNumber;
        }, z.core.$strict>;
        durationFrames: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        fadeInDurationFrames: z.ZodDefault<z.ZodOptional<z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>>;
        fadeOutDurationFrames: z.ZodDefault<z.ZodOptional<z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>>>;
        id: z.ZodString;
        startFrame: z.ZodCodec<z.ZodNumber, z.ZodCustom<import("./primitives.ts").Frame, import("./primitives.ts").Frame>>;
        stabilization: z.ZodOptional<z.ZodObject<{
            cropPolicy: z.ZodDefault<z.ZodEnum<{
                transparent: "transparent";
                auto: "auto";
            }>>;
            enabled: z.ZodBoolean;
            smoothingDurationSeconds: z.ZodDefault<z.ZodNumber>;
            strength: z.ZodDefault<z.ZodNumber>;
        }, z.core.$strict>>;
        appearance: z.ZodOptional<z.ZodObject<{
            beauty: z.ZodOptional<z.ZodObject<{
                enabled: z.ZodBoolean;
                settings: z.ZodObject<{
                    mode: z.ZodEnum<{
                        individual: "individual";
                        unified: "unified";
                    }>;
                    groups: z.ZodRecord<z.ZodString, z.ZodBoolean>;
                    global: z.ZodRecord<z.ZodString, z.ZodNumber>;
                    people: z.ZodRecord<z.ZodString, z.ZodRecord<z.ZodString, z.ZodNumber>>;
                    skinTone: z.ZodObject<{
                        id: z.ZodNullable<z.ZodString>;
                        temperature: z.ZodNumber;
                        amount: z.ZodNumber;
                    }, z.core.$strict>;
                    makeup: z.ZodRecord<z.ZodString, z.ZodObject<{
                        selected: z.ZodRecord<z.ZodString, z.ZodObject<{
                            id: z.ZodString;
                            amount: z.ZodNumber;
                        }, z.core.$strict>>;
                        disabledParts: z.ZodArray<z.ZodString>;
                    }, z.core.$strict>>;
                    preset: z.ZodNullable<z.ZodObject<{
                        id: z.ZodString;
                        amount: z.ZodNumber;
                    }, z.core.$strict>>;
                    manual: z.ZodObject<{
                        tool: z.ZodEnum<{
                            smooth: "smooth";
                            liquify: "liquify";
                            blemish: "blemish";
                        }>;
                        size: z.ZodNumber;
                        strength: z.ZodNumber;
                        erase: z.ZodBoolean;
                        protectFeatures: z.ZodBoolean;
                        strokes: z.ZodArray<z.ZodObject<{
                            id: z.ZodString;
                            personId: z.ZodString;
                            space: z.ZodDefault<z.ZodEnum<{
                                source: "source";
                                "face-uv": "face-uv";
                            }>>;
                            tool: z.ZodEnum<{
                                smooth: "smooth";
                                liquify: "liquify";
                                blemish: "blemish";
                            }>;
                            points: z.ZodArray<z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>>;
                            size: z.ZodNumber;
                            strength: z.ZodNumber;
                            erase: z.ZodBoolean;
                        }, z.core.$strict>>;
                    }, z.core.$strict>;
                    bodyRegions: z.ZodArray<z.ZodObject<{
                        id: z.ZodString;
                        tool: z.ZodEnum<{
                            scale: "scale";
                            stretch: "stretch";
                            slim: "slim";
                        }>;
                        center: z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>;
                        size: z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>;
                        rotation: z.ZodNumber;
                        amount: z.ZodNumber;
                    }, z.core.$strict>>;
                }, z.core.$strict>;
            }, z.core.$strict>>;
            body: z.ZodOptional<z.ZodObject<{
                enabled: z.ZodBoolean;
                settings: z.ZodObject<{
                    mode: z.ZodEnum<{
                        individual: "individual";
                        unified: "unified";
                    }>;
                    groups: z.ZodRecord<z.ZodString, z.ZodBoolean>;
                    global: z.ZodRecord<z.ZodString, z.ZodNumber>;
                    people: z.ZodRecord<z.ZodString, z.ZodRecord<z.ZodString, z.ZodNumber>>;
                    skinTone: z.ZodObject<{
                        id: z.ZodNullable<z.ZodString>;
                        temperature: z.ZodNumber;
                        amount: z.ZodNumber;
                    }, z.core.$strict>;
                    makeup: z.ZodRecord<z.ZodString, z.ZodObject<{
                        selected: z.ZodRecord<z.ZodString, z.ZodObject<{
                            id: z.ZodString;
                            amount: z.ZodNumber;
                        }, z.core.$strict>>;
                        disabledParts: z.ZodArray<z.ZodString>;
                    }, z.core.$strict>>;
                    preset: z.ZodNullable<z.ZodObject<{
                        id: z.ZodString;
                        amount: z.ZodNumber;
                    }, z.core.$strict>>;
                    manual: z.ZodObject<{
                        tool: z.ZodEnum<{
                            smooth: "smooth";
                            liquify: "liquify";
                            blemish: "blemish";
                        }>;
                        size: z.ZodNumber;
                        strength: z.ZodNumber;
                        erase: z.ZodBoolean;
                        protectFeatures: z.ZodBoolean;
                        strokes: z.ZodArray<z.ZodObject<{
                            id: z.ZodString;
                            personId: z.ZodString;
                            space: z.ZodDefault<z.ZodEnum<{
                                source: "source";
                                "face-uv": "face-uv";
                            }>>;
                            tool: z.ZodEnum<{
                                smooth: "smooth";
                                liquify: "liquify";
                                blemish: "blemish";
                            }>;
                            points: z.ZodArray<z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>>;
                            size: z.ZodNumber;
                            strength: z.ZodNumber;
                            erase: z.ZodBoolean;
                        }, z.core.$strict>>;
                    }, z.core.$strict>;
                    bodyRegions: z.ZodArray<z.ZodObject<{
                        id: z.ZodString;
                        tool: z.ZodEnum<{
                            scale: "scale";
                            stretch: "stretch";
                            slim: "slim";
                        }>;
                        center: z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>;
                        size: z.ZodTuple<[z.ZodNumber, z.ZodNumber], null>;
                        rotation: z.ZodNumber;
                        amount: z.ZodNumber;
                    }, z.core.$strict>>;
                }, z.core.$strict>;
            }, z.core.$strict>>;
        }, z.core.$strict>>;
        processing: z.ZodOptional<z.ZodType<import("./items.ts").MediaProcessingConfiguration, unknown, z.core.$ZodTypeInternals<import("./items.ts").MediaProcessingConfiguration, unknown>>>;
        direction: z.ZodOptional<z.ZodEnum<{
            reverse: "reverse";
            forward: "forward";
        }>>;
        speed: z.ZodOptional<z.ZodDiscriminatedUnion<[z.ZodObject<{
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
            mode: z.ZodLiteral<"constant">;
            rate: z.ZodNumber;
        }, z.core.$strict>, z.ZodObject<{
            mode: z.ZodLiteral<"curve">;
            interpolation: z.ZodEnum<{
                linear: "linear";
                smooth: "smooth";
            }>;
            points: z.ZodArray<z.ZodObject<{
                sourceTimestamp: z.ZodNumber;
                rate: z.ZodNumber;
            }, z.core.$strict>>;
            enabled: z.ZodCodec<z.ZodOptional<z.ZodBoolean>, z.ZodBoolean>;
        }, z.core.$strict>], "mode">>;
        playbackRate: z.ZodOptional<z.ZodNever>;
        speedCurve: z.ZodOptional<z.ZodNever>;
    }, z.core.$strip>>;
}, z.core.$strip>;
export declare function parseStoredTimeline(value: unknown): {
    compositionHeight: number;
    compositionWidth: number;
    id: string;
    audioEffectItems: {
        assetId: string;
        id: string;
        target: {
            itemId: string;
            kind: "item";
        } | {
            kind: "master";
        } | {
            kind: "track";
            trackId: string;
        };
        type: "audio-effect";
        capabilities?: import("./processing-capabilities.ts").ProcessingCapabilityItem[] | undefined;
        enabled?: boolean | undefined;
        propertyOverrides?: Record<string, import("./primitives.ts").JsonValue> | undefined;
        sortOrder?: number | undefined;
    }[];
    audioTransitionItems: {
        type: "audio-transition";
        assetId: string;
        durationFrames: import("./primitives.ts").Frame;
        enabled: boolean;
        id: string;
        incomingItemId: string;
        outgoingItemId: string;
        propertyOverrides: Record<string, import("./primitives.ts").JsonValue>;
        trackId: string | null;
    }[];
    audioItems: {
        assetId: string;
        audioPitchMode: "changePitch" | "preservePitch";
        durationFrames: import("./primitives.ts").Frame;
        fadeInDurationFrames: import("./primitives.ts").Frame;
        fadeOutDurationFrames: import("./primitives.ts").Frame;
        id: string;
        sourceIn: number;
        startFrame: import("./primitives.ts").Frame;
        trackId: string;
        type: "audio";
        audioStreamIndexes?: number[] | undefined;
        processing?: import("./items.ts").MediaProcessingConfiguration | undefined;
        enabled?: boolean | undefined;
        view?: {
            beats?: "all" | "off" | "downbeats" | undefined;
        } | undefined;
        animation?: {
            tracks: Record<string, {
                timing: "progress" | "microseconds";
                points: {
                    time: number;
                    value: import("./primitives.ts").JsonValue;
                    easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                        type: "cubic-bezier";
                        x1: number;
                        y1: number;
                        x2: number;
                        y2: number;
                    } | undefined;
                }[];
            }>;
        } | undefined;
        direction?: "reverse" | "forward" | undefined;
        speed?: {
            enabled: boolean;
            mode: "constant";
            rate: number;
        } | {
            mode: "curve";
            interpolation: "linear" | "smooth";
            points: {
                sourceTimestamp: number;
                rate: number;
            }[];
            enabled: boolean;
        } | undefined;
        playbackRate?: undefined;
        speedCurve?: undefined;
        pan?: number | undefined;
        tone?: {
            equalizer?: {
                enabled: boolean;
                high: {
                    enabled: boolean;
                    frequency: number;
                    gain: number;
                    q: number;
                };
                highMid: {
                    enabled: boolean;
                    frequency: number;
                    gain: number;
                    q: number;
                };
                low: {
                    enabled: boolean;
                    frequency: number;
                    gain: number;
                    q: number;
                };
                lowMid: {
                    enabled: boolean;
                    frequency: number;
                    gain: number;
                    q: number;
                };
            } | undefined;
            highPass?: {
                frequency: number;
                q: number;
            } | undefined;
            lowPass?: {
                frequency: number;
                q: number;
            } | undefined;
        } | undefined;
        volume?: {
            enabled: boolean;
            level: number;
        } | undefined;
    }[];
    durationFrames: import("./primitives.ts").Frame;
    gifItems: {
        assetId: string;
        sourceIn: number;
        trackId: string;
        type: "gif";
        keepAspectRatio: boolean;
        transform: {
            enabled: boolean;
            height: number;
            left: number;
            rotation: number;
            top: number;
            width: number;
            flipHorizontal?: boolean | undefined;
            flipVertical?: boolean | undefined;
        };
        durationFrames: import("./primitives.ts").Frame;
        fadeInDurationFrames: import("./primitives.ts").Frame;
        fadeOutDurationFrames: import("./primitives.ts").Frame;
        id: string;
        startFrame: import("./primitives.ts").Frame;
        crop?: {
            enabled: boolean;
            top: number;
            right: number;
            bottom: number;
            left: number;
        } | undefined;
        enabled?: boolean | undefined;
        colorGrade?: {
            enabled: boolean;
            corrections: {
                id: string;
                enabled: boolean;
                saturation?: number | undefined;
                fade?: number | undefined;
                temperature?: number | undefined;
                shadows?: number | undefined;
                brightness?: number | undefined;
                contrast?: number | undefined;
                highlights?: number | undefined;
                tint?: number | undefined;
                automaticColor?: {
                    source: {
                        bands: [{
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }, {
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }, {
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }];
                        estimates: {
                            brightness: number;
                            contrast: number;
                            highlights: number;
                            shadows: number;
                            saturation: number;
                            tint: number;
                            temperature: number;
                            whites: number;
                            blacks: number;
                        };
                        mean: number;
                        black: number;
                        white: number;
                    };
                    correction: {
                        enabled: boolean;
                        strength: number;
                    };
                    match: {
                        enabled: boolean;
                        strength: number;
                        reference?: {
                            name: string;
                            timestamp: import("./primitives.ts").Microseconds;
                            bands: [{
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }, {
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }, {
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }];
                        } | undefined;
                    };
                    smart: {
                        enabled: boolean;
                        mode: "general" | "degray";
                        generalStrength: number;
                        degrayStrength: number;
                    };
                } | null | undefined;
                basicEnabled?: boolean | undefined;
                bleachBypass?: number | undefined;
                blueCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                clarity?: number | undefined;
                colorBlend?: number | undefined;
                coreLook?: "cinematic" | "neutral" | undefined;
                creativeEnabled?: boolean | undefined;
                curvesEnabled?: boolean | undefined;
                damageDustCount?: number | undefined;
                damageDustDiameter?: number | undefined;
                damageEnabled?: boolean | undefined;
                damageScratchCount?: number | undefined;
                damageScratchDarkening?: number | undefined;
                damageScratchLightening?: number | undefined;
                damageScratchWidth?: number | undefined;
                damageSeed?: number | undefined;
                effectsBlend?: number | undefined;
                exposure?: number | undefined;
                fadeRolloff?: number | undefined;
                filmEffectsEnabled?: boolean | undefined;
                filmGateCurvature?: number | undefined;
                filmGateCurvatureEnabled?: boolean | undefined;
                filmGateEnabled?: boolean | undefined;
                filmGatePadding?: number | undefined;
                filmGateRatio?: number | undefined;
                filmGateSoftness?: number | undefined;
                filmLookBlend?: number | undefined;
                flickerDown?: number | undefined;
                flickerEnabled?: boolean | undefined;
                flickerFrames?: number | undefined;
                flickerSeed?: number | undefined;
                flickerUp?: number | undefined;
                gain_b?: number | undefined;
                gain_g?: number | undefined;
                gain_r?: number | undefined;
                gamma_b?: number | undefined;
                gamma_g?: number | undefined;
                gamma_r?: number | undefined;
                grainAmount?: number | undefined;
                grainApplyToBlack?: boolean | undefined;
                grainEnabled?: boolean | undefined;
                grainImageDefocus?: number | undefined;
                grainSaturation?: number | undefined;
                grainSize?: number | undefined;
                grainSoftness?: number | undefined;
                greenCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hslEnabled?: boolean | undefined;
                hslHueAqua?: number | undefined;
                hslHueBlue?: number | undefined;
                hslHueGreen?: number | undefined;
                hslHueMagenta?: number | undefined;
                hslHueOrange?: number | undefined;
                hslHuePurple?: number | undefined;
                hslHueRed?: number | undefined;
                hslHueYellow?: number | undefined;
                hslLuminanceAqua?: number | undefined;
                hslLuminanceBlue?: number | undefined;
                hslLuminanceGreen?: number | undefined;
                hslLuminanceMagenta?: number | undefined;
                hslLuminanceOrange?: number | undefined;
                hslLuminancePurple?: number | undefined;
                hslLuminanceRed?: number | undefined;
                hslLuminanceYellow?: number | undefined;
                hslSaturationAqua?: number | undefined;
                hslSaturationBlue?: number | undefined;
                hslSaturationGreen?: number | undefined;
                hslSaturationMagenta?: number | undefined;
                hslSaturationOrange?: number | undefined;
                hslSaturationPurple?: number | undefined;
                hslSaturationRed?: number | undefined;
                hslSaturationYellow?: number | undefined;
                hueVsHueCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hueVsLuminanceCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hueVsSaturationCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                lift_b?: number | undefined;
                lift_g?: number | undefined;
                lift_r?: number | undefined;
                lookLut?: string | undefined;
                lookLutIntensity?: number | undefined;
                luminanceCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                redCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                rgbCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                richness?: number | undefined;
                skinBias?: number | undefined;
                splitAmount?: number | undefined;
                splitEnabled?: boolean | undefined;
                splitHue?: number | undefined;
                splitMode?: "strong" | "natural" | undefined;
                splitPivot?: number | undefined;
                subtractiveSat?: number | undefined;
                vignetteAmount?: number | undefined;
                vignetteEnabled?: boolean | undefined;
                vignetteSize?: number | undefined;
                vignetteSoftness?: number | undefined;
                wheelsEnabled?: boolean | undefined;
                name?: string | undefined;
                mask?: {
                    enabled: boolean;
                    transparency: number;
                    alphaProcessing: "none" | "premultiply" | "unpremultiply";
                    stroke: {
                        style: "none" | "solid" | "dashed";
                        color: string;
                        width: number;
                        placement: number;
                        dashLength: number;
                        dashGap: number;
                        dashOffset: number;
                    };
                    mode: "set" | "coverage";
                    nodes: import("./index.ts").MaskTool[];
                    corrections: import("./index.ts").MaskTool[];
                    animation?: {
                        tracks: Record<string, {
                            timing: "progress" | "microseconds";
                            points: {
                                time: number;
                                value: import("./primitives.ts").JsonValue;
                                easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                                    type: "cubic-bezier";
                                    x1: number;
                                    y1: number;
                                    x2: number;
                                    y2: number;
                                } | undefined;
                            }[];
                        }>;
                    } | undefined;
                } | undefined;
            }[];
            inputProfile?: "auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5" | undefined;
            sourceLut?: string | undefined;
        } | undefined;
        mask?: {
            enabled: boolean;
            transparency: number;
            alphaProcessing: "none" | "premultiply" | "unpremultiply";
            stroke: {
                style: "none" | "solid" | "dashed";
                color: string;
                width: number;
                placement: number;
                dashLength: number;
                dashGap: number;
                dashOffset: number;
            };
            mode: "set" | "coverage";
            nodes: import("./index.ts").MaskTool[];
            corrections: import("./index.ts").MaskTool[];
            animation?: {
                tracks: Record<string, {
                    timing: "progress" | "microseconds";
                    points: {
                        time: number;
                        value: import("./primitives.ts").JsonValue;
                        easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                            type: "cubic-bezier";
                            x1: number;
                            y1: number;
                            x2: number;
                            y2: number;
                        } | undefined;
                    }[];
                }>;
            } | undefined;
        } | undefined;
        animation?: {
            tracks: Record<string, {
                timing: "progress" | "microseconds";
                points: {
                    time: number;
                    value: import("./primitives.ts").JsonValue;
                    easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                        type: "cubic-bezier";
                        x1: number;
                        y1: number;
                        x2: number;
                        y2: number;
                    } | undefined;
                }[];
            }>;
        } | undefined;
        composite?: {
            enabled: boolean;
            opacity: number;
            blendingMode: "normal" | "color" | "color-burn" | "color-dodge" | "darken" | "difference" | "exclusion" | "hard-light" | "hue" | "lighten" | "luminosity" | "multiply" | "overlay" | "saturation" | "screen" | "soft-light";
            borderRadius: number;
        } | undefined;
        stabilization?: {
            cropPolicy: "transparent" | "auto";
            enabled: boolean;
            smoothingDurationSeconds: number;
            strength: number;
        } | undefined;
        appearance?: {
            beauty?: {
                enabled: boolean;
                settings: {
                    mode: "individual" | "unified";
                    groups: Record<string, boolean>;
                    global: Record<string, number>;
                    people: Record<string, Record<string, number>>;
                    skinTone: {
                        id: string | null;
                        temperature: number;
                        amount: number;
                    };
                    makeup: Record<string, {
                        selected: Record<string, {
                            id: string;
                            amount: number;
                        }>;
                        disabledParts: string[];
                    }>;
                    preset: {
                        id: string;
                        amount: number;
                    } | null;
                    manual: {
                        tool: "smooth" | "liquify" | "blemish";
                        size: number;
                        strength: number;
                        erase: boolean;
                        protectFeatures: boolean;
                        strokes: {
                            id: string;
                            personId: string;
                            space: "source" | "face-uv";
                            tool: "smooth" | "liquify" | "blemish";
                            points: [number, number][];
                            size: number;
                            strength: number;
                            erase: boolean;
                        }[];
                    };
                    bodyRegions: {
                        id: string;
                        tool: "scale" | "stretch" | "slim";
                        center: [number, number];
                        size: [number, number];
                        rotation: number;
                        amount: number;
                    }[];
                };
            } | undefined;
            body?: {
                enabled: boolean;
                settings: {
                    mode: "individual" | "unified";
                    groups: Record<string, boolean>;
                    global: Record<string, number>;
                    people: Record<string, Record<string, number>>;
                    skinTone: {
                        id: string | null;
                        temperature: number;
                        amount: number;
                    };
                    makeup: Record<string, {
                        selected: Record<string, {
                            id: string;
                            amount: number;
                        }>;
                        disabledParts: string[];
                    }>;
                    preset: {
                        id: string;
                        amount: number;
                    } | null;
                    manual: {
                        tool: "smooth" | "liquify" | "blemish";
                        size: number;
                        strength: number;
                        erase: boolean;
                        protectFeatures: boolean;
                        strokes: {
                            id: string;
                            personId: string;
                            space: "source" | "face-uv";
                            tool: "smooth" | "liquify" | "blemish";
                            points: [number, number][];
                            size: number;
                            strength: number;
                            erase: boolean;
                        }[];
                    };
                    bodyRegions: {
                        id: string;
                        tool: "scale" | "stretch" | "slim";
                        center: [number, number];
                        size: [number, number];
                        rotation: number;
                        amount: number;
                    }[];
                };
            } | undefined;
        } | undefined;
        speed?: {
            enabled: boolean;
            mode: "constant";
            rate: number;
        } | {
            mode: "curve";
            interpolation: "linear" | "smooth";
            points: {
                sourceTimestamp: number;
                rate: number;
            }[];
            enabled: boolean;
        } | undefined;
        playbackRate?: undefined;
        speedCurve?: undefined;
    }[];
    imageItems: {
        assetId: string;
        trackId: string;
        type: "image";
        keepAspectRatio: boolean;
        transform: {
            enabled: boolean;
            height: number;
            left: number;
            rotation: number;
            top: number;
            width: number;
            flipHorizontal?: boolean | undefined;
            flipVertical?: boolean | undefined;
        };
        durationFrames: import("./primitives.ts").Frame;
        fadeInDurationFrames: import("./primitives.ts").Frame;
        fadeOutDurationFrames: import("./primitives.ts").Frame;
        id: string;
        startFrame: import("./primitives.ts").Frame;
        crop?: {
            enabled: boolean;
            top: number;
            right: number;
            bottom: number;
            left: number;
        } | undefined;
        enabled?: boolean | undefined;
        colorGrade?: {
            enabled: boolean;
            corrections: {
                id: string;
                enabled: boolean;
                saturation?: number | undefined;
                fade?: number | undefined;
                temperature?: number | undefined;
                shadows?: number | undefined;
                brightness?: number | undefined;
                contrast?: number | undefined;
                highlights?: number | undefined;
                tint?: number | undefined;
                automaticColor?: {
                    source: {
                        bands: [{
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }, {
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }, {
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }];
                        estimates: {
                            brightness: number;
                            contrast: number;
                            highlights: number;
                            shadows: number;
                            saturation: number;
                            tint: number;
                            temperature: number;
                            whites: number;
                            blacks: number;
                        };
                        mean: number;
                        black: number;
                        white: number;
                    };
                    correction: {
                        enabled: boolean;
                        strength: number;
                    };
                    match: {
                        enabled: boolean;
                        strength: number;
                        reference?: {
                            name: string;
                            timestamp: import("./primitives.ts").Microseconds;
                            bands: [{
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }, {
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }, {
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }];
                        } | undefined;
                    };
                    smart: {
                        enabled: boolean;
                        mode: "general" | "degray";
                        generalStrength: number;
                        degrayStrength: number;
                    };
                } | null | undefined;
                basicEnabled?: boolean | undefined;
                bleachBypass?: number | undefined;
                blueCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                clarity?: number | undefined;
                colorBlend?: number | undefined;
                coreLook?: "cinematic" | "neutral" | undefined;
                creativeEnabled?: boolean | undefined;
                curvesEnabled?: boolean | undefined;
                damageDustCount?: number | undefined;
                damageDustDiameter?: number | undefined;
                damageEnabled?: boolean | undefined;
                damageScratchCount?: number | undefined;
                damageScratchDarkening?: number | undefined;
                damageScratchLightening?: number | undefined;
                damageScratchWidth?: number | undefined;
                damageSeed?: number | undefined;
                effectsBlend?: number | undefined;
                exposure?: number | undefined;
                fadeRolloff?: number | undefined;
                filmEffectsEnabled?: boolean | undefined;
                filmGateCurvature?: number | undefined;
                filmGateCurvatureEnabled?: boolean | undefined;
                filmGateEnabled?: boolean | undefined;
                filmGatePadding?: number | undefined;
                filmGateRatio?: number | undefined;
                filmGateSoftness?: number | undefined;
                filmLookBlend?: number | undefined;
                flickerDown?: number | undefined;
                flickerEnabled?: boolean | undefined;
                flickerFrames?: number | undefined;
                flickerSeed?: number | undefined;
                flickerUp?: number | undefined;
                gain_b?: number | undefined;
                gain_g?: number | undefined;
                gain_r?: number | undefined;
                gamma_b?: number | undefined;
                gamma_g?: number | undefined;
                gamma_r?: number | undefined;
                grainAmount?: number | undefined;
                grainApplyToBlack?: boolean | undefined;
                grainEnabled?: boolean | undefined;
                grainImageDefocus?: number | undefined;
                grainSaturation?: number | undefined;
                grainSize?: number | undefined;
                grainSoftness?: number | undefined;
                greenCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hslEnabled?: boolean | undefined;
                hslHueAqua?: number | undefined;
                hslHueBlue?: number | undefined;
                hslHueGreen?: number | undefined;
                hslHueMagenta?: number | undefined;
                hslHueOrange?: number | undefined;
                hslHuePurple?: number | undefined;
                hslHueRed?: number | undefined;
                hslHueYellow?: number | undefined;
                hslLuminanceAqua?: number | undefined;
                hslLuminanceBlue?: number | undefined;
                hslLuminanceGreen?: number | undefined;
                hslLuminanceMagenta?: number | undefined;
                hslLuminanceOrange?: number | undefined;
                hslLuminancePurple?: number | undefined;
                hslLuminanceRed?: number | undefined;
                hslLuminanceYellow?: number | undefined;
                hslSaturationAqua?: number | undefined;
                hslSaturationBlue?: number | undefined;
                hslSaturationGreen?: number | undefined;
                hslSaturationMagenta?: number | undefined;
                hslSaturationOrange?: number | undefined;
                hslSaturationPurple?: number | undefined;
                hslSaturationRed?: number | undefined;
                hslSaturationYellow?: number | undefined;
                hueVsHueCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hueVsLuminanceCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hueVsSaturationCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                lift_b?: number | undefined;
                lift_g?: number | undefined;
                lift_r?: number | undefined;
                lookLut?: string | undefined;
                lookLutIntensity?: number | undefined;
                luminanceCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                redCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                rgbCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                richness?: number | undefined;
                skinBias?: number | undefined;
                splitAmount?: number | undefined;
                splitEnabled?: boolean | undefined;
                splitHue?: number | undefined;
                splitMode?: "strong" | "natural" | undefined;
                splitPivot?: number | undefined;
                subtractiveSat?: number | undefined;
                vignetteAmount?: number | undefined;
                vignetteEnabled?: boolean | undefined;
                vignetteSize?: number | undefined;
                vignetteSoftness?: number | undefined;
                wheelsEnabled?: boolean | undefined;
                name?: string | undefined;
                mask?: {
                    enabled: boolean;
                    transparency: number;
                    alphaProcessing: "none" | "premultiply" | "unpremultiply";
                    stroke: {
                        style: "none" | "solid" | "dashed";
                        color: string;
                        width: number;
                        placement: number;
                        dashLength: number;
                        dashGap: number;
                        dashOffset: number;
                    };
                    mode: "set" | "coverage";
                    nodes: import("./index.ts").MaskTool[];
                    corrections: import("./index.ts").MaskTool[];
                    animation?: {
                        tracks: Record<string, {
                            timing: "progress" | "microseconds";
                            points: {
                                time: number;
                                value: import("./primitives.ts").JsonValue;
                                easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                                    type: "cubic-bezier";
                                    x1: number;
                                    y1: number;
                                    x2: number;
                                    y2: number;
                                } | undefined;
                            }[];
                        }>;
                    } | undefined;
                } | undefined;
            }[];
            inputProfile?: "auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5" | undefined;
            sourceLut?: string | undefined;
        } | undefined;
        mask?: {
            enabled: boolean;
            transparency: number;
            alphaProcessing: "none" | "premultiply" | "unpremultiply";
            stroke: {
                style: "none" | "solid" | "dashed";
                color: string;
                width: number;
                placement: number;
                dashLength: number;
                dashGap: number;
                dashOffset: number;
            };
            mode: "set" | "coverage";
            nodes: import("./index.ts").MaskTool[];
            corrections: import("./index.ts").MaskTool[];
            animation?: {
                tracks: Record<string, {
                    timing: "progress" | "microseconds";
                    points: {
                        time: number;
                        value: import("./primitives.ts").JsonValue;
                        easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                            type: "cubic-bezier";
                            x1: number;
                            y1: number;
                            x2: number;
                            y2: number;
                        } | undefined;
                    }[];
                }>;
            } | undefined;
        } | undefined;
        animation?: {
            tracks: Record<string, {
                timing: "progress" | "microseconds";
                points: {
                    time: number;
                    value: import("./primitives.ts").JsonValue;
                    easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                        type: "cubic-bezier";
                        x1: number;
                        y1: number;
                        x2: number;
                        y2: number;
                    } | undefined;
                }[];
            }>;
        } | undefined;
        composite?: {
            enabled: boolean;
            opacity: number;
            blendingMode: "normal" | "color" | "color-burn" | "color-dodge" | "darken" | "difference" | "exclusion" | "hard-light" | "hue" | "lighten" | "luminosity" | "multiply" | "overlay" | "saturation" | "screen" | "soft-light";
            borderRadius: number;
        } | undefined;
        appearance?: {
            beauty?: {
                enabled: boolean;
                settings: {
                    mode: "individual" | "unified";
                    groups: Record<string, boolean>;
                    global: Record<string, number>;
                    people: Record<string, Record<string, number>>;
                    skinTone: {
                        id: string | null;
                        temperature: number;
                        amount: number;
                    };
                    makeup: Record<string, {
                        selected: Record<string, {
                            id: string;
                            amount: number;
                        }>;
                        disabledParts: string[];
                    }>;
                    preset: {
                        id: string;
                        amount: number;
                    } | null;
                    manual: {
                        tool: "smooth" | "liquify" | "blemish";
                        size: number;
                        strength: number;
                        erase: boolean;
                        protectFeatures: boolean;
                        strokes: {
                            id: string;
                            personId: string;
                            space: "source" | "face-uv";
                            tool: "smooth" | "liquify" | "blemish";
                            points: [number, number][];
                            size: number;
                            strength: number;
                            erase: boolean;
                        }[];
                    };
                    bodyRegions: {
                        id: string;
                        tool: "scale" | "stretch" | "slim";
                        center: [number, number];
                        size: [number, number];
                        rotation: number;
                        amount: number;
                    }[];
                };
            } | undefined;
            body?: {
                enabled: boolean;
                settings: {
                    mode: "individual" | "unified";
                    groups: Record<string, boolean>;
                    global: Record<string, number>;
                    people: Record<string, Record<string, number>>;
                    skinTone: {
                        id: string | null;
                        temperature: number;
                        amount: number;
                    };
                    makeup: Record<string, {
                        selected: Record<string, {
                            id: string;
                            amount: number;
                        }>;
                        disabledParts: string[];
                    }>;
                    preset: {
                        id: string;
                        amount: number;
                    } | null;
                    manual: {
                        tool: "smooth" | "liquify" | "blemish";
                        size: number;
                        strength: number;
                        erase: boolean;
                        protectFeatures: boolean;
                        strokes: {
                            id: string;
                            personId: string;
                            space: "source" | "face-uv";
                            tool: "smooth" | "liquify" | "blemish";
                            points: [number, number][];
                            size: number;
                            strength: number;
                            erase: boolean;
                        }[];
                    };
                    bodyRegions: {
                        id: string;
                        tool: "scale" | "stretch" | "slim";
                        center: [number, number];
                        size: [number, number];
                        rotation: number;
                        amount: number;
                    }[];
                };
            } | undefined;
        } | undefined;
    }[];
    markers: {
        color: "red" | "green" | "blue" | "cyan" | "fuchsia" | "pink" | "purple" | "yellow";
        durationFrames: import("./primitives.ts").Frame;
        id: string;
        name: string | null;
        note: string | null;
        startFrame: import("./primitives.ts").Frame;
        target: {
            assetId: string;
            kind: "asset";
        } | {
            itemId: string;
            kind: "item";
        } | {
            kind: "timeline";
        } | {
            kind: "track";
            trackId: string;
        };
    }[];
    motionGraphicItems: {
        assetId: string;
        attributeOverrides: {
            sourceVersion: string;
            targets: Record<string, {
                text?: string | undefined;
                style?: {
                    backgroundColor?: string | undefined;
                    color?: string | undefined;
                    fill?: string | undefined;
                    fontFamily?: string | undefined;
                    fontSize?: string | number | undefined;
                    fontWeight?: string | number | undefined;
                    letterSpacing?: string | number | undefined;
                    lineHeight?: string | number | undefined;
                    opacity?: number | undefined;
                    stroke?: string | undefined;
                    strokeWidth?: string | number | undefined;
                    textAlign?: string | undefined;
                } | undefined;
                transform?: {
                    rotate?: number | undefined;
                    scale?: [number, number] | undefined;
                    translate?: [number, number] | undefined;
                } | undefined;
                camera?: {
                    position: {
                        x: number;
                        y: number;
                        z: number;
                    };
                    target: {
                        x: number;
                        y: number;
                        z: number;
                    };
                } | undefined;
                objectTransform?: {
                    position?: {
                        x?: number | undefined;
                        y?: number | undefined;
                        z?: number | undefined;
                    } | undefined;
                    rotation?: {
                        x?: number | undefined;
                        y?: number | undefined;
                        z?: number | undefined;
                    } | undefined;
                    scale?: {
                        x?: number | undefined;
                        y?: number | undefined;
                        z?: number | undefined;
                    } | undefined;
                } | undefined;
            }>;
        } | null;
        playbackRate: number;
        propertyOverrides: Record<string, import("./primitives.ts").JsonValue> | null;
        trackId: string;
        type: "motion-graphic";
        keepAspectRatio: boolean;
        transform: {
            enabled: boolean;
            height: number;
            left: number;
            rotation: number;
            top: number;
            width: number;
            flipHorizontal?: boolean | undefined;
            flipVertical?: boolean | undefined;
        };
        durationFrames: import("./primitives.ts").Frame;
        fadeInDurationFrames: import("./primitives.ts").Frame;
        fadeOutDurationFrames: import("./primitives.ts").Frame;
        id: string;
        startFrame: import("./primitives.ts").Frame;
        crop?: {
            enabled: boolean;
            top: number;
            right: number;
            bottom: number;
            left: number;
        } | undefined;
        enabled?: boolean | undefined;
        colorGrade?: {
            enabled: boolean;
            corrections: {
                id: string;
                enabled: boolean;
                saturation?: number | undefined;
                fade?: number | undefined;
                temperature?: number | undefined;
                shadows?: number | undefined;
                brightness?: number | undefined;
                contrast?: number | undefined;
                highlights?: number | undefined;
                tint?: number | undefined;
                automaticColor?: {
                    source: {
                        bands: [{
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }, {
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }, {
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }];
                        estimates: {
                            brightness: number;
                            contrast: number;
                            highlights: number;
                            shadows: number;
                            saturation: number;
                            tint: number;
                            temperature: number;
                            whites: number;
                            blacks: number;
                        };
                        mean: number;
                        black: number;
                        white: number;
                    };
                    correction: {
                        enabled: boolean;
                        strength: number;
                    };
                    match: {
                        enabled: boolean;
                        strength: number;
                        reference?: {
                            name: string;
                            timestamp: import("./primitives.ts").Microseconds;
                            bands: [{
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }, {
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }, {
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }];
                        } | undefined;
                    };
                    smart: {
                        enabled: boolean;
                        mode: "general" | "degray";
                        generalStrength: number;
                        degrayStrength: number;
                    };
                } | null | undefined;
                basicEnabled?: boolean | undefined;
                bleachBypass?: number | undefined;
                blueCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                clarity?: number | undefined;
                colorBlend?: number | undefined;
                coreLook?: "cinematic" | "neutral" | undefined;
                creativeEnabled?: boolean | undefined;
                curvesEnabled?: boolean | undefined;
                damageDustCount?: number | undefined;
                damageDustDiameter?: number | undefined;
                damageEnabled?: boolean | undefined;
                damageScratchCount?: number | undefined;
                damageScratchDarkening?: number | undefined;
                damageScratchLightening?: number | undefined;
                damageScratchWidth?: number | undefined;
                damageSeed?: number | undefined;
                effectsBlend?: number | undefined;
                exposure?: number | undefined;
                fadeRolloff?: number | undefined;
                filmEffectsEnabled?: boolean | undefined;
                filmGateCurvature?: number | undefined;
                filmGateCurvatureEnabled?: boolean | undefined;
                filmGateEnabled?: boolean | undefined;
                filmGatePadding?: number | undefined;
                filmGateRatio?: number | undefined;
                filmGateSoftness?: number | undefined;
                filmLookBlend?: number | undefined;
                flickerDown?: number | undefined;
                flickerEnabled?: boolean | undefined;
                flickerFrames?: number | undefined;
                flickerSeed?: number | undefined;
                flickerUp?: number | undefined;
                gain_b?: number | undefined;
                gain_g?: number | undefined;
                gain_r?: number | undefined;
                gamma_b?: number | undefined;
                gamma_g?: number | undefined;
                gamma_r?: number | undefined;
                grainAmount?: number | undefined;
                grainApplyToBlack?: boolean | undefined;
                grainEnabled?: boolean | undefined;
                grainImageDefocus?: number | undefined;
                grainSaturation?: number | undefined;
                grainSize?: number | undefined;
                grainSoftness?: number | undefined;
                greenCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hslEnabled?: boolean | undefined;
                hslHueAqua?: number | undefined;
                hslHueBlue?: number | undefined;
                hslHueGreen?: number | undefined;
                hslHueMagenta?: number | undefined;
                hslHueOrange?: number | undefined;
                hslHuePurple?: number | undefined;
                hslHueRed?: number | undefined;
                hslHueYellow?: number | undefined;
                hslLuminanceAqua?: number | undefined;
                hslLuminanceBlue?: number | undefined;
                hslLuminanceGreen?: number | undefined;
                hslLuminanceMagenta?: number | undefined;
                hslLuminanceOrange?: number | undefined;
                hslLuminancePurple?: number | undefined;
                hslLuminanceRed?: number | undefined;
                hslLuminanceYellow?: number | undefined;
                hslSaturationAqua?: number | undefined;
                hslSaturationBlue?: number | undefined;
                hslSaturationGreen?: number | undefined;
                hslSaturationMagenta?: number | undefined;
                hslSaturationOrange?: number | undefined;
                hslSaturationPurple?: number | undefined;
                hslSaturationRed?: number | undefined;
                hslSaturationYellow?: number | undefined;
                hueVsHueCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hueVsLuminanceCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hueVsSaturationCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                lift_b?: number | undefined;
                lift_g?: number | undefined;
                lift_r?: number | undefined;
                lookLut?: string | undefined;
                lookLutIntensity?: number | undefined;
                luminanceCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                redCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                rgbCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                richness?: number | undefined;
                skinBias?: number | undefined;
                splitAmount?: number | undefined;
                splitEnabled?: boolean | undefined;
                splitHue?: number | undefined;
                splitMode?: "strong" | "natural" | undefined;
                splitPivot?: number | undefined;
                subtractiveSat?: number | undefined;
                vignetteAmount?: number | undefined;
                vignetteEnabled?: boolean | undefined;
                vignetteSize?: number | undefined;
                vignetteSoftness?: number | undefined;
                wheelsEnabled?: boolean | undefined;
                name?: string | undefined;
                mask?: {
                    enabled: boolean;
                    transparency: number;
                    alphaProcessing: "none" | "premultiply" | "unpremultiply";
                    stroke: {
                        style: "none" | "solid" | "dashed";
                        color: string;
                        width: number;
                        placement: number;
                        dashLength: number;
                        dashGap: number;
                        dashOffset: number;
                    };
                    mode: "set" | "coverage";
                    nodes: import("./index.ts").MaskTool[];
                    corrections: import("./index.ts").MaskTool[];
                    animation?: {
                        tracks: Record<string, {
                            timing: "progress" | "microseconds";
                            points: {
                                time: number;
                                value: import("./primitives.ts").JsonValue;
                                easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                                    type: "cubic-bezier";
                                    x1: number;
                                    y1: number;
                                    x2: number;
                                    y2: number;
                                } | undefined;
                            }[];
                        }>;
                    } | undefined;
                } | undefined;
            }[];
            inputProfile?: "auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5" | undefined;
            sourceLut?: string | undefined;
        } | undefined;
        mask?: {
            enabled: boolean;
            transparency: number;
            alphaProcessing: "none" | "premultiply" | "unpremultiply";
            stroke: {
                style: "none" | "solid" | "dashed";
                color: string;
                width: number;
                placement: number;
                dashLength: number;
                dashGap: number;
                dashOffset: number;
            };
            mode: "set" | "coverage";
            nodes: import("./index.ts").MaskTool[];
            corrections: import("./index.ts").MaskTool[];
            animation?: {
                tracks: Record<string, {
                    timing: "progress" | "microseconds";
                    points: {
                        time: number;
                        value: import("./primitives.ts").JsonValue;
                        easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                            type: "cubic-bezier";
                            x1: number;
                            y1: number;
                            x2: number;
                            y2: number;
                        } | undefined;
                    }[];
                }>;
            } | undefined;
        } | undefined;
        animation?: {
            tracks: Record<string, {
                timing: "progress" | "microseconds";
                points: {
                    time: number;
                    value: import("./primitives.ts").JsonValue;
                    easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                        type: "cubic-bezier";
                        x1: number;
                        y1: number;
                        x2: number;
                        y2: number;
                    } | undefined;
                }[];
            }>;
        } | undefined;
        composite?: {
            enabled: boolean;
            opacity: number;
            blendingMode: "normal" | "color" | "color-burn" | "color-dodge" | "darken" | "difference" | "exclusion" | "hard-light" | "hue" | "lighten" | "luminosity" | "multiply" | "overlay" | "saturation" | "screen" | "soft-light";
            borderRadius: number;
        } | undefined;
        capabilities?: import("./processing-capabilities.ts").ProcessingCapabilityItem[] | undefined;
    }[];
    name: string;
    pixelEffectItems: {
        assetId: string;
        durationFrames: import("./primitives.ts").Frame;
        id: string;
        startFrame: import("./primitives.ts").Frame;
        target: {
            kind: "track";
            trackId: string;
        } | {
            kind: "item";
            itemId: string;
        };
        type: "pixel-effect";
        mask?: {
            enabled: boolean;
            transparency: number;
            alphaProcessing: "none" | "premultiply" | "unpremultiply";
            stroke: {
                style: "none" | "solid" | "dashed";
                color: string;
                width: number;
                placement: number;
                dashLength: number;
                dashGap: number;
                dashOffset: number;
            };
            mode: "set" | "coverage";
            nodes: import("./index.ts").MaskTool[];
            corrections: import("./index.ts").MaskTool[];
            animation?: {
                tracks: Record<string, {
                    timing: "progress" | "microseconds";
                    points: {
                        time: number;
                        value: import("./primitives.ts").JsonValue;
                        easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                            type: "cubic-bezier";
                            x1: number;
                            y1: number;
                            x2: number;
                            y2: number;
                        } | undefined;
                    }[];
                }>;
            } | undefined;
        } | undefined;
        elementOverrides?: {
            sourceVersion: string;
            targets: Record<string, {
                text?: string | undefined;
                style?: {
                    backgroundColor?: string | undefined;
                    color?: string | undefined;
                    fill?: string | undefined;
                    fontFamily?: string | undefined;
                    fontSize?: string | number | undefined;
                    fontWeight?: string | number | undefined;
                    letterSpacing?: string | number | undefined;
                    lineHeight?: string | number | undefined;
                    opacity?: number | undefined;
                    stroke?: string | undefined;
                    strokeWidth?: string | number | undefined;
                    textAlign?: string | undefined;
                } | undefined;
                transform?: {
                    rotate?: number | undefined;
                    scale?: [number, number] | undefined;
                    translate?: [number, number] | undefined;
                } | undefined;
            }>;
        } | null | undefined;
        animation?: {
            tracks: Record<string, {
                timing: "progress" | "microseconds";
                points: {
                    time: number;
                    value: import("./primitives.ts").JsonValue;
                    easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                        type: "cubic-bezier";
                        x1: number;
                        y1: number;
                        x2: number;
                        y2: number;
                    } | undefined;
                }[];
            }>;
        } | undefined;
        enabled?: boolean | undefined;
        processing?: undefined;
        capabilities?: import("./processing-capabilities.ts").ProcessingCapabilityItem[] | undefined;
        propertyOverrides?: Record<string, import("./primitives.ts").JsonValue> | undefined;
        sortOrder?: number | undefined;
    }[];
    pixelTransitionItems: {
        type: "pixel-transition";
        assetId: string;
        durationFrames: import("./primitives.ts").Frame;
        enabled: boolean;
        id: string;
        incomingItemId: string;
        outgoingItemId: string;
        propertyOverrides: Record<string, import("./primitives.ts").JsonValue>;
        trackId: string | null;
        animation?: {
            tracks: Record<string, {
                timing: "progress" | "microseconds";
                points: {
                    time: number;
                    value: import("./primitives.ts").JsonValue;
                    easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                        type: "cubic-bezier";
                        x1: number;
                        y1: number;
                        x2: number;
                        y2: number;
                    } | undefined;
                }[];
            }>;
        } | undefined;
    }[];
    solidItems: {
        color: string;
        keepAspectRatio: boolean;
        type: "solid";
        trackId: string;
        transform: {
            enabled: boolean;
            height: number;
            left: number;
            rotation: number;
            top: number;
            width: number;
            flipHorizontal?: boolean | undefined;
            flipVertical?: boolean | undefined;
        };
        durationFrames: import("./primitives.ts").Frame;
        fadeInDurationFrames: import("./primitives.ts").Frame;
        fadeOutDurationFrames: import("./primitives.ts").Frame;
        id: string;
        startFrame: import("./primitives.ts").Frame;
        enabled?: boolean | undefined;
        colorGrade?: {
            enabled: boolean;
            corrections: {
                id: string;
                enabled: boolean;
                saturation?: number | undefined;
                fade?: number | undefined;
                temperature?: number | undefined;
                shadows?: number | undefined;
                brightness?: number | undefined;
                contrast?: number | undefined;
                highlights?: number | undefined;
                tint?: number | undefined;
                automaticColor?: {
                    source: {
                        bands: [{
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }, {
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }, {
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }];
                        estimates: {
                            brightness: number;
                            contrast: number;
                            highlights: number;
                            shadows: number;
                            saturation: number;
                            tint: number;
                            temperature: number;
                            whites: number;
                            blacks: number;
                        };
                        mean: number;
                        black: number;
                        white: number;
                    };
                    correction: {
                        enabled: boolean;
                        strength: number;
                    };
                    match: {
                        enabled: boolean;
                        strength: number;
                        reference?: {
                            name: string;
                            timestamp: import("./primitives.ts").Microseconds;
                            bands: [{
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }, {
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }, {
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }];
                        } | undefined;
                    };
                    smart: {
                        enabled: boolean;
                        mode: "general" | "degray";
                        generalStrength: number;
                        degrayStrength: number;
                    };
                } | null | undefined;
                basicEnabled?: boolean | undefined;
                bleachBypass?: number | undefined;
                blueCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                clarity?: number | undefined;
                colorBlend?: number | undefined;
                coreLook?: "cinematic" | "neutral" | undefined;
                creativeEnabled?: boolean | undefined;
                curvesEnabled?: boolean | undefined;
                damageDustCount?: number | undefined;
                damageDustDiameter?: number | undefined;
                damageEnabled?: boolean | undefined;
                damageScratchCount?: number | undefined;
                damageScratchDarkening?: number | undefined;
                damageScratchLightening?: number | undefined;
                damageScratchWidth?: number | undefined;
                damageSeed?: number | undefined;
                effectsBlend?: number | undefined;
                exposure?: number | undefined;
                fadeRolloff?: number | undefined;
                filmEffectsEnabled?: boolean | undefined;
                filmGateCurvature?: number | undefined;
                filmGateCurvatureEnabled?: boolean | undefined;
                filmGateEnabled?: boolean | undefined;
                filmGatePadding?: number | undefined;
                filmGateRatio?: number | undefined;
                filmGateSoftness?: number | undefined;
                filmLookBlend?: number | undefined;
                flickerDown?: number | undefined;
                flickerEnabled?: boolean | undefined;
                flickerFrames?: number | undefined;
                flickerSeed?: number | undefined;
                flickerUp?: number | undefined;
                gain_b?: number | undefined;
                gain_g?: number | undefined;
                gain_r?: number | undefined;
                gamma_b?: number | undefined;
                gamma_g?: number | undefined;
                gamma_r?: number | undefined;
                grainAmount?: number | undefined;
                grainApplyToBlack?: boolean | undefined;
                grainEnabled?: boolean | undefined;
                grainImageDefocus?: number | undefined;
                grainSaturation?: number | undefined;
                grainSize?: number | undefined;
                grainSoftness?: number | undefined;
                greenCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hslEnabled?: boolean | undefined;
                hslHueAqua?: number | undefined;
                hslHueBlue?: number | undefined;
                hslHueGreen?: number | undefined;
                hslHueMagenta?: number | undefined;
                hslHueOrange?: number | undefined;
                hslHuePurple?: number | undefined;
                hslHueRed?: number | undefined;
                hslHueYellow?: number | undefined;
                hslLuminanceAqua?: number | undefined;
                hslLuminanceBlue?: number | undefined;
                hslLuminanceGreen?: number | undefined;
                hslLuminanceMagenta?: number | undefined;
                hslLuminanceOrange?: number | undefined;
                hslLuminancePurple?: number | undefined;
                hslLuminanceRed?: number | undefined;
                hslLuminanceYellow?: number | undefined;
                hslSaturationAqua?: number | undefined;
                hslSaturationBlue?: number | undefined;
                hslSaturationGreen?: number | undefined;
                hslSaturationMagenta?: number | undefined;
                hslSaturationOrange?: number | undefined;
                hslSaturationPurple?: number | undefined;
                hslSaturationRed?: number | undefined;
                hslSaturationYellow?: number | undefined;
                hueVsHueCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hueVsLuminanceCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hueVsSaturationCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                lift_b?: number | undefined;
                lift_g?: number | undefined;
                lift_r?: number | undefined;
                lookLut?: string | undefined;
                lookLutIntensity?: number | undefined;
                luminanceCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                redCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                rgbCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                richness?: number | undefined;
                skinBias?: number | undefined;
                splitAmount?: number | undefined;
                splitEnabled?: boolean | undefined;
                splitHue?: number | undefined;
                splitMode?: "strong" | "natural" | undefined;
                splitPivot?: number | undefined;
                subtractiveSat?: number | undefined;
                vignetteAmount?: number | undefined;
                vignetteEnabled?: boolean | undefined;
                vignetteSize?: number | undefined;
                vignetteSoftness?: number | undefined;
                wheelsEnabled?: boolean | undefined;
                name?: string | undefined;
                mask?: {
                    enabled: boolean;
                    transparency: number;
                    alphaProcessing: "none" | "premultiply" | "unpremultiply";
                    stroke: {
                        style: "none" | "solid" | "dashed";
                        color: string;
                        width: number;
                        placement: number;
                        dashLength: number;
                        dashGap: number;
                        dashOffset: number;
                    };
                    mode: "set" | "coverage";
                    nodes: import("./index.ts").MaskTool[];
                    corrections: import("./index.ts").MaskTool[];
                    animation?: {
                        tracks: Record<string, {
                            timing: "progress" | "microseconds";
                            points: {
                                time: number;
                                value: import("./primitives.ts").JsonValue;
                                easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                                    type: "cubic-bezier";
                                    x1: number;
                                    y1: number;
                                    x2: number;
                                    y2: number;
                                } | undefined;
                            }[];
                        }>;
                    } | undefined;
                } | undefined;
            }[];
            inputProfile?: "auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5" | undefined;
            sourceLut?: string | undefined;
        } | undefined;
        mask?: {
            enabled: boolean;
            transparency: number;
            alphaProcessing: "none" | "premultiply" | "unpremultiply";
            stroke: {
                style: "none" | "solid" | "dashed";
                color: string;
                width: number;
                placement: number;
                dashLength: number;
                dashGap: number;
                dashOffset: number;
            };
            mode: "set" | "coverage";
            nodes: import("./index.ts").MaskTool[];
            corrections: import("./index.ts").MaskTool[];
            animation?: {
                tracks: Record<string, {
                    timing: "progress" | "microseconds";
                    points: {
                        time: number;
                        value: import("./primitives.ts").JsonValue;
                        easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                            type: "cubic-bezier";
                            x1: number;
                            y1: number;
                            x2: number;
                            y2: number;
                        } | undefined;
                    }[];
                }>;
            } | undefined;
        } | undefined;
        animation?: {
            tracks: Record<string, {
                timing: "progress" | "microseconds";
                points: {
                    time: number;
                    value: import("./primitives.ts").JsonValue;
                    easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                        type: "cubic-bezier";
                        x1: number;
                        y1: number;
                        x2: number;
                        y2: number;
                    } | undefined;
                }[];
            }>;
        } | undefined;
        composite?: {
            enabled: boolean;
            opacity: number;
            blendingMode: "normal" | "color" | "color-burn" | "color-dodge" | "darken" | "difference" | "exclusion" | "hard-light" | "hue" | "lighten" | "luminosity" | "multiply" | "overlay" | "saturation" | "screen" | "soft-light";
            borderRadius: number;
        } | undefined;
    }[];
    smoothAudioCuts: boolean;
    svgItems: {
        assetId: string;
        trackId: string;
        type: "svg";
        keepAspectRatio: boolean;
        transform: {
            enabled: boolean;
            height: number;
            left: number;
            rotation: number;
            top: number;
            width: number;
            flipHorizontal?: boolean | undefined;
            flipVertical?: boolean | undefined;
        };
        durationFrames: import("./primitives.ts").Frame;
        fadeInDurationFrames: import("./primitives.ts").Frame;
        fadeOutDurationFrames: import("./primitives.ts").Frame;
        id: string;
        startFrame: import("./primitives.ts").Frame;
        crop?: {
            enabled: boolean;
            top: number;
            right: number;
            bottom: number;
            left: number;
        } | undefined;
        enabled?: boolean | undefined;
        colorGrade?: {
            enabled: boolean;
            corrections: {
                id: string;
                enabled: boolean;
                saturation?: number | undefined;
                fade?: number | undefined;
                temperature?: number | undefined;
                shadows?: number | undefined;
                brightness?: number | undefined;
                contrast?: number | undefined;
                highlights?: number | undefined;
                tint?: number | undefined;
                automaticColor?: {
                    source: {
                        bands: [{
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }, {
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }, {
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }];
                        estimates: {
                            brightness: number;
                            contrast: number;
                            highlights: number;
                            shadows: number;
                            saturation: number;
                            tint: number;
                            temperature: number;
                            whites: number;
                            blacks: number;
                        };
                        mean: number;
                        black: number;
                        white: number;
                    };
                    correction: {
                        enabled: boolean;
                        strength: number;
                    };
                    match: {
                        enabled: boolean;
                        strength: number;
                        reference?: {
                            name: string;
                            timestamp: import("./primitives.ts").Microseconds;
                            bands: [{
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }, {
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }, {
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }];
                        } | undefined;
                    };
                    smart: {
                        enabled: boolean;
                        mode: "general" | "degray";
                        generalStrength: number;
                        degrayStrength: number;
                    };
                } | null | undefined;
                basicEnabled?: boolean | undefined;
                bleachBypass?: number | undefined;
                blueCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                clarity?: number | undefined;
                colorBlend?: number | undefined;
                coreLook?: "cinematic" | "neutral" | undefined;
                creativeEnabled?: boolean | undefined;
                curvesEnabled?: boolean | undefined;
                damageDustCount?: number | undefined;
                damageDustDiameter?: number | undefined;
                damageEnabled?: boolean | undefined;
                damageScratchCount?: number | undefined;
                damageScratchDarkening?: number | undefined;
                damageScratchLightening?: number | undefined;
                damageScratchWidth?: number | undefined;
                damageSeed?: number | undefined;
                effectsBlend?: number | undefined;
                exposure?: number | undefined;
                fadeRolloff?: number | undefined;
                filmEffectsEnabled?: boolean | undefined;
                filmGateCurvature?: number | undefined;
                filmGateCurvatureEnabled?: boolean | undefined;
                filmGateEnabled?: boolean | undefined;
                filmGatePadding?: number | undefined;
                filmGateRatio?: number | undefined;
                filmGateSoftness?: number | undefined;
                filmLookBlend?: number | undefined;
                flickerDown?: number | undefined;
                flickerEnabled?: boolean | undefined;
                flickerFrames?: number | undefined;
                flickerSeed?: number | undefined;
                flickerUp?: number | undefined;
                gain_b?: number | undefined;
                gain_g?: number | undefined;
                gain_r?: number | undefined;
                gamma_b?: number | undefined;
                gamma_g?: number | undefined;
                gamma_r?: number | undefined;
                grainAmount?: number | undefined;
                grainApplyToBlack?: boolean | undefined;
                grainEnabled?: boolean | undefined;
                grainImageDefocus?: number | undefined;
                grainSaturation?: number | undefined;
                grainSize?: number | undefined;
                grainSoftness?: number | undefined;
                greenCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hslEnabled?: boolean | undefined;
                hslHueAqua?: number | undefined;
                hslHueBlue?: number | undefined;
                hslHueGreen?: number | undefined;
                hslHueMagenta?: number | undefined;
                hslHueOrange?: number | undefined;
                hslHuePurple?: number | undefined;
                hslHueRed?: number | undefined;
                hslHueYellow?: number | undefined;
                hslLuminanceAqua?: number | undefined;
                hslLuminanceBlue?: number | undefined;
                hslLuminanceGreen?: number | undefined;
                hslLuminanceMagenta?: number | undefined;
                hslLuminanceOrange?: number | undefined;
                hslLuminancePurple?: number | undefined;
                hslLuminanceRed?: number | undefined;
                hslLuminanceYellow?: number | undefined;
                hslSaturationAqua?: number | undefined;
                hslSaturationBlue?: number | undefined;
                hslSaturationGreen?: number | undefined;
                hslSaturationMagenta?: number | undefined;
                hslSaturationOrange?: number | undefined;
                hslSaturationPurple?: number | undefined;
                hslSaturationRed?: number | undefined;
                hslSaturationYellow?: number | undefined;
                hueVsHueCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hueVsLuminanceCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hueVsSaturationCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                lift_b?: number | undefined;
                lift_g?: number | undefined;
                lift_r?: number | undefined;
                lookLut?: string | undefined;
                lookLutIntensity?: number | undefined;
                luminanceCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                redCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                rgbCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                richness?: number | undefined;
                skinBias?: number | undefined;
                splitAmount?: number | undefined;
                splitEnabled?: boolean | undefined;
                splitHue?: number | undefined;
                splitMode?: "strong" | "natural" | undefined;
                splitPivot?: number | undefined;
                subtractiveSat?: number | undefined;
                vignetteAmount?: number | undefined;
                vignetteEnabled?: boolean | undefined;
                vignetteSize?: number | undefined;
                vignetteSoftness?: number | undefined;
                wheelsEnabled?: boolean | undefined;
                name?: string | undefined;
                mask?: {
                    enabled: boolean;
                    transparency: number;
                    alphaProcessing: "none" | "premultiply" | "unpremultiply";
                    stroke: {
                        style: "none" | "solid" | "dashed";
                        color: string;
                        width: number;
                        placement: number;
                        dashLength: number;
                        dashGap: number;
                        dashOffset: number;
                    };
                    mode: "set" | "coverage";
                    nodes: import("./index.ts").MaskTool[];
                    corrections: import("./index.ts").MaskTool[];
                    animation?: {
                        tracks: Record<string, {
                            timing: "progress" | "microseconds";
                            points: {
                                time: number;
                                value: import("./primitives.ts").JsonValue;
                                easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                                    type: "cubic-bezier";
                                    x1: number;
                                    y1: number;
                                    x2: number;
                                    y2: number;
                                } | undefined;
                            }[];
                        }>;
                    } | undefined;
                } | undefined;
            }[];
            inputProfile?: "auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5" | undefined;
            sourceLut?: string | undefined;
        } | undefined;
        mask?: {
            enabled: boolean;
            transparency: number;
            alphaProcessing: "none" | "premultiply" | "unpremultiply";
            stroke: {
                style: "none" | "solid" | "dashed";
                color: string;
                width: number;
                placement: number;
                dashLength: number;
                dashGap: number;
                dashOffset: number;
            };
            mode: "set" | "coverage";
            nodes: import("./index.ts").MaskTool[];
            corrections: import("./index.ts").MaskTool[];
            animation?: {
                tracks: Record<string, {
                    timing: "progress" | "microseconds";
                    points: {
                        time: number;
                        value: import("./primitives.ts").JsonValue;
                        easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                            type: "cubic-bezier";
                            x1: number;
                            y1: number;
                            x2: number;
                            y2: number;
                        } | undefined;
                    }[];
                }>;
            } | undefined;
        } | undefined;
        animation?: {
            tracks: Record<string, {
                timing: "progress" | "microseconds";
                points: {
                    time: number;
                    value: import("./primitives.ts").JsonValue;
                    easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                        type: "cubic-bezier";
                        x1: number;
                        y1: number;
                        x2: number;
                        y2: number;
                    } | undefined;
                }[];
            }>;
        } | undefined;
        composite?: {
            enabled: boolean;
            opacity: number;
            blendingMode: "normal" | "color" | "color-burn" | "color-dodge" | "darken" | "difference" | "exclusion" | "hard-light" | "hue" | "lighten" | "luminosity" | "multiply" | "overlay" | "saturation" | "screen" | "soft-light";
            borderRadius: number;
        } | undefined;
    }[];
    textItems: {
        align: "center" | "left" | "right";
        background: {
            borderRadius: number;
            color: string;
            horizontalPadding: number;
        } | null;
        color: string;
        direction: "ltr" | "rtl";
        fontFamily: string;
        fontSize: number;
        fontStyle: {
            variant: string;
            weight: string;
        };
        letterSpacing: number;
        lineHeight: number;
        resizeOnEdit: boolean;
        strokeColor: string;
        strokeWidth: number;
        text: string;
        type: "text";
        trackId: string;
        transform: {
            enabled: boolean;
            height: number;
            left: number;
            rotation: number;
            top: number;
            width: number;
            flipHorizontal?: boolean | undefined;
            flipVertical?: boolean | undefined;
        };
        durationFrames: import("./primitives.ts").Frame;
        fadeInDurationFrames: import("./primitives.ts").Frame;
        fadeOutDurationFrames: import("./primitives.ts").Frame;
        id: string;
        startFrame: import("./primitives.ts").Frame;
        decor?: {
            background?: {
                paddingX: number;
                paddingY: number;
                paint: {
                    color: string;
                    type: "solid";
                    opacity?: number | undefined;
                } | {
                    kind: "linear" | "radial";
                    stops: {
                        color: string;
                        offset: number;
                        opacity?: number | undefined;
                    }[];
                    type: "gradient";
                    angleDeg?: number | undefined;
                    scope?: "block" | "line" | "char" | undefined;
                } | {
                    color: string;
                    kind: "brushed" | "dots" | "gingham" | "grain" | "stripes";
                    type: "pattern";
                    angleDeg?: number | undefined;
                    backgroundColor?: string | undefined;
                    opacity?: number | undefined;
                    scale?: number | undefined;
                } | {
                    presetId: string;
                    type: "texture";
                    angleDeg?: number | undefined;
                    blend?: "normal" | "multiply" | "overlay" | "screen" | undefined;
                    scale?: number | undefined;
                };
                shape: "none" | "rect" | "bubble" | "pill" | "ribbon" | "rounded-lines" | "slash" | "tape";
                backdropBlur?: number | undefined;
                border?: {
                    color: string;
                    width: number;
                    style?: "solid" | "dashed" | undefined;
                } | undefined;
                borderRadius?: number | undefined;
                boxShadow?: string | undefined;
                skewDeg?: number | undefined;
                tailPosition?: "bottom-center" | "bottom-left" | "bottom-right" | undefined;
            } | null | undefined;
            effects?: ({
                intensity: number;
                radius: number;
                type: "bloom";
                color?: string | undefined;
                threshold?: number | undefined;
            } | {
                angleDeg: number;
                depth: number;
                paint: {
                    color: string;
                    type: "solid";
                    opacity?: number | undefined;
                } | {
                    kind: "linear" | "radial";
                    stops: {
                        color: string;
                        offset: number;
                        opacity?: number | undefined;
                    }[];
                    type: "gradient";
                    angleDeg?: number | undefined;
                    scope?: "block" | "line" | "char" | undefined;
                } | {
                    color: string;
                    kind: "brushed" | "dots" | "gingham" | "grain" | "stripes";
                    type: "pattern";
                    angleDeg?: number | undefined;
                    backgroundColor?: string | undefined;
                    opacity?: number | undefined;
                    scale?: number | undefined;
                } | {
                    presetId: string;
                    type: "texture";
                    angleDeg?: number | undefined;
                    blend?: "normal" | "multiply" | "overlay" | "screen" | undefined;
                    scale?: number | undefined;
                };
                type: "extrude3d";
                bevel?: number | undefined;
            } | {
                depth: number;
                highlight: string;
                lightAngleDeg: number;
                shadow: string;
                type: "bevel";
            } | {
                angleDeg: number;
                color: string;
                intensity: number;
                speed: number;
                type: "shimmer";
                width: number;
            } | {
                intensity: number;
                rgbSplitPx: number;
                speed: number;
                type: "glitch";
                scanlines?: boolean | undefined;
            } | {
                amplitude: number;
                kind: "arc" | "bulge" | "flag" | "wave";
                type: "warp";
                frequency?: number | undefined;
                speed?: number | undefined;
            } | {
                amount: number;
                kind: "grain" | "halftone" | "paper";
                type: "distress";
                seed?: number | undefined;
            })[] | undefined;
            fill?: {
                color: string;
                type: "solid";
                opacity?: number | undefined;
            } | {
                kind: "linear" | "radial";
                stops: {
                    color: string;
                    offset: number;
                    opacity?: number | undefined;
                }[];
                type: "gradient";
                angleDeg?: number | undefined;
                scope?: "block" | "line" | "char" | undefined;
            } | {
                color: string;
                kind: "brushed" | "dots" | "gingham" | "grain" | "stripes";
                type: "pattern";
                angleDeg?: number | undefined;
                backgroundColor?: string | undefined;
                opacity?: number | undefined;
                scale?: number | undefined;
            } | {
                presetId: string;
                type: "texture";
                angleDeg?: number | undefined;
                blend?: "normal" | "multiply" | "overlay" | "screen" | undefined;
                scale?: number | undefined;
            } | undefined;
            innerShadows?: {
                angleDeg: number;
                blur: number;
                distance: number;
                paint: {
                    color: string;
                    type: "solid";
                    opacity?: number | undefined;
                } | {
                    kind: "linear" | "radial";
                    stops: {
                        color: string;
                        offset: number;
                        opacity?: number | undefined;
                    }[];
                    type: "gradient";
                    angleDeg?: number | undefined;
                    scope?: "block" | "line" | "char" | undefined;
                } | {
                    color: string;
                    kind: "brushed" | "dots" | "gingham" | "grain" | "stripes";
                    type: "pattern";
                    angleDeg?: number | undefined;
                    backgroundColor?: string | undefined;
                    opacity?: number | undefined;
                    scale?: number | undefined;
                } | {
                    presetId: string;
                    type: "texture";
                    angleDeg?: number | undefined;
                    blend?: "normal" | "multiply" | "overlay" | "screen" | undefined;
                    scale?: number | undefined;
                };
            }[] | undefined;
            ornaments?: {
                graphic: {
                    presetId: "ribbon" | "brush-card" | "burst" | "flame" | "keycap" | "leaf-cluster" | "no-entry" | "sparkles" | "tape-strip" | "tianzige";
                    type: "preset";
                    colors?: string[] | undefined;
                    roughen?: number | undefined;
                    seed?: number | undefined;
                } | {
                    shapes: ({
                        d: string;
                        type: "path";
                        fill?: string | undefined;
                        opacity?: number | undefined;
                        stroke?: string | undefined;
                        strokeDasharray?: string | undefined;
                        strokeLinecap?: "square" | "butt" | "round" | undefined;
                        strokeLinejoin?: "round" | "bevel" | "miter" | undefined;
                        strokeWidth?: number | undefined;
                    } | {
                        height: number;
                        type: "rect";
                        width: number;
                        x: number;
                        y: number;
                        fill?: string | undefined;
                        opacity?: number | undefined;
                        rx?: number | undefined;
                        stroke?: string | undefined;
                        strokeDasharray?: string | undefined;
                        strokeWidth?: number | undefined;
                    } | {
                        cx: number;
                        cy: number;
                        r: number;
                        type: "circle";
                        fill?: string | undefined;
                        opacity?: number | undefined;
                        stroke?: string | undefined;
                        strokeWidth?: number | undefined;
                    } | {
                        points: string;
                        type: "polygon";
                        fill?: string | undefined;
                        opacity?: number | undefined;
                        stroke?: string | undefined;
                        strokeWidth?: number | undefined;
                    } | {
                        stroke: string;
                        type: "line";
                        x1: number;
                        x2: number;
                        y1: number;
                        y2: number;
                        opacity?: number | undefined;
                        strokeDasharray?: string | undefined;
                        strokeLinecap?: "square" | "butt" | "round" | undefined;
                        strokeWidth?: number | undefined;
                    })[];
                    type: "inline";
                    viewBox: [number, number, number, number];
                };
                layer: "behind" | "front";
                placement: {
                    mode: "backdrop";
                    cellAspect?: "square" | "fit" | "min-square" | undefined;
                    fit?: "9-slice" | "stretch" | "tile-x" | undefined;
                    minWidthEm?: number | undefined;
                    offsetEm?: [number, number] | undefined;
                    padEm?: [number, number, number, number] | undefined;
                    skewDeg?: number | undefined;
                } | {
                    mode: "anchor";
                    sizeEm: number;
                    targetPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
                    anchorBasis?: "bbox" | "contour" | undefined;
                    offsetEm?: [number, number] | undefined;
                    rotateDeg?: number | undefined;
                    scaleX?: number | undefined;
                    scaleY?: number | undefined;
                };
                scope: "block" | "line" | "word" | "char";
                animate?: {
                    kind: "pop" | "flicker" | "sway" | "twinkle";
                    intensity?: number | undefined;
                    speed?: number | undefined;
                } | undefined;
                cycle?: {
                    offsetYEm?: number[] | undefined;
                    palette?: string[][] | undefined;
                    rotateDeg?: number[] | undefined;
                    scale?: number[] | undefined;
                } | undefined;
                layoutSpacing?: {
                    minCharAdvanceEm?: number | undefined;
                    minLetterSpacingEm?: number | undefined;
                    minLineHeight?: number | undefined;
                } | undefined;
                opacity?: number | undefined;
            }[] | undefined;
            presetId?: string | null | undefined;
            shadows?: {
                angleDeg: number;
                blur: number;
                distance: number;
                paint: {
                    color: string;
                    type: "solid";
                    opacity?: number | undefined;
                } | {
                    kind: "linear" | "radial";
                    stops: {
                        color: string;
                        offset: number;
                        opacity?: number | undefined;
                    }[];
                    type: "gradient";
                    angleDeg?: number | undefined;
                    scope?: "block" | "line" | "char" | undefined;
                } | {
                    color: string;
                    kind: "brushed" | "dots" | "gingham" | "grain" | "stripes";
                    type: "pattern";
                    angleDeg?: number | undefined;
                    backgroundColor?: string | undefined;
                    opacity?: number | undefined;
                    scale?: number | undefined;
                } | {
                    presetId: string;
                    type: "texture";
                    angleDeg?: number | undefined;
                    blend?: "normal" | "multiply" | "overlay" | "screen" | undefined;
                    scale?: number | undefined;
                };
                strokes?: {
                    paint: {
                        color: string;
                        type: "solid";
                        opacity?: number | undefined;
                    } | {
                        kind: "linear" | "radial";
                        stops: {
                            color: string;
                            offset: number;
                            opacity?: number | undefined;
                        }[];
                        type: "gradient";
                        angleDeg?: number | undefined;
                        scope?: "block" | "line" | "char" | undefined;
                    } | {
                        color: string;
                        kind: "brushed" | "dots" | "gingham" | "grain" | "stripes";
                        type: "pattern";
                        angleDeg?: number | undefined;
                        backgroundColor?: string | undefined;
                        opacity?: number | undefined;
                        scale?: number | undefined;
                    } | {
                        presetId: string;
                        type: "texture";
                        angleDeg?: number | undefined;
                        blend?: "normal" | "multiply" | "overlay" | "screen" | undefined;
                        scale?: number | undefined;
                    };
                    width: number;
                    join?: "round" | "bevel" | "miter" | undefined;
                }[] | undefined;
            }[] | undefined;
            strokes?: {
                paint: {
                    color: string;
                    type: "solid";
                    opacity?: number | undefined;
                } | {
                    kind: "linear" | "radial";
                    stops: {
                        color: string;
                        offset: number;
                        opacity?: number | undefined;
                    }[];
                    type: "gradient";
                    angleDeg?: number | undefined;
                    scope?: "block" | "line" | "char" | undefined;
                } | {
                    color: string;
                    kind: "brushed" | "dots" | "gingham" | "grain" | "stripes";
                    type: "pattern";
                    angleDeg?: number | undefined;
                    backgroundColor?: string | undefined;
                    opacity?: number | undefined;
                    scale?: number | undefined;
                } | {
                    presetId: string;
                    type: "texture";
                    angleDeg?: number | undefined;
                    blend?: "normal" | "multiply" | "overlay" | "screen" | undefined;
                    scale?: number | undefined;
                };
                width: number;
                join?: "round" | "bevel" | "miter" | undefined;
            }[] | undefined;
            textDecoration?: "none" | "line-through" | "underline" | undefined;
            textTransform?: "none" | "lowercase" | "uppercase" | undefined;
        } | null | undefined;
        motion?: {
            in?: {
                durationSec: number;
                cursor?: {
                    enabled: boolean;
                    blinkHz?: number | undefined;
                    char?: string | undefined;
                    color?: string | undefined;
                } | undefined;
                delaySec?: number | undefined;
                easing?: {
                    name: "linear" | "backOut" | "bounceOut" | "cubicOut" | "easeInOut" | "easeOut" | "expoOut";
                    type: "preset";
                } | {
                    points: [number, number, number, number];
                    type: "cubicBezier";
                } | {
                    damping: number;
                    stiffness: number;
                    type: "spring";
                    mass?: number | undefined;
                } | undefined;
                keyframes?: {
                    offset: number;
                    blurPx?: number | undefined;
                    clipInset?: [number, number, number, number] | undefined;
                    glowIntensity?: number | undefined;
                    letterSpacingDelta?: number | undefined;
                    opacity?: number | undefined;
                    rotateDeg?: number | undefined;
                    scaleX?: number | undefined;
                    scaleY?: number | undefined;
                    skewXDeg?: number | undefined;
                    strokeDrawProgress?: number | undefined;
                    tx?: number | undefined;
                    ty?: number | undefined;
                }[] | undefined;
                presetId?: string | undefined;
                revealMode?: "all" | "typewriter" | undefined;
                stagger?: {
                    stepSec: number;
                    unit: "block" | "line" | "word" | "char";
                    order?: "reverse" | "center" | "forward" | "random" | undefined;
                } | undefined;
            } | null | undefined;
            loop?: {
                durationSec: number;
                periodSec: number;
                easing?: {
                    name: "linear" | "backOut" | "bounceOut" | "cubicOut" | "easeInOut" | "easeOut" | "expoOut";
                    type: "preset";
                } | {
                    points: [number, number, number, number];
                    type: "cubicBezier";
                } | {
                    damping: number;
                    stiffness: number;
                    type: "spring";
                    mass?: number | undefined;
                } | undefined;
                delaySec?: number | undefined;
                keyframes?: {
                    offset: number;
                    blurPx?: number | undefined;
                    clipInset?: [number, number, number, number] | undefined;
                    glowIntensity?: number | undefined;
                    letterSpacingDelta?: number | undefined;
                    opacity?: number | undefined;
                    rotateDeg?: number | undefined;
                    scaleX?: number | undefined;
                    scaleY?: number | undefined;
                    skewXDeg?: number | undefined;
                    strokeDrawProgress?: number | undefined;
                    tx?: number | undefined;
                    ty?: number | undefined;
                }[] | undefined;
                presetId?: string | undefined;
                stagger?: {
                    stepSec: number;
                    unit: "block" | "line" | "word" | "char";
                    order?: "reverse" | "center" | "forward" | "random" | undefined;
                } | undefined;
            } | null | undefined;
            out?: {
                durationSec: number;
                cursor?: {
                    enabled: boolean;
                    blinkHz?: number | undefined;
                    char?: string | undefined;
                    color?: string | undefined;
                } | undefined;
                delaySec?: number | undefined;
                easing?: {
                    name: "linear" | "backOut" | "bounceOut" | "cubicOut" | "easeInOut" | "easeOut" | "expoOut";
                    type: "preset";
                } | {
                    points: [number, number, number, number];
                    type: "cubicBezier";
                } | {
                    damping: number;
                    stiffness: number;
                    type: "spring";
                    mass?: number | undefined;
                } | undefined;
                keyframes?: {
                    offset: number;
                    blurPx?: number | undefined;
                    clipInset?: [number, number, number, number] | undefined;
                    glowIntensity?: number | undefined;
                    letterSpacingDelta?: number | undefined;
                    opacity?: number | undefined;
                    rotateDeg?: number | undefined;
                    scaleX?: number | undefined;
                    scaleY?: number | undefined;
                    skewXDeg?: number | undefined;
                    strokeDrawProgress?: number | undefined;
                    tx?: number | undefined;
                    ty?: number | undefined;
                }[] | undefined;
                presetId?: string | undefined;
                revealMode?: "all" | "typewriter" | undefined;
                stagger?: {
                    stepSec: number;
                    unit: "block" | "line" | "word" | "char";
                    order?: "reverse" | "center" | "forward" | "random" | undefined;
                } | undefined;
            } | null | undefined;
        } | null | undefined;
        styleRanges?: {
            endOffset: number;
            startOffset: number;
            backgroundColor?: string | undefined;
            color?: string | undefined;
            decorOverride?: {
                background?: {
                    paddingX: number;
                    paddingY: number;
                    paint: {
                        color: string;
                        type: "solid";
                        opacity?: number | undefined;
                    } | {
                        kind: "linear" | "radial";
                        stops: {
                            color: string;
                            offset: number;
                            opacity?: number | undefined;
                        }[];
                        type: "gradient";
                        angleDeg?: number | undefined;
                        scope?: "block" | "line" | "char" | undefined;
                    } | {
                        color: string;
                        kind: "brushed" | "dots" | "gingham" | "grain" | "stripes";
                        type: "pattern";
                        angleDeg?: number | undefined;
                        backgroundColor?: string | undefined;
                        opacity?: number | undefined;
                        scale?: number | undefined;
                    } | {
                        presetId: string;
                        type: "texture";
                        angleDeg?: number | undefined;
                        blend?: "normal" | "multiply" | "overlay" | "screen" | undefined;
                        scale?: number | undefined;
                    };
                    shape: "none" | "rect" | "bubble" | "pill" | "ribbon" | "rounded-lines" | "slash" | "tape";
                    backdropBlur?: number | undefined;
                    border?: {
                        color: string;
                        width: number;
                        style?: "solid" | "dashed" | undefined;
                    } | undefined;
                    borderRadius?: number | undefined;
                    boxShadow?: string | undefined;
                    skewDeg?: number | undefined;
                    tailPosition?: "bottom-center" | "bottom-left" | "bottom-right" | undefined;
                } | null | undefined;
                effects?: ({
                    intensity: number;
                    radius: number;
                    type: "bloom";
                    color?: string | undefined;
                    threshold?: number | undefined;
                } | {
                    angleDeg: number;
                    depth: number;
                    paint: {
                        color: string;
                        type: "solid";
                        opacity?: number | undefined;
                    } | {
                        kind: "linear" | "radial";
                        stops: {
                            color: string;
                            offset: number;
                            opacity?: number | undefined;
                        }[];
                        type: "gradient";
                        angleDeg?: number | undefined;
                        scope?: "block" | "line" | "char" | undefined;
                    } | {
                        color: string;
                        kind: "brushed" | "dots" | "gingham" | "grain" | "stripes";
                        type: "pattern";
                        angleDeg?: number | undefined;
                        backgroundColor?: string | undefined;
                        opacity?: number | undefined;
                        scale?: number | undefined;
                    } | {
                        presetId: string;
                        type: "texture";
                        angleDeg?: number | undefined;
                        blend?: "normal" | "multiply" | "overlay" | "screen" | undefined;
                        scale?: number | undefined;
                    };
                    type: "extrude3d";
                    bevel?: number | undefined;
                } | {
                    depth: number;
                    highlight: string;
                    lightAngleDeg: number;
                    shadow: string;
                    type: "bevel";
                } | {
                    angleDeg: number;
                    color: string;
                    intensity: number;
                    speed: number;
                    type: "shimmer";
                    width: number;
                } | {
                    intensity: number;
                    rgbSplitPx: number;
                    speed: number;
                    type: "glitch";
                    scanlines?: boolean | undefined;
                } | {
                    amplitude: number;
                    kind: "arc" | "bulge" | "flag" | "wave";
                    type: "warp";
                    frequency?: number | undefined;
                    speed?: number | undefined;
                } | {
                    amount: number;
                    kind: "grain" | "halftone" | "paper";
                    type: "distress";
                    seed?: number | undefined;
                })[] | undefined;
                fill?: {
                    color: string;
                    type: "solid";
                    opacity?: number | undefined;
                } | {
                    kind: "linear" | "radial";
                    stops: {
                        color: string;
                        offset: number;
                        opacity?: number | undefined;
                    }[];
                    type: "gradient";
                    angleDeg?: number | undefined;
                    scope?: "block" | "line" | "char" | undefined;
                } | {
                    color: string;
                    kind: "brushed" | "dots" | "gingham" | "grain" | "stripes";
                    type: "pattern";
                    angleDeg?: number | undefined;
                    backgroundColor?: string | undefined;
                    opacity?: number | undefined;
                    scale?: number | undefined;
                } | {
                    presetId: string;
                    type: "texture";
                    angleDeg?: number | undefined;
                    blend?: "normal" | "multiply" | "overlay" | "screen" | undefined;
                    scale?: number | undefined;
                } | undefined;
                innerShadows?: {
                    angleDeg: number;
                    blur: number;
                    distance: number;
                    paint: {
                        color: string;
                        type: "solid";
                        opacity?: number | undefined;
                    } | {
                        kind: "linear" | "radial";
                        stops: {
                            color: string;
                            offset: number;
                            opacity?: number | undefined;
                        }[];
                        type: "gradient";
                        angleDeg?: number | undefined;
                        scope?: "block" | "line" | "char" | undefined;
                    } | {
                        color: string;
                        kind: "brushed" | "dots" | "gingham" | "grain" | "stripes";
                        type: "pattern";
                        angleDeg?: number | undefined;
                        backgroundColor?: string | undefined;
                        opacity?: number | undefined;
                        scale?: number | undefined;
                    } | {
                        presetId: string;
                        type: "texture";
                        angleDeg?: number | undefined;
                        blend?: "normal" | "multiply" | "overlay" | "screen" | undefined;
                        scale?: number | undefined;
                    };
                }[] | undefined;
                ornaments?: {
                    graphic: {
                        presetId: "ribbon" | "brush-card" | "burst" | "flame" | "keycap" | "leaf-cluster" | "no-entry" | "sparkles" | "tape-strip" | "tianzige";
                        type: "preset";
                        colors?: string[] | undefined;
                        roughen?: number | undefined;
                        seed?: number | undefined;
                    } | {
                        shapes: ({
                            d: string;
                            type: "path";
                            fill?: string | undefined;
                            opacity?: number | undefined;
                            stroke?: string | undefined;
                            strokeDasharray?: string | undefined;
                            strokeLinecap?: "square" | "butt" | "round" | undefined;
                            strokeLinejoin?: "round" | "bevel" | "miter" | undefined;
                            strokeWidth?: number | undefined;
                        } | {
                            height: number;
                            type: "rect";
                            width: number;
                            x: number;
                            y: number;
                            fill?: string | undefined;
                            opacity?: number | undefined;
                            rx?: number | undefined;
                            stroke?: string | undefined;
                            strokeDasharray?: string | undefined;
                            strokeWidth?: number | undefined;
                        } | {
                            cx: number;
                            cy: number;
                            r: number;
                            type: "circle";
                            fill?: string | undefined;
                            opacity?: number | undefined;
                            stroke?: string | undefined;
                            strokeWidth?: number | undefined;
                        } | {
                            points: string;
                            type: "polygon";
                            fill?: string | undefined;
                            opacity?: number | undefined;
                            stroke?: string | undefined;
                            strokeWidth?: number | undefined;
                        } | {
                            stroke: string;
                            type: "line";
                            x1: number;
                            x2: number;
                            y1: number;
                            y2: number;
                            opacity?: number | undefined;
                            strokeDasharray?: string | undefined;
                            strokeLinecap?: "square" | "butt" | "round" | undefined;
                            strokeWidth?: number | undefined;
                        })[];
                        type: "inline";
                        viewBox: [number, number, number, number];
                    };
                    layer: "behind" | "front";
                    placement: {
                        mode: "backdrop";
                        cellAspect?: "square" | "fit" | "min-square" | undefined;
                        fit?: "9-slice" | "stretch" | "tile-x" | undefined;
                        minWidthEm?: number | undefined;
                        offsetEm?: [number, number] | undefined;
                        padEm?: [number, number, number, number] | undefined;
                        skewDeg?: number | undefined;
                    } | {
                        mode: "anchor";
                        sizeEm: number;
                        targetPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
                        anchorBasis?: "bbox" | "contour" | undefined;
                        offsetEm?: [number, number] | undefined;
                        rotateDeg?: number | undefined;
                        scaleX?: number | undefined;
                        scaleY?: number | undefined;
                    };
                    scope: "block" | "line" | "word" | "char";
                    animate?: {
                        kind: "pop" | "flicker" | "sway" | "twinkle";
                        intensity?: number | undefined;
                        speed?: number | undefined;
                    } | undefined;
                    cycle?: {
                        offsetYEm?: number[] | undefined;
                        palette?: string[][] | undefined;
                        rotateDeg?: number[] | undefined;
                        scale?: number[] | undefined;
                    } | undefined;
                    layoutSpacing?: {
                        minCharAdvanceEm?: number | undefined;
                        minLetterSpacingEm?: number | undefined;
                        minLineHeight?: number | undefined;
                    } | undefined;
                    opacity?: number | undefined;
                }[] | undefined;
                presetId?: string | null | undefined;
                shadows?: {
                    angleDeg: number;
                    blur: number;
                    distance: number;
                    paint: {
                        color: string;
                        type: "solid";
                        opacity?: number | undefined;
                    } | {
                        kind: "linear" | "radial";
                        stops: {
                            color: string;
                            offset: number;
                            opacity?: number | undefined;
                        }[];
                        type: "gradient";
                        angleDeg?: number | undefined;
                        scope?: "block" | "line" | "char" | undefined;
                    } | {
                        color: string;
                        kind: "brushed" | "dots" | "gingham" | "grain" | "stripes";
                        type: "pattern";
                        angleDeg?: number | undefined;
                        backgroundColor?: string | undefined;
                        opacity?: number | undefined;
                        scale?: number | undefined;
                    } | {
                        presetId: string;
                        type: "texture";
                        angleDeg?: number | undefined;
                        blend?: "normal" | "multiply" | "overlay" | "screen" | undefined;
                        scale?: number | undefined;
                    };
                    strokes?: {
                        paint: {
                            color: string;
                            type: "solid";
                            opacity?: number | undefined;
                        } | {
                            kind: "linear" | "radial";
                            stops: {
                                color: string;
                                offset: number;
                                opacity?: number | undefined;
                            }[];
                            type: "gradient";
                            angleDeg?: number | undefined;
                            scope?: "block" | "line" | "char" | undefined;
                        } | {
                            color: string;
                            kind: "brushed" | "dots" | "gingham" | "grain" | "stripes";
                            type: "pattern";
                            angleDeg?: number | undefined;
                            backgroundColor?: string | undefined;
                            opacity?: number | undefined;
                            scale?: number | undefined;
                        } | {
                            presetId: string;
                            type: "texture";
                            angleDeg?: number | undefined;
                            blend?: "normal" | "multiply" | "overlay" | "screen" | undefined;
                            scale?: number | undefined;
                        };
                        width: number;
                        join?: "round" | "bevel" | "miter" | undefined;
                    }[] | undefined;
                }[] | undefined;
                strokes?: {
                    paint: {
                        color: string;
                        type: "solid";
                        opacity?: number | undefined;
                    } | {
                        kind: "linear" | "radial";
                        stops: {
                            color: string;
                            offset: number;
                            opacity?: number | undefined;
                        }[];
                        type: "gradient";
                        angleDeg?: number | undefined;
                        scope?: "block" | "line" | "char" | undefined;
                    } | {
                        color: string;
                        kind: "brushed" | "dots" | "gingham" | "grain" | "stripes";
                        type: "pattern";
                        angleDeg?: number | undefined;
                        backgroundColor?: string | undefined;
                        opacity?: number | undefined;
                        scale?: number | undefined;
                    } | {
                        presetId: string;
                        type: "texture";
                        angleDeg?: number | undefined;
                        blend?: "normal" | "multiply" | "overlay" | "screen" | undefined;
                        scale?: number | undefined;
                    };
                    width: number;
                    join?: "round" | "bevel" | "miter" | undefined;
                }[] | undefined;
                textDecoration?: "none" | "line-through" | "underline" | undefined;
                textTransform?: "none" | "lowercase" | "uppercase" | undefined;
            } | undefined;
            fill?: {
                color: string;
                type: "solid";
                opacity?: number | undefined;
            } | {
                kind: "linear" | "radial";
                stops: {
                    color: string;
                    offset: number;
                    opacity?: number | undefined;
                }[];
                type: "gradient";
                angleDeg?: number | undefined;
                scope?: "block" | "line" | "char" | undefined;
            } | {
                color: string;
                kind: "brushed" | "dots" | "gingham" | "grain" | "stripes";
                type: "pattern";
                angleDeg?: number | undefined;
                backgroundColor?: string | undefined;
                opacity?: number | undefined;
                scale?: number | undefined;
            } | {
                presetId: string;
                type: "texture";
                angleDeg?: number | undefined;
                blend?: "normal" | "multiply" | "overlay" | "screen" | undefined;
                scale?: number | undefined;
            } | undefined;
            fontFamily?: string | undefined;
            fontSizeScale?: number | undefined;
            fontWeight?: string | undefined;
            italic?: boolean | undefined;
        }[] | undefined;
        template?: {
            templateId: string;
            propertyOverrides?: Record<string, string> | undefined;
        } | null | undefined;
        enabled?: boolean | undefined;
        colorGrade?: {
            enabled: boolean;
            corrections: {
                id: string;
                enabled: boolean;
                saturation?: number | undefined;
                fade?: number | undefined;
                temperature?: number | undefined;
                shadows?: number | undefined;
                brightness?: number | undefined;
                contrast?: number | undefined;
                highlights?: number | undefined;
                tint?: number | undefined;
                automaticColor?: {
                    source: {
                        bands: [{
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }, {
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }, {
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }];
                        estimates: {
                            brightness: number;
                            contrast: number;
                            highlights: number;
                            shadows: number;
                            saturation: number;
                            tint: number;
                            temperature: number;
                            whites: number;
                            blacks: number;
                        };
                        mean: number;
                        black: number;
                        white: number;
                    };
                    correction: {
                        enabled: boolean;
                        strength: number;
                    };
                    match: {
                        enabled: boolean;
                        strength: number;
                        reference?: {
                            name: string;
                            timestamp: import("./primitives.ts").Microseconds;
                            bands: [{
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }, {
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }, {
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }];
                        } | undefined;
                    };
                    smart: {
                        enabled: boolean;
                        mode: "general" | "degray";
                        generalStrength: number;
                        degrayStrength: number;
                    };
                } | null | undefined;
                basicEnabled?: boolean | undefined;
                bleachBypass?: number | undefined;
                blueCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                clarity?: number | undefined;
                colorBlend?: number | undefined;
                coreLook?: "cinematic" | "neutral" | undefined;
                creativeEnabled?: boolean | undefined;
                curvesEnabled?: boolean | undefined;
                damageDustCount?: number | undefined;
                damageDustDiameter?: number | undefined;
                damageEnabled?: boolean | undefined;
                damageScratchCount?: number | undefined;
                damageScratchDarkening?: number | undefined;
                damageScratchLightening?: number | undefined;
                damageScratchWidth?: number | undefined;
                damageSeed?: number | undefined;
                effectsBlend?: number | undefined;
                exposure?: number | undefined;
                fadeRolloff?: number | undefined;
                filmEffectsEnabled?: boolean | undefined;
                filmGateCurvature?: number | undefined;
                filmGateCurvatureEnabled?: boolean | undefined;
                filmGateEnabled?: boolean | undefined;
                filmGatePadding?: number | undefined;
                filmGateRatio?: number | undefined;
                filmGateSoftness?: number | undefined;
                filmLookBlend?: number | undefined;
                flickerDown?: number | undefined;
                flickerEnabled?: boolean | undefined;
                flickerFrames?: number | undefined;
                flickerSeed?: number | undefined;
                flickerUp?: number | undefined;
                gain_b?: number | undefined;
                gain_g?: number | undefined;
                gain_r?: number | undefined;
                gamma_b?: number | undefined;
                gamma_g?: number | undefined;
                gamma_r?: number | undefined;
                grainAmount?: number | undefined;
                grainApplyToBlack?: boolean | undefined;
                grainEnabled?: boolean | undefined;
                grainImageDefocus?: number | undefined;
                grainSaturation?: number | undefined;
                grainSize?: number | undefined;
                grainSoftness?: number | undefined;
                greenCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hslEnabled?: boolean | undefined;
                hslHueAqua?: number | undefined;
                hslHueBlue?: number | undefined;
                hslHueGreen?: number | undefined;
                hslHueMagenta?: number | undefined;
                hslHueOrange?: number | undefined;
                hslHuePurple?: number | undefined;
                hslHueRed?: number | undefined;
                hslHueYellow?: number | undefined;
                hslLuminanceAqua?: number | undefined;
                hslLuminanceBlue?: number | undefined;
                hslLuminanceGreen?: number | undefined;
                hslLuminanceMagenta?: number | undefined;
                hslLuminanceOrange?: number | undefined;
                hslLuminancePurple?: number | undefined;
                hslLuminanceRed?: number | undefined;
                hslLuminanceYellow?: number | undefined;
                hslSaturationAqua?: number | undefined;
                hslSaturationBlue?: number | undefined;
                hslSaturationGreen?: number | undefined;
                hslSaturationMagenta?: number | undefined;
                hslSaturationOrange?: number | undefined;
                hslSaturationPurple?: number | undefined;
                hslSaturationRed?: number | undefined;
                hslSaturationYellow?: number | undefined;
                hueVsHueCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hueVsLuminanceCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hueVsSaturationCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                lift_b?: number | undefined;
                lift_g?: number | undefined;
                lift_r?: number | undefined;
                lookLut?: string | undefined;
                lookLutIntensity?: number | undefined;
                luminanceCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                redCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                rgbCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                richness?: number | undefined;
                skinBias?: number | undefined;
                splitAmount?: number | undefined;
                splitEnabled?: boolean | undefined;
                splitHue?: number | undefined;
                splitMode?: "strong" | "natural" | undefined;
                splitPivot?: number | undefined;
                subtractiveSat?: number | undefined;
                vignetteAmount?: number | undefined;
                vignetteEnabled?: boolean | undefined;
                vignetteSize?: number | undefined;
                vignetteSoftness?: number | undefined;
                wheelsEnabled?: boolean | undefined;
                name?: string | undefined;
                mask?: {
                    enabled: boolean;
                    transparency: number;
                    alphaProcessing: "none" | "premultiply" | "unpremultiply";
                    stroke: {
                        style: "none" | "solid" | "dashed";
                        color: string;
                        width: number;
                        placement: number;
                        dashLength: number;
                        dashGap: number;
                        dashOffset: number;
                    };
                    mode: "set" | "coverage";
                    nodes: import("./index.ts").MaskTool[];
                    corrections: import("./index.ts").MaskTool[];
                    animation?: {
                        tracks: Record<string, {
                            timing: "progress" | "microseconds";
                            points: {
                                time: number;
                                value: import("./primitives.ts").JsonValue;
                                easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                                    type: "cubic-bezier";
                                    x1: number;
                                    y1: number;
                                    x2: number;
                                    y2: number;
                                } | undefined;
                            }[];
                        }>;
                    } | undefined;
                } | undefined;
            }[];
            inputProfile?: "auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5" | undefined;
            sourceLut?: string | undefined;
        } | undefined;
        mask?: {
            enabled: boolean;
            transparency: number;
            alphaProcessing: "none" | "premultiply" | "unpremultiply";
            stroke: {
                style: "none" | "solid" | "dashed";
                color: string;
                width: number;
                placement: number;
                dashLength: number;
                dashGap: number;
                dashOffset: number;
            };
            mode: "set" | "coverage";
            nodes: import("./index.ts").MaskTool[];
            corrections: import("./index.ts").MaskTool[];
            animation?: {
                tracks: Record<string, {
                    timing: "progress" | "microseconds";
                    points: {
                        time: number;
                        value: import("./primitives.ts").JsonValue;
                        easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                            type: "cubic-bezier";
                            x1: number;
                            y1: number;
                            x2: number;
                            y2: number;
                        } | undefined;
                    }[];
                }>;
            } | undefined;
        } | undefined;
        animation?: {
            tracks: Record<string, {
                timing: "progress" | "microseconds";
                points: {
                    time: number;
                    value: import("./primitives.ts").JsonValue;
                    easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                        type: "cubic-bezier";
                        x1: number;
                        y1: number;
                        x2: number;
                        y2: number;
                    } | undefined;
                }[];
            }>;
        } | undefined;
        composite?: {
            enabled: boolean;
            opacity: number;
            blendingMode: "normal" | "color" | "color-burn" | "color-dodge" | "darken" | "difference" | "exclusion" | "hard-light" | "hue" | "lighten" | "luminosity" | "multiply" | "overlay" | "saturation" | "screen" | "soft-light";
            borderRadius: number;
        } | undefined;
    }[];
    tracks: {
        id: string;
        name: string | null;
        order: number;
        type: "unknown" | "audio" | "video";
        autoSelect?: boolean | undefined;
        syncLock?: boolean | undefined;
        solo?: boolean | undefined;
        audioDucking?: {
            role: "anchor";
        } | {
            role: "follower";
            attackMs?: number | undefined;
            duckDepthDb?: number | undefined;
            releaseMs?: number | undefined;
        } | null | undefined;
        hidden?: boolean | undefined;
        locked?: boolean | undefined;
        muted?: boolean | undefined;
    }[];
    videoItems: {
        assetId: string;
        sourceIn: number;
        trackId: string;
        type: "video";
        keepAspectRatio: boolean;
        transform: {
            enabled: boolean;
            height: number;
            left: number;
            rotation: number;
            top: number;
            width: number;
            flipHorizontal?: boolean | undefined;
            flipVertical?: boolean | undefined;
        };
        durationFrames: import("./primitives.ts").Frame;
        fadeInDurationFrames: import("./primitives.ts").Frame;
        fadeOutDurationFrames: import("./primitives.ts").Frame;
        id: string;
        startFrame: import("./primitives.ts").Frame;
        crop?: {
            enabled: boolean;
            top: number;
            right: number;
            bottom: number;
            left: number;
        } | undefined;
        enabled?: boolean | undefined;
        colorGrade?: {
            enabled: boolean;
            corrections: {
                id: string;
                enabled: boolean;
                saturation?: number | undefined;
                fade?: number | undefined;
                temperature?: number | undefined;
                shadows?: number | undefined;
                brightness?: number | undefined;
                contrast?: number | undefined;
                highlights?: number | undefined;
                tint?: number | undefined;
                automaticColor?: {
                    source: {
                        bands: [{
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }, {
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }, {
                            y: number;
                            u: number;
                            v: number;
                            uu: number;
                            uv: number;
                            vv: number;
                        }];
                        estimates: {
                            brightness: number;
                            contrast: number;
                            highlights: number;
                            shadows: number;
                            saturation: number;
                            tint: number;
                            temperature: number;
                            whites: number;
                            blacks: number;
                        };
                        mean: number;
                        black: number;
                        white: number;
                    };
                    correction: {
                        enabled: boolean;
                        strength: number;
                    };
                    match: {
                        enabled: boolean;
                        strength: number;
                        reference?: {
                            name: string;
                            timestamp: import("./primitives.ts").Microseconds;
                            bands: [{
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }, {
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }, {
                                y: number;
                                u: number;
                                v: number;
                                uu: number;
                                uv: number;
                                vv: number;
                            }];
                        } | undefined;
                    };
                    smart: {
                        enabled: boolean;
                        mode: "general" | "degray";
                        generalStrength: number;
                        degrayStrength: number;
                    };
                } | null | undefined;
                basicEnabled?: boolean | undefined;
                bleachBypass?: number | undefined;
                blueCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                clarity?: number | undefined;
                colorBlend?: number | undefined;
                coreLook?: "cinematic" | "neutral" | undefined;
                creativeEnabled?: boolean | undefined;
                curvesEnabled?: boolean | undefined;
                damageDustCount?: number | undefined;
                damageDustDiameter?: number | undefined;
                damageEnabled?: boolean | undefined;
                damageScratchCount?: number | undefined;
                damageScratchDarkening?: number | undefined;
                damageScratchLightening?: number | undefined;
                damageScratchWidth?: number | undefined;
                damageSeed?: number | undefined;
                effectsBlend?: number | undefined;
                exposure?: number | undefined;
                fadeRolloff?: number | undefined;
                filmEffectsEnabled?: boolean | undefined;
                filmGateCurvature?: number | undefined;
                filmGateCurvatureEnabled?: boolean | undefined;
                filmGateEnabled?: boolean | undefined;
                filmGatePadding?: number | undefined;
                filmGateRatio?: number | undefined;
                filmGateSoftness?: number | undefined;
                filmLookBlend?: number | undefined;
                flickerDown?: number | undefined;
                flickerEnabled?: boolean | undefined;
                flickerFrames?: number | undefined;
                flickerSeed?: number | undefined;
                flickerUp?: number | undefined;
                gain_b?: number | undefined;
                gain_g?: number | undefined;
                gain_r?: number | undefined;
                gamma_b?: number | undefined;
                gamma_g?: number | undefined;
                gamma_r?: number | undefined;
                grainAmount?: number | undefined;
                grainApplyToBlack?: boolean | undefined;
                grainEnabled?: boolean | undefined;
                grainImageDefocus?: number | undefined;
                grainSaturation?: number | undefined;
                grainSize?: number | undefined;
                grainSoftness?: number | undefined;
                greenCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hslEnabled?: boolean | undefined;
                hslHueAqua?: number | undefined;
                hslHueBlue?: number | undefined;
                hslHueGreen?: number | undefined;
                hslHueMagenta?: number | undefined;
                hslHueOrange?: number | undefined;
                hslHuePurple?: number | undefined;
                hslHueRed?: number | undefined;
                hslHueYellow?: number | undefined;
                hslLuminanceAqua?: number | undefined;
                hslLuminanceBlue?: number | undefined;
                hslLuminanceGreen?: number | undefined;
                hslLuminanceMagenta?: number | undefined;
                hslLuminanceOrange?: number | undefined;
                hslLuminancePurple?: number | undefined;
                hslLuminanceRed?: number | undefined;
                hslLuminanceYellow?: number | undefined;
                hslSaturationAqua?: number | undefined;
                hslSaturationBlue?: number | undefined;
                hslSaturationGreen?: number | undefined;
                hslSaturationMagenta?: number | undefined;
                hslSaturationOrange?: number | undefined;
                hslSaturationPurple?: number | undefined;
                hslSaturationRed?: number | undefined;
                hslSaturationYellow?: number | undefined;
                hueVsHueCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hueVsLuminanceCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                hueVsSaturationCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                lift_b?: number | undefined;
                lift_g?: number | undefined;
                lift_r?: number | undefined;
                lookLut?: string | undefined;
                lookLutIntensity?: number | undefined;
                luminanceCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                redCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                rgbCurve?: {
                    x: number;
                    y: number;
                }[] | undefined;
                richness?: number | undefined;
                skinBias?: number | undefined;
                splitAmount?: number | undefined;
                splitEnabled?: boolean | undefined;
                splitHue?: number | undefined;
                splitMode?: "strong" | "natural" | undefined;
                splitPivot?: number | undefined;
                subtractiveSat?: number | undefined;
                vignetteAmount?: number | undefined;
                vignetteEnabled?: boolean | undefined;
                vignetteSize?: number | undefined;
                vignetteSoftness?: number | undefined;
                wheelsEnabled?: boolean | undefined;
                name?: string | undefined;
                mask?: {
                    enabled: boolean;
                    transparency: number;
                    alphaProcessing: "none" | "premultiply" | "unpremultiply";
                    stroke: {
                        style: "none" | "solid" | "dashed";
                        color: string;
                        width: number;
                        placement: number;
                        dashLength: number;
                        dashGap: number;
                        dashOffset: number;
                    };
                    mode: "set" | "coverage";
                    nodes: import("./index.ts").MaskTool[];
                    corrections: import("./index.ts").MaskTool[];
                    animation?: {
                        tracks: Record<string, {
                            timing: "progress" | "microseconds";
                            points: {
                                time: number;
                                value: import("./primitives.ts").JsonValue;
                                easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                                    type: "cubic-bezier";
                                    x1: number;
                                    y1: number;
                                    x2: number;
                                    y2: number;
                                } | undefined;
                            }[];
                        }>;
                    } | undefined;
                } | undefined;
            }[];
            inputProfile?: "auto" | "none" | "slog3-sgamut3cine" | "slog3-sgamut3" | "slog3-venice-cine" | "slog3-venice" | "logc3" | "logc4" | "clog2" | "clog3" | "redlog3g10" | "applelog" | "dlog-dgamut" | "vlog-vgamut" | "bmdfilm5" | undefined;
            sourceLut?: string | undefined;
        } | undefined;
        mask?: {
            enabled: boolean;
            transparency: number;
            alphaProcessing: "none" | "premultiply" | "unpremultiply";
            stroke: {
                style: "none" | "solid" | "dashed";
                color: string;
                width: number;
                placement: number;
                dashLength: number;
                dashGap: number;
                dashOffset: number;
            };
            mode: "set" | "coverage";
            nodes: import("./index.ts").MaskTool[];
            corrections: import("./index.ts").MaskTool[];
            animation?: {
                tracks: Record<string, {
                    timing: "progress" | "microseconds";
                    points: {
                        time: number;
                        value: import("./primitives.ts").JsonValue;
                        easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                            type: "cubic-bezier";
                            x1: number;
                            y1: number;
                            x2: number;
                            y2: number;
                        } | undefined;
                    }[];
                }>;
            } | undefined;
        } | undefined;
        animation?: {
            tracks: Record<string, {
                timing: "progress" | "microseconds";
                points: {
                    time: number;
                    value: import("./primitives.ts").JsonValue;
                    easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                        type: "cubic-bezier";
                        x1: number;
                        y1: number;
                        x2: number;
                        y2: number;
                    } | undefined;
                }[];
            }>;
        } | undefined;
        composite?: {
            enabled: boolean;
            opacity: number;
            blendingMode: "normal" | "color" | "color-burn" | "color-dodge" | "darken" | "difference" | "exclusion" | "hard-light" | "hue" | "lighten" | "luminosity" | "multiply" | "overlay" | "saturation" | "screen" | "soft-light";
            borderRadius: number;
        } | undefined;
        stabilization?: {
            cropPolicy: "transparent" | "auto";
            enabled: boolean;
            smoothingDurationSeconds: number;
            strength: number;
        } | undefined;
        appearance?: {
            beauty?: {
                enabled: boolean;
                settings: {
                    mode: "individual" | "unified";
                    groups: Record<string, boolean>;
                    global: Record<string, number>;
                    people: Record<string, Record<string, number>>;
                    skinTone: {
                        id: string | null;
                        temperature: number;
                        amount: number;
                    };
                    makeup: Record<string, {
                        selected: Record<string, {
                            id: string;
                            amount: number;
                        }>;
                        disabledParts: string[];
                    }>;
                    preset: {
                        id: string;
                        amount: number;
                    } | null;
                    manual: {
                        tool: "smooth" | "liquify" | "blemish";
                        size: number;
                        strength: number;
                        erase: boolean;
                        protectFeatures: boolean;
                        strokes: {
                            id: string;
                            personId: string;
                            space: "source" | "face-uv";
                            tool: "smooth" | "liquify" | "blemish";
                            points: [number, number][];
                            size: number;
                            strength: number;
                            erase: boolean;
                        }[];
                    };
                    bodyRegions: {
                        id: string;
                        tool: "scale" | "stretch" | "slim";
                        center: [number, number];
                        size: [number, number];
                        rotation: number;
                        amount: number;
                    }[];
                };
            } | undefined;
            body?: {
                enabled: boolean;
                settings: {
                    mode: "individual" | "unified";
                    groups: Record<string, boolean>;
                    global: Record<string, number>;
                    people: Record<string, Record<string, number>>;
                    skinTone: {
                        id: string | null;
                        temperature: number;
                        amount: number;
                    };
                    makeup: Record<string, {
                        selected: Record<string, {
                            id: string;
                            amount: number;
                        }>;
                        disabledParts: string[];
                    }>;
                    preset: {
                        id: string;
                        amount: number;
                    } | null;
                    manual: {
                        tool: "smooth" | "liquify" | "blemish";
                        size: number;
                        strength: number;
                        erase: boolean;
                        protectFeatures: boolean;
                        strokes: {
                            id: string;
                            personId: string;
                            space: "source" | "face-uv";
                            tool: "smooth" | "liquify" | "blemish";
                            points: [number, number][];
                            size: number;
                            strength: number;
                            erase: boolean;
                        }[];
                    };
                    bodyRegions: {
                        id: string;
                        tool: "scale" | "stretch" | "slim";
                        center: [number, number];
                        size: [number, number];
                        rotation: number;
                        amount: number;
                    }[];
                };
            } | undefined;
        } | undefined;
        processing?: import("./items.ts").MediaProcessingConfiguration | undefined;
        direction?: "reverse" | "forward" | undefined;
        speed?: {
            enabled: boolean;
            mode: "constant";
            rate: number;
        } | {
            mode: "curve";
            interpolation: "linear" | "smooth";
            points: {
                sourceTimestamp: number;
                rate: number;
            }[];
            enabled: boolean;
        } | undefined;
        playbackRate?: undefined;
        speedCurve?: undefined;
    }[];
    captions?: {
        type: "captions";
        id: string;
        height: number;
        width: number;
        left: number;
        top: number;
        rotation: number;
        assetId: string;
        punctuationMode: "all" | "none" | "default";
        captionModelPath: string;
        composite?: {
            enabled: boolean;
            opacity: number;
            blendingMode: "normal" | "color" | "color-burn" | "color-dodge" | "darken" | "difference" | "exclusion" | "hard-light" | "hue" | "lighten" | "luminosity" | "multiply" | "overlay" | "saturation" | "screen" | "soft-light";
            borderRadius: number;
        } | undefined;
        backgroundColor?: string | undefined;
        color?: string | undefined;
        direction?: "auto" | "ltr" | "rtl" | undefined;
        fontFamily?: string | undefined;
        fontSize?: number | undefined;
        fontStyle?: string | {
            italic?: boolean | undefined;
            variant?: string | undefined;
            weight?: string | number | undefined;
        } | undefined;
        fontWeight?: string | number | undefined;
        letterSpacing?: number | undefined;
        lineHeight?: number | undefined;
        mask?: {
            enabled: boolean;
            transparency: number;
            alphaProcessing: "none" | "premultiply" | "unpremultiply";
            stroke: {
                style: "none" | "solid" | "dashed";
                color: string;
                width: number;
                placement: number;
                dashLength: number;
                dashGap: number;
                dashOffset: number;
            };
            mode: "set" | "coverage";
            nodes: import("./index.ts").MaskTool[];
            corrections: import("./index.ts").MaskTool[];
            animation?: {
                tracks: Record<string, {
                    timing: "progress" | "microseconds";
                    points: {
                        time: number;
                        value: import("./primitives.ts").JsonValue;
                        easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                            type: "cubic-bezier";
                            x1: number;
                            y1: number;
                            x2: number;
                            y2: number;
                        } | undefined;
                    }[];
                }>;
            } | undefined;
        } | undefined;
        opacity?: number | undefined;
        padding?: number | undefined;
        strokeOpacity?: number | undefined;
        strokeWidth?: number | undefined;
        textShadow?: string | undefined;
        textTransform?: "none" | "uppercase" | undefined;
        verticalAlign?: "center" | "flex-end" | "flex-start" | undefined;
        template?: {
            path: string;
            runtime: "html" | "remotion";
            properties?: Record<string, import("./primitives.ts").JsonValue> | undefined;
            capabilities?: {
                id: string;
                type: import("./processing-capabilities.ts").ProcessingCapabilityFor<"motion-graphic">;
                enabled?: boolean | undefined;
                trackId?: string | null | undefined;
                selection?: import("./processing-capabilities.ts").ProcessingSelection;
            }[] | undefined;
        } | null | undefined;
        preset?: string | undefined;
        align?: "center" | "left" | "right" | undefined;
        token?: {
            animation?: {
                enter?: {
                    durationMs: number;
                    keyframes: {
                        offset: number;
                        clipPath?: string | undefined;
                        opacity?: number | undefined;
                        transform?: {
                            rotate?: number | undefined;
                            scale?: number | undefined;
                            translateX?: string | undefined;
                            translateY?: string | undefined;
                        } | undefined;
                    }[];
                    easing?: string | undefined;
                } | undefined;
                exit?: {
                    durationMs: number;
                    keyframes: {
                        offset: number;
                        clipPath?: string | undefined;
                        opacity?: number | undefined;
                        transform?: {
                            rotate?: number | undefined;
                            scale?: number | undefined;
                            translateX?: string | undefined;
                            translateY?: string | undefined;
                        } | undefined;
                    }[];
                    easing?: string | undefined;
                } | undefined;
            } | null | undefined;
        } | undefined;
        activeToken?: {
            animation?: {
                enter?: {
                    durationMs: number;
                    keyframes: {
                        offset: number;
                        clipPath?: string | undefined;
                        opacity?: number | undefined;
                        transform?: {
                            rotate?: number | undefined;
                            scale?: number | undefined;
                            translateX?: string | undefined;
                            translateY?: string | undefined;
                        } | undefined;
                    }[];
                    easing?: string | undefined;
                } | undefined;
                exit?: {
                    durationMs: number;
                    keyframes: {
                        offset: number;
                        clipPath?: string | undefined;
                        opacity?: number | undefined;
                        transform?: {
                            rotate?: number | undefined;
                            scale?: number | undefined;
                            translateX?: string | undefined;
                            translateY?: string | undefined;
                        } | undefined;
                    }[];
                    easing?: string | undefined;
                } | undefined;
            } | null | undefined;
            color?: string | undefined;
            background?: {
                color: string;
                animation?: "none" | "bounce" | "fade" | "slide" | null | undefined;
                borderRadius?: number | undefined;
                opacity?: number | undefined;
                paddingX?: number | undefined;
                paddingY?: number | undefined;
                radius?: number | undefined;
                shadow?: string | null | undefined;
            } | null | undefined;
        } | undefined;
        stackedActiveStyle?: {
            background?: {
                color: string;
                animation?: "none" | "bounce" | "fade" | "slide" | null | undefined;
                borderRadius?: number | undefined;
                opacity?: number | undefined;
                paddingX?: number | undefined;
                paddingY?: number | undefined;
                radius?: number | undefined;
                shadow?: string | null | undefined;
            } | null | undefined;
            color?: string | undefined;
        } | undefined;
        reveal?: {
            mode: "all" | "progressive";
            unit: "word";
        } | undefined;
        backgroundOpacity?: number | undefined;
        backgroundRadius?: number | undefined;
        decorationSlot?: Record<string, import("./primitives.ts").JsonValue> | null | undefined;
        displayMode?: "single" | "stacked" | null | undefined;
        fontFallbacks?: string[] | null | undefined;
        highlightColors?: string[] | null | undefined;
        highlightUnit?: "off" | "line" | "word" | undefined;
        maxCharactersPerLine?: number | null | undefined;
        maxLines?: number | undefined;
        normalBackground?: {
            color: string;
            animation?: "none" | "bounce" | "fade" | "slide" | null | undefined;
            borderRadius?: number | undefined;
            opacity?: number | undefined;
            paddingX?: number | undefined;
            paddingY?: number | undefined;
            radius?: number | undefined;
            shadow?: string | null | undefined;
        } | null | undefined;
        pacing?: "auto" | "word" | "phrase" | undefined;
        chineseScript?: "original" | "simplified" | "traditional" | undefined;
        shadowStrength?: number | undefined;
        stackedActiveOnTop?: boolean | null | undefined;
        stackedGap?: number | null | undefined;
        stackedLineTiltDeg?: {
            active: number;
            normal: number;
        } | null | undefined;
        strokeColor?: string | undefined;
        wordGlow?: Record<string, import("./primitives.ts").JsonValue> | null | undefined;
        wordsPerPage?: number | null | undefined;
    } | null | undefined;
    captionTracks?: Record<string, unknown>[] | undefined;
    captionSettings?: {
        [x: string]: unknown;
        enabled?: boolean | undefined;
        mask?: {
            enabled: boolean;
            transparency: number;
            alphaProcessing: "none" | "premultiply" | "unpremultiply";
            stroke: {
                style: "none" | "solid" | "dashed";
                color: string;
                width: number;
                placement: number;
                dashLength: number;
                dashGap: number;
                dashOffset: number;
            };
            mode: "set" | "coverage";
            nodes: import("./index.ts").MaskTool[];
            corrections: import("./index.ts").MaskTool[];
            animation?: {
                tracks: Record<string, {
                    timing: "progress" | "microseconds";
                    points: {
                        time: number;
                        value: import("./primitives.ts").JsonValue;
                        easing?: "linear" | "ease-in-sine" | "ease-in-quad" | "ease-in-cubic" | "ease-in-quart" | "ease-in-quint" | "ease-in-expo" | "ease-in-circ" | "ease-in-back" | "ease-in-elastic" | "ease-in-bounce" | "ease-out-sine" | "ease-out-quad" | "ease-out-cubic" | "ease-out-quart" | "ease-out-quint" | "ease-out-expo" | "ease-out-circ" | "ease-out-back" | "ease-out-elastic" | "ease-out-bounce" | "ease-in-out-sine" | "ease-in-out-quad" | "ease-in-out-cubic" | "ease-in-out-quart" | "ease-in-out-quint" | "ease-in-out-expo" | "ease-in-out-circ" | "ease-in-out-back" | "ease-in-out-elastic" | "ease-in-out-bounce" | "ease" | "ease-in" | "ease-out" | "ease-in-out" | "step" | {
                            type: "cubic-bezier";
                            x1: number;
                            y1: number;
                            x2: number;
                            y2: number;
                        } | undefined;
                    }[];
                }>;
            } | undefined;
        } | undefined;
    } | undefined;
    relations?: ({
        id: string;
        kind: "group";
        members: ({
            id: string;
            kind: "group";
        } | {
            id: string;
            kind: "item";
        })[];
    } | {
        id: string;
        kind: "media-link";
        itemIds: string[];
    } | {
        childItemId: string;
        childOffsetFrames: import("./primitives.ts").Frame;
        id: string;
        kind: "connection";
        parentItemId: string;
        parentOffsetFrames: import("./primitives.ts").Frame;
    })[] | undefined;
    primaryTrackId?: string | undefined;
    hidden?: boolean | undefined;
    originalAspectRatio?: number | null | undefined;
    timelineItems?: undefined;
};
export declare function decodeStoredTimelineItem(property: string, value: unknown): Record<string, unknown>;
