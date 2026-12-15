type Point3 = readonly [number, number, number];
export type HeadCamera = {
  readonly cameraOffset: number;
  readonly focal: number;
  readonly matrix: readonly number[];
  readonly principal: readonly [number, number];
};
export type HeadPlane = {
  readonly corners: [number, number][];
  readonly homography: number[];
  readonly inverse: number[];
};

function transform(
  matrix: readonly number[],
  point: Point3,
  direction = false,
): [number, number, number] {
  return [0, 1, 2].map(
    (row) =>
      matrix[row] * point[0] +
      matrix[4 + row] * point[1] +
      matrix[8 + row] * point[2] +
      (direction ? 0 : matrix[12 + row]),
  ) as [number, number, number];
}

function inverse(matrix: readonly number[]): number[] | null {
  const [a, b, c, d, e, f, g, h, i] = matrix;
  const adjugate = [
    e * i - f * h,
    c * h - b * i,
    b * f - c * e,
    f * g - d * i,
    a * i - c * g,
    c * d - a * f,
    d * h - e * g,
    b * g - a * h,
    a * e - b * d,
  ];
  const determinant = a * adjugate[0] + b * adjugate[3] + c * adjugate[6];
  if (!Number.isFinite(determinant) || Math.abs(determinant) < 1e-9)
    return null;
  return adjugate.map((value) => value / determinant);
}

function cameraPoint(
  camera: Pick<HeadCamera, "matrix" | "cameraOffset">,
  point: Point3,
): [number, number, number] {
  const result = transform(camera.matrix, point);
  result[2] += camera.cameraOffset;
  return result;
}

export function createHeadCamera(
  points: readonly (readonly number[])[] | null | undefined,
  matrix: readonly number[] | null | undefined,
  width: number,
  height: number,
  distanceMultiplier = 4,
): HeadCamera | null {
  if (
    !points ||
    points.length !== 478 ||
    !matrix ||
    matrix.length !== 16 ||
    matrix[14] >= -0.1 ||
    !matrix.every(Number.isFinite) ||
    ![width, height].every((value) => Number.isFinite(value) && value > 0) ||
    !Number.isFinite(distanceMultiplier) ||
    distanceMultiplier < 1
  )
    return null;
  const eyes = [33, 263].map((id) => points[id]);
  if (
    eyes.some(
      (p) => !p || p.length < 2 || !p.slice(0, 2).every(Number.isFinite),
    )
  )
    return null;
  // Match MediaPipe canonical outer-eye positions in centimetres. The longer
  // artistic camera distance keeps above-head cards' perspective restrained.
  const cameraOffset = -Math.abs(matrix[14]) * (distanceMultiplier - 1);
  const camera = { matrix, cameraOffset };
  const metricEyes = [-1, 1].map((side) =>
    cameraPoint(camera, [side * 4.445859, 2.663991, 3.173422]),
  );
  if (metricEyes.some((p) => p[2] >= -0.1)) return null;
  const normalized = metricEyes.map(([x, y, z]) => [x / -z, -y / -z]);
  const observed = eyes.map(([x, y]) => [x * width, y * height]);
  const metricDistance = Math.hypot(
    normalized[1][0] - normalized[0][0],
    normalized[1][1] - normalized[0][1],
  );
  const pixelDistance = Math.hypot(
    observed[1][0] - observed[0][0],
    observed[1][1] - observed[0][1],
  );
  if (metricDistance < 1e-5 || pixelDistance < 2) return null;
  const focal = pixelDistance / metricDistance;
  const principal = [0, 1].map(
    (axis) =>
      (observed[0][axis] +
        observed[1][axis] -
        focal * (normalized[0][axis] + normalized[1][axis])) /
      2,
  ) as [number, number];
  return { matrix, cameraOffset, focal, principal };
}

export function projectHeadPlane(
  camera: HeadCamera,
  plane: {
    readonly bounds: readonly [number, number, number, number];
    readonly center: Point3;
    readonly horizontal: Point3;
    readonly vertical: Point3;
  },
): HeadPlane | null {
  const center = cameraPoint(camera, plane.center);
  const horizontal = transform(camera.matrix, plane.horizontal, true);
  const vertical = transform(camera.matrix, plane.vertical, true);
  const [cx, cy] = camera.principal,
    focal = camera.focal;
  const homography = [
    focal * horizontal[0] - cx * horizontal[2],
    focal * vertical[0] - cx * vertical[2],
    focal * center[0] - cx * center[2],
    -focal * horizontal[1] - cy * horizontal[2],
    -focal * vertical[1] - cy * vertical[2],
    -focal * center[1] - cy * center[2],
    -horizontal[2],
    -vertical[2],
    -center[2],
  ];
  const inv = inverse(homography);
  if (!inv) return null;
  const [left, top, right, bottom] = plane.bounds;
  const corners: [number, number][] = [];
  for (const [x, y] of [
    [left, top],
    [right, top],
    [right, bottom],
    [left, bottom],
  ]) {
    const depth = homography[6] * x + homography[7] * y + homography[8];
    if (depth < 0.1) return null;
    corners.push([
      (homography[0] * x + homography[1] * y + homography[2]) / depth,
      (homography[3] * x + homography[4] * y + homography[5]) / depth,
    ]);
  }
  return { homography, inverse: inv, corners };
}

export function headPlaneCssMatrix(homography: readonly number[]): string {
  const [a, b, c, d, e, f, g, h, i] = homography.map(
    (value) => value / homography[8],
  );
  return `matrix3d(${[a, d, 0, g, b, e, 0, h, 0, 0, 1, 0, c, f, 0, i].join(",")})`;
}
