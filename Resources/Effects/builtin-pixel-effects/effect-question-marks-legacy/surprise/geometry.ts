import { numberProperty } from "../face-frame.ts";
import { createHeadCamera, projectHeadPlane } from "../head-attachment.ts";

export function surprisePlanes(
  points: readonly (readonly number[])[] | null | undefined,
  matrix: readonly number[] | null | undefined,
  width: number,
  height: number,
  properties: Record<string, unknown>,
) {
  // Temple stickers retain the restrained temple perspective; above-head artwork
  // can use the helper's more distant artistic camera instead.
  const camera = createHeadCamera(points, matrix, width, height, 2);
  const size =
    Math.max(0, Math.min(250, numberProperty(properties, "size", 100))) / 100;
  if (!camera || size === 0) return null;
  const offsetX = numberProperty(properties, "offsetX", 0) * 0.14;
  const offsetY = numberProperty(properties, "offsetY", 0) * 0.18;
  const scale = (7.3 * size) / 74;
  return [-1, 1].map((side) => {
    const angle = side * 0.14;
    const cosine = Math.cos(angle),
      sine = Math.sin(angle);
    return projectHeadPlane(camera, {
      bounds: [-16, -50, 16, 42],
      center: [side * 7.1 + offsetX, 4.65 - offsetY, 5.5],
      horizontal: [cosine * scale * 1.3, -sine * scale * 1.3, 0],
      vertical: [-sine * scale, -cosine * scale, 0],
    });
  });
}
