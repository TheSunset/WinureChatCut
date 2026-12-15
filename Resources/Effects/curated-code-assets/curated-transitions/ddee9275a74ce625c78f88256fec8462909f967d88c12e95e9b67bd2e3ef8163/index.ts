class DriftingSmokeTransition extends TransitionProcessor {
  async initialize(ctx) {
    ctx.compileShader({
      id: "drifting-smoke",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform float u_style;
uniform float u_softness;
uniform vec3 u_tintColor;

in vec2 v_texCoord;
out vec4 fragColor;

const float PI = 3.14159265359;
const mat2 FBM_ROT = mat2(0.8, -0.6, 0.6, 0.8);

vec2 hash22(vec2 p) {
  p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
  return -1.0 + 2.0 * fract(sin(p) * 43758.5453123);
}

float gradNoise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);

  float a = dot(hash22(i + vec2(0.0, 0.0)), f - vec2(0.0, 0.0));
  float b = dot(hash22(i + vec2(1.0, 0.0)), f - vec2(1.0, 0.0));
  float c = dot(hash22(i + vec2(0.0, 1.0)), f - vec2(0.0, 1.0));
  float d = dot(hash22(i + vec2(1.0, 1.0)), f - vec2(1.0, 1.0));

  return 0.5 + 0.5 * mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm5(vec2 p) {
  float sum = 0.0;
  float amp = 0.5;
  float norm = 0.0;
  for (int i = 0; i < 5; i++) {
    sum += amp * gradNoise(p);
    norm += amp;
    p = FBM_ROT * p * 2.03 + vec2(17.1, 31.7);
    amp *= 0.5;
  }
  return sum / max(norm, 1e-5);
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
  vec2 centered = (uv - 0.5) * scale;

  // Smoke curls gently upward (-y is top) and rightward across the cut.
  vec2 sp = centered * 2.35;
  vec2 drift = vec2(-0.55, 0.78) * p;
  float curlPhase = p * 1.65;

  // Iq-style double domain warp for genuine billowing curl vortices.
  vec2 q = vec2(
    fbm5(sp + drift * 0.62 + vec2(0.0, 0.0)),
    fbm5(sp + drift * 0.48 + vec2(5.2, 1.3))
  );
  vec2 swirl = vec2(q.y - 0.5, -(q.x - 0.5)) * (0.65 + 0.45 * sin(PI * p));
  vec2 r = vec2(
    fbm5(sp + 2.25 * q + swirl + vec2(1.7, 9.2) + drift * 0.92),
    fbm5(sp + 2.25 * q - swirl * 0.6 + vec2(8.3, 2.8) + drift * 0.78 + vec2(curlPhase * 0.18, -curlPhase * 0.12))
  );

  vec2 warpedPos = sp + 2.05 * r + drift * 0.36;
  float density = fbm5(warpedPos);
  float fineWisp = fbm5(sp * 1.95 + 1.55 * r + drift * 1.28 + vec2(3.4, 7.1));
  // Directional tap toward upper-left key light for volumetric depth.
  float litDensity = fbm5(warpedPos + vec2(-0.18, -0.22));
  float lighting = clamp(0.54 + (density - litDensity) * 3.1 + (fineWisp - 0.5) * 0.28, 0.0, 1.0);

  // Diagonal billow flow bounded strictly to [0, 1] for exact endpoint purity.
  float flow = clamp(dot(uv - 0.5, vec2(0.56, -0.44)) + 0.5, 0.0, 1.0);
  float revealField = clamp(flow * 0.44 + density * 0.40 + q.x * 0.16, 0.0, 1.0);

  float pe = p * p * (3.0 - 2.0 * p);
  float softness = clamp(u_softness, 0.2, 1.0);
  float edgeW = mix(0.055, 0.27, softness);
  float thresh = mix(-edgeW - 0.005, 1.0 + edgeW + 0.005, pe);
  float reveal = 1.0 - smoothstep(thresh - edgeW, thresh + edgeW, revealField);

  float env = smoothstep(0.0, 0.15, p) * (1.0 - smoothstep(0.85, 1.0, p));
  float seam = 4.0 * reveal * (1.0 - reveal);

  // Subtle atmospheric turbulence advection inside the active smoke seam.
  vec2 advect = ((r - 0.5) / scale) * (0.018 * seam * env);
  vec4 outCol = texture(u_outgoing, clamp(uv + advect * (1.0 - reveal), 0.0, 1.0));
  vec4 inCol = texture(u_incoming, clamp(uv - advect * reveal, 0.0, 1.0));
  vec4 baseCol = mix(outCol, inCol, reveal);

  // Multi-layered volumetric vapor mass concentrated along the sweeping front.
  float bandWidth = max(edgeW * 1.55, 0.11);
  float frontDist = (revealField - thresh) / bandWidth;
  float frontBand = exp(-frontDist * frontDist * 1.15);
  float ambientBell = pow(max(sin(PI * p), 0.0), 1.6);

  float billowCore = smoothstep(0.18, 0.86, density * 0.64 + fineWisp * 0.36);
  float wispDetail = smoothstep(0.32, 0.92, fineWisp) * smoothstep(0.15, 0.85, length(r - 0.25));
  float rawVapor = frontBand * (0.58 + 0.48 * billowCore) + ambientBell * 0.30 * billowCore + frontBand * 0.32 * wispDetail;
  float vaporAlpha = clamp(rawVapor * env * mix(0.82, 0.95, softness), 0.0, 0.94);

  vec3 finalRgb = baseCol.rgb;

  if (u_style < 0.5) {
    // Light Mist: airy backlit silver-white atmospheric mist.
    vec3 mistShadow = vec3(0.66, 0.73, 0.82);
    vec3 mistLit = vec3(0.97, 0.985, 1.0);
    vec3 mistCol = mix(mistShadow, mistLit, lighting);
    vec3 mistLifted = mistCol + vec3(0.08, 0.09, 0.11) * wispDetail * lighting;
    vec3 normalBlend = mix(baseCol.rgb, clamp(mistLifted, 0.0, 1.0), vaporAlpha * 0.78);
    vec3 screenBlend = vec3(1.0) - (vec3(1.0) - normalBlend) * (vec3(1.0) - mistCol * (vaporAlpha * 0.26));
    finalRgb = screenBlend;
  } else if (u_style < 1.5) {
    // Dark Smoke: moody volumetric charcoal-slate plume with soft silver rim lighting.
    vec3 plumeCore = vec3(0.045, 0.052, 0.064);
    vec3 plumeRim = vec3(0.30, 0.34, 0.41);
    float rimMask = clamp((1.0 - billowCore * 0.65) * lighting + wispDetail * 0.35, 0.0, 1.0);
    vec3 smokeCol = mix(plumeCore, plumeRim, rimMask * 0.78);
    // Subtle translucent attenuation before opaque smoke core.
    vec3 darkened = baseCol.rgb * (1.0 - vaporAlpha * 0.28);
    finalRgb = mix(darkened, smokeCol, vaporAlpha * 0.92);
  } else {
    // Tinted: colored atmospheric haze guided by tintColor.
    vec3 tint = clamp(u_tintColor, 0.0, 1.0);
    vec3 tintShadow = tint * vec3(0.34, 0.36, 0.42);
    vec3 tintLit = mix(tint, vec3(0.98, 0.99, 1.0), 0.36);
    vec3 hazeCol = mix(tintShadow, tintLit, lighting);
    vec3 normalBlend = mix(baseCol.rgb, hazeCol, vaporAlpha * 0.80);
    vec3 scatter = tintLit * (vaporAlpha * wispDetail * 0.24);
    finalRgb = vec3(1.0) - (vec3(1.0) - normalBlend) * (vec3(1.0) - scatter);
  }

  float outAlpha = clamp(mix(outCol.a, inCol.a, reveal) + vaporAlpha * 0.2, 0.0, 1.0);
  fragColor = vec4(clamp(finalRgb, 0.0, 1.0), outAlpha);
}`,
    });
  }

  render(ctx) {
    const props = ctx.properties || {};
    const styleStr = typeof props.style === "string" ? props.style : "light-mist";
    const styleIndex = styleStr === "dark-smoke" ? 1 : styleStr === "tinted" ? 2 : 0;

    const rawSoft = props.softness;
    const softness =
      typeof rawSoft === "number" && Number.isFinite(rawSoft)
        ? Math.max(0.2, Math.min(1.0, rawSoft))
        : 0.65;

    let tint = [0.784, 0.839, 0.898];
    if (typeof props.tintColor === "string") {
      const cleaned = props.tintColor.replace("#", "").trim();
      const hex =
        cleaned.length === 3
          ? cleaned[0] + cleaned[0] + cleaned[1] + cleaned[1] + cleaned[2] + cleaned[2]
          : cleaned;
      if (hex.length === 6) {
        const parsed = Number.parseInt(hex, 16);
        if (Number.isFinite(parsed)) {
          tint = [
            ((parsed >> 16) & 255) / 255,
            ((parsed >> 8) & 255) / 255,
            (parsed & 255) / 255,
          ];
        }
      }
    }

    const progress =
      typeof ctx.progress === "number" && Number.isFinite(ctx.progress)
        ? Math.max(0, Math.min(1, ctx.progress))
        : 0;

    return ctx.renderPass({
      id: "drifting-smoke",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: progress,
        u_resolution: [Math.max(1, ctx.width), Math.max(1, ctx.height)],
        u_style: styleIndex,
        u_softness: softness,
        u_tintColor: tint,
      },
    });
  }
}