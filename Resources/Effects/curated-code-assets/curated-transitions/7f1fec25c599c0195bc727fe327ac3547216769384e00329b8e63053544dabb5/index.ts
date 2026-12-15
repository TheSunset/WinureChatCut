class SpinWhipTransition extends TransitionProcessor {
  initialize(ctx) {
    ctx.compileShader({
      id: "spin-whip",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform float u_dirSign;
uniform float u_angleRad;
uniform float u_blur;

in vec2 v_texCoord;
out vec4 fragColor;

const float PI = 3.14159265359;
const int SAMPLES = 17;

vec2 mirrorUV(vec2 uv) {
  return clamp(1.0 - abs(mod(uv, 2.0) - 1.0), 0.0, 1.0);
}

float easeSpin(float t) {
  float s = clamp(t, 0.0, 1.0);
  float quint = s * s * s * (s * (s * 6.0 - 15.0) + 10.0);
  float cubic = s < 0.5 ? 4.0 * s * s * s : 1.0 - 4.0 * (1.0 - s) * (1.0 - s) * (1.0 - s);
  return 0.5 * quint + 0.5 * cubic;
}

float velocitySpin(float t) {
  float s = clamp(t, 0.0, 1.0);
  float dQuint = 30.0 * s * s * (1.0 - s) * (1.0 - s);
  float dCubic = s < 0.5 ? 12.0 * s * s : 12.0 * (1.0 - s) * (1.0 - s);
  return 0.5 * dQuint + 0.5 * dCubic;
}

float hashNoise(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

vec2 rotatedMirrorUV(vec2 centeredAspect, float theta, float aspect, float zoom) {
  // Inverse rotation for visual clockwise spin (+theta) in y-down screen coordinates
  float c = cos(theta);
  float s = sin(theta);
  vec2 rp = vec2(
    centeredAspect.x * c + centeredAspect.y * s,
    -centeredAspect.x * s + centeredAspect.y * c
  );
  vec2 uv = vec2(rp.x / max(aspect, 1e-5), rp.y) / max(zoom, 1e-5) + vec2(0.5);
  return mirrorUV(uv);
}

vec4 sampleArcBlur(sampler2D tex, vec2 centeredAspect, float baseTheta, float arcSpan, float aspect, float zoom, float jitter) {
  if (arcSpan < 0.001) {
    return texture(tex, rotatedMirrorUV(centeredAspect, baseTheta, aspect, zoom));
  }
  vec4 acc = vec4(0.0);
  float wSum = 0.0;
  for (int i = 0; i < SAMPLES; i++) {
    float f = ((float(i) + 0.5 + jitter * 0.8) / float(SAMPLES)) - 0.5;
    float w = exp(-4.2 * f * f);
    float sampleTheta = baseTheta + f * arcSpan;
    acc += texture(tex, rotatedMirrorUV(centeredAspect, sampleTheta, aspect, zoom)) * w;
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

  float e = easeSpin(p);
  float vel = velocitySpin(p);
  float aspect = u_resolution.x / max(u_resolution.y, 1.0);
  vec2 centeredAspect = vec2((v_texCoord.x - 0.5) * aspect, v_texCoord.y - 0.5);

  float totalAngle = u_dirSign * u_angleRad;
  float thetaOut = e * totalAngle;
  float thetaIn = (e - 1.0) * totalAngle;

  float midBell = sin(PI * p);
  float zoom = 1.0 + 0.08 * midBell;
  float arcSpan = clamp(u_angleRad * vel * u_blur * 0.085, 0.0, 0.68);
  float jitter = hashNoise(gl_FragCoord.xy + vec2(p * 139.0, p * 59.0)) - 0.5;

  float mixB = smoothstep(0.45, 0.55, p);
  vec4 outCol = vec4(0.0);
  vec4 inCol = vec4(0.0);

  if (mixB < 0.999) {
    outCol = sampleArcBlur(u_outgoing, centeredAspect, thetaOut, arcSpan, aspect, zoom, jitter);
  }
  if (mixB > 0.001) {
    inCol = sampleArcBlur(u_incoming, centeredAspect, thetaIn, arcSpan, aspect, zoom, jitter);
  }

  vec4 col = mix(outCol, inCol, mixB);
  float midPulse = midBell * midBell;
  col.rgb = clamp((col.rgb - vec3(0.5)) * (1.0 + 0.045 * midPulse) + vec3(0.5), 0.0, 1.0);
  fragColor = col;
}
`,
    });
  }

  render(ctx) {
    const rawDir = ctx.properties?.direction;
    const dirSign = rawDir === "counterclockwise" ? -1.0 : 1.0;

    const rawAngle = ctx.properties?.angle;
    let angleDeg = 180;
    if (rawAngle === "90") angleDeg = 90;
    else if (rawAngle === "360") angleDeg = 360;
    const angleRad = (angleDeg * Math.PI) / 180;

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

    const width = Number.isFinite(ctx.width) && ctx.width > 0 ? ctx.width : 1920;
    const height = Number.isFinite(ctx.height) && ctx.height > 0 ? ctx.height : 1080;
    const progress = Number.isFinite(ctx.progress)
      ? Math.min(1, Math.max(0, ctx.progress))
      : 0;

    return ctx.renderPass({
      id: "spin-whip",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: progress,
        u_resolution: [width, height],
        u_dirSign: dirSign,
        u_angleRad: angleRad,
        u_blur: blur,
      },
    });
  }
}