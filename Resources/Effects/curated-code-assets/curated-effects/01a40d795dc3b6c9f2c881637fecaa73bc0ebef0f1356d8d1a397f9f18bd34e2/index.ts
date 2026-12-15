class ChromaticJitterEffect extends EffectProcessor {
  initialize(ctx) {
    ctx.compileShader({
      id: "chromatic-jitter",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_input;
uniform vec2 u_resolution;
uniform float u_time;
uniform float u_mode;
uniform float u_intensity;
uniform float u_speed;
uniform float u_hShift;
uniform float u_vShift;

in vec2 v_texCoord;
out vec4 fragColor;

vec2 mirrorUv(vec2 uv) {
  return 1.0 - abs(1.0 - clamp(abs(uv), 0.0, 2.0));
}

float hash11(float p) {
  p = fract(p * 0.1031);
  p *= p + 33.33;
  p *= p + p;
  return fract(p);
}

void main() {
  vec4 orig = texture(u_input, v_texCoord);
  if (u_intensity <= 0.001) {
    fragColor = orig;
    return;
  }

  float minDim = max(min(u_resolution.x, u_resolution.y), 1.0);
  vec2 pxScale = vec2(minDim) / max(u_resolution, vec2(1.0));

  float punch = 0.0;
  float zoomAmt = 0.0;
  vec2 jitterOffset = vec2(0.0);
  float splitSign = 1.0;

  if (u_mode < 0.5) {
    // Beat Burst mode: rhythmic multi-step punch-in with clean rest intervals.
    // Phase offset keeps thumbnails (t ~= 0.5-1.0s at default speed) on an active burst.
    float cyclePos = u_time * u_speed * 2.15 + 0.22;
    float beatIdx = floor(cyclePos);
    float phase = fract(cyclePos);

    if (phase < 0.48) {
      float localP = phase / 0.48;
      float stepPos = localP * 6.0;
      float sIdx = floor(stepPos);
      float sFrac = smoothstep(0.0, 0.35, fract(stepPos));

      float a = 0.0;
      float b = 0.0;
      if (sIdx < 0.5) {
        a = 0.55; b = 0.82;
      } else if (sIdx < 1.5) {
        a = 0.82; b = 0.96;
      } else if (sIdx < 2.5) {
        a = 0.96; b = 1.00;
      } else if (sIdx < 3.5) {
        a = 1.00; b = 0.88;
      } else if (sIdx < 4.5) {
        a = 0.88; b = 0.54;
      } else {
        a = 0.54; b = 0.0;
      }
      punch = mix(a, b, sFrac);
      zoomAmt = punch * (0.045 + 0.135 * u_intensity);

      float stepSeed = beatIdx * 13.0 + sIdx;
      float jx = (hash11(stepSeed + 1.7) - 0.5) * 2.0;
      float jy = (hash11(stepSeed + 9.3) - 0.5) * 2.0;
      jitterOffset = vec2(jx * (0.35 + 0.65 * u_hShift), jy * (0.35 + 0.65 * u_vShift))
        * (0.0085 * u_intensity * punch) * pxScale;
      splitSign = (hash11(beatIdx + 3.1) > 0.5) ? 1.0 : -1.0;
    }
  } else {
    // Continuous mode: refined kinetic micro-pulse and chromatic vibration.
    float w = u_time * u_speed * 6.2831853;
    float env = 0.58 + 0.28 * sin(w * 1.15) + 0.14 * sin(w * 2.71 + 1.3);
    punch = clamp(env, 0.15, 1.0);
    zoomAmt = (0.025 + 0.055 * u_intensity) * punch;
    float jx = sin(w * 2.35) * 0.62 + cos(w * 4.85 + 0.9) * 0.38;
    float jy = cos(w * 1.95 + 0.4) * 0.62 + sin(w * 4.15 + 2.1) * 0.38;
    jitterOffset = vec2(jx * (0.3 + 0.7 * u_hShift), jy * (0.3 + 0.7 * u_vShift))
      * (0.006 * u_intensity * punch) * pxScale;
    splitSign = sin(w * 0.85) >= 0.0 ? 1.0 : -1.0;
  }

  float scale = 1.0 + zoomAmt;
  vec2 centered = (v_texCoord - 0.5) / max(scale, 1e-5) + 0.5 + jitterOffset;
  vec2 baseUv = mirrorUv(centered);

  float dist = length((v_texCoord - 0.5) / max(pxScale, vec2(1e-5)));
  float edgeGain = 0.68 + 0.48 * smoothstep(0.05, 0.72, dist);

  vec2 shift = vec2(u_hShift * splitSign, u_vShift * 0.82 * -splitSign)
    * (0.048 * u_intensity * punch * edgeGain) * pxScale;

  vec2 uvR = mirrorUv(baseUv + shift);
  vec2 uvB = mirrorUv(baseUv - shift);
  vec2 uvMidR = mirrorUv(baseUv + shift * 0.48);
  vec2 uvMidB = mirrorUv(baseUv - shift * 0.48);

  vec4 cG = texture(u_input, baseUv);
  vec4 cR = texture(u_input, uvR);
  vec4 cB = texture(u_input, uvB);
  vec4 cMR = texture(u_input, uvMidR);
  vec4 cMB = texture(u_input, uvMidB);

  vec3 sG = cG.rgb / max(cG.a, 1e-5);
  vec3 sR = cR.rgb / max(cR.a, 1e-5);
  vec3 sB = cB.rgb / max(cB.a, 1e-5);
  vec3 sMR = cMR.rgb / max(cMR.a, 1e-5);
  vec3 sMB = cMB.rgb / max(cMB.a, 1e-5);

  float outR = sR.r * 0.72 + sMR.r * 0.28;
  float outG = sG.g * 0.76 + (sMR.g + sMB.g) * 0.12;
  float outB = sB.b * 0.72 + sMB.b * 0.28;

  vec3 col = clamp(vec3(outR, outG, outB), 0.0, 1.0);
  // Subtle crisp punch contrast lift during burst peak.
  col = clamp(col * (1.0 + 0.045 * u_intensity * punch), 0.0, 1.0);

  float outA = clamp(max(cG.a, max(cR.a, cB.a) * 0.65), 0.0, 1.0);
  fragColor = vec4(col * outA, outA);
}
`,
    });
  }

  render(ctx) {
    const p = ctx.properties || {};
    const mode = p.mode === "continuous" ? 1 : 0;
    const intensity = Math.min(1, Math.max(0, Number(p.intensity ?? 0.32)));
    const speed = Math.min(2, Math.max(0.2, Number(p.speed ?? 0.85)));
    const hShift = Math.min(1, Math.max(0, Number(p.horizontalShift ?? 0.35)));
    const vShift = Math.min(1, Math.max(0, Number(p.verticalShift ?? 0.25)));
    const w = Math.max(1, Number(ctx.width) || 1);
    const h = Math.max(1, Number(ctx.height) || 1);
    const t = Number.isFinite(ctx.time) ? ctx.time : 0;

    return ctx.renderPass({
      id: "chromatic-jitter",
      textures: {
        u_input: { texture: ctx.inputTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_resolution: [w, h],
        u_time: t,
        u_mode: mode,
        u_intensity: Number.isFinite(intensity) ? intensity : 0.32,
        u_speed: Number.isFinite(speed) ? speed : 0.85,
        u_hShift: Number.isFinite(hShift) ? hShift : 0.35,
        u_vShift: Number.isFinite(vShift) ? vShift : 0.25,
      },
    });
  }
}