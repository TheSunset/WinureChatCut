import type { FaceObservation } from "../../../sdk/src/contracts/processing-results.js";

export type FaceFrame = {
  center: [number, number];
  axis: [number, number];
  scale: number;
  boxCenter: [number, number];
  faceHeight: number;
};

// A screen-space sticker frame, not a metric camera or a 3D head-pose estimate.
export function faceFrame(
  faces: readonly FaceObservation[] | null | undefined,
  width: number,
  height: number,
): FaceFrame | null {
  if (!faces?.length || !(width > 0 && height > 0)) return null;
  let selected: FaceObservation | null = null;
  let largest = 0;
  for (const face of faces) {
    const { left, top, right, bottom } = face.bounds;
    const eyes = [face.keypoints.leftEye, face.keypoints.rightEye];
    if (
      ![left, top, right, bottom, ...eyes.flatMap((p) => [p.x, p.y])].every(
        Number.isFinite,
      ) ||
      right <= left ||
      bottom <= top
    )
      continue;
    const area = (right - left) * (bottom - top);
    if (area > largest) {
      selected = face;
      largest = area;
    }
  }
  if (!selected) return null;
  const eyes = [selected.keypoints.leftEye, selected.keypoints.rightEye].sort(
    (a, b) => a.x - b.x,
  );
  const dx = (eyes[1].x - eyes[0].x) * width;
  const dy = (eyes[1].y - eyes[0].y) * height;
  const length = Math.hypot(dx, dy);
  if (length < 1) return null;
  return {
    center: [
      (eyes[0].x + eyes[1].x) * 0.5 * width,
      (eyes[0].y + eyes[1].y) * 0.5 * height,
    ],
    axis: [dx / length, dy / length],
    scale: (selected.bounds.right - selected.bounds.left) * width,
    boxCenter: [
      (selected.bounds.left + selected.bounds.right) * 0.5 * width,
      (selected.bounds.top + selected.bounds.bottom) * 0.5 * height,
    ],
    faceHeight: (selected.bounds.bottom - selected.bounds.top) * height,
  };
}

export function numberProperty(
  properties: Record<string, unknown>,
  key: string,
  fallback: number,
  min = 0,
  max = 100,
): number {
  const value = properties[key];
  return typeof value === "number" && Number.isFinite(value)
    ? Math.min(max, Math.max(min, value))
    : fallback;
}
