class ParallaxSlideTransition extends TransitionProcessor {
  initialize(ctx) {
    ctx.compileShader({
      id: "parallax-slide",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform vec2 u_slideDir;
uniform float u_blur;

in vec2 v_texCoord;
out vec4 fragColor;

const float PI = 3.14159265359;
const int IN_SAMPLES = 13;
const int OUT_SAMPLES = 7;

float easeParallax(float t) {
  float s = clamp(t, 0.0, 1.0);
  if (s >= 1.0) return 1.0;
  float fastOut = 1.0 - pow(max(1.0 - s, 1e-6), 2.6);
  float smoothS = s * s * (3.0 - 2.0 * s);
  return 0.6 * fastOut + 0.4 * smoothS;
}

float velocityParallax(float t) {
  float s = clamp(t, 0.0, 1.0);
  if (s >= 1.0) return 0.0;
  float dFastOut = 2.6 * pow(max(1.0 - s, 1e-6), 1.6);
  float dSmoothS = 6.0 * s * (1.0 - s);
  return 0.6 * dFastOut + 0.4 * dSmoothS;
}

float hashNoise(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

vec4 sampleIncoming(vec2 uv, float motionSpan, float defocus, vec2 aspectScale, float jitter) {
  if (motionSpan < 0.0006 && defocus < 0.0004) {
    return texture(u_incoming, clamp(uv, 0.0, 1.0));
  }
  vec2 perpDir = vec2(-u_slideDir.y, u_slideDir.x);
  vec4 acc = vec4(0.0);
  float wSum = 0.0;
  for (int i = 0; i < IN_SAMPLES; i++) {
    float f = ((float(i) + 0.5 + jitter * 0.75) / float(IN_SAMPLES)) - 0.5;
    float w = exp(-4.8 * f * f);
    float crossJitter = sin(float(i) * 2.39996 + jitter * 6.28318) * defocus;
    vec2 sampleUV = uv + u_slideDir * (f * motionSpan) + perpDir * aspectScale * crossJitter;
    acc += texture(u_incoming, clamp(sampleUV, 0.0, 1.0)) * w;
    wSum += w;
  }
  return acc / max(wSum, 1e-5);
}

vec4 sampleOutgoing(vec2 uv, float blurRad, vec2 aspectScale) {
  if (blurRad < 0.0005) {
    return texture(u_outgoing, clamp(uv, 0.0, 1.0));
  }
  vec4 acc = texture(u_outgoing, clamp(uv, 0.0, 1.0)) * 0.28;
  float wSum = 0.28;
  for (int i = 0; i < OUT_SAMPLES - 1; i++) {
    float angle = float(i) * (2.0 * PI / float(OUT_SAMPLES - 1)) + 0.35;
    vec2 offs = vec2(cos(angle), sin(angle)) * blurRad * aspectScale;
    acc += texture(u_outgoing, clamp(uv + offs, 0.0, 1.0)) * 0.12;
    wSum += 0.12;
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

  float t = easeParallax(p);
  float vel = velocityParallax(p);

  float refSize = sqrt(max(u_resolution.x * u_resolution.y, 1.0));
  float axisRes = abs(u_slideDir.x) > 0.5 ? u_resolution.x : u_resolution.y;
  float axisComp = refSize / max(axisRes, 1.0);
  vec2 aspectScale = vec2(refSize / max(u_resolution.x, 1.0), refSize / max(u_resolution.y, 1.0));

  float dist = 0.0;
  if (u_slideDir.x > 0.5) dist = t - v_texCoord.x;
  else if (u_slideDir.x < -0.5) dist = v_texCoord.x - (1.0 - t);
  else if (u_slideDir.y > 0.5) dist = t - v_texCoord.y;
  else dist = v_texCoord.y - (1.0 - t);

  float aa = 1.25 / max(axisRes, 1.0);
  float inMask = smoothstep(-aa, aa, dist);

  vec4 outColor = vec4(0.0);
  if (inMask < 0.999) {
    vec2 uvOut = v_texCoord - u_slideDir * (t * 0.28);
    float outBlur = t * u_blur * 0.0075;
    outColor = sampleOutgoing(uvOut, outBlur, aspectScale);

    // Gentle recession dimming plus delicate soft cast shadow ahead of the incoming edge
    float recedeDim = mix(1.0, 0.72, t);
    float shadowFade = sin(PI * p);
    float shadowWidth = 0.068 * axisComp;
    float edgeDist = max(-dist, 0.0);
    float castShadow = 1.0 - 0.38 * shadowFade * exp(-edgeDist / max(shadowWidth, 1e-4));
    outColor.rgb *= recedeDim * castShadow;
  }

  vec4 inColor = vec4(0.0);
  if (inMask > 0.001) {
    vec2 uvIn = v_texCoord + u_slideDir * (1.0 - t);
    float launchRamp = smoothstep(0.0, 0.08, p);
    float settleCurve = pow(max(1.0 - t, 0.0), 1.35);
    float motionSpan = min(vel * launchRamp * u_blur * 0.075 * axisComp, 0.16);
    float defocus = settleCurve * launchRamp * u_blur * 0.0055;
    float jitter = hashNoise(gl_FragCoord.xy + vec2(p * 83.0, p * 41.0)) - 0.5;
    inColor = sampleIncoming(uvIn, motionSpan, defocus, aspectScale, jitter);

    // Whisper of highlight polish right along the incoming leading edge
    float rimWidth = 0.0045 * axisComp;
    float rimGlow = exp(-max(dist, 0.0) / max(rimWidth, 1e-4)) * sin(PI * p) * 0.04;
    inColor.rgb = clamp(inColor.rgb + vec3(rimGlow), 0.0, 1.0);
  }

  fragColor = mix(outColor, inColor, inMask);
}
`,
    });
  }

  render(ctx) {
    const rawDir = ctx.properties?.direction;
    const direction = typeof rawDir === "string" ? rawDir : "up";
    let slideDir = [0.0, -1.0];
    if (direction === "down") slideDir = [0.0, 1.0];
    else if (direction === "left") slideDir = [-1.0, 0.0];
    else if (direction === "right") slideDir = [1.0, 0.0];

    const rawBlur = ctx.properties?.blur;
    const parsedBlur =
      typeof rawBlur === "number"
        ? rawBlur
        : typeof rawBlur === "string" && rawBlur.trim() !== ""
          ? Number(rawBlur)
          : NaN;
    const blur = Number.isFinite(parsedBlur)
      ? Math.min(1, Math.max(0, parsedBlur))
      : 0.5;

    const width = Number.isFinite(ctx.width) && ctx.width > 0 ? ctx.width : 1920;
    const height = Number.isFinite(ctx.height) && ctx.height > 0 ? ctx.height : 1080;
    const progress = Number.isFinite(ctx.progress)
      ? Math.min(1, Math.max(0, ctx.progress))
      : 0;

    return ctx.renderPass({
      id: "parallax-slide",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: progress,
        u_resolution: [width, height],
        u_slideDir: slideDir,
        u_blur: blur,
      },
    });
  }
}