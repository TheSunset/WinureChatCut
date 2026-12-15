const curves = [
  [
    [40, -103],
    [65, -84],
    [68, -65],
  ],
  [
    [71, -38],
    [92, -24],
    [98, 2],
  ],
  [
    [106, 32],
    [90, 44],
    [72, 58],
  ],
  [
    [47, 78],
    [35, 105],
    [2, 102],
  ],
  [
    [-8, 100],
    [-10, 98],
    [-25, 98],
  ],
  [
    [-65, 101],
    [-92, 84],
    [-101, 49],
  ],
  [
    [-116, 12],
    [-109, -29],
    [-91, -55],
  ],
  [
    [-65, -86],
    [-29, -101],
    [0, -100],
  ],
];
const loops = [
  [-14, -7, 35, 54, -0.4],
  [8, -18, 42, 35, 0.8],
  [-18, 12, 25, 45, 0.5],
  [20, 8, 45, 34, -0.4],
  [1, 20, 43, 42, 0.2],
  [-26, -24, 45, 24, -0.4],
  [5, -34, 25, 35, -0.3],
  [22, -11, 38, 40, 0.3],
  [-8, -4, 26, 20, 1.3],
  [-4, 0, 15, 18, 0.5],
  [-6, -2, 12, 9, 0],
  [10, 4, 45, 49, 0.7],
  [-18, 0, 36, 39, -0.8],
  [-9, -8, 21, 29, 0.7],
  [10, -9, 26, 24, -0.5],
  [-4, 8, 20, 26, 0.3],
  [3, -17, 17, 25, -0.6],
  [-19, 1, 28, 18, 0.9],
  [12, 13, 22, 31, -0.2],
  [-1, -3, 10, 17, 0.8],
  [7, 1, 15, 12, -0.5],
];
const phaseAngles = [0, Math.PI, Math.PI * 0.75];
function rotate(x, y, angle) {
  const c = Math.cos(angle),
    s = Math.sin(angle);
  return [c * x - s * y, s * x + c * y];
}
function buildPaths() {
  const bubble = new Path2D();
  const points = [];
  bubble.moveTo(0, -100);
  let from = [0, -100];
  for (const [a, b, to] of curves) {
    bubble.bezierCurveTo(...a, ...b, ...to);
    for (let i = 0; i < 32; i++) {
      const t = i / 32,
        s = 1 - t;
      points.push(
        [0, 1].map(
          (k) =>
            s * s * s * from[k] +
            3 * s * s * t * a[k] +
            3 * s * t * t * b[k] +
            t * t * t * to[k],
        ),
      );
    }
    from = to;
  }
  bubble.closePath();
  const contour = new Path2D();
  points.forEach(([x, y], i) => {
    const before = points[(i + points.length - 1) % points.length],
      after = points[(i + 1) % points.length];
    const dx = after[0] - before[0],
      dy = after[1] - before[1],
      len = Math.hypot(dx, dy);
    const angle = Math.atan2(y, x),
      inset = 5 + Math.sin(angle * 37) * 0.2 + Math.sin(angle * 61) * 0.12;
    const p = [x - (dy / len) * inset, y + (dx / len) * inset];
    if (i === 0) contour.moveTo(...p);
    else contour.lineTo(...p);
  });
  contour.closePath();
  const scribbles = phaseAngles.map((phaseAngle, phase) => {
    const path = new Path2D();
    loops.forEach(([cx, cy, rx, ry, rotation], n) => {
      const center = [
        cx + phase * Math.sin(n * 2.7) * 3,
        cy + phase * Math.cos(n * 1.8) * 3,
      ];
      for (let i = 0; i <= 160; i++) {
        const angle = (i / 160) * Math.PI * 2;
        const hand =
          Math.sin(angle * 5 + n) * 0.55 +
          Math.sin(angle * 9 + n * 2) * 0.3 +
          Math.sin(angle * 17 + n) * 0.12;
        const radius = 1 + hand / Math.min(rx, ry);
        const q = rotate(
          Math.cos(angle) * rx * radius,
          Math.sin(angle) * ry * radius,
          rotation + phase * Math.sin(n) * 0.18,
        );
        const p = rotate(q[0] + center[0], q[1] + center[1], phaseAngle);
        if (i === 0) path.moveTo(...p);
        else path.lineTo(...p);
      }
      path.closePath();
    });
    for (const [a, b] of [
      [
        [-68, 26],
        [-14, 68],
      ],
      [
        [-53, 53],
        [25, 69],
      ],
    ]) {
      path.moveTo(...rotate(...a, phaseAngle));
      path.lineTo(...rotate(...b, phaseAngle));
    }
    return path;
  });
  return { bubble, contour, scribbles };
}
function property(props, key, fallback, min, max) {
  const n = props[key];
  return typeof n === "number" && Number.isFinite(n)
    ? Math.max(min, Math.min(max, n))
    : fallback;
}
function frame(faces, width, height) {
  let selected = null,
    largest = 0;
  for (const face of faces ?? []) {
    const { left, right, top, bottom } = face.bounds;
    const eyes = [face.keypoints.leftEye, face.keypoints.rightEye].sort(
      (a, b) => a.x - b.x,
    );
    if (
      ![left, right, top, bottom, ...eyes.flatMap((p) => [p.x, p.y])].every(
        Number.isFinite,
      ) ||
      right <= left ||
      bottom <= top
    )
      continue;
    const dx = (eyes[1].x - eyes[0].x) * width,
      dy = (eyes[1].y - eyes[0].y) * height;
    if (Math.hypot(dx, dy) < 1) continue;
    const area = (right - left) * (bottom - top);
    if (area <= largest) continue;
    largest = area;
    const eyeX = ((eyes[0].x + eyes[1].x) * width) / 2;
    selected = {
      x: (((left + right) * width) / 2) * 0.68 + eyeX * 0.32,
      y: ((eyes[0].y + eyes[1].y) * height) / 2,
      scale: (right - left) * width,
      roll: Math.atan2(dy, dx) * 0.2,
    };
  }
  return selected;
}
export default function mount({ root, input, props: initialProps, viewport }) {
  const canvas = root.querySelector("canvas");
  canvas.width = viewport.width;
  canvas.height = viewport.height;
  const ctx = canvas.getContext("2d");
  if (!ctx) throw new Error("Brain Confusion requires Canvas 2D");
  const { bubble, contour, scribbles } = buildPaths();
  let props = initialProps ?? {};
  return {
    update({ props: next }) {
      props = next ?? {};
    },
    render({ timeSeconds, faceTracking }) {
      const { width, height } = canvas;
      ctx.resetTransform();
      ctx.clearRect(0, 0, width, height);
      ctx.drawImage(input, 0, 0, width, height);
      const face = frame(faceTracking?.faces, width, height);
      const size = property(props, "size", 1, 0, 3);
      if (!face || size === 0) return;
      const x = property(props, "offsetX", -0.82, -3, 3),
        y = property(props, "offsetY", -0.82, -3, 3);
      const speed = property(props, "speed", 1, 0, 4);
      const phase = Math.floor(Math.max(0, timeSeconds) * 5 * speed) % 3;
      const c = Math.cos(face.roll),
        s = Math.sin(face.roll);
      ctx.save();
      ctx.translate(
        face.x + face.scale * (c * x - s * y),
        face.y + face.scale * (s * x + c * y),
      );
      ctx.rotate(face.roll);
      const scale = (face.scale * 0.9 * size) / 210;
      ctx.scale(scale, scale);
      ctx.fillStyle = "#fff";
      ctx.strokeStyle = "rgb(77,46,36)";
      ctx.lineJoin = "round";
      ctx.lineCap = "round";
      ctx.fill(bubble);
      ctx.lineWidth = 1.7;
      ctx.stroke(contour);
      for (const [cx, cy, rx, ry, angle, inset] of [
        [80, 86, 13, 10, -0.4, 3],
        [109, 101, 10, 9.3, -0.35, 2.8],
      ]) {
        ctx.beginPath();
        ctx.ellipse(cx, cy, rx, ry, angle, 0, Math.PI * 2);
        ctx.fill();
        ctx.beginPath();
        ctx.ellipse(cx, cy, rx - inset, ry - inset, angle, 0, Math.PI * 2);
        ctx.lineWidth = 1.5;
        ctx.stroke();
      }
      ctx.save();
      ctx.clip(bubble);
      ctx.lineWidth = 1.5;
      ctx.stroke(scribbles[phase]);
      ctx.restore();
      ctx.restore();
    },
    dispose() {
      canvas.remove();
    },
  };
}
