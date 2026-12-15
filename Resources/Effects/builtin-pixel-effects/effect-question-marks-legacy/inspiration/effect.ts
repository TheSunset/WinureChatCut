import { faceFrame, numberProperty } from "../face-frame.js";

const FRAGMENT_SHADER: ShaderDefinition = {
  id: "inspiration",
  source: `#version 300 es
precision highp float;
uniform sampler2D u_input;
uniform sampler2D u_matte;
uniform vec2 u_resolution;
uniform vec2 u_center;
uniform vec2 u_axis;
uniform float u_unit;
uniform float u_aspect;
uniform float u_time;
uniform float u_intensity;
uniform float u_bolt;
uniform float u_broad;
uniform float u_detail;
uniform float u_glint;
uniform float u_atmosphere;
in vec2 v_texCoord;
out vec4 fragColor;

float segment(vec2 p, vec2 a, vec2 b) {
  vec2 ab = b - a;
  return length(p - a - ab * clamp(dot(p - a, ab) / dot(ab, ab), 0.0, 1.0));
}

float boltDistance(vec2 p) {
  float d = segment(p, vec2(-0.03, -0.56), vec2(0.08, -0.34));
  d = min(d, segment(p, vec2(0.08, -0.34), vec2(-0.10, -0.22)));
  d = min(d, segment(p, vec2(-0.10, -0.22), vec2(0.13, 0.02)));
  d = min(d, segment(p, vec2(0.13, 0.02), vec2(-0.12, 0.12)));
  d = min(d, segment(p, vec2(-0.12, 0.12), vec2(0.09, 0.34)));
  d = min(d, segment(p, vec2(0.09, 0.34), vec2(-0.02, 0.60)));
  d = min(d, segment(p, vec2(0.08, -0.34), vec2(0.29, -0.47)));
  d = min(d, segment(p, vec2(0.29, -0.47), vec2(0.36, -0.38)));
  d = min(d, segment(p, vec2(0.13, 0.02), vec2(0.34, -0.12)));
  d = min(d, segment(p, vec2(-0.12, 0.12), vec2(-0.32, 0.22)));
  return min(d, segment(p, vec2(-0.32, 0.22), vec2(-0.42, 0.16)));
}

float shardDistance(vec2 p) {
  float d = segment(p, vec2(-0.34, -0.44), vec2(-0.23, -0.27));
  d = min(d, segment(p, vec2(0.23, -0.10), vec2(0.39, 0.01)));
  d = min(d, segment(p, vec2(-0.35, 0.06), vec2(-0.21, 0.23)));
  d = min(d, segment(p, vec2(0.16, 0.18), vec2(0.31, 0.30)));
  return min(d, segment(p, vec2(-0.20, 0.40), vec2(-0.05, 0.49)));
}

void main() {
  vec4 base = texture(u_input, v_texCoord);
  float matte = texture(u_matte, v_texCoord).r;
  float background = 1.0 - smoothstep(0.28, 0.72, matte);
  vec3 color = mix(
    base.rgb,
    base.rgb * vec3(0.52, 0.56, 0.70),
    u_atmosphere * 0.9 * background
  );
  if (u_bolt <= 0.001 && u_detail <= 0.001 && u_glint <= 0.001) {
    fragColor = vec4(color, base.a);
    return;
  }

  vec2 normal = vec2(-u_axis.y, u_axis.x);
  vec2 offset = v_texCoord * u_resolution - u_center;
  vec2 q = vec2(dot(offset, u_axis), dot(offset, normal)) / u_unit;
  vec2 local = q - vec2(-0.68 * u_aspect, -0.01);
  bool inBolt = abs(local.x) < 0.68 && local.y > -0.78 && local.y < 0.78;
  bool inGlint = q.x > 0.04 && q.x < 1.82 && abs(q.y) < 0.16;
  if (!inBolt && !inGlint) {
    fragColor = vec4(color, base.a);
    return;
  }
  if (background <= 0.001) {
    fragColor = vec4(color, base.a);
    return;
  }

  float flicker = 0.9 + 0.1 * sin(u_time * 113.0) * sin(u_time * 47.0 + 1.7);
  float bolt = 0.0;
  float shard = 0.0;
  if (inBolt && u_bolt > 0.001) {
    float d = boltDistance(local);
    float width = mix(0.0036, 0.019, u_broad);
    float core = 1.0 - smoothstep(width, width * 2.2, d);
    float halo = exp(-d / mix(0.022, 0.115, u_broad));
    bolt = (core * mix(0.36, 1.0, u_broad) + halo * 0.34) * u_bolt * flicker;
  }
  if (inBolt && u_detail > 0.001) {
    float d = shardDistance(local);
    shard = (1.0 - smoothstep(0.003, 0.008, d)) * u_detail *
      (0.72 + 0.28 * sin(u_time * 173.0));
  }

  float glint = 0.0;
  if (inGlint && u_glint > 0.001) {
    float x = (q.x - 0.12 * u_aspect) / 1.66;
    if (x >= 0.0 && x <= 1.0) {
      float edge = smoothstep(0.0, 0.055, x) * (1.0 - smoothstep(0.55, 1.0, x));
      float y = q.y + 0.018;
      glint = edge * (exp(-abs(y) / 0.0055) + 0.32 * exp(-abs(y) / 0.045)) * u_glint;
    }
  }

  float lightAmount = clamp(
    (bolt + shard * 0.75 + glint * 0.95) * u_intensity * background,
    0.0,
    1.0
  );
  vec3 gold = vec3(1.0, 0.76, 0.22);
  vec3 whiteGold = vec3(1.0, 0.965, 0.82);
  vec3 light = mix(gold, whiteGold, clamp(bolt + shard + glint, 0.0, 1.0));
  color = mix(color, light * base.a, lightAmount);
  fragColor = vec4(clamp(color, vec3(0.0), vec3(base.a)), base.a);
}`,
};

