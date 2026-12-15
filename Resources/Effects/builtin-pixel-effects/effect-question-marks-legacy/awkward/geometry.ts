export type AwkwardFaceGeometry = {
  readonly axis: readonly [number, number];
  readonly center: readonly [number, number];
  readonly chin: readonly [number, number];
  readonly height: number;
  readonly leftBrow: readonly [number, number];
  readonly leftCheek: readonly [number, number];
  readonly leftEye: readonly [number, number];
  readonly leftEyeOuter: readonly [number, number];
  readonly mouth: readonly [number, number];
  readonly rightBrow: readonly [number, number];
  readonly rightCheek: readonly [number, number];
  readonly rightEye: readonly [number, number];
  readonly rightEyeOuter: readonly [number, number];
  readonly width: number;
  readonly yaw: number;
};

type Point = readonly [number, number];

const LEFT_EYE = [33, 133, 159, 145] as const;
const RIGHT_EYE = [362, 263, 386, 374] as const;
const MOUTH = [61, 291, 13, 14] as const;

function distance(left: Point, right: Point): number {
  return Math.hypot(right[0] - left[0], right[1] - left[1]);
}

function midpoint(left: Point, right: Point): Point {
  return [(left[0] + right[0]) * 0.5, (left[1] + right[1]) * 0.5];
}

function average(points: readonly Point[]): Point {
  let x = 0;
  let y = 0;
  for (const point of points) {
    x += point[0];
    y += point[1];
  }
  return [x / points.length, y / points.length];
}

export function awkwardFaceGeometry(
  points: readonly (readonly number[])[],
  matrix: readonly number[],
  width: number,
  height: number,
): AwkwardFaceGeometry | null {
  if (
    points.length !== 478 ||
    matrix.length !== 16 ||
    !(width > 0) ||
    !(height > 0) ||
    !Number.isFinite(width) ||
    !Number.isFinite(height) ||
    matrix.some((value) => !Number.isFinite(value)) ||
    points.some(
      (point) =>
        point.length < 2 ||
        !Number.isFinite(point[0]) ||
        !Number.isFinite(point[1]),
    )
  )
    return null;

  const raster = (index: number): Point => [
    points[index][0] * width,
    points[index][1] * height,
  ];
  const leftEyeCenter = average(LEFT_EYE.map(raster));
  const rightEyeCenter = average(RIGHT_EYE.map(raster));
  const eyeDistance = distance(leftEyeCenter, rightEyeCenter);
  if (!(eyeDistance > 1)) return null;

  const center = midpoint(leftEyeCenter, rightEyeCenter);
  const axis: Point = [
    (rightEyeCenter[0] - leftEyeCenter[0]) / eyeDistance,
    (rightEyeCenter[1] - leftEyeCenter[1]) / eyeDistance,
  ];
  const normal: Point = [-axis[1], axis[0]];
  const local = (point: Point): Point => {
    const dx = point[0] - center[0];
    const dy = point[1] - center[1];
    return [dx * axis[0] + dy * axis[1], dx * normal[0] + dy * normal[1]];
  };

  const faceWidth = distance(raster(234), raster(454));
  const faceHeight = distance(raster(10), raster(152));
  if (!(faceWidth > 8) || !(faceHeight > 8)) return null;

  const mouthCorners = [raster(61), raster(291)] as const;
  const mouthWidth = distance(mouthCorners[0], mouthCorners[1]);
  if (!(mouthWidth > 1)) return null;

  return {
    axis,
    center,
    chin: local(raster(152)),
    height: faceHeight,
    leftBrow: local(raster(107)),
    leftCheek: local(raster(93)),
    leftEye: local(leftEyeCenter),
    leftEyeOuter: local(raster(33)),
    mouth: local(average(MOUTH.map(raster))),
    rightBrow: local(raster(336)),
    rightCheek: local(raster(323)),
    rightEye: local(rightEyeCenter),
    rightEyeOuter: local(raster(263)),
    width: faceWidth,
    yaw: Math.max(-0.75, Math.min(0.75, matrix[8])),
  };
}
