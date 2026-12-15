import { createHeadCamera, projectHeadPlane } from "../head-attachment.ts";

function numberProperty(props, key, fallback, min, max) {
  const value = props?.[key];
  return typeof value === "number" && Number.isFinite(value)
    ? Math.max(min, Math.min(max, value))
    : fallback;
}

export function doubtProjection(
  points,
  matrix,
  width,
  height,
  timeSeconds,
  props = {},
) {
  const camera = createHeadCamera(points, matrix, width, height);
  if (!camera) return null;
  const size = numberProperty(props, "size", 1, 0, 2);
  if (size === 0) return null;
  const offsetX = numberProperty(props, "offsetX", 0, -2, 2);
  const offsetY = numberProperty(props, "offsetY", 0, -2, 2);
  const speed = numberProperty(props, "speed", 1, 0, 4);
  const seconds = Number.isFinite(timeSeconds) ? Math.max(0, timeSeconds) : 0;
  const phase = (seconds * speed * Math.PI * 2) / 2.8;
  const heightCm = 6.1 * size;
  const transforms = [];
  const corners = [];
  for (const side of [-1, 1]) {
    const tilt = side * 0.035 + Math.sin(phase + side * 1.7) * 0.011;
    const cosine = Math.cos(tilt),
      sine = Math.sin(tilt);
    const center = [
      side * 3.95 * size + offsetX * 8.9,
      9.0 - offsetY * 8.9 + Math.sin(phase * 2 + side * 1.35) * 0.045,
      4.481535,
    ];
    const projected = projectHeadPlane(camera, {
      center,
      horizontal: [
        (cosine * heightCm * 1.23) / 100,
        (sine * heightCm * 1.23) / 100,
        0,
      ],
      vertical: [(sine * heightCm) / 100, (-cosine * heightCm) / 100, 0],
      bounds: [-42, -60, 42, 60],
    });
    if (!projected) return null;
    transforms.push(...projected.inverse);
    corners.push(...projected.corners);
  }
  return transforms.every(Number.isFinite) ? { transforms, corners } : null;
}

export const MARK_POINTS = [
  [-31, -19],
  [-31, -38],
  [-21, -50],
  [20, -50],
  [32, -38],
  [32, -12],
  [26, -3],
  [9, 14],
  [9, 50],
  [-12, 50],
  [-12, 5],
  [10, -17],
  [10, -28],
  [-10, -28],
  [-10, -19],
];
