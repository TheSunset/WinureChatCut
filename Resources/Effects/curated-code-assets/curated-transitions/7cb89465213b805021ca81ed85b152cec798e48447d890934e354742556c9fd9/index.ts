class BounceSlideTransition extends TransitionProcessor {
  initialize(ctx) {
    ctx.compileShader({
      id: "bounce-slide",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform vec2 u_dir;
uniform float u_bounce;
uniform float u_blur;

in vec2 v_texCoord;
out vec4 fragColor;

const float PI = 3.14159265359;
const int SAMPLES = 13;

vec2 mirrorUV(vec2 uv) {
  return clamp(1.0 - abs(mod(uv, 2.0) - 1.0), 0.0, 1.0);
}

float hashNoise(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

// Kinetic push curve with crisp anticipation pullback and damped elastic spring overshoot settling exactly to 1.0.
float evalBouncePos(float p, float bounce) {
  float s = clamp(p, 0.0, 1.0);
  if (s <= 0.0) return 0.0;
  if (s >= 1.0) return 1.0;

  // Swift whip travel crossing 0.5 near p = 0.42 and reaching 1.0 at p = 0.64, then elastic spring rebound.
  float travelT = clamp(s / 0.64, 0.0, 1.0);
  float base = travelT * travelT * travelT * (travelT * (6.0 * travelT - 15.0) + 10.0);

  // Subtle tactile anticipation pullback at launch.
  float anti = -0.036 * bounce * sin(PI * clamp(s / 0.18, 0.0, 1.0)) * (1.0 - smoothstep(0.12, 0.24, s));

  // Damped elastic overshoot & rebound after crossing 1.0, strictly windowed to 0 at s = 1.0.
  float springT = clamp((s - 0.56) / 0.44, 0.0, 1.0);
  float windowEnd = smoothstep(0.0, 0.14, springT) * (1.0 - smoothstep(0.84, 1.0, springT));
  float overshoot = 0.125 * bounce * exp(-3.1 * springT) * sin(springT * 2.15 * PI) * windowEnd;

  return base + anti + overshoot;
}

vec4 sampleTape(vec2 uv, float offset, float feather) {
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

  float pos = evalBouncePos(p, u_bounce);
  float posNext = evalBouncePos(min(p + 0.006, 1.0), u_bounce);
  float posPrev = evalBouncePos(max(p - 0.006, 0.0), u_bounce);
  float vel = abs(posNext - posPrev) / 0.012;

  float refSize = sqrt(max(u_resolution.x * u_resolution.y, 1.0));
  float axisRes = abs(u_dir.x) > 0.5 ? u_resolution.x : u_resolution.y;
  float aspectComp = refSize / max(axisRes, 1.0);
  float feather = 1.6 / max(axisRes, 1.0);

  // Subtle elastic squash/stretch breathing at peak overshoot (strictly 0 at endpoints).
  float stretch = clamp((pos - 1.0) * 0.28, -0.025, 0.035);
  vec2 stretchScale = abs(u_dir.x) > 0.5
    ? vec2(1.0 + stretch, 1.0 - stretch * 0.45)
    : vec2(1.0 - stretch * 0.45, 1.0 + stretch);
  vec2 uvStretched = (v_texCoord - 0.5) / stretchScale + 0.5;

  float blurSpan = min(vel * u_blur * 0.068 * aspectComp, 0.24);
  vec4 acc = vec4(0.0);

  if (blurSpan < 0.0008) {
    acc = sampleTape(uvStretched, pos, feather);
  } else {
    float jitter = hashNoise(gl_FragCoord.xy + vec2(p * 79.0, p * 43.0)) - 0.5;
    float wSum = 0.0;
    for (int i = 0; i < SAMPLES; i++) {
      float f = ((float(i) + 0.5 + jitter * 0.75) / float(SAMPLES)) - 0.5;
      float w = exp(-4.2 * f * f);
      acc += sampleTape(uvStretched, pos + f * blurSpan, feather) * w;
      wSum += w;
    }
    acc /= max(wSum, 1e-5);
  }

  fragColor = vec4(clamp(acc.rgb, 0.0, 1.0), acc.a);
}
`,
    });
  }

  render(ctx) {
    const p = ctx.properties || {};
    const direction = typeof p.direction === "string" ? p.direction : "left";
    // "left" slides outgoing left & brings incoming in from right -> +x tape traversal.
    let dir = [1.0, 0.0];
    if (direction === "right") dir = [-1.0, 0.0];
    else if (direction === "up") dir = [0.0, 1.0];
    else if (direction === "down") dir = [0.0, -1.0];

    const bounce = Math.min(1, Math.max(0, Number(p.bounce ?? 0.65)));
    const blur = Math.min(1, Math.max(0, Number(p.blur ?? 0.65)));
    const w = Math.max(1, Number(ctx.width) || 1);
    const h = Math.max(1, Number(ctx.height) || 1);
    const progress = Number.isFinite(ctx.progress) ? Math.min(1, Math.max(0, ctx.progress)) : 0;

    return ctx.renderPass({
      id: "bounce-slide",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: progress,
        u_resolution: [w, h],
        u_dir: dir,
        u_bounce: Number.isFinite(bounce) ? bounce : 0.65,
        u_blur: Number.isFinite(blur) ? blur : 0.65,
      },
    });
  }
}