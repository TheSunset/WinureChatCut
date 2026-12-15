import type { FaceAnalysisContextResult } from "../../../../sdk/src/contracts/processing-results.js";
import { createHeadCamera, projectHeadPlane } from "../head-attachment.ts";

const FRAGMENT_SHADER: ShaderDefinition = {
  id: "down-fragment",
  source: `#version 300 es
precision highp float;
uniform sampler2D u_input;
uniform vec2 u_resolution;
uniform vec2 u_center;
uniform float u_radius;
uniform float u_rotation;
uniform vec4 u_color;
in vec2 v_texCoord;
out vec4 fragColor;
const float TAU = 6.28318530718;
void main() {
  vec4 color = texture(u_input, v_texCoord);
  vec2 delta = v_texCoord * u_resolution - u_center;
  if (dot(delta, delta) > u_radius * u_radius * 1.15) {
    fragColor = color;
    return;
  }
  vec2 p = delta / u_radius;
  float cosine = cos(u_rotation), sine = sin(u_rotation);
  p = mat2(cosine, -sine, sine, cosine) * p;
  float aa = 1.0 / u_radius;
  for (int i = 0; i < 16; i++) {
    float angle = -TAU * 0.25 + float(i) * TAU / 16.0;
    vec2 direction = vec2(cos(angle), sin(angle));
    vec2 relative = p - direction * 0.57;
    vec2 nearest = relative - direction * clamp(dot(relative, direction), 0.0, 0.39);
    float coverage = 1.0 - smoothstep(0.0475 - aa, 0.0475 + aa, length(nearest));
    float level = pow(float(i) / 15.0, 1.35);
    vec3 ink = mix(vec3(86.0 / 255.0), u_color.rgb, level);
    float alpha = coverage * u_color.a;
    color = vec4(ink * alpha, alpha) + color * (1.0 - alpha);
  }
  fragColor = color;
}`,
};

function property(
  ctx: EffectRenderContext,
  key: string,
  fallback: number,
  min: number,
  max: number,
): number {
  const value = ctx.properties[key];
  return typeof value === "number" && Number.isFinite(value)
    ? Math.max(min, Math.min(max, value))
    : fallback;
}

function parseColor(value: unknown): number[] {
  if (typeof value !== "string") return [238 / 255, 240 / 255, 241 / 255, 1];
  const match = value.match(/^#([0-9a-f]{3,8})$/i);
  if (!match) return [238 / 255, 240 / 255, 241 / 255, 1];
  let text = match[1];
  if (text.length === 3 || text.length === 4)
    text = [...text].map((v) => v + v).join("");
  if (text.length !== 6 && text.length !== 8)
    return [238 / 255, 240 / 255, 241 / 255, 1];
  return [0, 2, 4, 6].map((i) =>
    i < text.length ? parseInt(text.slice(i, i + 2), 16) / 255 : 1,
  );
}

export class DownProcessor extends EffectProcessor {
  async initialize(ctx: ShaderInitContext): Promise<void> {
    ctx.compileShader({ id: "down", fragmentShader: FRAGMENT_SHADER });
  }

  protected render(ctx: EffectRenderContext): WebGLTexture {
    const analysis = ctx.faceAnalysis as FaceAnalysisContextResult | undefined;
    const camera = createHeadCamera(
      analysis?.landmarks?.[0],
      analysis?.matrices?.[0],
      ctx.width,
      ctx.height,
    );
    const size = property(ctx, "size", 1, 0, 3);
    if (!camera || size === 0) return ctx.inputTexture;
    // Only the attachment point turns with the head. The spinner faces the viewer.
    const anchor = projectHeadPlane(camera, {
      center: [
        8.5 + property(ctx, "offsetX", 0, -3, 3) * 8.9,
        7.3 - property(ctx, "offsetY", 0, -3, 3) * 8.9,
        3.173422,
      ],
      horizontal: [1, 0, 0],
      vertical: [0, 1, 0],
      bounds: [-1, -1, 1, 1],
    });
    if (!anchor) return ctx.inputTexture;
    const h = anchor.homography;
    const radius = (camera.focal / h[8]) * 3.5 * size;
    if (radius < 0.5) return ctx.inputTexture;
    return ctx.renderPass({
      id: "down",
      uniforms: {
        u_resolution: [ctx.width, ctx.height],
        u_center: [h[2] / h[8], h[5] / h[8]],
        u_radius: radius,
        u_rotation:
          ctx.time * property(ctx, "speed", 1, 0, 4) * 0.6 * Math.PI * 2,
        u_color: parseColor(ctx.properties.color),
      },
      textures: { u_input: { texture: ctx.inputTexture, filter: "linear" } },
    });
  }
}
