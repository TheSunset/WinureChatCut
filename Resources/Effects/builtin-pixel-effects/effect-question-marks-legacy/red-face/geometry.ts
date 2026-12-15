const FACE_OVAL = [
  10, 338, 297, 332, 284, 251, 389, 356, 454, 323, 361, 288, 397, 365, 379, 378,
  400, 377, 152, 148, 176, 149, 150, 136, 172, 58, 132, 93, 234, 127, 162, 21,
  54, 103, 67, 109,
];
function numberProperty(
  properties: Record<string, unknown>,
  key: string,
  fallback: number,
  min: number,
  max: number,
) {
  const value = properties[key];
  return typeof value === "number" && Number.isFinite(value)
    ? Math.max(min, Math.min(max, value))
    : fallback;
}
export function redFaceGeometry(
  points: readonly (readonly number[])[] | null | undefined,
  width: number,
  height: number,
  properties: Record<string, unknown>,
) {
  if (
    !points ||
    points.length !== 478 ||
    ![width, height].every((n) => Number.isFinite(n) && n > 0)
  )
    return null;
  const required = [...FACE_OVAL, 33, 263].map((id) => points[id]);
  if (
    required.some(
      (p) => !p || p.length < 2 || !p.slice(0, 2).every(Number.isFinite),
    )
  )
    return null;
  const contour = FACE_OVAL.map((id) => [
    points[id][0] * width,
    points[id][1] * height,
  ]);
  const xs = contour.map((p) => p[0]),
    ys = contour.map((p) => p[1]);
  const left = Math.min(...xs),
    right = Math.max(...xs),
    top = Math.min(...ys),
    bottom = Math.max(...ys);
  const faceWidth = right - left,
    faceHeight = bottom - top;
  if (faceWidth < 2 || faceHeight < 2) return null;
  const size = numberProperty(properties, "size", 1, 0, 3),
    intensity = numberProperty(properties, "intensity", 1, 0, 2);
  if (size === 0 || intensity === 0) return null;
  const offsetX =
    numberProperty(properties, "offsetX", 0, -1.5, 1.5) * faceWidth;
  const offsetY =
    numberProperty(properties, "offsetY", 0, -1.5, 1.5) * faceHeight;
  const eyeY = (points[33][1] + points[263][1]) * height * 0.5;
  const headScale = numberProperty(properties, "headScale", 1.45, 1, 2.5);
  return {
    bounds: [
      left + offsetX,
      top + offsetY - faceHeight * 0.08,
      right + offsetX,
      bottom + offsetY,
    ],
    center: [
      (points[33][0] + points[263][0]) * width * 0.5 + offsetX,
      (points[33][1] + points[263][1]) * height * 0.5 +
        faceHeight * 0.05 +
        offsetY,
    ],
    contour: contour.flatMap(([x, y]) => [
      x + offsetX,
      y +
        offsetY -
        (y < eyeY
          ? (Math.max(0, eyeY - y) / Math.max(1, eyeY - top)) *
            faceHeight *
            0.08
          : 0),
    ]),
    destinationCenter: [
      (points[33][0] + points[263][0]) * width * 0.5 + offsetX,
      eyeY +
        faceHeight * 0.05 +
        offsetY -
        (faceHeight * 0.16 * (headScale - 1)) / 0.45,
    ],
    feather: Math.max(2, faceWidth * 0.05),
    intensity,
    radius: Math.max(faceWidth, faceHeight) * 0.78 * size,
    scale: headScale,
  };
}
