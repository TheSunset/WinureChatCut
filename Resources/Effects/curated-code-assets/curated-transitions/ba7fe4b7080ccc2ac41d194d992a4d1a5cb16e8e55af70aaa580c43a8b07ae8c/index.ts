class ZoomCutTransition extends TransitionProcessor {
  initialize(ctx) {
    ctx.compileShader({
      id: "zoom-cut",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform float u_zoomDir;
uniform float u_blur;

in vec2 v_texCoord;
out vec4 fragColor;

const float PI = 3.14159265359;
const int SAMPLES = 21;

vec2 mirrorUV(vec2 uv) {
  return clamp(1.0 - abs(mod(uv, 2.0) - 1.0), 0.0, 1.0);
}

float easeQuint(float t) {
  float s = clamp(t, 0.0, 1.0);
  return s * s * s * (s * (s * 6.0 - 15.0) + 10.0);
}

float velocityQuint(float t) {
  float s = clamp(t, 0.0, 1.0);
  return 30.0 * s * s * (1.0 - s) * (1.0 - s);
}

float hashNoise(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

vec4 sampleRadialZoom(sampler2D tex, vec2 uv, float baseLogScale, float blurSpan, float caAmount, float jitter) {
  vec2 centered = uv - vec2(0.5);
  if (blurSpan < 0.001) {
    float s = exp2(baseLogScale);
    return texture(tex, mirrorUV(centered / max(s, 1e-5) + vec2(0.5)));
  }

  vec4 acc = vec4(0.0);
  float wSum = 0.0;
  for (int i = 0; i < SAMPLES; i++) {
    float f = ((float(i) + 0.5 + jitter * 0.8) / float(SAMPLES)) - 0.5;
    float w = exp(-4.2 * f * f);
    float s = exp2(baseLogScale + f * blurSpan);
    vec2 sampleUV = mirrorUV(centered / max(s, 1e-5) + vec2(0.5));
    acc += texture(tex, sampleUV) * w;
    wSum += w;
  }
  acc /= max(wSum, 1e-5);

  if (caAmount > 0.0005) {
    float sR = exp2(baseLogScale + caAmount);
    float sB = exp2(baseLogScale - caAmount);
    float rVal = texture(tex, mirrorUV(centered / max(sR, 1e-5) + vec2(0.5))).r;
    float bVal = texture(tex, mirrorUV(centered / max(sB, 1e-5) + vec2(0.5))).b;
    acc.r = mix(acc.r, rVal, 0.35);
    acc.b = mix(acc.b, bVal, 0.35);
  }

  return acc;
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

  float e = easeQuint(p);
  float vel = velocityQuint(p);
  float zoomRange = 2.65;

  float logScaleOut = u_zoomDir * e * zoomRange;
  float logScaleIn = u_zoomDir * (e - 1.0) * zoomRange;
  float blurSpan = min(vel * u_blur * 0.44, 0.95);
  float caAmount = vel * u_blur * 0.016 * length(v_texCoord - vec2(0.5));
  float jitter = hashNoise(gl_FragCoord.xy + vec2(p * 113.0, p * 67.0)) - 0.5;

  float mixB = smoothstep(0.46, 0.54, p);
  vec4 outCol = vec4(0.0);
  vec4 inCol = vec4(0.0);

  if (mixB < 0.999) {
    outCol = sampleRadialZoom(u_outgoing, v_texCoord, logScaleOut, blurSpan, caAmount, jitter);
  }
  if (mixB > 0.001) {
    inCol = sampleRadialZoom(u_incoming, v_texCoord, logScaleIn, blurSpan, caAmount, jitter);
  }

  vec4 col = mix(outCol, inCol, mixB);
  float midPulse = sin(PI * p);
  midPulse *= midPulse;
  col.rgb = clamp((col.rgb - vec3(0.5)) * (1.0 + 0.05 * midPulse) + vec3(0.5), 0.0, 1.0);
  fragColor = col;
}
`,
    });
  }

  render(ctx) {
    const rawDir = ctx.properties?.direction;
    const zoomDir = rawDir === "out" ? -1.0 : 1.0;

    const rawBlur = ctx.properties?.blur;
    const parsedBlur =
      typeof rawBlur === "number"
        ? rawBlur
        : typeof rawBlur === "string" && rawBlur.trim() !== ""
          ? Number(rawBlur)
          : NaN;
    const blur = Number.isFinite(parsedBlur)
      ? Math.min(1, Math.max(0, parsedBlur))
      : 0.65;

    const progress = Number.isFinite(ctx.progress)
      ? Math.min(1, Math.max(0, ctx.progress))
      : 0;

    return ctx.renderPass({
      id: "zoom-cut",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: progress,
        u_zoomDir: zoomDir,
        u_blur: blur,
      },
    });
  }
}