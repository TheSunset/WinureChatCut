class TurbulentWaterTransition extends TransitionProcessor {
  async initialize(ctx) {
    ctx.compileShader({
      id: "turbulent-water",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform float u_strength;
uniform float u_caustics;

in vec2 v_texCoord;
out vec4 fragColor;

const float PI = 3.14159265359;
const mat2 ROT = mat2(0.8, -0.6, 0.6, 0.8);

float hash12(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

float smoothNoise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
  float a = hash12(i + vec2(0.0, 0.0));
  float b = hash12(i + vec2(1.0, 0.0));
  float c = hash12(i + vec2(0.0, 1.0));
  float d = hash12(i + vec2(1.0, 1.0));
  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fluidFbm(vec2 p) {
  float sum = 0.0;
  float amp = 0.5;
  for (int i = 0; i < 3; i++) {
    sum += amp * (smoothNoise(p) - 0.5);
    p = ROT * p * 2.02 + vec2(7.3, 13.1);
    amp *= 0.5;
  }
  return sum;
}

float gerstnerCrest(vec2 p, vec2 dir, float freq, float speed, float t) {
  float phase = dot(p, dir) * freq - t * speed;
  float s = sin(phase);
  // Sharpen crests gently like real gravity-capillary water waves.
  return s + 0.22 * sin(2.0 * phase - 0.4);
}

float waterHeight(vec2 p, float t) {
  float h = 0.0;
  h += 0.34 * gerstnerCrest(p, normalize(vec2(0.91, 0.41)), 7.2, 5.2, t);
  h += 0.26 * gerstnerCrest(p, normalize(vec2(-0.46, 0.89)), 9.6, 6.4, t);
  h += 0.20 * gerstnerCrest(p, normalize(vec2(0.66, -0.75)), 12.8, 7.6, t);
  h += 0.14 * gerstnerCrest(p, normalize(vec2(-0.85, -0.52)), 16.5, 8.8, t);
  h += 0.10 * gerstnerCrest(p, normalize(vec2(0.24, 0.97)), 21.0, 9.5, t);
  h += 0.42 * fluidFbm(p * 3.8 + vec2(-t * 1.05, t * 0.65));
  return h;
}

void main() {
  float p = clamp(u_progress, 0.0, 1.0);
  vec2 uv = v_texCoord;

  if (p <= 0.0001) {
    fragColor = texture(u_outgoing, uv);
    return;
  }
  if (p >= 0.9999) {
    fragColor = texture(u_incoming, uv);
    return;
  }

  float minDim = max(min(u_resolution.x, u_resolution.y), 1.0);
  vec2 scale = u_resolution / minDim;
  vec2 pos = (uv - 0.5) * scale;

  float strength = clamp(u_strength, 0.2, 1.5);
  float causticsAmt = clamp(u_caustics, 0.0, 1.0);
  float t = p * 2.4;

  // Finite-difference surface height, analytical normal, and wave curvature (Laplacian).
  float eps = 0.009;
  float hC = waterHeight(pos, t);
  float hXP = waterHeight(pos + vec2(eps, 0.0), t);
  float hXM = waterHeight(pos - vec2(eps, 0.0), t);
  float hYP = waterHeight(pos + vec2(0.0, eps), t);
  float hYM = waterHeight(pos - vec2(0.0, eps), t);

  vec2 grad = vec2(hXP - hXM, hYP - hYM) / (2.0 * eps);
  float laplacian = (hXP + hXM + hYP + hYM - 4.0 * hC) / (eps * eps);

  // Fluid wave-front reveal from outgoing to incoming, strictly bounded in [0, 1].
  float pe = p * p * (3.0 - 2.0 * p);
  float waveFront = clamp(uv.x * 0.70 + uv.y * 0.30 + clamp(hC, -1.2, 1.2) * 0.11, 0.0, 1.0);
  float revealW = 0.16;
  float thresh = mix(-revealW - 0.005, 1.0 + revealW + 0.005, pe);
  float reveal = 1.0 - smoothstep(thresh - revealW, thresh + revealW, waveFront);

  float env = pow(max(sin(PI * p), 0.0), 1.22);
  float crestBoost = 1.0 + 0.72 * (4.0 * reveal * (1.0 - reveal));
  float normalGain = 0.12 * strength * env * crestBoost;
  vec3 N = normalize(vec3(-grad.x * normalGain, -grad.y * normalGain, 1.0));

  // Glass-clear Snell optical refraction with subtle RGB chromatic dispersion.
  vec2 refractBase = (N.xy / scale) * (0.072 * strength * env * crestBoost);
  vec2 uvR = clamp(uv + refractBase * 0.88, 0.0, 1.0);
  vec2 uvG = clamp(uv + refractBase * 1.00, 0.0, 1.0);
  vec2 uvB = clamp(uv + refractBase * 1.14, 0.0, 1.0);

  vec4 outG = texture(u_outgoing, uvG);
  vec4 inG = texture(u_incoming, uvG);
  vec3 outRgb = vec3(texture(u_outgoing, uvR).r, outG.g, texture(u_outgoing, uvB).b);
  vec3 inRgb = vec3(texture(u_incoming, uvR).r, inG.g, texture(u_incoming, uvB).b);
  vec3 baseRgb = mix(outRgb, inRgb, reveal);

  // Shimmering optical caustics where fluid wave curvature focuses light rays.
  float focused = clamp(-laplacian * 0.011, 0.0, 1.4);
  float causticFilament = pow(clamp(focused, 0.0, 1.0), 2.15);

  // Secondary overlapping liquid interference caustic web for crystalline sparkle.
  float hFine = waterHeight(pos * 1.45 + N.xy * 0.12, t * 1.15);
  float webRidge = pow(clamp(1.0 - abs(hFine) * 1.85, 0.0, 1.0), 4.5);

  // Glossy Fresnel rim + specular water-crest glint (top-left key light).
  vec3 lightDir = normalize(vec3(-0.42, -0.58, 0.70));
  vec3 halfVec = normalize(lightDir + vec3(0.0, 0.0, 1.0));
  float specular = pow(max(dot(N, halfVec), 0.0), 48.0);
  float fresnel = pow(clamp(1.0 - max(N.z, 0.0), 0.0, 1.0), 2.2);

  vec3 causticHdr =
    vec3(0.80, 0.96, 1.00) * (causticFilament * 0.95 + webRidge * 0.42) * causticsAmt * env * crestBoost +
    vec3(0.95, 0.99, 1.00) * (specular * (0.45 + 0.70 * causticsAmt) + fresnel * 0.48 * (0.35 + 0.65 * causticsAmt)) * env * crestBoost;

  // Soft-shoulder screen composite preserves crystal-clear luminance with zero gray mud.
  vec3 shimmer = vec3(1.0) - exp(-causticHdr * 1.15);
  vec3 finalRgb = vec3(1.0) - (vec3(1.0) - clamp(baseRgb, 0.0, 1.0)) * (vec3(1.0) - shimmer);

  float outAlpha = clamp(mix(outG.a, inG.a, reveal), 0.0, 1.0);
  fragColor = vec4(clamp(finalRgb, 0.0, 1.0), outAlpha);
}`,
    });
  }

  render(ctx) {
    const props = ctx.properties || {};
    const rawStrength = props.strength;
    const strength =
      typeof rawStrength === "number" && Number.isFinite(rawStrength)
        ? Math.max(0.2, Math.min(1.5, rawStrength))
        : 0.85;

    const rawCaustics = props.caustics;
    const caustics =
      typeof rawCaustics === "number" && Number.isFinite(rawCaustics)
        ? Math.max(0.0, Math.min(1.0, rawCaustics))
        : 0.5;

    const progress =
      typeof ctx.progress === "number" && Number.isFinite(ctx.progress)
        ? Math.max(0, Math.min(1, ctx.progress))
        : 0;

    return ctx.renderPass({
      id: "turbulent-water",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: progress,
        u_resolution: [Math.max(1, ctx.width), Math.max(1, ctx.height)],
        u_strength: strength,
        u_caustics: caustics,
      },
    });
  }
}