const DEFAULT_COLOR = "#9b8fc4";
const RIBBON_WIDTH = 0.34;
const OUTLINE_WIDTH = 0.022;
const SPRITE_SIZE = 384;
const SPRITE_EXTENT = 1.15;
const MAX_SPIRALS = 5;
const SECONDS_PER_TURN = 5.0;
const FACE_OFFSET = { x: -0.035, y: -0.075 };

const SPIRAL_LAYOUT = [
  { x: -0.66, y: 0.18, radius: 0.17, phase: 1.13 },
  { x: 0.47, y: 0.10, radius: 0.115, phase: 4.39 },
  { x: 0.78, y: 0.36, radius: 0.13, phase: 1.60 },
  { x: 0.78, y: -0.06, radius: 0.155, phase: 2.70 },
  { x: -0.32, y: -0.27, radius: 0.14, phase: 4.0 },
];

function createSpiralPoints() {
  // Sample a drawn, counter-wound strip with a loose outer corner and long tail.
  const segments = [
    [[0.12, -0.10], [-0.12, -0.04], [-0.09, 0.16], [0.10, 0.18]],
    [[0.10, 0.18], [0.42, 0.22], [0.58, 0.04], [0.50, -0.26]],
    [[0.50, -0.26], [0.42, -0.61], [0.06, -0.76], [-0.28, -0.60]],
    [[-0.28, -0.60], [-0.63, -0.44], [-0.76, -0.04], [-0.63, 0.28]],
    [[-0.63, 0.28], [-0.51, 0.59], [-0.19, 0.65], [0.27, 0.84]],
  ];
  const points = [];
  for (const [start, c1, c2, end] of segments) {
    for (let i = points.length ? 1 : 0; i <= 24; i++) {
      const t = i / 24;
      const u = 1 - t;
      const coordinate = (axis) =>
        u ** 3 * start[axis] + 3 * u ** 2 * t * c1[axis] +
        3 * u * t ** 2 * c2[axis] + t ** 3 * end[axis];
      points.push({ x: coordinate(0), y: coordinate(1) });
    }
  }
  return points;
}

const SPIRAL_POINTS = createSpiralPoints();

function numberProperty(props, key, fallback, min, max) {
  const value = props?.[key];
  return typeof value === "number" && Number.isFinite(value)
    ? Math.max(min, Math.min(max, value))
    : fallback;
}

function integerProperty(props, key, fallback, min, max) {
  return Math.round(numberProperty(props, key, fallback, min, max));
}

