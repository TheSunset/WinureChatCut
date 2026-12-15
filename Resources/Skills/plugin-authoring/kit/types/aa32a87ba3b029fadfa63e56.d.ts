export type TextPaintGradientScope = "block" | "char" | "line";
export type TextPaintPatternKind = "brushed" | "dots" | "gingham" | "grain" | "stripes";
export type TextPaintTextureBlend = "multiply" | "normal" | "overlay" | "screen";
export interface TextGradientStop {
    color: string;
    offset: number;
    opacity?: number;
}
export type TextPaint = {
    color: string;
    opacity?: number;
    type: "solid";
} | {
    angleDeg?: number;
    kind: "linear" | "radial";
    scope?: TextPaintGradientScope;
    stops: TextGradientStop[];
    type: "gradient";
} | {
    angleDeg?: number;
    backgroundColor?: string;
    color: string;
    kind: TextPaintPatternKind;
    opacity?: number;
    scale?: number;
    type: "pattern";
} | {
    angleDeg?: number;
    blend?: TextPaintTextureBlend;
    presetId: string;
    scale?: number;
    type: "texture";
};
export type TextStrokeJoin = "bevel" | "miter" | "round";
export interface TextStrokeLayer {
    join?: TextStrokeJoin;
    paint: TextPaint;
    /** Stroke width relative to fontSize (e.g. 0.08 = 8% of fontSize). */
    width: number;
}
export interface TextShadowLayer {
    angleDeg: number;
    /** Blur radius relative to fontSize (0 = hard offset / 3D comic extrusion). */
    blur: number;
    /** Offset distance relative to fontSize. */
    distance: number;
    paint: TextPaint;
    /** Optional outline applied to the shadow layer itself (e.g. comic 3D text). */
    strokes?: TextStrokeLayer[];
}
export interface TextInnerShadowLayer {
    angleDeg: number;
    blur: number;
    distance: number;
    paint: TextPaint;
}
export type TextVisualEffect = {
    color?: string;
    intensity: number;
    radius: number;
    threshold?: number;
    type: "bloom";
} | {
    angleDeg: number;
    bevel?: number;
    depth: number;
    paint: TextPaint;
    type: "extrude3d";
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
    scanlines?: boolean;
    speed: number;
    type: "glitch";
} | {
    amplitude: number;
    frequency?: number;
    kind: "arc" | "bulge" | "flag" | "wave";
    speed?: number;
    type: "warp";
} | {
    amount: number;
    kind: "grain" | "halftone" | "paper";
    seed?: number;
    type: "distress";
};
export type TextBoxBackgroundShape = "bubble" | "none" | "pill" | "rect" | "ribbon" | "rounded-lines" | "slash" | "tape";
export type TextBoxBubbleTail = "bottom-center" | "bottom-left" | "bottom-right";
export interface TextBoxBackgroundBorder {
    color: string;
    style?: "dashed" | "solid";
    width: number;
}
export interface TextBoxBackground {
    backdropBlur?: number;
    border?: TextBoxBackgroundBorder;
    borderRadius?: number;
    boxShadow?: string;
    paddingX: number;
    paddingY: number;
    paint: TextPaint;
    shape: TextBoxBackgroundShape;
    skewDeg?: number;
    tailPosition?: TextBoxBubbleTail;
}
export type TextOrnamentScope = "block" | "char" | "line" | "word";
export type TextOrnamentLayer = "behind" | "front";
export type TextOrnamentFit = "9-slice" | "stretch" | "tile-x";
export type TextOrnamentCellAspect = "fit" | "min-square" | "square";
export type TextOrnamentPresetId = "brush-card" | "burst" | "flame" | "keycap" | "leaf-cluster" | "no-entry" | "ribbon" | "sparkles" | "tape-strip" | "tianzige";
export type TextOrnamentSvgShape = {
    d: string;
    fill?: string;
    opacity?: number;
    stroke?: string;
    strokeDasharray?: string;
    strokeLinecap?: "butt" | "round" | "square";
    strokeLinejoin?: "bevel" | "miter" | "round";
    strokeWidth?: number;
    type: "path";
} | {
    fill?: string;
    height: number;
    opacity?: number;
    rx?: number;
    stroke?: string;
    strokeDasharray?: string;
    strokeWidth?: number;
    type: "rect";
    width: number;
    x: number;
    y: number;
} | {
    cx: number;
    cy: number;
    fill?: string;
    opacity?: number;
    r: number;
    stroke?: string;
    strokeWidth?: number;
    type: "circle";
} | {
    fill?: string;
    opacity?: number;
    points: string;
    stroke?: string;
    strokeWidth?: number;
    type: "polygon";
} | {
    opacity?: number;
    stroke: string;
    strokeDasharray?: string;
    strokeLinecap?: "butt" | "round" | "square";
    strokeWidth?: number;
    type: "line";
    x1: number;
    x2: number;
    y1: number;
    y2: number;
};
export type TextOrnamentGraphic = {
    /** Optional preset palette override. */
    colors?: string[];
    /** Procedural pure-SVG ornament preset (zero raster images or sequence frames). */
    presetId: TextOrnamentPresetId;
    /** Optional organic edge roughening intensity in 0..1 (SVG turbulence). */
    roughen?: number;
    /** Optional deterministic motif/variant seed. */
    seed?: number;
    type: "preset";
} | {
    /** Bounded pure-SVG vector shapes (max 12); no raster images, scripts, or external URLs. */
    shapes: TextOrnamentSvgShape[];
    type: "inline";
    /** Coordinate box [minX, minY, width, height]. */
    viewBox: [number, number, number, number];
};
export type TextOrnamentPlacement = {
    /** Cell proportion rule (e.g. "square" for keycaps, tianzige, badges). */
    cellAspect?: TextOrnamentCellAspect;
    /** Horizontal width-adaptation strategy: stretch, 9-slice caps, or repeating tile-x. */
    fit?: TextOrnamentFit;
    /** Minimum ornament width in em (also reserves char advance when scope="char"). */
    minWidthEm?: number;
    mode: "backdrop";
    /** Offset in em [x, y]. */
    offsetEm?: [number, number];
    /** Padding around measured unit in em [top, right, bottom, left]. */
    padEm?: [number, number, number, number];
    /** Optional horizontal skew in degrees. */
    skewDeg?: number;
} | {
    /** "contour" anchors to first/last actual line edges; "bbox" uses outer bounding box. */
    anchorBasis?: "bbox" | "contour";
    mode: "anchor";
    /** Offset from anchor point in em [x, y]. */
    offsetEm?: [number, number];
    /** Rotation in degrees. */
    rotateDeg?: number;
    scaleX?: number;
    scaleY?: number;
    /** Uniform size in em (independent of character count). */
    sizeEm: number;
    targetPoint: TextAnchorPoint;
};
export interface TextOrnamentCycle {
    /** Per-unit vertical offset in em (cycled modulo length, skipping whitespace). */
    offsetYEm?: number[];
    /** Per-unit color palette override (cycled modulo length, skipping whitespace). */
    palette?: string[][];
    /** Per-unit rotation in degrees (cycled modulo length, skipping whitespace). */
    rotateDeg?: number[];
    /** Per-unit scale factor (cycled modulo length, skipping whitespace). */
    scale?: number[];
}
export interface TextOrnamentAnimation {
    intensity?: number;
    kind: "flicker" | "pop" | "sway" | "twinkle";
    speed?: number;
}
export interface TextOrnamentLayoutSpacing {
    /** Minimum per-character cell advance in em (prevents narrow Latin/punctuation overlap). */
    minCharAdvanceEm?: number;
    /** Minimum extra letter spacing in em. */
    minLetterSpacingEm?: number;
    /** Minimum CSS line-height multiplier (prevents multi-line ornament collision). */
    minLineHeight?: number;
}
export interface TextVectorOrnament {
    animate?: TextOrnamentAnimation;
    cycle?: TextOrnamentCycle;
    graphic: TextOrnamentGraphic;
    layer: TextOrnamentLayer;
    layoutSpacing?: TextOrnamentLayoutSpacing;
    opacity?: number;
    placement: TextOrnamentPlacement;
    scope: TextOrnamentScope;
}
export interface TextDecoration {
    background?: TextBoxBackground | null;
    effects?: TextVisualEffect[];
    fill?: TextPaint;
    innerShadows?: TextInnerShadowLayer[];
    ornaments?: TextVectorOrnament[];
    presetId?: string | null;
    shadows?: TextShadowLayer[];
    strokes?: TextStrokeLayer[];
    textDecoration?: "line-through" | "none" | "underline";
    textTransform?: "lowercase" | "none" | "uppercase";
}
export interface TextStyleRange {
    backgroundColor?: string;
    color?: string;
    decorOverride?: Partial<TextDecoration>;
    endOffset: number;
    fill?: TextPaint;
    fontFamily?: string;
    fontSizeScale?: number;
    fontWeight?: string;
    italic?: boolean;
    startOffset: number;
}
export type TextEasingPreset = "backOut" | "bounceOut" | "cubicOut" | "easeInOut" | "easeOut" | "expoOut" | "linear";
export type TextEasing = {
    name: TextEasingPreset;
    type: "preset";
} | {
    points: [number, number, number, number];
    type: "cubicBezier";
} | {
    damping: number;
    mass?: number;
    stiffness: number;
    type: "spring";
};
export interface TextMotionKeyframe {
    blurPx?: number;
    /** Normalized inset [top, right, bottom, left] in 0..1 for clip-path reveals. */
    clipInset?: [number, number, number, number];
    glowIntensity?: number;
    letterSpacingDelta?: number;
    /** Normalized progress in 0..1 within the motion phase. */
    offset: number;
    opacity?: number;
    rotateDeg?: number;
    scaleX?: number;
    scaleY?: number;
    skewXDeg?: number;
    /** Normalized SVG stroke draw progress in 0..1. */
    strokeDrawProgress?: number;
    /** Horizontal offset in px. */
    tx?: number;
    /** Vertical offset in px. */
    ty?: number;
}
export type TextMotionStaggerUnit = "block" | "char" | "line" | "word";
export type TextMotionStaggerOrder = "center" | "forward" | "random" | "reverse";
export interface TextMotionStagger {
    order?: TextMotionStaggerOrder;
    stepSec: number;
    unit: TextMotionStaggerUnit;
}
export interface TextMotionCursor {
    blinkHz?: number;
    char?: string;
    color?: string;
    enabled: boolean;
}
export interface TextMotionPhase {
    cursor?: TextMotionCursor;
    delaySec?: number;
    durationSec: number;
    easing?: TextEasing;
    keyframes?: TextMotionKeyframe[];
    presetId?: string;
    revealMode?: "all" | "typewriter";
    stagger?: TextMotionStagger;
}
export interface TextMotionLoopPhase extends Omit<TextMotionPhase, "cursor" | "revealMode"> {
    periodSec: number;
}
export interface TextMotion {
    in?: TextMotionPhase | null;
    loop?: TextMotionLoopPhase | null;
    out?: TextMotionPhase | null;
}
export type TextAnchorPoint = "bottom-center" | "bottom-left" | "bottom-right" | "center" | "middle-left" | "middle-right" | "top-center" | "top-left" | "top-right";
/** A text parameter a template exposes to the host and the user. */
export interface TextTemplateProperty {
    default: string;
    id: string;
    type: "text";
}
export interface TextTemplateAnchor {
    alignX?: "center" | "end" | "start";
    alignY?: "center" | "end" | "start";
    offsetX?: number;
    offsetY?: number;
    stretch?: "both" | "height" | "width";
}
export interface TextTemplateNodeBase<Anchor = TextTemplateAnchor> {
    anchor?: Anchor;
    clipOverflow?: boolean;
    id: string;
    motion?: TextMotion;
    rotationDeg?: number;
}
export interface TextSlotDefaultStyle {
    align?: "center" | "left" | "right";
    color?: string;
    decor?: TextDecoration;
    fontFamily: string;
    fontSize: number;
    fontWeight?: string;
    italic?: boolean;
    letterSpacing?: number;
    lineHeight?: number;
}
export interface TextTemplateGroupNode<Anchor = TextTemplateAnchor> extends TextTemplateNodeBase<Anchor> {
    align?: "center" | "end" | "start" | "stretch";
    background?: TextBoxBackground | null;
    children: TextTemplateNode<Anchor>[];
    gap?: number;
    kind: "group";
    layout: "overlay" | "stack-h" | "stack-v";
}
export interface TextTemplateSlotNode<Anchor = TextTemplateAnchor> extends TextTemplateNodeBase<Anchor> {
    defaultStyle: TextSlotDefaultStyle;
    fitMode?: "expand" | "shrink-to-fit" | "wrap";
    kind: "text-slot";
    maxWidth?: number;
    propertyId: string;
}
/** The host's existing text, with its typography, timing and editing identity. */
export interface TextTemplateContentNode<Anchor = TextTemplateAnchor> extends TextTemplateNodeBase<Anchor> {
    decor?: TextDecoration;
    kind: "text-content";
}
export interface TextTemplateDividerNode<Anchor = TextTemplateAnchor> extends TextTemplateNodeBase<Anchor> {
    borderRadius?: number;
    kind: "divider";
    length: number | "match-parent";
    orientation: "horizontal" | "vertical";
    paint: TextPaint;
    thickness: number;
}
export type TextSvgDecorPresetId = "arrow" | "autumn-leaves" | "exclamation" | "heart" | "pin" | "quote-close" | "quote-open" | "rays" | "sparkles" | "star" | "underline-swoosh";
/** Pure vector SVG ornament (built-in preset or path data); no raster sequence frames. */
export interface TextTemplateSvgDecorNode<Anchor = TextTemplateAnchor> extends TextTemplateNodeBase<Anchor> {
    fill?: TextPaint | "none";
    height: number;
    kind: "svg-decor";
    presetId?: TextSvgDecorPresetId;
    stroke?: {
        dasharray?: string;
        paint: TextPaint;
        width: number;
    };
    svgPath?: string;
    viewBox?: [number, number, number, number];
    width: number;
}
export type TextTemplateNode<Anchor = TextTemplateAnchor> = TextTemplateContentNode<Anchor> | TextTemplateDividerNode<Anchor> | TextTemplateGroupNode<Anchor> | TextTemplateSlotNode<Anchor> | TextTemplateSvgDecorNode<Anchor>;
export interface TextTemplateLayout {
    properties: TextTemplateProperty[];
    root: TextTemplateNode;
    templateId?: string | null;
}
export interface EnhancedTextFields {
    decor?: TextDecoration | null;
    motion?: TextMotion | null;
    styleRanges?: TextStyleRange[];
    template?: TextTemplateLayout | null;
}
