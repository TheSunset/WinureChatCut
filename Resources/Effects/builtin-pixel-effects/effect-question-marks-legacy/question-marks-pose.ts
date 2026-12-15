import { numberProperty } from "./face-frame.ts";
import {
  createHeadCamera,
  projectHeadPlane,
  type HeadPlane,
} from "./head-attachment.ts";

export function questionMarkPoses(
  timeSeconds: number,
  properties: Record<string, unknown>,
): number[] {
  const faceWidth = 14;
  const size = numberProperty(properties, "size", 44);
  const time =
    (Math.max(0, timeSeconds) * (numberProperty(properties, "speed", 35) + 5)) /
    40;
  const offsetX =
    (numberProperty(properties, "horizontalOffset", 60) - 60) * 0.04;
  const offsetY =
    (numberProperty(properties, "verticalOffset", 60) - 60) * 0.04;
  return Array.from({ length: 5 }, (_, i) => {
    const position = i - 2;
    const phase = time * Math.PI * 2 + i * 0.65;
    const elapsed = time - [0.086, 0.105, 0.15, 0.17, 0.19][i];
    const period = i === 4 ? 0.4 : 0.35;
    const envelope = Math.exp(-2 * elapsed - 6 * Math.max(0, elapsed - 0.4));
    const crest =
      elapsed > 0 && elapsed < 0.4
        ? 0.2 * Math.pow(Math.sin((elapsed * Math.PI) / 0.4), 2)
        : 0;
    const pop =
      elapsed > 0
        ? 1 - envelope * Math.cos((elapsed * Math.PI * 2) / period) + crest
        : 0;
    const x = faceWidth * (position * 0.48 + 0.02 + offsetX);
    const y =
      faceWidth *
      (-0.88 + position * position * 0.1 + offsetY + Math.sin(phase) * 0.018);
    const angle = [-1.2, -0.23, 0, 0.45, 0.85][i] + Math.sin(phase) * 0.08;
    const height =
      ((faceWidth * 0.43 * (i === 4 ? 0.93 : 1) * size) / 44) *
      (1 + Math.sin(phase) * 0.035);
    const pivot = height * 0.5 * (1 - pop);
    return [
      x - Math.sin(angle) * pivot,
      y + Math.cos(angle) * pivot,
      height * pop,
      angle,
    ];
  }).flat();
}

export function questionMarkPlanes(
  points: readonly (readonly number[])[] | null | undefined,
  matrix: readonly number[] | null | undefined,
  width: number,
  height: number,
  timeSeconds: number,
  properties: Record<string, unknown>,
): (HeadPlane | null)[] | null {
  const camera = createHeadCamera(points, matrix, width, height);
  if (!camera) return null;
  const poses = questionMarkPoses(timeSeconds, properties);
  return Array.from({ length: 5 }, (_, i) => {
    const [x, y, glyphHeight, angle] = poses.slice(i * 4, i * 4 + 4);
    if (glyphHeight < 0.001) return null;
    const cosine = Math.cos(angle),
      sine = Math.sin(angle),
      scale = glyphHeight / 100;
    return projectHeadPlane(camera, {
      center: [x, 2.663991 - y, 3.173422],
      horizontal: [cosine * scale, -sine * scale, 0],
      vertical: [-sine * scale, -cosine * scale, 0],
      bounds: [-50, -50, 50, 60],
    });
  });
}
