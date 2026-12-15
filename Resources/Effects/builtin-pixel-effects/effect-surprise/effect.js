import { EXCLAMATION_URI } from "./atlas-data.js";

function numProp(props, key, fallback, min, max) {
  const value = props[key];
  return Number.isFinite(value) ? clamp(value, min, max) : fallback;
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

function easeOutBack(t, duration = 0.28, s = 2.1) {
  if (t <= 0) return 0;
  if (t >= duration) return 1;
  const u = t / duration - 1;
  return 1 + (s + 1) * u * u * u + s * u * u;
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

function drawImpactRays(ctx, cx, cy, side, scale, burstAlpha, size) {
  if (burstAlpha <= 0.01) return;
  const rightRays = [
    { deg: -46, inner: 0.34, outer: 0.7, w: 0.05 },
    { deg: -22, inner: 0.38, outer: 0.88, w: 0.064 },
    { deg: 2, inner: 0.38, outer: 0.84, w: 0.058 },
    { deg: 26, inner: 0.36, outer: 0.72, w: 0.048 },
  ];
  ctx.save();
  ctx.translate(cx, cy);
  ctx.globalAlpha = burstAlpha;

  for (let i = 0; i < rightRays.length; i++) {
    const r = rightRays[i];
    const rightRad = (r.deg * Math.PI) / 180;
    const ang = side > 0 ? rightRad : Math.PI - rightRad;
    const r0 = size * r.inner * (0.74 + 0.26 * scale);
    const r1 = size * r.outer * (0.64 + 0.42 * scale);
    const halfW = size * r.w * 0.56;

    ctx.save();
    ctx.rotate(ang);
    ctx.beginPath();
    ctx.moveTo(r0, 0);
    ctx.lineTo(r0 + (r1 - r0) * 0.36, -halfW);
    ctx.lineTo(r1, 0);
    ctx.lineTo(r0 + (r1 - r0) * 0.36, halfW);
    ctx.closePath();

    ctx.shadowColor = "rgba(24, 12, 2, 0.44)";
    ctx.shadowBlur = Math.max(2, size * 0.06);
    ctx.shadowOffsetY = size * 0.025;
    ctx.fillStyle = "#fffef8";
    ctx.fill();
    ctx.lineWidth = Math.max(1.3, size * 0.023);
    ctx.strokeStyle = "rgba(42, 24, 8, 0.82)";
    ctx.stroke();
    ctx.restore();
  }
  ctx.restore();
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
  if (!ctx) throw new Error("Surprise requires Canvas 2D");

  const stickerImg = await loadImage(EXCLAMATION_URI);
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

      const burstProp = numProp(props, "burstIntensity", 1, 0, 1.5);
      const offsetX = numProp(props, "offsetX", 0, -1.5, 1.5) * head.faceWidth;
      const offsetY = numProp(props, "offsetY", 0, -1.5, 1.5) * head.faceHeight;
      const t = Math.max(0, Number.isFinite(timeSeconds) ? timeSeconds : 0);

      const drawSize = clamp(
        head.faceWidth * 0.96 * sizeProp,
        38,
        Math.min(width, height) * 0.36,
      );
      const safePad = Math.max(7, Math.min(width, height) * 0.022);
      const roll = head.roll * 0.4;
      const cosR = Math.cos(roll);
      const sinR = Math.sin(roll);

      const pop = springOvershoot(t, 0.28, 1.32);
      const alpha = clamp(t / 0.06, 0, 1);

      const entryBurst =
        t < 0.45
          ? Math.sin(clamp(t / 0.4, 0, 1) * Math.PI) *
            (1 - clamp((t - 0.14) / 0.34, 0, 1) * 0.4)
          : 0;
      const pulsePhase = ((t - 0.12 + 0.88) % 0.88) / 0.88;
      const echoBurst =
        t >= 0.35
          ? Math.exp(-Math.pow((pulsePhase - 0.0) / 0.16, 2)) * 0.62 +
            Math.exp(-Math.pow((pulsePhase - 1.0) / 0.16, 2)) * 0.62 +
            0.38
          : 0;
      const burstAlpha = clamp(
        Math.max(entryBurst, echoBurst) * burstProp * alpha,
        0,
        0.98,
      );
      const burstExpand =
        t < 0.38
          ? easeOutBack(t, 0.22, 1.4)
          : 0.88 + 0.16 * Math.cos((t - 1.0) * 7.1);

      const settleJump =
        Math.sin(clamp(t / 0.26, 0, 1) * Math.PI) * head.faceHeight * 0.1;
      const idleBob = Math.sin(t * 7.2) * head.faceHeight * 0.018;
      const idleScalePulse =
        1 + Math.exp(-Math.pow(((t - 1.0) % 0.88) / 0.12, 2)) * 0.07;

      const sides = [-1, 1];
      ctx.imageSmoothingEnabled = true;
      ctx.imageSmoothingQuality = "high";

      for (let i = 0; i < 2; i++) {
        const side = sides[i];
        const lx = side * head.faceWidth * 1.02;
        const ly =
          -head.faceHeight * 0.44 - settleJump + idleBob * (i === 0 ? 1 : -0.8);

        let px = head.centerX + offsetX + lx * cosR - ly * sinR;
        let py = head.eyeY + offsetY + lx * sinR + ly * cosR;

        const halfW = drawSize * 0.25;
        const halfH = drawSize * 0.46;
        px = clamp(px, safePad + halfW, width - safePad - halfW);
        py = clamp(py, safePad + halfH, height - safePad - halfH);

        drawImpactRays(
          ctx,
          px,
          py - drawSize * 0.04,
          side,
          burstExpand,
          burstAlpha,
          drawSize,
        );

        const tiltRad =
          roll +
          side * ((15.5 * Math.PI) / 180) +
          Math.sin(t * 14 + i * 2.1) * 0.03;
        const slamStretch = Math.exp(-t * 9.5) * Math.sin(t * 24) * 0.14;
        const sx = pop * idleScalePulse * (1 - slamStretch * 0.7);
        const sy = pop * idleScalePulse * (1 + slamStretch);

        ctx.save();
        ctx.globalAlpha = alpha;
        ctx.translate(px, py);
        ctx.rotate(tiltRad);
        ctx.scale(sx, sy);

        ctx.shadowColor = "rgba(32, 14, 2, 0.40)";
        ctx.shadowBlur = Math.max(4, drawSize * 0.13);
        ctx.shadowOffsetX = side * drawSize * 0.025;
        ctx.shadowOffsetY = drawSize * 0.055;

        ctx.drawImage(
          stickerImg,
          -drawSize * 0.5,
          -drawSize * 0.5,
          drawSize,
          drawSize,
        );
        ctx.restore();
      }
    },
    dispose() {
      canvas.remove();
    },
  };
}
