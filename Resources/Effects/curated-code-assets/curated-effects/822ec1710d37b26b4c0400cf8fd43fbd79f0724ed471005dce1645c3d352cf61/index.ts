class FilmLightLeakEffect extends EffectProcessor {
  initialize(ctx) {
    ctx.compileShader({
      id: "film-light-leak",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_input;
uniform vec2 u_resolution;
uniform float u_time;
uniform float u_palette;
uniform float u_intensity;
uniform float u_frequency;
uniform float u_softness;

in vec2 v_texCoord;
out vec4 fragColor;

float hash12(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

float vnoise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);
  float a = hash12(i);
  float b = hash12(i + vec2(1.0, 0.0));
  float c = hash12(i + vec2(0.0, 1.0));
  float d = hash12(i + vec2(1.0, 1.0));
  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
  float v = 0.0;
  float a = 0.5;
  mat2 rot = mat2(0.80, 0.60, -0.60, 0.80);
  for (int i = 0; i < 4; i++) {
    v += a * vnoise(p);
    p = rot * p * 2.02 + vec2(17.3, 9.2);
    a *= 0.5;
  }
  return v;
}

vec3 evalPalette(float energy, float paletteId) {
  vec3 outerCol;
  vec3 midCol;
  vec3 coreCol;

  if (paletteId < 0.5) {
    // Amber Gold: deep burnt sienna -> rich sunset amber -> luminous pale sunlit gold.
    outerCol = vec3(0.68, 0.14, 0.02);
    midCol   = vec3(0.98, 0.46, 0.08);
    coreCol  = vec3(1.00, 0.88, 0.58);
  } else if (paletteId < 1.5) {
    // Crimson Gold: deep Kodak ruby red -> fiery tangerine -> luminous amber gold.
    outerCol = vec3(0.76, 0.03, 0.07);
    midCol   = vec3(0.98, 0.24, 0.05);
    coreCol  = vec3(1.00, 0.78, 0.22);
  } else {
    // Cool Cyan: deep sapphire cobalt -> electric teal-cyan -> crisp ice highlight.
    outerCol = vec3(0.04, 0.16, 0.68);
    midCol   = vec3(0.08, 0.66, 0.88);
    coreCol  = vec3(0.78, 0.96, 1.00);
  }

  vec3 c1 = mix(outerCol, midCol, smoothstep(0.08, 0.58, energy));
  return mix(c1, coreCol, smoothstep(0.66, 1.0, energy));
}

void main() {
  vec4 base = texture(u_input, v_texCoord);
  vec3 baseRgb = base.rgb / max(base.a, 1e-5);

  float aspect = u_resolution.x / max(u_resolution.y, 1.0);
  // Gentle aspect normalization so leaks hug borders nicely in both 16:9 and 9:16.
  vec2 uv = v_texCoord;
  vec2 asp = vec2(mix(1.0, aspect, 0.32), mix(1.0, 1.0 / max(aspect, 0.45), 0.32));

  float t = u_time * u_frequency;
  float spread = mix(0.55, 1.08, u_softness);

  // Domain-warped FBM for organic optical curtain folds and film-emulsion fog.
  vec2 warpUv = uv * vec2(2.6, 1.8) * asp;
  vec2 warp = vec2(
    fbm(warpUv + vec2(t * 0.34, -t * 0.22)),
    fbm(warpUv + vec2(-t * 0.26 + 4.2, t * 0.31 + 1.8))
  );
  float curtain = fbm(warpUv * 1.25 + warp * 1.45 + vec2(t * 0.18, 0.0));

  // Primary sculpted edge light plume drifting along the left / upper-left film gate edge.
  // Phase-aligned so t ~= 0.5-1.0s sits on a rich optical mid-bloom phase.
  vec2 pos1 = vec2(
    0.02 + 0.10 * sin(t * 0.95 + 0.4),
    0.30 + 0.24 * cos(t * 0.72 - 0.3)
  );
  vec2 d1 = (uv - pos1) * asp;
  d1 = vec2(d1.x * 1.65, d1.y * 0.72) + (warp - 0.5) * 0.26;
  float breath1 = 0.60 + 0.40 * sin(t * 1.25 + 0.75);
  float lobe1 = exp(-dot(d1, d1) / max(0.17 * spread * spread, 1e-5)) * breath1;

  // Secondary warm optical burn drifting along the right / lower-right edge.
  vec2 pos2 = vec2(
    0.98 - 0.10 * cos(t * 0.82 + 0.5),
    0.72 - 0.22 * sin(t * 0.68 + 0.2)
  );
  vec2 d2 = (uv - pos2) * asp;
  d2 = vec2(d2.x * 1.60, d2.y * 0.78) + (warp.yx - 0.5) * 0.24;
  float breath2 = 0.52 + 0.48 * sin(t * 1.05 + 2.15);
  float lobe2 = exp(-dot(d2, d2) / max(0.16 * spread * spread, 1e-5)) * breath2;

  // Anamorphic-style diagonal optical flare ribbon sweeping across the upper edge third.
  float streakAngle = -0.34 + 0.12 * sin(t * 0.55);
  float cs = cos(streakAngle);
  float ss = sin(streakAngle);
  vec2 rotUv = mat2(cs, -ss, ss, cs) * (uv - vec2(0.24 + 0.16 * sin(t * 0.65), 0.18));
  float streakDist = rotUv.y + (curtain - 0.5) * 0.18;
  float streak = exp(-(streakDist * streakDist) / max(0.032 * spread * spread, 1e-5))
    * smoothstep(0.88, 0.08, abs(rotUv.x))
    * (0.45 + 0.55 * sin(t * 1.45 + 0.35));

  // Combine lobes with strong organic curtain striation modulation.
  float rawEnergy = (lobe1 * 1.05 + lobe2 * 0.84 + streak * 0.52) * (0.55 + 0.82 * curtain);

  // Lower softness gives crisper optical flare falloff; higher softness gives silky diffusion.
  float contrastExp = mix(1.55, 0.92, u_softness);
  float shaped = pow(max(rawEnergy, 0.0), contrastExp);

  // Smooth filmic highlight roll-off to preserve rich chromaticity without milky washout.
  float energy = shaped / (1.0 + 0.45 * shaped);
  float leakWeight = clamp(energy * u_intensity * 1.45, 0.0, 0.96);

  vec3 leakCol = evalPalette(clamp(energy * 1.05, 0.0, 1.0), u_palette) * leakWeight;

  // Filmic screen composite + subtle optical bloom interaction with scene highlights.
  vec3 screened = 1.0 - (1.0 - baseRgb) * (1.0 - clamp(leakCol, 0.0, 0.94));
  float sceneHi = smoothstep(0.32, 0.95, dot(baseRgb, vec3(0.299, 0.587, 0.114)));
  vec3 col = clamp(screened + leakCol * sceneHi * 0.16, 0.0, 1.0);

  // Subtle silver-halide film grain inside the fogged light-leak area.
  float f24 = floor(u_time * 24.0);
  float grain = (hash12(floor(v_texCoord * min(u_resolution, vec2(960.0))) + vec2(f24 * 6.3, f24 * 9.1)) - 0.5);
  col = clamp(col + grain * (0.014 + 0.032 * leakWeight), 0.0, 1.0);

  float outA = clamp(max(base.a, leakWeight * 0.85), 0.0, 1.0);
  fragColor = vec4(col * outA, outA);
}
`,
    });
  }

  render(ctx) {
    const p = ctx.properties || {};
    const palette =
      p.palette === "crimson-gold" ? 1 : p.palette === "cool-cyan" ? 2 : 0;
    const intensity = Math.min(1, Math.max(0.1, Number(p.intensity ?? 0.55)));
    const frequency = Math.min(2, Math.max(0.2, Number(p.frequency ?? 0.85)));
    const softness = Math.min(1, Math.max(0.2, Number(p.softness ?? 0.7)));
    const w = Math.max(1, Number(ctx.width) || 1);
    const h = Math.max(1, Number(ctx.height) || 1);
    const t = Number.isFinite(ctx.time) ? ctx.time : 0;

    return ctx.renderPass({
      id: "film-light-leak",
      textures: {
        u_input: { texture: ctx.inputTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_resolution: [w, h],
        u_time: t,
        u_palette: palette,
        u_intensity: Number.isFinite(intensity) ? intensity : 0.55,
        u_frequency: Number.isFinite(frequency) ? frequency : 0.85,
        u_softness: Number.isFinite(softness) ? softness : 0.7,
      },
    });
  }
}