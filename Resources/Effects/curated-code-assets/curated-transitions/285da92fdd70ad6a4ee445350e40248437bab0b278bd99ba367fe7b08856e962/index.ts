class DiagonalWhipTransition extends TransitionProcessor {
  initialize(ctx) {
    ctx.compileShader({
      id: "diagonal-whip",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform vec2 u_dir;
uniform float u_blur;

in vec2 v_texCoord;
out vec4 fragColor;

const float PI = 3.14159265359;
const int SAMPLES = 25;

vec2 mirrorUV(vec2 uv) {
  return clamp(1.0 - abs(mod(uv, 2.0) - 1.0), 0.0, 1.0);
}

float easeInOutCubic(float t) {
  float s = clamp(t, 0.0, 1.0);
  if (s < 0.5) {
    return 4.0 * s * s * s;
  }
  float inv = 1.0 - s;
  return 1.0 - 4.0 * inv * inv * inv;
}

float velocityCubic(float t) {
  float s = clamp(t, 0.0, 1.0);
  if (s < 0.5) {
    return 12.0 * s * s;
  }
  float inv = 1.0 - s;
  return 12.0 * inv * inv;
}

float hashNoise(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

vec4 sampleDiagonalStreak(sampler2D tex, vec2 baseUV, vec2 streakVec, float jitter) {
  if (length(streakVec) < 0.0008) {
    return texture(tex, mirrorUV(baseUV));
  }
  vec4 acc = vec4(0.0);
  float wSum = 0.0;
  for (int i = 0; i < SAMPLES; i++) {
    float f = ((float(i) + 0.5 + jitter * 0.85) / float(SAMPLES)) - 0.5;
    float w = exp(-4.4 * f * f);
    acc += texture(tex, mirrorUV(baseUV + streakVec * f)) * w;
    wSum += w;
  }
  return acc / max(wSum, 1e-5);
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

  float e = easeInOutCubic(p);
  float vel = velocityCubic(p);

  float aspect = u_resolution.x / max(u_resolution.y, 1.0);
  vec2 travelVec = aspect >= 1.0
    ? u_dir * vec2(1.0, min(aspect, 1.45))
    : u_dir * vec2(min(1.0 / max(aspect, 1e-5), 1.45), 1.0);

  vec2 uvOut = v_texCoord + travelVec * e;
  vec2 uvIn = v_texCoord + travelVec * (e - 1.0);

  float streakScale = min(vel * u_blur * 0.095, 0.30);
  vec2 streakVec = travelVec * streakScale;
  float jitter = hashNoise(gl_FragCoord.xy + vec2(p * 127.0, p * 71.0)) - 0.5;

  float mixB = smoothstep(0.44, 0.56, p);
  vec4 outCol = vec4(0.0);
  vec4 inCol = vec4(0.0);

  if (mixB < 0.999) {
    outCol = sampleDiagonalStreak(u_outgoing, uvOut, streakVec, jitter);
  }
  if (mixB > 0.001) {
    inCol = sampleDiagonalStreak(u_incoming, uvIn, streakVec, jitter);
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
    const direction = typeof rawDir === "string" ? rawDir : "down-right";
    let dir = [1.0, 1.0];
    if (direction === "down-left") dir = [-1.0, 1.0];
    else if (direction === "up-right") dir = [1.0, -1.0];
    else if (direction === "up-left") dir = [-1.0, -1.0];

    const rawBlur = ctx.properties?.blur;
    const parsedBlur =
      typeof rawBlur === "number"
        ? rawBlur
        : typeof rawBlur === "string" && rawBlur.trim() !== ""
          ? Number(rawBlur)
          : NaN;
    const blur = Number.isFinite(parsedBlur)
      ? Math.min(1, Math.max(0, parsedBlur))
      : 0.7;

    const width = Number.isFinite(ctx.width) && ctx.width > 0 ? ctx.width : 1920;
    const height = Number.isFinite(ctx.height) && ctx.height > 0 ? ctx.height : 1080;
    const progress = Number.isFinite(ctx.progress)
      ? Math.min(1, Math.max(0, ctx.progress))
      : 0;

    return ctx.renderPass({
      id: "diagonal-whip",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: progress,
        u_resolution: [width, height],
        u_dir: dir,
        u_blur: blur,
      },
    });
  }
}