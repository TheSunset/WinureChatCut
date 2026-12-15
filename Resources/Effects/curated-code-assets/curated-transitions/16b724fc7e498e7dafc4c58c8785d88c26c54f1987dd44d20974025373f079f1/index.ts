const GRAIN_DISSOLVE_FRAG = `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform float u_grainSize;
uniform float u_softness;

in vec2 v_texCoord;
out vec4 fragColor;

float hash12(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

float valueNoise(vec2 pos) {
  vec2 cell = floor(pos);
  vec2 f = fract(pos);
  vec2 w = f * f * (3.0 - 2.0 * f);
  float a = hash12(cell);
  float b = hash12(cell + vec2(1.0, 0.0));
  float c = hash12(cell + vec2(0.0, 1.0));
  float d = hash12(cell + vec2(1.0, 1.0));
  return mix(mix(a, b, w.x), mix(c, d, w.x), w.y);
}

float blueLikeGrain(vec2 coord) {
  float center = valueNoise(coord);
  float avg = 0.25 * (
    valueNoise(coord + vec2(0.85, 0.0)) +
    valueNoise(coord - vec2(0.85, 0.0)) +
    valueNoise(coord + vec2(0.0, 0.85)) +
    valueNoise(coord - vec2(0.0, 0.85))
  );
  return clamp(0.5 + (center - avg) * 1.4, 0.0, 1.0);
}

void main() {
  float p = clamp(u_progress, 0.0, 1.0);
  if (p <= 0.0001) {
    fragColor = texture(u_outgoing, v_texCoord);
    return;
  }
  if (p >= 0.9999) {
    fragColor = texture(u_incoming, v_texCoord);
    return;
  }

  float grainSize = clamp(u_grainSize, 0.5, 2.0);
  float softness = clamp(u_softness, 0.1, 1.0);

  // Resolution-independent, square grain coordinates normalized to 720p base scale
  float resScale = max(min(u_resolution.x, u_resolution.y) / 720.0, 0.25);
  vec2 gCoord = (v_texCoord * u_resolution) / max(resScale * grainSize, 1e-5);

  // Spatially coherent organic film-grain field so grains dissolve cleanly without static flicker
  float fineBase = valueNoise(gCoord * 0.72 + vec2(11.3, 27.9));
  float fineCrisp = blueLikeGrain(gCoord * 1.48 + vec2(43.1, 19.7));
  float macroCloud = valueNoise(gCoord * 0.085 + vec2(5.7, 3.1));
  float rawField = 0.44 * fineBase + 0.44 * fineCrisp + 0.12 * macroCloud;
  float grainField = smoothstep(0.16, 0.84, rawField);

  // Smooth organic threshold sweep covering full [0, 1] with zero dead frames
  float softBand = mix(0.05, 0.46, softness);
  float sweep = mix(-softBand, 1.0 + softBand, p);
  float mask = smoothstep(grainField - softBand, grainField + softBand, sweep);

  vec4 outCol = texture(u_outgoing, v_texCoord);
  vec4 inCol = texture(u_incoming, v_texCoord);
  vec4 blended = mix(outCol, inCol, mask);

  // Subtle living analog film-emulsion texture peaking at midpoint and vanishing cleanly at 0 and 1
  float bell = sin(p * 3.14159265);
  float midEnv = bell * bell;
  float liveGrain = blueLikeGrain(gCoord * 1.35 + vec2(p * 17.0, p * 11.0)) - 0.5;
  float luma = dot(blended.rgb, vec3(0.2126, 0.7152, 0.0722));
  float midtoneMask = 0.35 + 0.65 * (1.0 - abs(2.0 * luma - 1.0));
  blended.rgb += vec3(liveGrain * 0.13 * midEnv * midtoneMask);

  fragColor = clamp(blended, 0.0, 1.0);
}
`;

class GrainDissolveTransition extends TransitionProcessor {
  async initialize(ctx) {
    ctx.compileShader({ id: "grain_dissolve", fragmentShader: GRAIN_DISSOLVE_FRAG });
  }

  render(ctx) {
    const rawGrainSize = ctx.properties ? ctx.properties.grainSize : undefined;
    const rawSoftness = ctx.properties ? ctx.properties.softness : undefined;
    const sizeNum = typeof rawGrainSize === "number" ? rawGrainSize : Number(rawGrainSize);
    const softNum = typeof rawSoftness === "number" ? rawSoftness : Number(rawSoftness);
    const grainSize = Number.isFinite(sizeNum) ? Math.min(2, Math.max(0.5, sizeNum)) : 1.0;
    const softness = Number.isFinite(softNum) ? Math.min(1, Math.max(0.1, softNum)) : 0.4;

    return ctx.renderPass({
      id: "grain_dissolve",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: ctx.progress,
        u_resolution: [ctx.width, ctx.height],
        u_grainSize: grainSize,
        u_softness: softness,
      },
    });
  }
}