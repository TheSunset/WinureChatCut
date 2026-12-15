import type { FaceAnalysisContextResult } from "../../../../sdk/src/contracts/processing-results.js";
import { doubtProjection, MARK_POINTS } from "./geometry.js";

const FRAGMENT_SHADER: ShaderDefinition = {
  id: "doubt-fragment",
  source: `#version 300 es
precision highp float;
uniform sampler2D u_input;
uniform vec2 u_resolution;
uniform vec3 u_inverse[6];
in vec2 v_texCoord;
out vec4 fragColor;
const vec2 points[${MARK_POINTS.length}] = vec2[${MARK_POINTS.length}](
  ${MARK_POINTS.map(([x, y]) => `vec2(${x.toFixed(1)}, ${y.toFixed(1)})`).join(",\n  ")}
);

float markDistance(vec2 p) {
  float squaredDistance = dot(p - points[0], p - points[0]);
  float sign = 1.0;
  for (int i = 0, j = ${MARK_POINTS.length - 1}; i < ${MARK_POINTS.length}; j = i, i++) {
    vec2 edge = points[j] - points[i];
    vec2 relative = p - points[i];
    vec2 nearest = relative - edge * clamp(dot(relative, edge) / dot(edge, edge), 0.0, 1.0);
    squaredDistance = min(squaredDistance, dot(nearest, nearest));
    bvec3 crossing = bvec3(p.y >= points[i].y, p.y < points[j].y,
                          edge.x * relative.y > edge.y * relative.x);
    if (all(crossing) || all(not(crossing))) sign = -sign;
  }
  return sign * sqrt(squaredDistance);
}

vec4 overlayMark(vec4 color, vec2 pixel, int index) {
  vec3 raster = vec3(pixel, 1.0);
  vec3 local = vec3(dot(u_inverse[index], raster),
                    dot(u_inverse[index + 1], raster),
                    dot(u_inverse[index + 2], raster));
  if (local.z <= 0.0) return color;
  vec2 p = local.xy / local.z;
  // Evaluate the polygon only around the small sticker, not over the full raster.
  if (abs(p.x) > 42.0 || abs(p.y) > 60.0) return color;
  float distance = markDistance(p);
  float aa = max(fwidth(distance), 0.15);
  float alpha = 1.0 - smoothstep(7.5 - aa, 7.5 + aa, distance);
  float white = smoothstep(-aa, aa, distance) *
                (1.0 - smoothstep(3.0 - aa, 3.0 + aa, distance));
  vec3 ink = mix(vec3(5.0 / 255.0), vec3(248.0 / 255.0), white);
  return vec4(ink * alpha, alpha) + color * (1.0 - alpha);
}

void main() {
  vec2 pixel = v_texCoord * u_resolution;
  vec4 color = texture(u_input, v_texCoord);
  color = overlayMark(color, pixel, 0);
  fragColor = overlayMark(color, pixel, 3);
}`,
};

export class DoubtProcessor extends EffectProcessor {
  async initialize(ctx: ShaderInitContext): Promise<void> {
    ctx.compileShader({ id: "doubt", fragmentShader: FRAGMENT_SHADER });
  }

  protected render(ctx: EffectRenderContext): WebGLTexture {
    const analysis = ctx.faceAnalysis as FaceAnalysisContextResult | undefined;
    const data = analysis;
    const marks = doubtProjection(
      data?.landmarks?.[0],
      data?.matrices?.[0],
      ctx.width,
      ctx.height,
      ctx.time,
      ctx.properties,
    );
    if (!marks) return ctx.inputTexture;
    return ctx.renderPass({
      id: "doubt",
      uniforms: {
        u_resolution: [ctx.width, ctx.height],
        u_inverse: marks.transforms,
      },
      textures: { u_input: { texture: ctx.inputTexture, filter: "linear" } },
    });
  }
}