function smoothstep(edge0: number, edge1: number, value: number): number {
  const t = Math.min(1, Math.max(0, (value - edge0) / (edge1 - edge0)));
  return t * t * (3 - 2 * t);
}

export class InspirationEffectProcessor extends EffectProcessor {
  async initialize(ctx: ShaderInitContext): Promise<void> {
    ctx.compileShader({ id: "inspiration", fragmentShader: FRAGMENT_SHADER });
  }

  protected render(ctx: EffectRenderContext): WebGLTexture {
    const speed = numberProperty(ctx.properties, "speed", 1, 0.25, 3);
    const time = ctx.time * speed;
    if (!(time > 0.012 && time < 0.82)) return ctx.inputTexture;

    const intensity =
      numberProperty(ctx.properties, "intensity", 100, 0, 200) / 100;
    const size = numberProperty(ctx.properties, "size", 100, 0, 200) / 100;
    if (intensity === 0 || size === 0) return ctx.inputTexture;
    if (
      !(ctx.width > 0) ||
      !(ctx.height > 0) ||
      !Number.isFinite(ctx.width) ||
      !Number.isFinite(ctx.height)
    ) {
      return ctx.inputTexture;
    }

    const matte = ctx.portraitMatte;
    if (
      !matte?.matteTexture ||
      !(matte.matteWidth > 0) ||
      !(matte.matteHeight > 0)
    ) {
      return ctx.inputTexture;
    }
    const face = faceFrame(ctx.faceTracking?.faces, ctx.width, ctx.height);
    if (
      !face ||
      ![
        ...face.center,
        ...face.axis,
        ...face.boxCenter,
        face.scale,
        face.faceHeight,
      ].every(Number.isFinite) ||
      !(face.scale > 1) ||
      !(face.faceHeight > 1)
    ) {
      return ctx.inputTexture;
    }
    const unit = face.faceHeight * size;
    if (!Number.isFinite(unit) || !(unit > 1)) return ctx.inputTexture;

    const onset = smoothstep(0.012, 0.04, time);
    const bolt = onset * (1 - smoothstep(0.33, 0.48, time));
    const broad = onset * (1 - smoothstep(0.14, 0.28, time));
    const detail =
      smoothstep(0.3, 0.36, time) * (1 - smoothstep(0.43, 0.53, time));
    const glint = onset * (1 - smoothstep(0.33, 0.48, time));
    const atmosphere =
      smoothstep(0.012, 0.055, time) * (1 - smoothstep(0.35, 0.82, time));

    return ctx.renderPass({
      id: "inspiration",
      textures: {
        u_input: { texture: ctx.inputTexture, filter: "linear" },
        u_matte: { texture: matte.matteTexture, filter: "linear" },
      },
      uniforms: {
        u_resolution: [ctx.width, ctx.height],
        u_center: [face.boxCenter[0], face.center[1]],
        u_axis: face.axis,
        u_unit: unit,
        u_aspect: face.scale / unit,
        u_time: time,
        u_intensity: intensity,
        u_bolt: bolt,
        u_broad: broad,
        u_detail: detail,
        u_glint: glint,
        u_atmosphere: atmosphere,
      },
    });
  }
}
