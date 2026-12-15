import type { FaceAnalysisContextResult } from "../../../../sdk/src/contracts/processing-results.js";
import { awkwardFaceGeometry } from "./geometry.js";

const FRAGMENT_SHADER: ShaderDefinition = {
  id: "awkward-fragment",
  source: `#version 300 es
precision highp float;
uniform sampler2D u_input;
uniform vec2 u_resolution;
uniform vec2 u_faceCenter;
uniform vec2 u_faceAxis;
uniform vec2 u_faceSize;
uniform float u_yaw;
uniform float u_intensity;
uniform vec2 u_leftEye;
uniform vec2 u_rightEye;
uniform vec2 u_leftBrow;
uniform vec2 u_rightBrow;
uniform vec2 u_leftEyeOuter;
uniform vec2 u_rightEyeOuter;
uniform vec2 u_mouth;
uniform vec2 u_leftCheek;
uniform vec2 u_rightCheek;
uniform vec2 u_chin;
uniform float u_sweatAmount;
uniform float u_sweatSpeed;
uniform float u_time;
in vec2 v_texCoord;
out vec4 fragColor;

vec2 expandRegion(vec2 p, vec2 center, vec2 scale, vec2 radii) {
  vec2 q = (p - center) / max(radii, vec2(1.0));
  float influence = 1.0 - smoothstep(0.38, 1.0, length(q));
  return (p - center) * (1.0 / scale - 1.0) * influence;
}

float blob(vec2 p, vec2 center, vec2 radii) {
  vec2 q = (p - center) / max(radii, vec2(1.0));
  return exp(-3.2 * dot(q, q));
}

vec4 sweatDrop(vec2 p, vec2 center, vec2 halfSize, float visibility) {
  if (visibility <= 0.001) return vec4(0.0);
  vec2 q = (p - center) / max(halfSize, vec2(0.5));
  if (abs(q.x) > 1.1 || abs(q.y) > 1.2) return vec4(0.0);
  float tailT = clamp((q.y + 1.0) / 1.25, 0.0, 1.0);
  float tailHalfWidth = 0.015 + 0.70 * pow(tailT, 0.72);
  float bulb = length(vec2(q.x / 0.78, (q.y - 0.24) / 0.74)) - 1.0;
  float tail = max(
    abs(q.x) - tailHalfWidth,
    max(q.y - 0.28, -1.0 - q.y)
  );
  float shape = min(bulb, tail);
  float aa = max(fwidth(shape), 0.012);
  float fill = 1.0 - smoothstep(-aa, aa, shape);
  if (fill <= 0.001) return vec4(0.0);

  vec2 bodyOffset = q - vec2(0.0, 0.22);
  float centerLight = exp(-1.9 * dot(bodyOffset, bodyOffset));
  vec2 lightDirection = normalize(vec2(-0.62, -0.78));
  float facing = dot(normalize(bodyOffset + vec2(0.0, 0.001)), lightDirection);
  float rim = fill * smoothstep(-0.20, -0.03, shape) *
              (1.0 - smoothstep(-0.03, 0.08, shape)) *
              smoothstep(-0.25, 0.85, facing);
  vec2 hotspot = q - vec2(-0.24, -0.14);
  float specular = fill * exp(-8.0 * dot(hotspot, hotspot));

  vec3 body = mix(vec3(0.67, 0.78, 0.79), vec3(0.90, 0.94, 0.94),
                  0.38 + centerLight * 0.30);
  vec3 color = mix(body, vec3(1.0), clamp(rim * 0.92 + specular * 0.62, 0.0, 1.0));
  float alpha = fill * visibility * (0.54 + rim * 0.16);
  return vec4(color, clamp(alpha, 0.0, 0.82));
}

void main() {
  vec2 p = v_texCoord * u_resolution;
  vec2 offset = p - u_faceCenter;
  vec2 normal = vec2(-u_faceAxis.y, u_faceAxis.x);
  vec2 local = vec2(dot(offset, u_faceAxis), dot(offset, normal));
  float fw = max(u_faceSize.x, 1.0);
  float fh = max(u_faceSize.y, 1.0);
  float profile = clamp(abs(u_yaw) / 0.75, 0.0, 1.0);

  vec2 displacement = vec2(0.0);
  displacement += expandRegion(
    local, u_mouth,
    vec2(mix(2.05, 1.85, profile * 0.55), 1.32),
    vec2(0.84 * fw, 0.32 * fh)
  );
  displacement += expandRegion(
    local, u_leftCheek,
    vec2(mix(1.34, 1.25, profile * 0.5), 1.08),
    vec2(0.34 * fw, 0.27 * fh)
  );
  displacement += expandRegion(
    local, u_rightCheek,
    vec2(mix(1.34, 1.25, profile * 0.5), 1.08),
    vec2(0.34 * fw, 0.27 * fh)
  );
  displacement += expandRegion(
    local, u_chin,
    vec2(0.92, 0.93),
    vec2(0.30 * fw, 0.22 * fh)
  );
  displacement += expandRegion(
    local, u_leftEye,
    vec2(1.02, 1.46),
    vec2(0.25 * fw, 0.25 * fh)
  );
  displacement += expandRegion(
    local, u_rightEye,
    vec2(1.02, 1.46),
    vec2(0.25 * fw, 0.25 * fh)
  );

  vec2 smileRadii = vec2(0.18 * fw, 0.15 * fh);
  vec2 leftSmile = u_mouth + vec2(-0.30 * fw, -0.015 * fh);
  vec2 rightSmile = u_mouth + vec2(0.30 * fw, -0.015 * fh);
  displacement.y += mix(0.065, 0.040, profile) * fh *
    (blob(local, leftSmile, smileRadii) + blob(local, rightSmile, smileRadii));

  vec2 browRadii = vec2(0.11 * fw, 0.17 * fh);
  displacement.y += 0.075 * fh *
    (blob(local, u_leftBrow, browRadii) + blob(local, u_rightBrow, browRadii));
  vec2 outerRadii = vec2(0.11 * fw, 0.12 * fh);
  displacement.y -= 0.025 * fh *
    (blob(local, u_leftEyeOuter, outerRadii) + blob(local, u_rightEyeOuter, outerRadii));

  displacement = clamp(displacement, vec2(-0.24 * fw, -0.20 * fh),
                       vec2(0.24 * fw, 0.20 * fh)) * u_intensity;
  vec2 warpedLocal = local + displacement;
  vec2 source = u_faceCenter + u_faceAxis * warpedLocal.x + normal * warpedLocal.y;
  vec4 color = texture(u_input, clamp(source / u_resolution, vec2(0.0), vec2(1.0)));

  float amount = clamp(u_sweatAmount, 0.0, 2.0);
  float sizeScale = 0.84 + 0.16 * min(amount, 1.4);
  float leftCycle = fract(u_time * u_sweatSpeed / 4.8 + 0.08);
  float rightCycle = fract(u_time * u_sweatSpeed / 5.9 + 0.56);
  float leftShow = smoothstep(0.01, 0.16, amount) *
                   smoothstep(0.0, 0.09, leftCycle) *
                   (1.0 - smoothstep(0.38, 0.50, leftCycle));
  float rightShow = smoothstep(0.68, 0.92, amount) *
                    smoothstep(0.0, 0.09, rightCycle) *
                    (1.0 - smoothstep(0.38, 0.50, rightCycle));
  float leftSlide = smoothstep(0.03, 0.46, leftCycle);
  float rightSlide = smoothstep(0.03, 0.46, rightCycle);
  vec2 halfSize = vec2(0.010 * fw, 0.027 * fw) * sizeScale;
  vec2 leftAnchor = u_leftCheek + vec2(fw * (0.10 + 0.012 * leftSlide),
                                        fh * (0.01 + 0.13 * leftSlide));
  vec2 rightAnchor = u_rightCheek + vec2(-fw * (0.10 + 0.012 * rightSlide),
                                         fh * (0.01 + 0.13 * rightSlide));

  vec4 leftDrop = sweatDrop(local, leftAnchor, halfSize, leftShow);
  vec4 rightDrop = sweatDrop(local, rightAnchor, halfSize, rightShow);
  color.rgb = mix(color.rgb, leftDrop.rgb, leftDrop.a);
  color.rgb = mix(color.rgb, rightDrop.rgb, rightDrop.a);
  fragColor = color;
}`,
};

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

