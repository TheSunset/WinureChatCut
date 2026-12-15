import { BRAIN_TANGLE_URI } from "./atlas-data.js";

function numProp(props, key, fallback, min, max) {
  const v = props && props[key];
  return typeof v === "number" && Number.isFinite(v)
    ? Math.max(min, Math.min(max, v))
    : fallback;
}

function clamp(v, lo, hi) {
  return Math.max(lo, Math.min(hi, v));
}

function springOvershoot(t, duration = 0.3, overshoot = 1.24) {
  if (t <= 0) return 0;
  if (t >= duration) return 1;
  const u = t / duration;
  const decay = Math.exp(-5.4 * u);
  const osc = Math.cos(u * Math.PI * 2.15);
  const raw = 1 - decay * osc;
  const boost =
    Math.sin(Math.min(1, u * 1.45) * Math.PI) * (overshoot - 1) * 0.92;
  return Math.max(0, raw + boost * Math.exp(-2.2 * u));
}

function meanLm(points, indices, w, h) {
  let x = 0;
  let y = 0;
  for (let i = 0; i < indices.length; i++) {
    const p = points[indices[i]];
    x += p[0] * w;
    y += p[1] * h;
  }
  return [x / indices.length, y / indices.length];
}

function extractHeadFrame(faceAnalysis, faceTracking, w, h) {
  const pts =
    faceAnalysis && faceAnalysis.landmarks && faceAnalysis.landmarks[0];
  if (pts && pts.length >= 468) {
    let leftEye = meanLm(pts, [33, 133, 159, 145], w, h);
    let rightEye = meanLm(pts, [362, 263, 386, 374], w, h);
    if (leftEye[0] > rightEye[0]) {
      const tmp = leftEye;
      leftEye = rightEye;
      rightEye = tmp;
    }
    const eyeDx = rightEye[0] - leftEye[0];
    const eyeDy = rightEye[1] - leftEye[1];
    const eyeDist = Math.hypot(eyeDx, eyeDy);
    if (eyeDist > 2) {
      const leftCheek = [pts[234][0] * w, pts[234][1] * h];
      const rightCheek = [pts[454][0] * w, pts[454][1] * h];
      const forehead = [pts[10][0] * w, pts[10][1] * h];
      const chin = [pts[152][0] * w, pts[152][1] * h];
      const faceWidth = Math.hypot(
        rightCheek[0] - leftCheek[0],
        rightCheek[1] - leftCheek[1],
      );
      const faceHeight = Math.hypot(
        chin[0] - forehead[0],
        chin[1] - forehead[1],
      );
      if (faceWidth > 8 && faceHeight > 8) {
        const roll = clamp(Math.atan2(eyeDy, eyeDx), -0.45, 0.45);
        const eyeMidX = (leftEye[0] + rightEye[0]) * 0.5;
        const eyeMidY = (leftEye[1] + rightEye[1]) * 0.5;
        const upX = Math.sin(roll);
        const upY = -Math.cos(roll);
        const crownX = forehead[0] + upX * faceHeight * 0.17;
        const crownY = forehead[1] + upY * faceHeight * 0.17;
        return {
          centerX: (leftCheek[0] + rightCheek[0]) * 0.5 * 0.55 + eyeMidX * 0.45,
          eyeY: eyeMidY,
          foreheadX: forehead[0],
          foreheadY: forehead[1],
          crownX,
          crownY,
          faceWidth,
          faceHeight,
          roll,
        };
      }
    }
  }
  const faces = faceTracking && faceTracking.faces;
  if (Array.isArray(faces) && faces.length) {
    let best = null;
    let bestArea = 0;
    for (const f of faces) {
      if (!f || !f.bounds || !f.keypoints) continue;
      const b = f.bounds;
      const area = (b.right - b.left) * (b.bottom - b.top);
      if (area > bestArea) {
        best = f;
        bestArea = area;
      }
    }
    if (best) {
      const b = best.bounds;
      const fw = (b.right - b.left) * w;
      const fh = (b.bottom - b.top) * h;
      const le = best.keypoints.leftEye;
      const re = best.keypoints.rightEye;
      const roll =
        le && re
          ? clamp(Math.atan2((re.y - le.y) * h, (re.x - le.x) * w), -0.45, 0.45)
          : 0;
      const cx = (b.left + b.right) * 0.5 * w;
      const topY = b.top * h;
      return {
        centerX: cx,
        eyeY: le && re ? (le.y + re.y) * 0.5 * h : topY + fh * 0.38,
        foreheadX: cx,
        foreheadY: topY + fh * 0.08,
        crownX: cx,
        crownY: topY - fh * 0.06,
        faceWidth: fw,
        faceHeight: fh,
        roll,
      };
    }
  }
  return null;
}

