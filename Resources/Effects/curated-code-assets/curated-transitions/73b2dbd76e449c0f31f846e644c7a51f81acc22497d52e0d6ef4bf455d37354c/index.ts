const OPPOSITE_SPLIT_FRAG = `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform float u_isVertical;
uniform float u_dirSign;
uniform vec2 u_curve;
uniform vec2 u_velocity;

in vec2 v_texCoord;
out vec4 fragColor;

vec4 sampleSlideHalf(vec2 uv, float amount, float vel, float forwardSign, float isVert, float axisPx, float blurScale) {
  float shutterBlur = clamp(vel * 0.015 * blurScale, 0.0, 0.085);
  vec4 accum = vec4(0.0);
  float weightSum = 0.0;

  for (int i = -5; i <= 5; i++) {
    float t = float(i) / 5.0;
    float w = exp(-2.0 * t * t);
    float sampleAmt = clamp(amount + t * shutterBlur, 0.0, 1.0);

    float s = isVert > 0.5 ? uv.y : uv.x;
    float useIn;
    float outS;
    float inS;

    if (forwardSign > 0.0) {
      float seam = sampleAmt;
      useIn = 1.0 - smoothstep(seam - axisPx, seam + axisPx, s);
      outS = clamp(s - sampleAmt, 0.0, 1.0);
      inS = clamp(s + (1.0 - sampleAmt), 0.0, 1.0);
    } else {
      float seam = 1.0 - sampleAmt;
      useIn = smoothstep(seam - axisPx, seam + axisPx, s);
      outS = clamp(s + sampleAmt, 0.0, 1.0);
      inS = clamp(s - (1.0 - sampleAmt), 0.0, 1.0);
    }

    vec2 uvOut = isVert > 0.5 ? vec2(uv.x, outS) : vec2(outS, uv.y);
    vec2 uvIn = isVert > 0.5 ? vec2(uv.x, inS) : vec2(inS, uv.y);

    vec4 col;
    if (useIn <= 0.0001) {
      col = texture(u_outgoing, uvOut);
    } else if (useIn >= 0.9999) {
      col = texture(u_incoming, uvIn);
    } else {
      col = mix(texture(u_outgoing, uvOut), texture(u_incoming, uvIn), useIn);
    }

    accum += col * w;
    weightSum += w;
  }

  return accum / max(weightSum, 1e-5);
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

  float isVert = u_isVertical;
  float minDim = max(min(u_resolution.x, u_resolution.y), 1.0);
  float axisRes = max(isVert > 0.5 ? u_resolution.y : u_resolution.x, 1.0);
  float crossRes = max(isVert > 0.5 ? u_resolution.x : u_resolution.y, 1.0);
  float axisPx = 0.75 / axisRes;
  float crossPx = 0.75 / crossRes;
  float blurScale = clamp(minDim / axisRes, 0.55, 1.15);

  float crossCoord = isVert > 0.5 ? v_texCoord.x : v_texCoord.y;
  float seamDelta = crossCoord - 0.5;

  float signLow = u_dirSign;
  float signHigh = -u_dirSign;

  vec4 color;
  if (seamDelta < -crossPx) {
    color = sampleSlideHalf(v_texCoord, u_curve.x, u_velocity.x, signLow, isVert, axisPx, blurScale);
  } else if (seamDelta > crossPx) {
    color = sampleSlideHalf(v_texCoord, u_curve.y, u_velocity.y, signHigh, isVert, axisPx, blurScale);
  } else {
    float blend = smoothstep(-crossPx, crossPx, seamDelta);
    vec4 lowCol = sampleSlideHalf(v_texCoord, u_curve.x, u_velocity.x, signLow, isVert, axisPx, blurScale);
    vec4 highCol = sampleSlideHalf(v_texCoord, u_curve.y, u_velocity.y, signHigh, isVert, axisPx, blurScale);
    color = mix(lowCol, highCol, blend);
  }

  // Subtle velocity-linked hairline contact shade along the active center split
  float velAvg = 0.5 * (u_velocity.x + u_velocity.y);
  float motionEnv = smoothstep(0.0, 1.2, velAvg);
  float seamPxDist = abs(seamDelta) * crossRes;
  float seamShade = 1.0 - 0.14 * motionEnv * exp(-seamPxDist * 0.55);
  color.rgb *= seamShade;

  fragColor = clamp(color, 0.0, 1.0);
}
`;

function solveCubicBezier(p, x1, y1, x2, y2) {
  if (p <= 0) return 0;
  if (p >= 1) return 1;
  let low = 0;
  let high = 1;
  for (let i = 0; i < 18; i++) {
    const mid = 0.5 * (low + high);
    const inv = 1 - mid;
    const x = 3 * inv * inv * mid * x1 + 3 * inv * mid * mid * x2 + mid * mid * mid;
    if (x < p) low = mid;
    else high = mid;
  }
  const t = 0.5 * (low + high);
  const inv = 1 - t;
  return 3 * inv * inv * t * y1 + 3 * inv * t * t * y2 + t * t * t;
}

function evalCurveAndVelocity(p, x1, y1, x2, y2) {
  const val = solveCubicBezier(p, x1, y1, x2, y2);
  if (p <= 0.0001 || p >= 0.9999) return [val, 0];
  const eps = 0.004;
  const p0 = Math.max(0, p - eps);
  const p1 = Math.min(1, p + eps);
  const v0 = solveCubicBezier(p0, x1, y1, x2, y2);
  const v1 = solveCubicBezier(p1, x1, y1, x2, y2);
  const span = Math.max(p1 - p0, 1e-5);
  const edgeFade = Math.min(1, p / 0.03) * Math.min(1, (1 - p) / 0.03);
  return [val, Math.max(0, ((v1 - v0) / span) * edgeFade)];
}

class OppositeSplitTransition extends TransitionProcessor {
  async initialize(ctx) {
    ctx.compileShader({ id: "opposite_split", fragmentShader: OPPOSITE_SPLIT_FRAG });
  }

  render(ctx) {
    const rawAxis = ctx.properties ? ctx.properties.axis : undefined;
    const rawDirection = ctx.properties ? ctx.properties.direction : undefined;
    const isVertical = rawAxis === "vertical" ? 1.0 : 0.0;
    const dirSign = rawDirection === "reverse" ? -1.0 : 1.0;

    const p = Math.min(1, Math.max(0, ctx.progress));
    const [curveA, velA] = evalCurveAndVelocity(p, 0.76, 0.0, 0.20, 1.0);
    const [curveB, velB] = evalCurveAndVelocity(p, 0.82, 0.0, 0.14, 1.0);

    return ctx.renderPass({
      id: "opposite_split",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: p,
        u_resolution: [ctx.width, ctx.height],
        u_isVertical: isVertical,
        u_dirSign: dirSign,
        u_curve: [curveA, curveB],
        u_velocity: [velA, velB],
      },
    });
  }
}