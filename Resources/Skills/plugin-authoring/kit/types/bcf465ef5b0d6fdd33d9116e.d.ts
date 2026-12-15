import { z } from "zod/v4";
export declare const captionTextDecorationSchema: z.ZodObject<{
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
}, z.core.$strict>;
export declare const captionTextTemplateSchema: z.ZodObject<{
    properties: z.ZodArray<z.ZodType<{
        default: string;
        id: string;
        type: "text";
        color?: string | undefined;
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
        } | undefined;
        fontFamily?: string | undefined;
        fontSize?: number | undefined;
        fontWeight?: string | undefined;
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
    }, unknown, z.core.$ZodTypeInternals<{
        default: string;
        id: string;
        type: "text";
        color?: string | undefined;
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
        } | undefined;
        fontFamily?: string | undefined;
        fontSize?: number | undefined;
        fontWeight?: string | undefined;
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
    }, unknown>>>;
    root: z.ZodType<import("./text-decor.ts").TextTemplateNode<{
        alignX?: "center" | "end" | "start" | undefined;
        alignY?: "center" | "end" | "start" | undefined;
        offsetX?: number | undefined;
        offsetY?: number | undefined;
        stretch?: "both" | "height" | "width" | undefined;
    } | {
        selfPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
        targetPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
        toNodeId: string;
        offsetX?: number | undefined;
        offsetY?: number | undefined;
        matchSize?: "none" | "both" | "height" | "width" | undefined;
    }>, unknown, z.core.$ZodTypeInternals<import("./text-decor.ts").TextTemplateNode<{
        alignX?: "center" | "end" | "start" | undefined;
        alignY?: "center" | "end" | "start" | undefined;
        offsetX?: number | undefined;
        offsetY?: number | undefined;
        stretch?: "both" | "height" | "width" | undefined;
    } | {
        selfPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
        targetPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
        toNodeId: string;
        offsetX?: number | undefined;
        offsetY?: number | undefined;
        matchSize?: "none" | "both" | "height" | "width" | undefined;
    }>, unknown>>;
    templateId: z.ZodOptional<z.ZodNullable<z.ZodString>>;
}, z.core.$strict>;
export declare const captionCssEasingSchema: z.ZodString;
export declare const captionCssClipPathSchema: z.ZodString;
export declare const captionCssAnimationTransformSchema: z.ZodObject<{
    rotate: z.ZodOptional<z.ZodNumber>;
    scale: z.ZodOptional<z.ZodNumber>;
    translateX: z.ZodOptional<z.ZodString>;
    translateY: z.ZodOptional<z.ZodString>;
}, z.core.$strict>;
export declare const captionCssAnimationKeyframeSchema: z.ZodObject<{
    clipPath: z.ZodOptional<z.ZodString>;
    offset: z.ZodNumber;
    opacity: z.ZodOptional<z.ZodNumber>;
    transform: z.ZodOptional<z.ZodObject<{
        rotate: z.ZodOptional<z.ZodNumber>;
        scale: z.ZodOptional<z.ZodNumber>;
        translateX: z.ZodOptional<z.ZodString>;
        translateY: z.ZodOptional<z.ZodString>;
    }, z.core.$strict>>;
}, z.core.$strict>;
export declare const captionCssAnimationPhaseSchema: z.ZodObject<{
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
}, z.core.$strict>;
export declare const captionHighlightCarryOverSchema: z.ZodObject<{
    durationMs: z.ZodNumber;
    easing: z.ZodOptional<z.ZodString>;
}, z.core.$strict>;
export declare const captionCssAnimationSchema: z.ZodCodec<z.ZodUnknown, z.ZodObject<{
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
}, z.core.$strict>>;
export declare const captionRevealSchema: z.ZodObject<{
    mode: z.ZodEnum<{
        all: "all";
        progressive: "progressive";
    }>;
    unit: z.ZodLiteral<"word">;
}, z.core.$strict>;
export declare const captionBackgroundSchema: z.ZodObject<{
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
}, z.core.$strip>;
export declare const captionTokenStyleSchema: z.ZodObject<{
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
}, z.core.$strict>;
export declare const captionActiveStyleSchema: z.ZodObject<{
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
}, z.core.$strict>;
export declare const captionStackedActiveStyleSchema: z.ZodObject<{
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
}, z.core.$strict>;
export declare const captionStyleSchema: z.ZodObject<{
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
    align: z.ZodOptional<z.ZodEnum<{
        center: "center";
        left: "left";
        right: "right";
    }>>;
    backgroundColor: z.ZodOptional<z.ZodString>;
    backgroundOpacity: z.ZodOptional<z.ZodNumber>;
    backgroundRadius: z.ZodOptional<z.ZodNumber>;
    color: z.ZodOptional<z.ZodString>;
    decorationSlot: z.ZodOptional<z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>>;
    direction: z.ZodOptional<z.ZodEnum<{
        auto: "auto";
        ltr: "ltr";
        rtl: "rtl";
    }>>;
    displayMode: z.ZodOptional<z.ZodNullable<z.ZodEnum<{
        single: "single";
        stacked: "stacked";
    }>>>;
    fontFallbacks: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
    fontFamily: z.ZodOptional<z.ZodString>;
    fontSize: z.ZodOptional<z.ZodNumber>;
    fontStyle: z.ZodOptional<z.ZodUnion<readonly [z.ZodString, z.ZodObject<{
        italic: z.ZodOptional<z.ZodBoolean>;
        variant: z.ZodOptional<z.ZodString>;
        weight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
    }, z.core.$strip>]>>;
    fontWeight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
    highlightColors: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
    highlightUnit: z.ZodOptional<z.ZodEnum<{
        off: "off";
        line: "line";
        word: "word";
    }>>;
    letterSpacing: z.ZodOptional<z.ZodNumber>;
    lineHeight: z.ZodOptional<z.ZodNumber>;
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
    opacity: z.ZodOptional<z.ZodNumber>;
    rotation: z.ZodOptional<z.ZodNumber>;
    padding: z.ZodOptional<z.ZodNumber>;
    pacing: z.ZodOptional<z.ZodEnum<{
        auto: "auto";
        word: "word";
        phrase: "phrase";
    }>>;
    punctuationMode: z.ZodOptional<z.ZodEnum<{
        all: "all";
        none: "none";
        default: "default";
    }>>;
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
    wordGlow: z.ZodOptional<z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>>;
    wordsPerPage: z.ZodOptional<z.ZodNullable<z.ZodNumber>>;
}, z.core.$strip>;
export declare const translationSourceBindingSchema: z.ZodObject<{
    translationAssetId: z.ZodString;
    segmentId: z.ZodString;
    text: z.ZodOptional<z.ZodString>;
}, z.core.$strip>;
export declare const captionSourceBindingSchema: z.ZodObject<{
    occurrenceId: z.ZodString;
    sourceTokenIds: z.ZodArray<z.ZodString>;
    sourceStart: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
    sourceEnd: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
}, z.core.$strip>;
export declare const storedCaptionTokenSchema: z.ZodObject<{
    displayReplacementHead: z.ZodOptional<z.ZodBoolean>;
    displayReplacementTail: z.ZodOptional<z.ZodBoolean>;
    end: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
    highlight: z.ZodOptional<z.ZodBoolean>;
    hidden: z.ZodOptional<z.ZodNullable<z.ZodBoolean>>;
    id: z.ZodString;
    languageCode: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    lineIndex: z.ZodOptional<z.ZodNumber>;
    manualGroupId: z.ZodOptional<z.ZodString>;
    rawText: z.ZodOptional<z.ZodString>;
    sourceBindings: z.ZodOptional<z.ZodArray<z.ZodObject<{
        occurrenceId: z.ZodString;
        sourceTokenIds: z.ZodArray<z.ZodString>;
        sourceStart: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
        sourceEnd: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
    }, z.core.$strip>>>;
    sourceOccurrenceId: z.ZodOptional<z.ZodString>;
    sourceTokenIds: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
    start: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
    text: z.ZodString;
    timingSource: z.ZodOptional<z.ZodEnum<{
        manual: "manual";
        aligned: "aligned";
        measured: "measured";
    }>>;
    translationSource: z.ZodOptional<z.ZodObject<{
        translationAssetId: z.ZodString;
        segmentId: z.ZodString;
        text: z.ZodOptional<z.ZodString>;
    }, z.core.$strip>>;
}, z.core.$loose>;
export declare const storedCaptionCardSchema: z.ZodObject<{
    detached: z.ZodOptional<z.ZodBoolean>;
    locked: z.ZodOptional<z.ZodBoolean>;
    timingEdited: z.ZodOptional<z.ZodBoolean>;
    translationSource: z.ZodOptional<z.ZodObject<{
        translationAssetId: z.ZodString;
        segmentId: z.ZodString;
        text: z.ZodOptional<z.ZodString>;
    }, z.core.$strip>>;
    end: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
    height: z.ZodOptional<z.ZodNumber>;
    hidden: z.ZodOptional<z.ZodBoolean>;
    id: z.ZodString;
    left: z.ZodOptional<z.ZodNumber>;
    start: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
    style: z.ZodOptional<z.ZodObject<{
        reveal: z.ZodOptional<z.ZodObject<{
            mode: z.ZodEnum<{
                all: "all";
                progressive: "progressive";
            }>;
            unit: z.ZodLiteral<"word">;
        }, z.core.$strict>>;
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
        align: z.ZodOptional<z.ZodEnum<{
            center: "center";
            left: "left";
            right: "right";
        }>>;
        backgroundColor: z.ZodOptional<z.ZodString>;
        backgroundOpacity: z.ZodOptional<z.ZodNumber>;
        backgroundRadius: z.ZodOptional<z.ZodNumber>;
        color: z.ZodOptional<z.ZodString>;
        decorationSlot: z.ZodOptional<z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>>;
        direction: z.ZodOptional<z.ZodEnum<{
            auto: "auto";
            ltr: "ltr";
            rtl: "rtl";
        }>>;
        displayMode: z.ZodOptional<z.ZodNullable<z.ZodEnum<{
            single: "single";
            stacked: "stacked";
        }>>>;
        fontFallbacks: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
        fontFamily: z.ZodOptional<z.ZodString>;
        fontSize: z.ZodOptional<z.ZodNumber>;
        fontStyle: z.ZodOptional<z.ZodUnion<readonly [z.ZodString, z.ZodObject<{
            italic: z.ZodOptional<z.ZodBoolean>;
            variant: z.ZodOptional<z.ZodString>;
            weight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
        }, z.core.$strip>]>>;
        fontWeight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
        highlightColors: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
        highlightUnit: z.ZodOptional<z.ZodEnum<{
            off: "off";
            line: "line";
            word: "word";
        }>>;
        letterSpacing: z.ZodOptional<z.ZodNumber>;
        lineHeight: z.ZodOptional<z.ZodNumber>;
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
        opacity: z.ZodOptional<z.ZodNumber>;
        rotation: z.ZodOptional<z.ZodNumber>;
        padding: z.ZodOptional<z.ZodNumber>;
        pacing: z.ZodOptional<z.ZodEnum<{
            auto: "auto";
            word: "word";
            phrase: "phrase";
        }>>;
        punctuationMode: z.ZodOptional<z.ZodEnum<{
            all: "all";
            none: "none";
            default: "default";
        }>>;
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
        wordGlow: z.ZodOptional<z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>>;
        wordsPerPage: z.ZodOptional<z.ZodNullable<z.ZodNumber>>;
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
        }, z.core.$loose>>;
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
        }, z.core.$loose>>;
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
        }, z.core.$loose>>;
    }, z.core.$loose>>;
    textStyleRanges: z.ZodOptional<z.ZodArray<z.ZodObject<{
        endOffset: z.ZodNumber;
        id: z.ZodString;
        lineIndex: z.ZodNumber;
        selectedText: z.ZodString;
        emphasis: z.ZodOptional<z.ZodBoolean>;
        startOffset: z.ZodNumber;
        style: z.ZodObject<{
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
            template: z.ZodOptional<z.ZodNullable<z.ZodObject<{
                properties: z.ZodArray<z.ZodType<{
                    default: string;
                    id: string;
                    type: "text";
                    color?: string | undefined;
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
                    } | undefined;
                    fontFamily?: string | undefined;
                    fontSize?: number | undefined;
                    fontWeight?: string | undefined;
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
                }, unknown, z.core.$ZodTypeInternals<{
                    default: string;
                    id: string;
                    type: "text";
                    color?: string | undefined;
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
                    } | undefined;
                    fontFamily?: string | undefined;
                    fontSize?: number | undefined;
                    fontWeight?: string | undefined;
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
                }, unknown>>>;
                root: z.ZodType<import("./text-decor.ts").TextTemplateNode<{
                    alignX?: "center" | "end" | "start" | undefined;
                    alignY?: "center" | "end" | "start" | undefined;
                    offsetX?: number | undefined;
                    offsetY?: number | undefined;
                    stretch?: "both" | "height" | "width" | undefined;
                } | {
                    selfPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
                    targetPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
                    toNodeId: string;
                    offsetX?: number | undefined;
                    offsetY?: number | undefined;
                    matchSize?: "none" | "both" | "height" | "width" | undefined;
                }>, unknown, z.core.$ZodTypeInternals<import("./text-decor.ts").TextTemplateNode<{
                    alignX?: "center" | "end" | "start" | undefined;
                    alignY?: "center" | "end" | "start" | undefined;
                    offsetX?: number | undefined;
                    offsetY?: number | undefined;
                    stretch?: "both" | "height" | "width" | undefined;
                } | {
                    selfPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
                    targetPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
                    toNodeId: string;
                    offsetX?: number | undefined;
                    offsetY?: number | undefined;
                    matchSize?: "none" | "both" | "height" | "width" | undefined;
                }>, unknown>>;
                templateId: z.ZodOptional<z.ZodNullable<z.ZodString>>;
            }, z.core.$strict>>>;
            backgroundColor: z.ZodOptional<z.ZodString>;
            color: z.ZodOptional<z.ZodString>;
            fontFamily: z.ZodOptional<z.ZodString>;
            fontSizeScale: z.ZodOptional<z.ZodNumber>;
            fontStyle: z.ZodOptional<z.ZodEnum<{
                normal: "normal";
                italic: "italic";
            }>>;
            fontWeight: z.ZodOptional<z.ZodString>;
            strokeColor: z.ZodOptional<z.ZodString>;
            strokeWidth: z.ZodOptional<z.ZodNumber>;
            textDecoration: z.ZodOptional<z.ZodEnum<{
                none: "none";
                underline: "underline";
            }>>;
            textShadow: z.ZodOptional<z.ZodString>;
        }, z.core.$strip>;
    }, z.core.$strip>>>;
    tokens: z.ZodArray<z.ZodObject<{
        displayReplacementHead: z.ZodOptional<z.ZodBoolean>;
        displayReplacementTail: z.ZodOptional<z.ZodBoolean>;
        end: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
        highlight: z.ZodOptional<z.ZodBoolean>;
        hidden: z.ZodOptional<z.ZodNullable<z.ZodBoolean>>;
        id: z.ZodString;
        languageCode: z.ZodOptional<z.ZodNullable<z.ZodString>>;
        lineIndex: z.ZodOptional<z.ZodNumber>;
        manualGroupId: z.ZodOptional<z.ZodString>;
        rawText: z.ZodOptional<z.ZodString>;
        sourceBindings: z.ZodOptional<z.ZodArray<z.ZodObject<{
            occurrenceId: z.ZodString;
            sourceTokenIds: z.ZodArray<z.ZodString>;
            sourceStart: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
            sourceEnd: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
        }, z.core.$strip>>>;
        sourceOccurrenceId: z.ZodOptional<z.ZodString>;
        sourceTokenIds: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
        start: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
        text: z.ZodString;
        timingSource: z.ZodOptional<z.ZodEnum<{
            manual: "manual";
            aligned: "aligned";
            measured: "measured";
        }>>;
        translationSource: z.ZodOptional<z.ZodObject<{
            translationAssetId: z.ZodString;
            segmentId: z.ZodString;
            text: z.ZodOptional<z.ZodString>;
        }, z.core.$strip>>;
    }, z.core.$loose>>;
    top: z.ZodOptional<z.ZodNumber>;
    width: z.ZodOptional<z.ZodNumber>;
}, z.core.$loose>;
export declare const storedCaptionTrackSchema: z.ZodObject<{
    migrationBaseline: z.ZodOptional<z.ZodObject<{
        version: z.ZodLiteral<1>;
        requiresRebase: z.ZodOptional<z.ZodBoolean>;
        inputFingerprint: z.ZodString;
        wordCount: z.ZodNumber;
        assetIds: z.ZodArray<z.ZodString>;
    }, z.core.$strip>>;
    suppressedTokenIds: z.ZodOptional<z.ZodArray<z.ZodString>>;
    translationAssetIds: z.ZodOptional<z.ZodArray<z.ZodString>>;
    name: z.ZodOptional<z.ZodString>;
    locked: z.ZodOptional<z.ZodBoolean>;
    cards: z.ZodArray<z.ZodObject<{
        detached: z.ZodOptional<z.ZodBoolean>;
        locked: z.ZodOptional<z.ZodBoolean>;
        timingEdited: z.ZodOptional<z.ZodBoolean>;
        translationSource: z.ZodOptional<z.ZodObject<{
            translationAssetId: z.ZodString;
            segmentId: z.ZodString;
            text: z.ZodOptional<z.ZodString>;
        }, z.core.$strip>>;
        end: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
        height: z.ZodOptional<z.ZodNumber>;
        hidden: z.ZodOptional<z.ZodBoolean>;
        id: z.ZodString;
        left: z.ZodOptional<z.ZodNumber>;
        start: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
        style: z.ZodOptional<z.ZodObject<{
            reveal: z.ZodOptional<z.ZodObject<{
                mode: z.ZodEnum<{
                    all: "all";
                    progressive: "progressive";
                }>;
                unit: z.ZodLiteral<"word">;
            }, z.core.$strict>>;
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
            align: z.ZodOptional<z.ZodEnum<{
                center: "center";
                left: "left";
                right: "right";
            }>>;
            backgroundColor: z.ZodOptional<z.ZodString>;
            backgroundOpacity: z.ZodOptional<z.ZodNumber>;
            backgroundRadius: z.ZodOptional<z.ZodNumber>;
            color: z.ZodOptional<z.ZodString>;
            decorationSlot: z.ZodOptional<z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>>;
            direction: z.ZodOptional<z.ZodEnum<{
                auto: "auto";
                ltr: "ltr";
                rtl: "rtl";
            }>>;
            displayMode: z.ZodOptional<z.ZodNullable<z.ZodEnum<{
                single: "single";
                stacked: "stacked";
            }>>>;
            fontFallbacks: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
            fontFamily: z.ZodOptional<z.ZodString>;
            fontSize: z.ZodOptional<z.ZodNumber>;
            fontStyle: z.ZodOptional<z.ZodUnion<readonly [z.ZodString, z.ZodObject<{
                italic: z.ZodOptional<z.ZodBoolean>;
                variant: z.ZodOptional<z.ZodString>;
                weight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
            }, z.core.$strip>]>>;
            fontWeight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
            highlightColors: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
            highlightUnit: z.ZodOptional<z.ZodEnum<{
                off: "off";
                line: "line";
                word: "word";
            }>>;
            letterSpacing: z.ZodOptional<z.ZodNumber>;
            lineHeight: z.ZodOptional<z.ZodNumber>;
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
            opacity: z.ZodOptional<z.ZodNumber>;
            rotation: z.ZodOptional<z.ZodNumber>;
            padding: z.ZodOptional<z.ZodNumber>;
            pacing: z.ZodOptional<z.ZodEnum<{
                auto: "auto";
                word: "word";
                phrase: "phrase";
            }>>;
            punctuationMode: z.ZodOptional<z.ZodEnum<{
                all: "all";
                none: "none";
                default: "default";
            }>>;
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
            wordGlow: z.ZodOptional<z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>>;
            wordsPerPage: z.ZodOptional<z.ZodNullable<z.ZodNumber>>;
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
            }, z.core.$loose>>;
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
            }, z.core.$loose>>;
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
            }, z.core.$loose>>;
        }, z.core.$loose>>;
        textStyleRanges: z.ZodOptional<z.ZodArray<z.ZodObject<{
            endOffset: z.ZodNumber;
            id: z.ZodString;
            lineIndex: z.ZodNumber;
            selectedText: z.ZodString;
            emphasis: z.ZodOptional<z.ZodBoolean>;
            startOffset: z.ZodNumber;
            style: z.ZodObject<{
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
                template: z.ZodOptional<z.ZodNullable<z.ZodObject<{
                    properties: z.ZodArray<z.ZodType<{
                        default: string;
                        id: string;
                        type: "text";
                        color?: string | undefined;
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
                        } | undefined;
                        fontFamily?: string | undefined;
                        fontSize?: number | undefined;
                        fontWeight?: string | undefined;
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
                    }, unknown, z.core.$ZodTypeInternals<{
                        default: string;
                        id: string;
                        type: "text";
                        color?: string | undefined;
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
                        } | undefined;
                        fontFamily?: string | undefined;
                        fontSize?: number | undefined;
                        fontWeight?: string | undefined;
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
                    }, unknown>>>;
                    root: z.ZodType<import("./text-decor.ts").TextTemplateNode<{
                        alignX?: "center" | "end" | "start" | undefined;
                        alignY?: "center" | "end" | "start" | undefined;
                        offsetX?: number | undefined;
                        offsetY?: number | undefined;
                        stretch?: "both" | "height" | "width" | undefined;
                    } | {
                        selfPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
                        targetPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
                        toNodeId: string;
                        offsetX?: number | undefined;
                        offsetY?: number | undefined;
                        matchSize?: "none" | "both" | "height" | "width" | undefined;
                    }>, unknown, z.core.$ZodTypeInternals<import("./text-decor.ts").TextTemplateNode<{
                        alignX?: "center" | "end" | "start" | undefined;
                        alignY?: "center" | "end" | "start" | undefined;
                        offsetX?: number | undefined;
                        offsetY?: number | undefined;
                        stretch?: "both" | "height" | "width" | undefined;
                    } | {
                        selfPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
                        targetPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
                        toNodeId: string;
                        offsetX?: number | undefined;
                        offsetY?: number | undefined;
                        matchSize?: "none" | "both" | "height" | "width" | undefined;
                    }>, unknown>>;
                    templateId: z.ZodOptional<z.ZodNullable<z.ZodString>>;
                }, z.core.$strict>>>;
                backgroundColor: z.ZodOptional<z.ZodString>;
                color: z.ZodOptional<z.ZodString>;
                fontFamily: z.ZodOptional<z.ZodString>;
                fontSizeScale: z.ZodOptional<z.ZodNumber>;
                fontStyle: z.ZodOptional<z.ZodEnum<{
                    normal: "normal";
                    italic: "italic";
                }>>;
                fontWeight: z.ZodOptional<z.ZodString>;
                strokeColor: z.ZodOptional<z.ZodString>;
                strokeWidth: z.ZodOptional<z.ZodNumber>;
                textDecoration: z.ZodOptional<z.ZodEnum<{
                    none: "none";
                    underline: "underline";
                }>>;
                textShadow: z.ZodOptional<z.ZodString>;
            }, z.core.$strip>;
        }, z.core.$strip>>>;
        tokens: z.ZodArray<z.ZodObject<{
            displayReplacementHead: z.ZodOptional<z.ZodBoolean>;
            displayReplacementTail: z.ZodOptional<z.ZodBoolean>;
            end: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
            highlight: z.ZodOptional<z.ZodBoolean>;
            hidden: z.ZodOptional<z.ZodNullable<z.ZodBoolean>>;
            id: z.ZodString;
            languageCode: z.ZodOptional<z.ZodNullable<z.ZodString>>;
            lineIndex: z.ZodOptional<z.ZodNumber>;
            manualGroupId: z.ZodOptional<z.ZodString>;
            rawText: z.ZodOptional<z.ZodString>;
            sourceBindings: z.ZodOptional<z.ZodArray<z.ZodObject<{
                occurrenceId: z.ZodString;
                sourceTokenIds: z.ZodArray<z.ZodString>;
                sourceStart: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
                sourceEnd: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
            }, z.core.$strip>>>;
            sourceOccurrenceId: z.ZodOptional<z.ZodString>;
            sourceTokenIds: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
            start: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
            text: z.ZodString;
            timingSource: z.ZodOptional<z.ZodEnum<{
                manual: "manual";
                aligned: "aligned";
                measured: "measured";
            }>>;
            translationSource: z.ZodOptional<z.ZodObject<{
                translationAssetId: z.ZodString;
                segmentId: z.ZodString;
                text: z.ZodOptional<z.ZodString>;
            }, z.core.$strip>>;
        }, z.core.$loose>>;
        top: z.ZodOptional<z.ZodNumber>;
        width: z.ZodOptional<z.ZodNumber>;
    }, z.core.$loose>>;
    generationScope: z.ZodOptional<z.ZodLiteral<"bound-items">>;
    height: z.ZodOptional<z.ZodNumber>;
    id: z.ZodString;
    languageCode: z.ZodOptional<z.ZodNullable<z.ZodString>>;
    left: z.ZodOptional<z.ZodNumber>;
    sourceFilter: z.ZodOptional<z.ZodObject<{
        includeHiddenTracks: z.ZodOptional<z.ZodLiteral<true>>;
        includeMuted: z.ZodOptional<z.ZodLiteral<true>>;
    }, z.core.$strip>>;
    sourceTrackId: z.ZodCodec<z.ZodOptional<z.ZodNullable<z.ZodString>>, z.ZodNullable<z.ZodString>>;
    style: z.ZodOptional<z.ZodObject<{
        reveal: z.ZodOptional<z.ZodObject<{
            mode: z.ZodEnum<{
                all: "all";
                progressive: "progressive";
            }>;
            unit: z.ZodLiteral<"word">;
        }, z.core.$strict>>;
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
        align: z.ZodOptional<z.ZodEnum<{
            center: "center";
            left: "left";
            right: "right";
        }>>;
        backgroundColor: z.ZodOptional<z.ZodString>;
        backgroundOpacity: z.ZodOptional<z.ZodNumber>;
        backgroundRadius: z.ZodOptional<z.ZodNumber>;
        color: z.ZodOptional<z.ZodString>;
        decorationSlot: z.ZodOptional<z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>>;
        direction: z.ZodOptional<z.ZodEnum<{
            auto: "auto";
            ltr: "ltr";
            rtl: "rtl";
        }>>;
        displayMode: z.ZodOptional<z.ZodNullable<z.ZodEnum<{
            single: "single";
            stacked: "stacked";
        }>>>;
        fontFallbacks: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
        fontFamily: z.ZodOptional<z.ZodString>;
        fontSize: z.ZodOptional<z.ZodNumber>;
        fontStyle: z.ZodOptional<z.ZodUnion<readonly [z.ZodString, z.ZodObject<{
            italic: z.ZodOptional<z.ZodBoolean>;
            variant: z.ZodOptional<z.ZodString>;
            weight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
        }, z.core.$strip>]>>;
        fontWeight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
        highlightColors: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
        highlightUnit: z.ZodOptional<z.ZodEnum<{
            off: "off";
            line: "line";
            word: "word";
        }>>;
        letterSpacing: z.ZodOptional<z.ZodNumber>;
        lineHeight: z.ZodOptional<z.ZodNumber>;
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
        opacity: z.ZodOptional<z.ZodNumber>;
        rotation: z.ZodOptional<z.ZodNumber>;
        padding: z.ZodOptional<z.ZodNumber>;
        pacing: z.ZodOptional<z.ZodEnum<{
            auto: "auto";
            word: "word";
            phrase: "phrase";
        }>>;
        punctuationMode: z.ZodOptional<z.ZodEnum<{
            all: "all";
            none: "none";
            default: "default";
        }>>;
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
        wordGlow: z.ZodOptional<z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>>;
        wordsPerPage: z.ZodOptional<z.ZodNullable<z.ZodNumber>>;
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
        }, z.core.$loose>>;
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
        }, z.core.$loose>>;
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
        }, z.core.$loose>>;
        preset: z.ZodOptional<z.ZodString>;
    }, z.core.$loose>>;
    top: z.ZodOptional<z.ZodNumber>;
    visible: z.ZodOptional<z.ZodBoolean>;
    width: z.ZodOptional<z.ZodNumber>;
}, z.core.$loose>;
export declare const storedCaptionModelSchema: z.ZodObject<{
    tracks: z.ZodArray<z.ZodObject<{
        migrationBaseline: z.ZodOptional<z.ZodObject<{
            version: z.ZodLiteral<1>;
            requiresRebase: z.ZodOptional<z.ZodBoolean>;
            inputFingerprint: z.ZodString;
            wordCount: z.ZodNumber;
            assetIds: z.ZodArray<z.ZodString>;
        }, z.core.$strip>>;
        suppressedTokenIds: z.ZodOptional<z.ZodArray<z.ZodString>>;
        translationAssetIds: z.ZodOptional<z.ZodArray<z.ZodString>>;
        name: z.ZodOptional<z.ZodString>;
        locked: z.ZodOptional<z.ZodBoolean>;
        cards: z.ZodArray<z.ZodObject<{
            detached: z.ZodOptional<z.ZodBoolean>;
            locked: z.ZodOptional<z.ZodBoolean>;
            timingEdited: z.ZodOptional<z.ZodBoolean>;
            translationSource: z.ZodOptional<z.ZodObject<{
                translationAssetId: z.ZodString;
                segmentId: z.ZodString;
                text: z.ZodOptional<z.ZodString>;
            }, z.core.$strip>>;
            end: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
            height: z.ZodOptional<z.ZodNumber>;
            hidden: z.ZodOptional<z.ZodBoolean>;
            id: z.ZodString;
            left: z.ZodOptional<z.ZodNumber>;
            start: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
            style: z.ZodOptional<z.ZodObject<{
                reveal: z.ZodOptional<z.ZodObject<{
                    mode: z.ZodEnum<{
                        all: "all";
                        progressive: "progressive";
                    }>;
                    unit: z.ZodLiteral<"word">;
                }, z.core.$strict>>;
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
                align: z.ZodOptional<z.ZodEnum<{
                    center: "center";
                    left: "left";
                    right: "right";
                }>>;
                backgroundColor: z.ZodOptional<z.ZodString>;
                backgroundOpacity: z.ZodOptional<z.ZodNumber>;
                backgroundRadius: z.ZodOptional<z.ZodNumber>;
                color: z.ZodOptional<z.ZodString>;
                decorationSlot: z.ZodOptional<z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>>;
                direction: z.ZodOptional<z.ZodEnum<{
                    auto: "auto";
                    ltr: "ltr";
                    rtl: "rtl";
                }>>;
                displayMode: z.ZodOptional<z.ZodNullable<z.ZodEnum<{
                    single: "single";
                    stacked: "stacked";
                }>>>;
                fontFallbacks: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
                fontFamily: z.ZodOptional<z.ZodString>;
                fontSize: z.ZodOptional<z.ZodNumber>;
                fontStyle: z.ZodOptional<z.ZodUnion<readonly [z.ZodString, z.ZodObject<{
                    italic: z.ZodOptional<z.ZodBoolean>;
                    variant: z.ZodOptional<z.ZodString>;
                    weight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
                }, z.core.$strip>]>>;
                fontWeight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
                highlightColors: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
                highlightUnit: z.ZodOptional<z.ZodEnum<{
                    off: "off";
                    line: "line";
                    word: "word";
                }>>;
                letterSpacing: z.ZodOptional<z.ZodNumber>;
                lineHeight: z.ZodOptional<z.ZodNumber>;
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
                opacity: z.ZodOptional<z.ZodNumber>;
                rotation: z.ZodOptional<z.ZodNumber>;
                padding: z.ZodOptional<z.ZodNumber>;
                pacing: z.ZodOptional<z.ZodEnum<{
                    auto: "auto";
                    word: "word";
                    phrase: "phrase";
                }>>;
                punctuationMode: z.ZodOptional<z.ZodEnum<{
                    all: "all";
                    none: "none";
                    default: "default";
                }>>;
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
                wordGlow: z.ZodOptional<z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>>;
                wordsPerPage: z.ZodOptional<z.ZodNullable<z.ZodNumber>>;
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
                }, z.core.$loose>>;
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
                }, z.core.$loose>>;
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
                }, z.core.$loose>>;
            }, z.core.$loose>>;
            textStyleRanges: z.ZodOptional<z.ZodArray<z.ZodObject<{
                endOffset: z.ZodNumber;
                id: z.ZodString;
                lineIndex: z.ZodNumber;
                selectedText: z.ZodString;
                emphasis: z.ZodOptional<z.ZodBoolean>;
                startOffset: z.ZodNumber;
                style: z.ZodObject<{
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
                    template: z.ZodOptional<z.ZodNullable<z.ZodObject<{
                        properties: z.ZodArray<z.ZodType<{
                            default: string;
                            id: string;
                            type: "text";
                            color?: string | undefined;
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
                            } | undefined;
                            fontFamily?: string | undefined;
                            fontSize?: number | undefined;
                            fontWeight?: string | undefined;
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
                        }, unknown, z.core.$ZodTypeInternals<{
                            default: string;
                            id: string;
                            type: "text";
                            color?: string | undefined;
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
                            } | undefined;
                            fontFamily?: string | undefined;
                            fontSize?: number | undefined;
                            fontWeight?: string | undefined;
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
                        }, unknown>>>;
                        root: z.ZodType<import("./text-decor.ts").TextTemplateNode<{
                            alignX?: "center" | "end" | "start" | undefined;
                            alignY?: "center" | "end" | "start" | undefined;
                            offsetX?: number | undefined;
                            offsetY?: number | undefined;
                            stretch?: "both" | "height" | "width" | undefined;
                        } | {
                            selfPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
                            targetPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
                            toNodeId: string;
                            offsetX?: number | undefined;
                            offsetY?: number | undefined;
                            matchSize?: "none" | "both" | "height" | "width" | undefined;
                        }>, unknown, z.core.$ZodTypeInternals<import("./text-decor.ts").TextTemplateNode<{
                            alignX?: "center" | "end" | "start" | undefined;
                            alignY?: "center" | "end" | "start" | undefined;
                            offsetX?: number | undefined;
                            offsetY?: number | undefined;
                            stretch?: "both" | "height" | "width" | undefined;
                        } | {
                            selfPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
                            targetPoint: "center" | "bottom-center" | "bottom-left" | "bottom-right" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
                            toNodeId: string;
                            offsetX?: number | undefined;
                            offsetY?: number | undefined;
                            matchSize?: "none" | "both" | "height" | "width" | undefined;
                        }>, unknown>>;
                        templateId: z.ZodOptional<z.ZodNullable<z.ZodString>>;
                    }, z.core.$strict>>>;
                    backgroundColor: z.ZodOptional<z.ZodString>;
                    color: z.ZodOptional<z.ZodString>;
                    fontFamily: z.ZodOptional<z.ZodString>;
                    fontSizeScale: z.ZodOptional<z.ZodNumber>;
                    fontStyle: z.ZodOptional<z.ZodEnum<{
                        normal: "normal";
                        italic: "italic";
                    }>>;
                    fontWeight: z.ZodOptional<z.ZodString>;
                    strokeColor: z.ZodOptional<z.ZodString>;
                    strokeWidth: z.ZodOptional<z.ZodNumber>;
                    textDecoration: z.ZodOptional<z.ZodEnum<{
                        none: "none";
                        underline: "underline";
                    }>>;
                    textShadow: z.ZodOptional<z.ZodString>;
                }, z.core.$strip>;
            }, z.core.$strip>>>;
            tokens: z.ZodArray<z.ZodObject<{
                displayReplacementHead: z.ZodOptional<z.ZodBoolean>;
                displayReplacementTail: z.ZodOptional<z.ZodBoolean>;
                end: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
                highlight: z.ZodOptional<z.ZodBoolean>;
                hidden: z.ZodOptional<z.ZodNullable<z.ZodBoolean>>;
                id: z.ZodString;
                languageCode: z.ZodOptional<z.ZodNullable<z.ZodString>>;
                lineIndex: z.ZodOptional<z.ZodNumber>;
                manualGroupId: z.ZodOptional<z.ZodString>;
                rawText: z.ZodOptional<z.ZodString>;
                sourceBindings: z.ZodOptional<z.ZodArray<z.ZodObject<{
                    occurrenceId: z.ZodString;
                    sourceTokenIds: z.ZodArray<z.ZodString>;
                    sourceStart: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
                    sourceEnd: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
                }, z.core.$strip>>>;
                sourceOccurrenceId: z.ZodOptional<z.ZodString>;
                sourceTokenIds: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
                start: z.ZodCustom<import("./primitives.ts").Microseconds, import("./primitives.ts").Microseconds>;
                text: z.ZodString;
                timingSource: z.ZodOptional<z.ZodEnum<{
                    manual: "manual";
                    aligned: "aligned";
                    measured: "measured";
                }>>;
                translationSource: z.ZodOptional<z.ZodObject<{
                    translationAssetId: z.ZodString;
                    segmentId: z.ZodString;
                    text: z.ZodOptional<z.ZodString>;
                }, z.core.$strip>>;
            }, z.core.$loose>>;
            top: z.ZodOptional<z.ZodNumber>;
            width: z.ZodOptional<z.ZodNumber>;
        }, z.core.$loose>>;
        generationScope: z.ZodOptional<z.ZodLiteral<"bound-items">>;
        height: z.ZodOptional<z.ZodNumber>;
        id: z.ZodString;
        languageCode: z.ZodOptional<z.ZodNullable<z.ZodString>>;
        left: z.ZodOptional<z.ZodNumber>;
        sourceFilter: z.ZodOptional<z.ZodObject<{
            includeHiddenTracks: z.ZodOptional<z.ZodLiteral<true>>;
            includeMuted: z.ZodOptional<z.ZodLiteral<true>>;
        }, z.core.$strip>>;
        sourceTrackId: z.ZodCodec<z.ZodOptional<z.ZodNullable<z.ZodString>>, z.ZodNullable<z.ZodString>>;
        style: z.ZodOptional<z.ZodObject<{
            reveal: z.ZodOptional<z.ZodObject<{
                mode: z.ZodEnum<{
                    all: "all";
                    progressive: "progressive";
                }>;
                unit: z.ZodLiteral<"word">;
            }, z.core.$strict>>;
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
            align: z.ZodOptional<z.ZodEnum<{
                center: "center";
                left: "left";
                right: "right";
            }>>;
            backgroundColor: z.ZodOptional<z.ZodString>;
            backgroundOpacity: z.ZodOptional<z.ZodNumber>;
            backgroundRadius: z.ZodOptional<z.ZodNumber>;
            color: z.ZodOptional<z.ZodString>;
            decorationSlot: z.ZodOptional<z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>>;
            direction: z.ZodOptional<z.ZodEnum<{
                auto: "auto";
                ltr: "ltr";
                rtl: "rtl";
            }>>;
            displayMode: z.ZodOptional<z.ZodNullable<z.ZodEnum<{
                single: "single";
                stacked: "stacked";
            }>>>;
            fontFallbacks: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
            fontFamily: z.ZodOptional<z.ZodString>;
            fontSize: z.ZodOptional<z.ZodNumber>;
            fontStyle: z.ZodOptional<z.ZodUnion<readonly [z.ZodString, z.ZodObject<{
                italic: z.ZodOptional<z.ZodBoolean>;
                variant: z.ZodOptional<z.ZodString>;
                weight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
            }, z.core.$strip>]>>;
            fontWeight: z.ZodOptional<z.ZodUnion<readonly [z.ZodNumber, z.ZodString]>>;
            highlightColors: z.ZodOptional<z.ZodNullable<z.ZodArray<z.ZodString>>>;
            highlightUnit: z.ZodOptional<z.ZodEnum<{
                off: "off";
                line: "line";
                word: "word";
            }>>;
            letterSpacing: z.ZodOptional<z.ZodNumber>;
            lineHeight: z.ZodOptional<z.ZodNumber>;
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
            opacity: z.ZodOptional<z.ZodNumber>;
            rotation: z.ZodOptional<z.ZodNumber>;
            padding: z.ZodOptional<z.ZodNumber>;
            pacing: z.ZodOptional<z.ZodEnum<{
                auto: "auto";
                word: "word";
                phrase: "phrase";
            }>>;
            punctuationMode: z.ZodOptional<z.ZodEnum<{
                all: "all";
                none: "none";
                default: "default";
            }>>;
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
            wordGlow: z.ZodOptional<z.ZodNullable<z.ZodRecord<z.ZodString, z.ZodType<import("./primitives.ts").JsonValue, unknown, z.core.$ZodTypeInternals<import("./primitives.ts").JsonValue, unknown>>>>>;
            wordsPerPage: z.ZodOptional<z.ZodNullable<z.ZodNumber>>;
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
            }, z.core.$loose>>;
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
            }, z.core.$loose>>;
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
            }, z.core.$loose>>;
            preset: z.ZodOptional<z.ZodString>;
        }, z.core.$loose>>;
        top: z.ZodOptional<z.ZodNumber>;
        visible: z.ZodOptional<z.ZodBoolean>;
        width: z.ZodOptional<z.ZodNumber>;
    }, z.core.$loose>>;
}, z.core.$strip>;
export type StoredCaptionToken = z.infer<typeof storedCaptionTokenSchema>;
export type StoredCaptionCard = z.infer<typeof storedCaptionCardSchema>;
export type StoredCaptionTrack = z.infer<typeof storedCaptionTrackSchema>;
export type StoredCaptionModel = z.infer<typeof storedCaptionModelSchema>;