export class AwkwardEffectProcessor extends EffectProcessor {
  async initialize(ctx: ShaderInitContext): Promise<void> {
    ctx.compileShader({ id: "awkward", fragmentShader: FRAGMENT_SHADER });
  }

  protected render(ctx: EffectRenderContext): WebGLTexture {
    const analysis = ctx.faceAnalysis as FaceAnalysisContextResult | undefined;
    const points = analysis?.landmarks?.[0];
    const matrix = analysis?.matrices?.[0];
    if (!points || !matrix) return ctx.inputTexture;
    const face = awkwardFaceGeometry(points, matrix, ctx.width, ctx.height);
    if (!face) return ctx.inputTexture;

    const intensity = numberProperty(ctx, "intensity", 1, 0, 1.5);
    const sweatAmount = numberProperty(ctx, "sweatAmount", 1, 0, 2);
    const sweatSpeed = numberProperty(ctx, "sweatSpeed", 1, 0.25, 3);
    if (
      ![
        intensity,
        sweatAmount,
        sweatSpeed,
        ctx.time,
        face.width,
        face.height,
        face.yaw,
      ].every(Number.isFinite)
    )
      return ctx.inputTexture;

    return ctx.renderPass({
      id: "awkward",
      textures: { u_input: { filter: "linear", texture: ctx.inputTexture } },
      uniforms: {
        u_resolution: [ctx.width, ctx.height],
        u_faceCenter: face.center,
        u_faceAxis: face.axis,
        u_faceSize: [face.width, face.height],
        u_yaw: face.yaw,
        u_intensity: intensity,
        u_leftEye: face.leftEye,
        u_rightEye: face.rightEye,
        u_leftBrow: face.leftBrow,
        u_rightBrow: face.rightBrow,
        u_leftEyeOuter: face.leftEyeOuter,
        u_rightEyeOuter: face.rightEyeOuter,
        u_mouth: face.mouth,
        u_leftCheek: face.leftCheek,
        u_rightCheek: face.rightCheek,
        u_chin: face.chin,
        u_sweatAmount: sweatAmount,
        u_sweatSpeed: sweatSpeed,
        u_time: ctx.time,
      },
    });
  }
}