async function loadImage(dataUri) {
  const img = new Image();
  img.src = dataUri;
  await img.decode();
  return img;
}

// Deterministic pseudo-random for 8fps hand-drawn cel line-boil.
function boilHash(step, seed) {
  const x = Math.sin(step * 127.1 + seed * 311.7) * 43758.5453;
  return (x - Math.floor(x)) * 2 - 1;
}

export default async function mount({
  root,
  input,
  viewport,
  props: initialProps,
}) {
  const { width, height } = viewport;
  const canvas = root.querySelector("canvas");
  canvas.width = width;
  canvas.height = height;
  const ctx = canvas.getContext("2d");
  if (!ctx) throw new Error("Brain Confusion requires Canvas 2D");

  const stickerImg = await loadImage(BRAIN_TANGLE_URI);
  let props = initialProps || {};

  return {
    update({ props: nextProps }) {
      props = nextProps || {};
    },
    render({ timeSeconds, faceAnalysis, faceTracking }) {
      ctx.resetTransform();
      ctx.clearRect(0, 0, width, height);
      ctx.drawImage(input, 0, 0, width, height);

      const head = extractHeadFrame(faceAnalysis, faceTracking, width, height);
      const sizeProp = numProp(props, "size", 1, 0, 2.2);
      if (!head || sizeProp <= 0.001) return;

      const speed = numProp(props, "speed", 1, 0.2, 3);
      const offsetX = numProp(props, "offsetX", 0, -1.5, 1.5) * head.faceWidth;
      const offsetY = numProp(props, "offsetY", 0, -1.5, 1.5) * head.faceHeight;
      const t = Math.max(0, Number.isFinite(timeSeconds) ? timeSeconds : 0);

      const drawSize = clamp(
        head.faceWidth * 1.46 * sizeProp,
        64,
        Math.min(width, height) * 0.45,
      );
      const safePad = Math.max(10, Math.min(width, height) * 0.03);
      const roll = head.roll * 0.3;
      const cosR = Math.cos(roll);
      const sinR = Math.sin(roll);

      // Anchor beside upper-right temple with trailing thought dots aimed toward temple.
      const lx = head.faceWidth * 1.15;
      const ly = -head.faceHeight * 0.34;
      const floatY = Math.sin(t * 2.8 * speed) * head.faceHeight * 0.028;
      const floatX = Math.cos(t * 2.1 * speed) * head.faceWidth * 0.016;

      let px =
        head.centerX + offsetX + (lx + floatX) * cosR - (ly + floatY) * sinR;
      let py =
        head.eyeY + offsetY + (lx + floatX) * sinR + (ly + floatY) * cosR;

      const half = drawSize * 0.47;
      px = clamp(px, safePad + half, width - safePad - half);
      py = clamp(py, safePad + half, height - safePad - half);

      const pop = springOvershoot(t, 0.32, 1.18);
      if (pop <= 0.005) return;
      const alpha = clamp(t / 0.08, 0, 1);

      const boilStep = Math.floor(t * 8 * speed);
      const boilRockRad = boilHash(boilStep, 1) * ((2.5 * Math.PI) / 180);
      const boilSquash = boilHash(boilStep, 2) * 0.022;
      const boilDx = boilHash(boilStep, 3) * 1.15;
      const boilDy = boilHash(boilStep, 4) * 1.15;

      const pivotX = -drawSize * 0.32;
      const pivotY = drawSize * 0.34;

      ctx.imageSmoothingEnabled = true;
      ctx.imageSmoothingQuality = "high";
      ctx.save();
      ctx.globalAlpha = alpha;
      ctx.translate(px + boilDx + pivotX, py + boilDy + pivotY);
      ctx.rotate(roll + boilRockRad + Math.sin(t * 2.4 * speed) * 0.024);
      ctx.scale(pop * (1 + boilSquash), pop * (1 - boilSquash));
      ctx.translate(-pivotX, -pivotY);

      ctx.shadowColor = "rgba(20, 22, 30, 0.30)";
      ctx.shadowBlur = Math.max(5, drawSize * 0.1);
      ctx.shadowOffsetX = drawSize * 0.02;
      ctx.shadowOffsetY = drawSize * 0.045;

      ctx.drawImage(
        stickerImg,
        -drawSize * 0.5,
        -drawSize * 0.5,
        drawSize,
        drawSize,
      );
      ctx.restore();
    },
    dispose() {
      canvas.remove();
    },
  };
}
