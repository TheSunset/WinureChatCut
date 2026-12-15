function numProp(props, key, fallback, min, max) {
  const value = props[key];
  return Number.isFinite(value) ? clamp(value, min, max) : fallback;
}

function clamp(v, lo, hi) {
  return Math.max(lo, Math.min(hi, v));
}

function springOvershoot(t, duration = 0.28, overshoot = 1.22) {
  if (t <= 0) return 0;
  if (t >= duration) return 1;
  const u = t / duration;
  const decay = Math.exp(-5.6 * u);
  const osc = Math.cos(u * Math.PI * 2.1);
  const raw = 1 - decay * osc;
  const boost =
    Math.sin(Math.min(1, u * 1.45) * Math.PI) * (overshoot - 1) * 0.9;
  return Math.max(0, raw + boost * Math.exp(-2.3 * u));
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
        return {
          centerX: (leftCheek[0] + rightCheek[0]) * 0.5 * 0.55 + eyeMidX * 0.45,
          eyeY: eyeMidY,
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
        faceWidth: fw,
        faceHeight: fh,
        roll,
      };
    }
  }
  return null;
}

// Crisp editorial flat geometric '?' glyph drawn cleanly in normalized units (-0.5..0.5).
// Pure vector flat design with soft offset drop shadow and hairline separation halo.
function drawFlatQuestionMark(ctx, size, fillColor, shadowColor) {
  const s = size;
  const strokeW = s * 0.195;

  const traceStem = () => {
    ctx.beginPath();
    ctx.moveTo(-0.215 * s, -0.205 * s);
    ctx.bezierCurveTo(
      -0.215 * s,
      -0.375 * s,
      -0.095 * s,
      -0.435 * s,
      0.025 * s,
      -0.435 * s,
    );
    ctx.bezierCurveTo(
      0.175 * s,
      -0.435 * s,
      0.255 * s,
      -0.345 * s,
      0.255 * s,
      -0.225 * s,
    );
    ctx.bezierCurveTo(
      0.255 * s,
      -0.105 * s,
      0.145 * s,
      -0.055 * s,
      0.065 * s,
      -0.005 * s,
    );
    ctx.bezierCurveTo(
      0.012 * s,
      0.028 * s,
      0.0 * s,
      0.058 * s,
      0.0 * s,
      0.12 * s,
    );
  };

  const dotY = 0.345 * s;
  const dotR = s * 0.102;

  // 1. Subtle crisp flat offset shadow for legibility on bright and dark footage.
  ctx.save();
  ctx.translate(s * 0.032, s * 0.055);
  ctx.lineCap = "round";
  ctx.lineJoin = "round";
  ctx.strokeStyle = shadowColor;
  ctx.lineWidth = strokeW;
  traceStem();
  ctx.stroke();
  ctx.fillStyle = shadowColor;
  ctx.beginPath();
  ctx.arc(0, dotY, dotR, 0, Math.PI * 2);
  ctx.fill();
  ctx.restore();

  // 2. Ultra-fine clean hairline halo for light backgrounds.
  ctx.save();
  ctx.lineCap = "round";
  ctx.lineJoin = "round";
  ctx.strokeStyle = "rgba(22, 20, 18, 0.18)";
  ctx.lineWidth = strokeW + Math.max(2, s * 0.042);
  traceStem();
  ctx.stroke();
  ctx.fillStyle = "rgba(22, 20, 18, 0.18)";
  ctx.beginPath();
  ctx.arc(0, dotY, dotR + Math.max(1, s * 0.021), 0, Math.PI * 2);
  ctx.fill();
  ctx.restore();

  // 3. Pure matte flat geometric fill.
  ctx.save();
  ctx.lineCap = "round";
  ctx.lineJoin = "round";
  ctx.strokeStyle = fillColor;
  ctx.lineWidth = strokeW;
  traceStem();
  ctx.stroke();
  ctx.fillStyle = fillColor;
  ctx.beginPath();
  ctx.arc(0, dotY, dotR, 0, Math.PI * 2);
  ctx.fill();
  ctx.restore();
}

