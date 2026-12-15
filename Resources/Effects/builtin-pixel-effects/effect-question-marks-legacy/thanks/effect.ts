import type { FaceAnalysisContextResult } from "../../../../sdk/src/contracts/processing-results.js";
import { createHeadCamera, projectHeadPlane } from "../head-attachment.ts";

const FRAGMENT_SHADER: ShaderDefinition = {
  id: "thanks-fragment",
  source: `#version 300 es
precision highp float;
uniform sampler2D u_input;
uniform vec2 u_resolution;
uniform vec2 u_faceCenter;
uniform vec2 u_faceAxis;
uniform vec2 u_faceSize;
uniform vec2 u_leftEye;
uniform vec2 u_rightEye;
uniform vec2 u_leftCheek;
uniform vec2 u_rightCheek;
uniform vec2 u_chin;
uniform vec2 u_brow;
uniform vec2 u_mouth;
uniform float u_yaw;
uniform float u_intensity;
uniform vec3 u_dropInverse0;
uniform vec3 u_dropInverse1;
uniform vec3 u_dropInverse2;
uniform vec2 u_dropMin;
uniform vec2 u_dropMax;
in vec2 v_texCoord;
out vec4 fragColor;

vec2 expandRegion(vec2 p, vec2 center, vec2 scale, vec2 radii) {
  vec2 q = (p - center) / max(radii, vec2(1.0));
  if (abs(q.x) >= 1.0 || abs(q.y) >= 1.0) return vec2(0.0);
  float radiusSquared = dot(q, q);
  if (radiusSquared >= 1.0) return vec2(0.0);
  float influence = 1.0 - smoothstep(0.22, 1.0, sqrt(radiusSquared));
  return (p - center) * (1.0 / scale - 1.0) * influence;
}

float blob(vec2 p, vec2 center, vec2 radii) {
  vec2 q = (p - center) / max(radii, vec2(1.0));
  float radiusSquared = dot(q, q);
  if (radiusSquared > 4.0) return 0.0;
  return exp(-3.2 * radiusSquared);
}

float dropDistance(vec2 q) {
  float bulb = length(vec2(q.x / 0.62, (q.y - 0.12) / 0.70)) - 1.0;
  float taper = clamp((q.y + 0.98) / 1.22, 0.0, 1.0);
  float halfWidth = 0.035 + 0.58 * pow(taper, 0.72);
  float tail = max(abs(q.x) - halfWidth, max(q.y - 0.30, -0.98 - q.y));
  return min(bulb, tail);
}

vec4 glossyDrop(vec4 color, vec2 pixel) {
  if (pixel.x < u_dropMin.x || pixel.y < u_dropMin.y ||
      pixel.x > u_dropMax.x || pixel.y > u_dropMax.y) {
    return color;
  }

  vec3 raster = vec3(pixel, 1.0);
  float w = dot(u_dropInverse2, raster);
  if (w <= 0.00001) return color;
  vec2 q = vec2(dot(u_dropInverse0, raster), dot(u_dropInverse1, raster)) / w;
  if (abs(q.x) > 0.78 || q.y < -1.08 || q.y > 0.98) return color;

  float distanceToDrop = dropDistance(q);
  float aa = max(fwidth(distanceToDrop), 0.008);
  float fill = 1.0 - smoothstep(-aa, aa, distanceToDrop);
  if (fill <= 0.001) return color;

  float shadow = 1.0 - smoothstep(-0.02, 0.16, dropDistance(q - vec2(0.06, 0.075)));
  color.rgb *= 1.0 - 0.16 * shadow;

  float inner = 1.0 - smoothstep(-0.13, 0.02, distanceToDrop);
  float bodyLight = exp(-2.4 * dot(q - vec2(0.0, 0.03), q - vec2(0.0, 0.03)));
  vec3 deepBlue = vec3(0.025, 0.45, 0.86);
  vec3 cyan = vec3(0.08, 0.78, 1.0);
  vec3 dropColor = mix(deepBlue, cyan, 0.46 + 0.30 * bodyLight);

  float rim = smoothstep(-0.20, -0.07, distanceToDrop) *
              (1.0 - smoothstep(-0.035, 0.025, distanceToDrop));
  dropColor = mix(dropColor, vec3(0.73, 0.97, 1.0), rim * 0.55);

  vec2 specularQ = q - vec2(-0.22, -0.18);
  float specular = exp(-3.1 * dot(specularQ, specularQ)) * inner;
  vec2 glintQ = q - vec2(0.21, 0.37);
  glintQ = vec2(glintQ.x / 0.52, glintQ.y / 0.82);
  float glint = exp(-2.2 * dot(glintQ, glintQ)) * inner;
  dropColor = mix(dropColor, vec3(0.96, 1.0, 1.0),
                  clamp(0.74 * specular + 0.46 * glint, 0.0, 0.92));

  float alpha = fill * (0.90 + 0.08 * specular);
  color.rgb = mix(color.rgb, dropColor * color.a, alpha);
  return color;
}

void main() {
  vec2 p = v_texCoord * u_resolution;
  vec2 normal = vec2(-u_faceAxis.y, u_faceAxis.x);
  vec2 offset = p - u_faceCenter;
  vec2 local = vec2(dot(offset, u_faceAxis), dot(offset, normal));
  float faceWidth = max(u_faceSize.x, 1.0);
  float faceHeight = max(u_faceSize.y, 1.0);
  float profile = clamp(abs(u_yaw) / 0.78, 0.0, 1.0);
  if (abs(local.x) > faceWidth || local.y < -0.65 * faceHeight ||
      local.y > 1.1 * faceHeight) {
    fragColor = glossyDrop(texture(u_input, v_texCoord), p);
    return;
  }

  vec2 displacement = vec2(0.0);
  displacement += expandRegion(
    local,
    u_mouth,
    vec2(mix(2.10, 1.85, profile), mix(1.80, 1.55, profile)),
    vec2(0.76 * faceWidth, 0.25 * faceHeight)
  );
  displacement += expandRegion(
    local, u_leftCheek,
    vec2(mix(1.24, 1.15, profile), 1.10),
    vec2(0.31 * faceWidth, 0.25 * faceHeight)
  );
  displacement += expandRegion(
    local, u_rightCheek,
    vec2(mix(1.24, 1.15, profile), 1.10),
    vec2(0.31 * faceWidth, 0.25 * faceHeight)
  );
  displacement += expandRegion(
    local, u_chin,
    vec2(1.13, 1.20),
    vec2(0.32 * faceWidth, 0.22 * faceHeight)
  );
  displacement += expandRegion(
    local, u_leftEye,
    vec2(1.03, 1.11),
    vec2(0.23 * faceWidth, 0.21 * faceHeight)
  );
  displacement += expandRegion(
    local, u_rightEye,
    vec2(1.03, 1.11),
    vec2(0.23 * faceWidth, 0.21 * faceHeight)
  );

  displacement.y += 0.055 * faceHeight *
    blob(local, u_brow, vec2(0.39 * faceWidth, 0.18 * faceHeight));
  displacement.y -= 0.010 * faceHeight *
    blob(local, u_mouth + vec2(0.0, 0.025 * faceHeight),
         vec2(0.39 * faceWidth, 0.17 * faceHeight));

  displacement = clamp(
    displacement,
    vec2(-0.26 * faceWidth, -0.18 * faceHeight),
    vec2(0.26 * faceWidth, 0.18 * faceHeight)
  ) * u_intensity;

  vec2 warpedLocal = local + displacement;
  vec2 source = u_faceCenter + warpedLocal.x * u_faceAxis + warpedLocal.y * normal;
  vec4 color = texture(
    u_input,
    clamp(source / u_resolution, vec2(0.0), vec2(1.0))
  );
  fragColor = glossyDrop(color, p);
}`,
};

