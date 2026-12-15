class SteppedSlideTransition extends TransitionProcessor {
  initialize(ctx) {
    ctx.compileShader({
      id: "stepped-slide",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform vec2 u_slideDir;
uniform float u_steps;

in vec2 v_texCoord;
out vec4 fragColor;

const float PI = 3.14159265359;

vec2 mirrorUV(vec2 uv) {
  return clamp(1.0 - abs(mod(uv, 2.0) - 1.0), 0.0, 1.0);
}

vec4 sampleFilmStrip(vec2 uv, float pos, float feather) {
  vec2 tape = uv - u_slideDir * pos;
  vec2 uvA = mirrorUV(tape);
  vec2 uvB = mirrorUV(tape + u_slideDir);

  float seamVal = 0.0;
  if (u_slideDir.x > 0.5) seamVal = -tape.x;
  else if (u_slideDir.x < -0.5) seamVal = tape.x - 1.0;
  else if (u_slideDir.y > 0.5) seamVal = -tape.y;
  else seamVal = tape.y - 1.0;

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

  float steps = clamp(floor(u_steps + 0.5), 3.0, 10.0);
  float snapFrac = 0.34;
  float holdFrac = 1.0 - snapFrac;
  float totalUnits = max(steps - holdFrac, 1.0);
  float u = p * totalUnits;

  float stepIdx = floor(u);
  float local = fract(u);
  float rawStep = clamp(local / max(snapFrac, 1e-5), 0.0, 1.0);
  float microEase = rawStep * rawStep * (3.0 - 2.0 * rawStep);
  float pos = clamp((stepIdx + microEase) / max(steps, 1.0), 0.0, 1.0);

  // Instantaneous movement pulse during each step advance (0 during holds & at endpoints)
  float moving = sin(PI * rawStep);
  float settleDiff = (local - snapFrac) / 0.11;
  float settlePulse = exp(-(settleDiff * settleDiff)) * sin(PI * p);

  float axisRes = abs(u_slideDir.x) > 0.5 ? u_resolution.x : u_resolution.y;
  float feather = 1.25 / max(axisRes, 1.0);

  // Crisp frame with light 5-tap shutter smear during snap transport
  vec4 baseCol = sampleFilmStrip(v_texCoord, pos, feather);
  float smearSpan = moving * (0.36 / max(steps, 1.0));

  if (smearSpan > 0.001) {
    vec4 smear = baseCol * 0.36;
    smear += sampleFilmStrip(v_texCoord, clamp(pos - smearSpan * 0.5, 0.0, 1.0), feather) * 0.22;
    smear += sampleFilmStrip(v_texCoord, clamp(pos + smearSpan * 0.5, 0.0, 1.0), feather) * 0.22;
    smear += sampleFilmStrip(v_texCoord, clamp(pos - smearSpan, 0.0, 1.0), feather) * 0.10;
    smear += sampleFilmStrip(v_texCoord, clamp(pos + smearSpan, 0.0, 1.0), feather) * 0.10;
    baseCol = smear;
  }

  // Subtle trailing ghost echo behind the advancing frame
  float ghostAmount = moving * 0.20;
  if (ghostAmount > 0.002) {
    float trailPos = clamp(pos - 0.58 / max(steps, 1.0), 0.0, 1.0);
    vec4 ghostCol = sampleFilmStrip(v_texCoord, trailPos, feather);
    baseCol = mix(baseCol, ghostCol, ghostAmount);
  }

  // Subtle shutter dip mid-step + crisp micro-contrast lock-in pulse on each step snap
  float shutterDim = 1.0 - 0.035 * moving;
  float contrastLift = 1.0 + 0.07 * settlePulse;
  vec3 rgb = clamp((baseCol.rgb * shutterDim - vec3(0.5)) * contrastLift + vec3(0.5), 0.0, 1.0);
  fragColor = vec4(rgb, baseCol.a);
}
`,
    });
  }

  render(ctx) {
    const rawDir = ctx.properties?.direction;
    const direction = typeof rawDir === "string" ? rawDir : "down";
    let slideDir = [0.0, 1.0];
    if (direction === "up") slideDir = [0.0, -1.0];
    else if (direction === "left") slideDir = [-1.0, 0.0];
    else if (direction === "right") slideDir = [1.0, 0.0];

    const rawSteps = ctx.properties?.steps;
    const parsedSteps =
      typeof rawSteps === "number"
        ? rawSteps
        : typeof rawSteps === "string" && rawSteps.trim() !== ""
          ? Number(rawSteps)
          : NaN;
    const steps = Number.isFinite(parsedSteps)
      ? Math.round(Math.min(10, Math.max(3, parsedSteps)))
      : 6;

    const width = Number.isFinite(ctx.width) && ctx.width > 0 ? ctx.width : 1920;
    const height = Number.isFinite(ctx.height) && ctx.height > 0 ? ctx.height : 1080;
    const progress = Number.isFinite(ctx.progress)
      ? Math.min(1, Math.max(0, ctx.progress))
      : 0;

    return ctx.renderPass({
      id: "stepped-slide",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: progress,
        u_resolution: [width, height],
        u_slideDir: slideDir,
        u_steps: steps,
      },
    });
  }
}