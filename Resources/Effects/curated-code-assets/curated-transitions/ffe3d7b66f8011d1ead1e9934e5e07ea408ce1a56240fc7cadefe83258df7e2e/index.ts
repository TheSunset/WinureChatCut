class SeamlessPanTransition extends TransitionProcessor {
  initialize(ctx) {
    ctx.compileShader({
      id: "seamless-pan",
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

float easePan(float t) {
  float s = clamp(t, 0.0, 1.0);
  float quint = s * s * s * (s * (s * 6.0 - 15.0) + 10.0);
  float cosEase = 0.5 - 0.5 * cos(PI * s);
  return 0.65 * quint + 0.35 * cosEase;
}

float velocityPan(float t) {
  float s = clamp(t, 0.0, 1.0);
  float dQuint = 30.0 * s * s * (1.0 - s) * (1.0 - s);
  float dCos = 0.5 * PI * sin(PI * s);
  return 0.65 * dQuint + 0.35 * dCos;
}

float hashNoise(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

vec4 sampleStrip(vec2 uv, float offset, float feather) {
  vec2 tape = uv + u_dir * offset;
  vec2 uvA = mirrorUV(tape);
  vec2 uvB = mirrorUV(tape - u_dir);

  float seamVal = 0.0;
  if (u_dir.x > 0.5) seamVal = tape.x - 1.0;
  else if (u_dir.x < -0.5) seamVal = -tape.x;
  else if (u_dir.y > 0.5) seamVal = tape.y - 1.0;
  else seamVal = -tape.y;

  float mask = smoothstep(-feather, feather, seamVal);
  return mix(texture(u_outgoing, uvA), texture(u_incoming, uvB), mask);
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

  float offset = easePan(p);
  float vel = velocityPan(p);
  float midBell = sin(PI * p);

  float refSize = sqrt(max(u_resolution.x * u_resolution.y, 1.0));
  float axisRes = abs(u_dir.x) > 0.5 ? u_resolution.x : u_resolution.y;
  float aspectComp = refSize / max(axisRes, 1.0);
  float feather = 1.5 / max(axisRes, 1.0);

  // Subtle wide-angle optical flow bow during mid-pan (zero at endpoints)
  vec2 perpDir = vec2(-u_dir.y, u_dir.x);
  float perpDist = dot(v_texCoord - vec2(0.5), perpDir);
  float flowLead = midBell * (0.012 + 0.010 * u_blur) * (0.25 - perpDist * perpDist) * 2.0;
  vec2 flowUV = v_texCoord - u_dir * flowLead;

  float blurSpan = min(vel * u_blur * 0.135 * aspectComp, 0.34);
  vec4 acc = vec4(0.0);

  if (blurSpan < 0.0008) {
    acc = sampleStrip(flowUV, offset, feather);
  } else {
    float jitter = hashNoise(gl_FragCoord.xy + vec2(p * 97.0, p * 53.0)) - 0.5;
    float weightSum = 0.0;
    for (int i = 0; i < SAMPLES; i++) {
      float f = ((float(i) + 0.5 + jitter * 0.85) / float(SAMPLES)) - 0.5;
      float w = exp(-4.5 * f * f);
      acc += sampleStrip(flowUV, offset + f * blurSpan, feather) * w;
      weightSum += w;
    }
    acc /= max(weightSum, 1e-5);
  }

  // Subtle ~6% cinematic contrast lift mid-pan
  float contrastCurve = midBell * midBell;
  vec3 graded = clamp((acc.rgb - vec3(0.5)) * (1.0 + 0.06 * contrastCurve) + vec3(0.5) + vec3(0.012 * contrastCurve), 0.0, 1.0);
  fragColor = vec4(mix(acc.rgb, graded, 0.9), acc.a);
}
`,
    });
  }

  render(ctx) {
    const rawDir = ctx.properties?.direction;
    const direction = typeof rawDir === "string" ? rawDir : "right";
    let dir = [1.0, 0.0];
    if (direction === "left") dir = [-1.0, 0.0];
    else if (direction === "up") dir = [0.0, -1.0];
    else if (direction === "down") dir = [0.0, 1.0];

    const rawBlur = ctx.properties?.blur;
    const parsedBlur =
      typeof rawBlur === "number"
        ? rawBlur
        : typeof rawBlur === "string" && rawBlur.trim() !== ""
          ? Number(rawBlur)
          : NaN;
    const blur = Number.isFinite(parsedBlur)
      ? Math.min(1, Math.max(0, parsedBlur))
      : 0.6;

    const width = Number.isFinite(ctx.width) && ctx.width > 0 ? ctx.width : 1920;
    const height = Number.isFinite(ctx.height) && ctx.height > 0 ? ctx.height : 1080;
    const progress = Number.isFinite(ctx.progress)
      ? Math.min(1, Math.max(0, ctx.progress))
      : 0;

    return ctx.renderPass({
      id: "seamless-pan",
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