type Point = readonly [number, number];

function numberProperty(
  ctx: EffectRenderContext,
  key: string,
  fallback: number,
  min: number,
  max: number,
): number {
  const value = ctx.properties[key];
  return typeof value === "number" && Number.isFinite(value)
    ? Math.min(max, Math.max(min, value))
    : fallback;
}

export class ThanksEffectProcessor extends EffectProcessor {
  async initialize(ctx: ShaderInitContext): Promise<void> {
    ctx.compileShader({ id: "thanks", fragmentShader: FRAGMENT_SHADER });
  }

  protected render(ctx: EffectRenderContext): WebGLTexture {
    const analysis = ctx.faceAnalysis as FaceAnalysisContextResult | undefined;
    const points = analysis?.landmarks?.[0];
    const matrix = analysis?.matrices?.[0];
    const width = ctx.width;
    const height = ctx.height;
    if (
      !points ||
      points.length !== 478 ||
      !matrix ||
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
    ) {
      return ctx.inputTexture;
    }

    const intensity = numberProperty(ctx, "intensity", 1, 0, 1.5);
    const sweatSize = numberProperty(ctx, "sweatSize", 1, 0, 2);
    if (intensity === 0 && sweatSize === 0) return ctx.inputTexture;

    const raster = (index: number): Point => [
      points[index][0] * width,
      points[index][1] * height,
    ];
    const mean = (indices: readonly number[]): Point => {
      let x = 0;
      let y = 0;
      for (const index of indices) {
        const point = raster(index);
        x += point[0] / indices.length;
        y += point[1] / indices.length;
      }
      return [x, y];
    };
    const distance = (left: Point, right: Point): number =>
      Math.hypot(right[0] - left[0], right[1] - left[1]);

    const leftEye = mean([33, 133, 159, 145]);
    const rightEye = mean([362, 263, 386, 374]);
    const eyeDistance = distance(leftEye, rightEye);
    if (!(eyeDistance > 1)) return ctx.inputTexture;

    const center: Point = [
      (leftEye[0] + rightEye[0]) * 0.5,
      (leftEye[1] + rightEye[1]) * 0.5,
    ];
    const axis: Point = [
      (rightEye[0] - leftEye[0]) / eyeDistance,
      (rightEye[1] - leftEye[1]) / eyeDistance,
    ];
    const normal: Point = [-axis[1], axis[0]];
    const local = (point: Point): Point => {
      const dx = point[0] - center[0];
      const dy = point[1] - center[1];
      return [dx * axis[0] + dy * axis[1], dx * normal[0] + dy * normal[1]];
    };

    const faceWidth = distance(raster(234), raster(454));
    const faceHeight = distance(raster(10), raster(152));
    const mouthWidth = distance(raster(61), raster(291));
    if (!(faceWidth > 8) || !(faceHeight > 8) || !(mouthWidth > 1)) {
      return ctx.inputTexture;
    }

    const mouth = local(mean([61, 291, 13, 14]));
    const leftCheek = local(raster(93));
    const rightCheek = local(raster(323));
    const chin = local(raster(152));
    const brow = local(mean([55, 285, 107, 336]));

    let dropInverse: readonly number[] = [1, 0, 0, 0, 1, 0, 0, 0, 1];
    let dropMin: [number, number] = [1, 1];
    let dropMax: [number, number] = [-1, -1];
    if (sweatSize > 0) {
      const camera = createHeadCamera(points, matrix, width, height);
      const dropPlane = camera
        ? projectHeadPlane(camera, {
            center: [5.2, 6.85, 4.78],
            horizontal: [1.75 * sweatSize, 0, 0],
            vertical: [0, -2.35 * sweatSize, 0],
            bounds: [-1.05, -1.1, 1.05, 1.0],
          })
        : null;
      if (
        dropPlane &&
        dropPlane.inverse.length === 9 &&
        dropPlane.inverse.every(Number.isFinite) &&
        dropPlane.corners.every((corner) => corner.every(Number.isFinite))
      ) {
        dropInverse = dropPlane.inverse;
        const xs = dropPlane.corners.map((corner) => corner[0]);
        const ys = dropPlane.corners.map((corner) => corner[1]);
        const minX = Math.max(0, Math.min(...xs) - 3);
        const minY = Math.max(0, Math.min(...ys) - 3);
        const maxX = Math.min(width, Math.max(...xs) + 3);
        const maxY = Math.min(height, Math.max(...ys) + 3);
        if (minX <= maxX && minY <= maxY) {
          dropMin = [minX, minY];
          dropMax = [maxX, maxY];
        }
      }
    }

    return ctx.renderPass({
      id: "thanks",
      textures: { u_input: { texture: ctx.inputTexture, filter: "linear" } },
      uniforms: {
        u_resolution: [width, height],
        u_faceCenter: center,
        u_faceAxis: axis,
        u_faceSize: [faceWidth, faceHeight],
        u_leftEye: local(leftEye),
        u_rightEye: local(rightEye),
        u_leftCheek: leftCheek,
        u_rightCheek: rightCheek,
        u_chin: chin,
        u_brow: brow,
        u_mouth: mouth,
        u_yaw: Math.max(-0.78, Math.min(0.78, matrix[8])),
        u_intensity: intensity,
        u_dropInverse0: dropInverse.slice(0, 3),
        u_dropInverse1: dropInverse.slice(3, 6),
        u_dropInverse2: dropInverse.slice(6, 9),
        u_dropMin: dropMin,
        u_dropMax: dropMax,
      },
    });
  }
}
