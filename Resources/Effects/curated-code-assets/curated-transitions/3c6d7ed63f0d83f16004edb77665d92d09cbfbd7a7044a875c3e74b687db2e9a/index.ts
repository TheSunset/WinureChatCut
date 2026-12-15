class AnamorphicFlareTransition extends TransitionProcessor {
  async initialize(ctx) {
    ctx.compileShader({
      id: "anamorphic-flare",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform float u_temperature;
uniform float u_intensity;

in vec2 v_texCoord;
out vec4 fragColor;

const float PI = 3.14159265359;

float anamorphicGhostDisc(vec2 p, vec2 center, float radius, float ringWeight) {
  vec2 d = (p - center) * vec2(1.24, 0.84);
  float dist = length(d) / max(radius, 1e-4);
  float disc = (1.0 - smoothstep(0.22, 1.18, dist)) * 0.42;
  float ring = exp(-pow((dist - 0.86) / 0.16, 2.0)) * ringWeight;
  return disc + ring;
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
  float halfW = 0.5 * scale.x;

  float intensity = clamp(u_intensity, 0.3, 1.5);
  float env = smoothstep(0.0, 0.12, p) * (1.0 - smoothstep(0.88, 1.0, p));
  float broadBell = pow(max(sin(PI * p), 0.0), 1.25);
  float peak = exp(-pow((p - 0.5) / 0.19, 2.0)) * env;

  // Sweep the physical optical source across the upper horizontal third with a subtle arc.
  float sweepCurve = mix(p, p * p * (3.0 - 2.0 * p), 0.62);
  vec2 flareCenter = vec2(
    mix(-halfW * 1.15, halfW * 1.15, sweepCurve),
    -0.055 + 0.045 * sin(PI * p)
  );

  // Subtle chromatic aberration and exposure lift right around the cut peak.
  float cutMix = smoothstep(0.30, 0.70, p);
  vec2 caOffset = (vec2(0.0095, 0.0018) / scale) * peak * intensity;

  vec3 outRgb = vec3(
    texture(u_outgoing, clamp(uv + caOffset, 0.0, 1.0)).r,
    texture(u_outgoing, uv).g,
    texture(u_outgoing, clamp(uv - caOffset, 0.0, 1.0)).b
  );
  vec3 inRgb = vec3(
    texture(u_incoming, clamp(uv + caOffset, 0.0, 1.0)).r,
    texture(u_incoming, uv).g,
    texture(u_incoming, clamp(uv - caOffset, 0.0, 1.0)).b
  );
  float outA = texture(u_outgoing, uv).a;
  float inA = texture(u_incoming, uv).a;
  vec3 baseRgb = mix(outRgb, inRgb, cutMix);

  // Temperature color palettes (Warm Gold / Cool Blue / Neutral).
  vec3 streakCol;
  vec3 coreCol;
  vec3 auraCol;
  vec3 ghostColA;
  vec3 ghostColB;
  if (u_temperature < 0.5) {
    streakCol = vec3(1.00, 0.72, 0.30);
    coreCol = vec3(1.00, 0.96, 0.86);
    auraCol = vec3(0.95, 0.44, 0.14);
    ghostColA = vec3(1.00, 0.68, 0.32);
    ghostColB = vec3(0.92, 0.38, 0.26);
  } else if (u_temperature < 1.5) {
    streakCol = vec3(0.28, 0.66, 1.00);
    coreCol = vec3(0.92, 0.97, 1.00);
    auraCol = vec3(0.16, 0.44, 0.96);
    ghostColA = vec3(0.34, 0.80, 1.00);
    ghostColB = vec3(0.50, 0.46, 1.00);
  } else {
    streakCol = vec3(0.88, 0.93, 1.00);
    coreCol = vec3(1.00, 0.99, 0.97);
    auraCol = vec3(0.76, 0.83, 0.92);
    ghostColA = vec3(0.86, 0.94, 1.00);
    ghostColB = vec3(0.98, 0.89, 0.80);
  }

  vec2 d = pos - flareCenter;
  float r = length(d);

  // Dual-lobe full-width horizontal anamorphic streak + wide optical coating aura.
  float streakCore = exp(-abs(d.y) * 92.0) * exp(-abs(d.x) * (0.55 / max(halfW, 0.5)));
  float streakMid = exp(-abs(d.y) * 24.0) * exp(-abs(d.x) * (0.34 / max(halfW, 0.5)));
  float streakWide = exp(-abs(d.y) * 6.2) * exp(-abs(d.x) * (0.65 / max(halfW, 0.5)));
  float coatRipple = 0.88 + 0.12 * cos(d.x * 16.0 - p * 8.0);

  // Focal bloom & restrained 6-blade cinema iris diffraction.
  float focalCore = exp(-r * 13.5) * 1.45 + exp(-r * 4.4) * 0.55;
  float safeX = (abs(d.x) < 1e-5 && abs(d.y) < 1e-5) ? 1e-5 : d.x;
  float angle = atan(d.y, safeX);
  float irisRays = pow(max(0.5 + 0.5 * cos(angle * 6.0 + 0.25), 0.0), 10.0) * exp(-r * 6.0) * 0.20;

  // 4 physical secondary optical iris ghosts along the opposing lens axis.
  vec2 axisDir = flareCenter / max(length(flareCenter), 1e-4);
  vec2 chromaShift = axisDir * 0.010;

  float g1 = anamorphicGhostDisc(pos, -flareCenter * 0.36, 0.068, 0.35);
  float g2R = anamorphicGhostDisc(pos, -flareCenter * 0.78 + chromaShift, 0.118, 0.72);
  float g2G = anamorphicGhostDisc(pos, -flareCenter * 0.78, 0.118, 0.72);
  float g2B = anamorphicGhostDisc(pos, -flareCenter * 0.78 - chromaShift, 0.118, 0.72);
  float g3 = anamorphicGhostDisc(pos, -flareCenter * 1.18, 0.046, 0.55);
  float g4 = anamorphicGhostDisc(pos, flareCenter * 0.48, 0.145, 0.24);

  vec3 ghostsHdr =
    ghostColA * g1 * 0.26 +
    vec3(g2R * ghostColB.r, g2G * ghostColA.g, g2B * ghostColA.b) * 0.34 +
    coreCol * g3 * 0.28 +
    auraCol * g4 * 0.18;

  // Veiling glare & exposure flash centered on the cut.
  float flashVeil = peak * (0.28 + 0.42 * exp(-abs(d.y) * 4.2));
  vec3 liftedBase = baseRgb * (1.0 + 0.34 * peak * intensity);

  vec3 flareHdr =
    coreCol * (streakCore * 1.45 + focalCore * (0.85 + 0.55 * peak) + irisRays) * broadBell +
    streakCol * (streakMid * 0.92 * coatRipple + flashVeil * 0.65) * broadBell +
    auraCol * (streakWide * 0.52 + flashVeil * 0.45) * broadBell +
    ghostsHdr * env;

  flareHdr *= intensity * env;

  // Filmic highlight desaturation + soft-shoulder screen tone-map (exact identity at flareHdr = 0).
  float hdrLuma = dot(flareHdr, vec3(0.2126, 0.7152, 0.0722));
  vec3 hotFlare = mix(flareHdr, max(flareHdr, vec3(hdrLuma * 0.92)), clamp(hdrLuma * 0.32, 0.0, 0.85));
  vec3 bloomScreen = vec3(1.0) - exp(-hotFlare * 1.18);
  vec3 clampedBase = clamp(liftedBase, 0.0, 1.0);
  vec3 finalRgb = vec3(1.0) - (vec3(1.0) - clampedBase) * (vec3(1.0) - bloomScreen);

  float outAlpha = clamp(mix(outA, inA, cutMix), 0.0, 1.0);
  fragColor = vec4(clamp(finalRgb, 0.0, 1.0), outAlpha);
}`,
    });
  }

  render(ctx) {
    const props = ctx.properties || {};
    const tempStr = typeof props.temperature === "string" ? props.temperature : "warm-gold";
    const tempIndex = tempStr === "cool-blue" ? 1 : tempStr === "neutral" ? 2 : 0;

    const rawIntensity = props.intensity;
    const intensity =
      typeof rawIntensity === "number" && Number.isFinite(rawIntensity)
        ? Math.max(0.3, Math.min(1.5, rawIntensity))
        : 0.9;

    const progress =
      typeof ctx.progress === "number" && Number.isFinite(ctx.progress)
        ? Math.max(0, Math.min(1, ctx.progress))
        : 0;

    return ctx.renderPass({
      id: "anamorphic-flare",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: progress,
        u_resolution: [Math.max(1, ctx.width), Math.max(1, ctx.height)],
        u_temperature: tempIndex,
        u_intensity: intensity,
      },
    });
  }
}