// Five refined flat '?' marks in a balanced airy halo above the head (warm gold + crisp ivory + soft coral).
const MARKS = [
  {
    angleDeg: -72,
    radiusX: 1.32,
    radiusY: 0.78,
    sizeScale: 0.72,
    baseTiltDeg: -22,
    delay: 0.0,
    phase: 0.2,
    bobAmp: 0.03,
    rockDeg: 6.0,
    freq: 3.0,
    fill: "#FF8566",
    shadow: "rgba(38, 18, 12, 0.24)",
  },
  {
    angleDeg: -36,
    radiusX: 1.18,
    radiusY: 0.96,
    sizeScale: 0.88,
    baseTiltDeg: -12,
    delay: 0.06,
    phase: 1.7,
    bobAmp: 0.034,
    rockDeg: 5.2,
    freq: 2.7,
    fill: "#FFFFFF",
    shadow: "rgba(20, 20, 22, 0.22)",
  },
  {
    angleDeg: 0,
    radiusX: 1.0,
    radiusY: 1.16,
    sizeScale: 0.8,
    baseTiltDeg: 2,
    delay: 0.12,
    phase: 3.1,
    bobAmp: 0.03,
    rockDeg: 4.5,
    freq: 2.4,
    fill: "#FFD24C",
    shadow: "rgba(36, 26, 8, 0.24)",
  },
  {
    angleDeg: 36,
    radiusX: 1.18,
    radiusY: 0.96,
    sizeScale: 0.86,
    baseTiltDeg: 13,
    delay: 0.18,
    phase: 4.4,
    bobAmp: 0.034,
    rockDeg: 5.4,
    freq: 2.8,
    fill: "#FFFFFF",
    shadow: "rgba(20, 20, 22, 0.22)",
  },
  {
    angleDeg: 72,
    radiusX: 1.32,
    radiusY: 0.78,
    sizeScale: 0.7,
    baseTiltDeg: 23,
    delay: 0.24,
    phase: 5.6,
    bobAmp: 0.03,
    rockDeg: 6.0,
    freq: 3.1,
    fill: "#FF8566",
    shadow: "rgba(38, 18, 12, 0.24)",
  },
];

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
  if (!ctx) throw new Error("Question Marks requires Canvas 2D");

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

      const baseSize = clamp(
        head.faceWidth * 0.5 * sizeProp,
        26,
        Math.min(width, height) * 0.26,
      );
      const safePad = Math.max(6, Math.min(width, height) * 0.012);

      const arcOriginX = head.centerX + offsetX;
      const arcOriginY = head.eyeY - head.faceHeight * 0.14 + offsetY;
      const roll = head.roll * 0.42;

      const idealTopY = arcOriginY - head.faceHeight * 0.98 - baseSize * 0.5;
      const headroomDeficit = Math.max(0, safePad - idealTopY);
      const extraSpreadX =
        clamp(headroomDeficit / Math.max(20, head.faceHeight), 0, 0.65) * 0.24;

      const cosR = Math.cos(roll);
      const sinR = Math.sin(roll);

      for (let i = 0; i < MARKS.length; i++) {
        const m = MARKS[i];
        const localT = t - m.delay;
        if (localT <= 0) continue;

        const pop = springOvershoot(localT, 0.28, 1.22);
        if (pop <= 0.005) continue;
        const alpha = clamp(localT / 0.08, 0, 1);

        const settledT = Math.max(0, localT - 0.14) * speed;
        const bobY =
          Math.sin(settledT * m.freq + m.phase) * head.faceHeight * m.bobAmp;
        const wobbleRad =
          Math.sin(settledT * (m.freq * 0.92) + m.phase * 1.3) *
          ((m.rockDeg * Math.PI) / 180);

        const launchSlide = 1 - Math.exp(-9.5 * localT);
        const radScale = 0.74 + 0.26 * launchSlide;

        const ang = (m.angleDeg * Math.PI) / 180;
        const rx = head.faceWidth * (m.radiusX + extraSpreadX) * radScale;
        const ry = head.faceHeight * m.radiusY * radScale;

        const lx = Math.sin(ang) * rx;
        const ly = -Math.cos(ang) * ry + bobY;

        let px = arcOriginX + lx * cosR - ly * sinR;
        let py = arcOriginY + lx * sinR + ly * cosR;

        const drawSize = baseSize * m.sizeScale;
        const halfH = drawSize * 0.48;
        const halfW = drawSize * 0.36;
        const minY = safePad + halfH;
        if (py < minY) {
          const pushDown = minY - py;
          py = minY;
          if (m.angleDeg !== 0) {
            px += Math.sign(m.angleDeg) * pushDown * 0.48;
          }
        }
        px = clamp(px, safePad + halfW, width - safePad - halfW);
        py = clamp(py, minY, height - safePad - halfH);

        const totalRot = roll + (m.baseTiltDeg * Math.PI) / 180 + wobbleRad;

        ctx.save();
        ctx.globalAlpha = alpha;
        ctx.translate(px, py);
        ctx.rotate(totalRot);
        ctx.scale(pop, pop);
        drawFlatQuestionMark(ctx, drawSize, m.fill, m.shadow);
        ctx.restore();
      }
    },
    dispose() {
      canvas.remove();
    },
  };
}