function parseColor(value) {
  if (typeof value !== "string") return [155, 143, 196];
  const text = value.trim().toLowerCase();
  const shortHex = text.match(/^#([0-9a-f]{3})$/);
  if (shortHex) {
    return [...shortHex[1]].map((digit) => parseInt(digit + digit, 16));
  }
  const longHex = text.match(/^#([0-9a-f]{6})$/);
  if (longHex) {
    const hex = longHex[1];
    return [0, 2, 4].map((offset) => parseInt(hex.slice(offset, offset + 2), 16));
  }
  const rgb = text.match(/^rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)/);
  if (rgb) {
    return rgb.slice(1, 4).map((channel) => Math.max(0, Math.min(255, Number(channel))));
  }
  return [155, 143, 196];
}

function mixColor(from, to, amount) {
  return from.map((channel, index) => channel + (to[index] - channel) * amount);
}

function colorCss(color, alpha = 1) {
  const channels = color.map((channel) => Math.round(channel));
  return `rgba(${channels[0]}, ${channels[1]}, ${channels[2]}, ${alpha})`;
}

function buildPalette(value) {
  const base = mixColor(parseColor(value), [133, 117, 219], 0.45);
  return {
    paper: colorCss(mixColor(base, [255, 254, 255], 0.91)),
    purple: colorCss(mixColor(base, [136, 130, 224], 0.65)),
    ink: "#494365",
    film: mixColor(base, [92, 72, 174], 0.7),
  };
}

function selectFace(faces, width, height) {
  if (!Array.isArray(faces)) return null;
  let selected = null;
  let largestArea = 0;

  for (const face of faces) {
    const bounds = face?.bounds;
    const keypoints = face?.keypoints;
    const leftEye = keypoints?.leftEye;
    const rightEye = keypoints?.rightEye;
    if (!bounds || !leftEye || !rightEye) continue;

    const { left, top, right, bottom } = bounds;
    const values = [left, top, right, bottom, leftEye.x, leftEye.y, rightEye.x, rightEye.y];
    if (!values.every(Number.isFinite) || right <= left || bottom <= top) continue;

    const eyes = [leftEye, rightEye].sort((a, b) => a.x - b.x);
    const eyeDx = (eyes[1].x - eyes[0].x) * width;
    const eyeDy = (eyes[1].y - eyes[0].y) * height;
    if (Math.hypot(eyeDx, eyeDy) < 1) continue;

    const area = (right - left) * (bottom - top);
    if (area <= largestArea) continue;
    largestArea = area;
    const roll = Math.max(-0.45, Math.min(0.45, Math.atan2(eyeDy, eyeDx) * 0.55));
    selected = {
      x: ((left + right) * width) / 2,
      top: top * height,
      width: (right - left) * width,
      height: (bottom - top) * height,
      roll,
    };
  }

  return selected;
}

function createPath(points, offsetX = 0, offsetY = 0) {
  const path = new Path2D();
  for (let index = 0; index < points.length; index++) {
    const x = points[index].x + offsetX;
    const y = points[index].y + offsetY;
    if (index === 0) path.moveTo(x, y);
    else path.lineTo(x, y);
  }
  return path;
}

function strokePath(ctx, path, style, width) {
  ctx.strokeStyle = style;
  ctx.lineWidth = width;
  ctx.stroke(path);
}

function createRibbonSprite(palette) {
  const sprite = document.createElement("canvas");
  sprite.width = sprite.height = SPRITE_SIZE;
  const ctx = sprite.getContext("2d");
  if (!ctx) throw new Error("Shuai requires Canvas 2D");
  const ribbon = createPath(SPIRAL_POINTS);
  const paper = createPath(SPIRAL_POINTS, FACE_OFFSET.x, FACE_OFFSET.y);
  const radius = SPRITE_SIZE / (2 * SPRITE_EXTENT);
  ctx.translate(SPRITE_SIZE / 2, SPRITE_SIZE / 2);
  ctx.scale(radius, radius);
  ctx.lineCap = "round";
  ctx.lineJoin = "round";

  // Broad paper face over a flat lavender edge; no tubular lighting.
  strokePath(ctx, ribbon, palette.ink, RIBBON_WIDTH + 2 * OUTLINE_WIDTH);
  strokePath(ctx, ribbon, palette.purple, RIBBON_WIDTH);
  strokePath(ctx, paper, palette.ink, RIBBON_WIDTH * 0.79 + OUTLINE_WIDTH);
  strokePath(ctx, paper, palette.paper, RIBBON_WIDTH * 0.79);

  // Printed halftone stays inside the sticker and is baked only on color changes.
  ctx.globalCompositeOperation = "source-atop";
  ctx.fillStyle = "rgba(58, 49, 100, 0.26)";
  const spacing = 0.052;
  for (let row = -22; row <= 22; row++) {
    for (let column = -22; column <= 22; column++) {
      ctx.beginPath();
      ctx.arc((column + (row & 1) * 0.5) * spacing, row * spacing,
        0.009, 0, Math.PI * 2);
      ctx.fill();
    }
  }
  return sprite;
}

function createFilm(palette) {
  const film = document.createElement("canvas");
  film.width = 512;
  film.height = 256;
  const ctx = film.getContext("2d");
  if (!ctx) throw new Error("Shuai requires Canvas 2D");
  ctx.translate(film.width / 2, film.height / 2);
  ctx.scale(film.width / 2, film.height / 2);
  const haze = ctx.createRadialGradient(0, -0.12, 0.05, 0, 0, 1);
  haze.addColorStop(0, colorCss(palette.film, 0.34));
  haze.addColorStop(0.35, colorCss(palette.film, 0.29));
  haze.addColorStop(0.65, colorCss(palette.film, 0.17));
  haze.addColorStop(0.85, colorCss(palette.film, 0.07));
  haze.addColorStop(1, colorCss(palette.film, 0));
  ctx.fillStyle = haze;
  ctx.fillRect(-1, -1, 2, 2);
  return film;
}

export default function mount({ root, input, props: initialProps, viewport }) {
  const canvas = root.querySelector("canvas");
  if (!canvas) throw new Error("Shuai requires a canvas");
  canvas.width = Math.max(1, Math.round(viewport?.width ?? 1));
  canvas.height = Math.max(1, Math.round(viewport?.height ?? 1));
  const ctx = canvas.getContext("2d");
  if (!ctx) throw new Error("Shuai requires Canvas 2D");

  let props = initialProps ?? {};
  let spriteColor;
  let sprite = null;
  let film = null;

  return {
    update({ props: next }) {
      props = next ?? {};
    },
    render({ timeSeconds, faceTracking }) {
      const { width, height } = canvas;
      ctx.setTransform(1, 0, 0, 1, 0, 0);
      ctx.globalAlpha = 1;
      ctx.globalCompositeOperation = "source-over";
      ctx.clearRect(0, 0, width, height);
      ctx.drawImage(input, 0, 0, width, height);

      const face = selectFace(faceTracking?.faces, width, height);
      const size = numberProperty(props, "size", 1, 0, 3);
      const count = integerProperty(props, "count", 5, 0, MAX_SPIRALS);
      if (!face || size <= 0 || count <= 0) return;

      const speed = numberProperty(props, "speed", 1, 0, 4);
      const offsetX = numberProperty(props, "offsetX", 0, -2, 2);
      const offsetY = numberProperty(props, "offsetY", 0, -2, 2);
      const time = Number.isFinite(timeSeconds) ? Math.max(0, timeSeconds) : 0;
      const animationTime = time * speed;
      const color = props.color ?? DEFAULT_COLOR;
      if (color !== spriteColor) {
        const palette = buildPalette(color);
        sprite = createRibbonSprite(palette);
        film = createFilm(palette);
        spriteColor = color;
      }

      const spin = -(animationTime * Math.PI * 2) / SECONDS_PER_TURN;
      const bodySway = face.width * 0.012 * Math.sin(animationTime * 1.45 + 0.4);
      const bodyBob = face.height * 0.011 * Math.sin(animationTime * 1.15 - 0.3);
      const cosRoll = Math.cos(face.roll);
      const sinRoll = Math.sin(face.roll);
      const pivotX = face.x;
      const pivotY = face.top + face.height * 0.5;

      ctx.save();
      ctx.translate(pivotX, pivotY);
      ctx.rotate(face.roll);
      const hazeWidth = face.width * 3.5 * size;
      const hazeHeight = face.height * 1.05 * size;
      ctx.drawImage(film,
        offsetX * face.width - hazeWidth / 2,
        (offsetY - 0.55) * face.height - hazeHeight / 2,
        hazeWidth, hazeHeight);
      ctx.restore();

      for (let index = 0; index < count; index++) {
        const spiral = SPIRAL_LAYOUT[index];
        const shellRadius = face.height * spiral.radius * size;
        const localX = (spiral.x + offsetX) * face.width + bodySway;
        const localY = (spiral.y - 0.5 + offsetY) * face.height + bodyBob;
        const shellSway =
          face.width * 0.014 * Math.cos(animationTime * 1.7 + spiral.phase * 1.3);
        const shellBob =
          face.height * 0.022 * Math.sin(animationTime * 2.1 + spiral.phase * 1.7);
        const centerX =
          pivotX + localX * cosRoll - localY * sinRoll + shellSway;
        const centerY =
          pivotY + localX * sinRoll + localY * cosRoll + shellBob;
        const projectedX =
          1 + Math.sin(animationTime * 1.85 + spiral.phase * 1.9) * 0.035;
        const projectedY =
          1 + Math.cos(animationTime * 2.15 + spiral.phase) * 0.028;
        const angle =
          spin +
          spiral.phase +
          face.roll +
          Math.sin(animationTime * 1.3 + spiral.phase) * 0.04;
        ctx.save();
        ctx.translate(centerX, centerY);
        ctx.rotate(angle);
        ctx.scale(shellRadius * projectedX, shellRadius * projectedY);
        ctx.drawImage(
          sprite,
          -SPRITE_EXTENT,
          -SPRITE_EXTENT,
          2 * SPRITE_EXTENT,
          2 * SPRITE_EXTENT,
        );
        ctx.restore();
      }
    },
    dispose() {
      if (sprite) sprite.width = sprite.height = 0;
      if (film) film.width = film.height = 0;
      sprite = film = null;
      canvas.remove();
    },
  };
}
