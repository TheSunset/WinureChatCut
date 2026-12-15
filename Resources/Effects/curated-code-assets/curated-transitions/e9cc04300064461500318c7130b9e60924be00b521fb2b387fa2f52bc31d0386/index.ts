class FilmBurnTransition extends TransitionProcessor {
  async initialize(ctx) {
    ctx.compileShader({
      id: "film-burn",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform float u_style;
uniform float u_intensity;

in vec2 v_texCoord;
out vec4 fragColor;

const float PI = 3.14159265359;
const mat2 ROT = mat2(0.8, -0.6, 0.6, 0.8);

float hash12(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

float valueNoise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);
  float a = hash12(i + vec2(0.0, 0.0));
  float b = hash12(i + vec2(1.0, 0.0));
  float c = hash12(i + vec2(0.0, 1.0));
  float d = hash12(i + vec2(1.0, 1.0));
  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm4(vec2 p) {
  float sum = 0.0;
  float amp = 0.5;
  float norm = 0.0;
  for (int i = 0; i < 4; i++) {
    sum += amp * valueNoise(p);
    norm += amp;
    p = ROT * p * 2.05 + vec2(11.3, 27.9);
    amp *= 0.5;
  }
  return sum / max(norm, 1e-5);
}

float easeInOutQuart(float t) {
  if (t < 0.5) {
    return 8.0 * t * t * t * t;
  }
  float k = -2.0 * t + 2.0;
  return 1.0 - (k * k * k * k) * 0.5;
}

vec4 fetchGateStrip(vec2 uv, float scrollY, float gapHeight, float intensity, float jitterX) {
  float stripY = uv.y + scrollY;
  float xCoord = clamp(uv.x + jitterX, 0.0, 1.0);

  // Outgoing frame occupies [0.0, 1.0].
  if (stripY <= 1.0) {
    vec4 texCol = texture(u_outgoing, vec2(xCoord, clamp(stripY, 0.0, 1.0)));
    float edgeProx = smoothstep(0.92, 1.0, stripY);
    vec3 edgeHalation = vec3(0.82, 0.22, 0.06) * (edgeProx * edgeProx * 0.35 * intensity);
    float gateShade = mix(1.0, 0.62, smoothstep(0.965, 1.0, stripY));
    return vec4(clamp(texCol.rgb * gateShade + edgeHalation, 0.0, 1.0), texCol.a);
  }

  // Incoming frame occupies [1.0 + gapHeight, 2.0 + gapHeight].
  if (stripY >= 1.0 + gapHeight) {
    float inY = stripY - (1.0 + gapHeight);
    vec4 texCol = texture(u_incoming, vec2(xCoord, clamp(inY, 0.0, 1.0)));
    float edgeProx = 1.0 - smoothstep(0.0, 0.08, inY);
    vec3 edgeHalation = vec3(0.86, 0.28, 0.08) * (edgeProx * edgeProx * 0.35 * intensity);
    float gateShade = mix(0.62, 1.0, smoothstep(0.0, 0.035, inY));
    return vec4(clamp(texCol.rgb * gateShade + edgeHalation, 0.0, 1.0), texCol.a);
  }

  // Dark celluloid frame-line divider with warm reddish-amber edge halation.
  float gapT = (stripY - 1.0) / max(gapHeight, 1e-4);
  float borderGlow = exp(-pow(min(gapT, 1.0 - gapT) / 0.22, 2.0));
  vec3 celluloid = vec3(0.022, 0.018, 0.017) + vec3(0.76, 0.20, 0.05) * (borderGlow * 0.42 * intensity);
  return vec4(clamp(celluloid, 0.0, 1.0), 1.0);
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
  float intensity = clamp(u_intensity, 0.3, 1.5);

  if (u_style > 0.5) {
    // Gate Roll: physical 35mm vertical film-strip transport with shutter blur & halation.
    float gapHeight = 0.068;
    float totalTravel = 1.0 + gapHeight;
    float scroll = easeInOutQuart(p) * totalTravel;

    float pPrev = clamp(p - 0.01, 0.0, 1.0);
    float pNext = clamp(p + 0.01, 0.0, 1.0);
    float vel = (easeInOutQuart(pNext) - easeInOutQuart(pPrev)) / 0.02;
    float env = smoothstep(0.0, 0.10, p) * (1.0 - smoothstep(0.90, 1.0, p));

    float blurSpan = vel * 0.042 * totalTravel * env;
    float gateJitterX = (sin(p * 47.0) * 0.6 + sin(p * 83.0) * 0.4) * 0.0024 * clamp(vel, 0.0, 2.0) * env;
    float dither = hash12(uv * u_resolution + vec2(floor(p * 24.0) * 19.7)) - 0.5;

    vec4 accum = vec4(0.0);
    const int TAPS = 12;
    for (int i = 0; i < TAPS; i++) {
      float f = (float(i) + 0.5 + dither * 0.75) / float(TAPS) - 0.5;
      float tapScroll = clamp(scroll + f * blurSpan, 0.0, totalTravel);
      accum += fetchGateStrip(uv, tapScroll, gapHeight, intensity, gateJitterX);
    }
    vec4 rolled = accum / float(TAPS);

    // Subtle 24fps film grain & warm projector gate flicker peaking mid-transport.
    float grainStep = floor(p * 24.0);
    float grain = (hash12(floor(uv * u_resolution * 0.65) + vec2(grainStep * 13.7, grainStep * 7.3)) - 0.5) * 0.055 * env;
    float flicker = 1.0 + (sin(p * 39.0) * 0.045) * clamp(vel, 0.0, 1.5) * env;
    vec3 finalRgb = clamp(rolled.rgb * flicker + vec3(grain), 0.0, 1.0);
    fragColor = vec4(finalRgb, clamp(rolled.a, 0.0, 1.0));
    return;
  }

  // Emulsion Burn: authentic Kodak 35mm asymmetric edge light-leak flash burn.
  float env = smoothstep(0.0, 0.14, p) * (1.0 - smoothstep(0.86, 1.0, p));
  float bell = pow(max(sin(PI * p), 0.0), 1.35);

  vec2 warp = vec2(
    fbm4(pos * 1.85 + vec2(p * 0.6, 1.7)),
    fbm4(pos * 1.85 + vec2(4.3, -p * 0.5))
  ) - 0.5;
  float emulsionNoise = fbm4(pos * 2.5 + warp * 1.35 + vec2(p * 0.45, -p * 0.35));
  float fineLeak = fbm4(pos * 5.2 + warp * 0.9 + vec2(7.1, 2.9));

  // Asymmetric sprocket-edge light-leak lobes blooming across the frame with rich crimson-to-amber gradients.
  vec2 halfExt = 0.5 * scale;
  float lobeLeft = exp(-length((pos - vec2(-halfExt.x * 0.96, -halfExt.y * 0.14)) * vec2(0.95, 0.58) + warp * 0.45) * mix(3.8, 1.75, bell));
  float lobeTopRight = exp(-length((pos - vec2(halfExt.x * 0.84, -halfExt.y * 0.90)) * vec2(0.82, 0.96) + warp * 0.38) * mix(4.0, 1.95, bell));
  float lobeLower = exp(-length((pos - vec2(halfExt.x * 0.12, halfExt.y * 0.98)) * vec2(0.75, 0.92) - warp * 0.34) * mix(4.2, 2.15, bell));

  float leakShape = clamp(lobeLeft * 1.15 + lobeTopRight * 0.95 + lobeLower * 0.65, 0.0, 2.0);
  float burnField = (leakShape * (0.48 + 0.78 * emulsionNoise) + bell * (0.14 * emulsionNoise + 0.12 * fineLeak)) * bell * env;
  float e = burnField * intensity * 1.28;

  // Organic emulsion melt reveal biased so hottest burned regions dissolve first.
  float meltField = clamp(emulsionNoise * 0.55 + (1.0 - clamp(leakShape * 0.42, 0.0, 0.8)) * 0.45, 0.0, 1.0);
  float meltW = 0.18;
  float meltT = mix(-meltW - 0.005, 1.0 + meltW + 0.005, p * p * (3.0 - 2.0 * p));
  float reveal = 1.0 - smoothstep(meltT - meltW, meltT + meltW, meltField);

  vec4 outCol = texture(u_outgoing, uv);
  vec4 inCol = texture(u_incoming, uv);
  vec4 baseCol = mix(outCol, inCol, reveal);

  // Subtle warm photochemical dye shift & emulsion exposure lift.
  vec3 warmShift = baseCol.rgb * mix(vec3(1.0), vec3(1.12, 0.90, 0.74), clamp(e * 0.42, 0.0, 0.55));
  vec3 exposed = warmShift * (1.0 + clamp(e * 0.24, 0.0, 0.55));

  // Kodak 35mm three-stage emulsion spectral burn ramp:
  // deep crimson outer halo -> glowing tangerine-amber mid-band -> hot pale-cream core along sprocket edges.
  vec3 crimson = vec3(0.68, 0.05, 0.02);
  vec3 amber = vec3(1.00, 0.38, 0.05);
  vec3 creamCore = vec3(1.00, 0.92, 0.72);

  vec3 burnHdr =
    crimson * smoothstep(0.05, 0.55, e) * 0.92 +
    amber * smoothstep(0.32, 0.98, e) * 1.25 +
    creamCore * smoothstep(0.88, 1.55, e) * 1.55;

  // Authentic 24fps 35mm silver-halide grain modulated by burn envelope.
  float grainStep = floor(p * 24.0);
  float grain = (hash12(floor(uv * u_resolution * 0.7) + vec2(grainStep * 17.3, grainStep * 9.1)) - 0.5) * 0.065 * env * (0.45 + 0.55 * clamp(e, 0.0, 1.0));

  vec3 bloomScreen = vec3(1.0) - exp(-burnHdr * 1.15);
  vec3 finalRgb = vec3(1.0) - (vec3(1.0) - clamp(exposed, 0.0, 1.0)) * (vec3(1.0) - bloomScreen);
  finalRgb = clamp(finalRgb + vec3(grain), 0.0, 1.0);

  fragColor = vec4(finalRgb, clamp(baseCol.a, 0.0, 1.0));
}`,
    });
  }

  render(ctx) {
    const props = ctx.properties || {};
    const styleStr = typeof props.style === "string" ? props.style : "emulsion-burn";
    const styleIndex = styleStr === "gate-roll" ? 1 : 0;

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
      id: "film-burn",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: progress,
        u_resolution: [Math.max(1, ctx.width), Math.max(1, ctx.height)],
        u_style: styleIndex,
        u_intensity: intensity,
      },
    });
  }
}