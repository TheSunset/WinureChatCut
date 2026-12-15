const SPLIT_REVEAL_FRAG = `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform float u_isVertical;
uniform float u_reveal;
uniform float u_velocity;

in vec2 v_texCoord;
out vec4 fragColor;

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
  float reveal = clamp(u_reveal, 0.0, 1.0);
  float minDim = max(min(u_resolution.x, u_resolution.y), 1.0);
  float axisRes = max(isVert > 0.5 ? u_resolution.y : u_resolution.x, 1.0);
  float axisLengthInMinDim = axisRes / minDim;
  float edgePx = 0.85 / axisRes;

  float coord = isVert > 0.5 ? v_texCoord.y : v_texCoord.x;
  float dCenter = abs(coord - 0.5);
  float shift = 0.5 * reveal;

  float rawOutMask = smoothstep(shift - edgePx, shift + edgePx, dCenter);
  float outMask = mix(1.0, rawOutMask, smoothstep(0.0, edgePx * 2.0, shift))
    * (1.0 - smoothstep(0.5 - edgePx * 2.0, 0.5, shift));
  float shadowEnv = smoothstep(0.0, 0.12, reveal) * (1.0 - smoothstep(0.86, 1.0, reveal));

  // Unveiled incoming shot settles softly from 1.04x -> 1.0x for subtle depth
  vec4 inCol = vec4(0.0);
  if (outMask < 0.9999) {
    float invP = 1.0 - p;
    float settle = 1.0 - invP * invP * invP;
    float inScale = mix(1.04, 1.0, settle);
    vec2 inUv = vec2(0.5) + (v_texCoord - vec2(0.5)) / max(inScale, 1e-5);
    inCol = texture(u_incoming, clamp(inUv, vec2(0.0), vec2(1.0)));

    // Subtle lift from slight initial depth shade + soft inner shadow from parted edges
    float depthLift = mix(0.90, 1.0, smoothstep(0.0, 0.55, reveal));
    float innerDist = max(shift - dCenter, 0.0) * axisLengthInMinDim;
    float contact = 0.38 * exp(-innerDist / 0.011);
    float penumbra = 0.24 * exp(-innerDist / 0.062);
    float innerShadow = clamp((contact + penumbra) * shadowEnv, 0.0, 0.65);
    inCol.rgb *= depthLift * (1.0 - innerShadow);
  }

  // Parting outgoing halves with gentle directional motion blur
  vec4 outCol = vec4(0.0);
  if (outMask > 0.0001) {
    bool isLowHalf = coord < 0.5;
    float halfSign = isLowHalf ? 1.0 : -1.0;
    float minHalf = isLowHalf ? 0.0 : 0.5;
    float maxHalf = isLowHalf ? 0.5 : 1.0;
    float baseCoord = clamp(coord + halfSign * shift, minHalf, maxHalf);
    float blurSpan = clamp(u_velocity * 0.009 * (minDim / axisRes), 0.0, 0.036);

    vec4 sum = vec4(0.0);
    float weightSum = 0.0;
    for (int i = -4; i <= 4; i++) {
      float f = float(i) / 4.0;
      float w = exp(-2.0 * f * f);
      float sampleCoord = clamp(baseCoord + f * blurSpan, minHalf, maxHalf);
      vec2 sampleUv = isVert > 0.5 ? vec2(v_texCoord.x, sampleCoord) : vec2(sampleCoord, v_texCoord.y);
      sum += texture(u_outgoing, sampleUv) * w;
      weightSum += w;
    }
    outCol = sum / max(weightSum, 1e-5);

    // Subtle crisp edge highlight on the parted lip
    float lipPx = max(dCenter - shift, 0.0) * axisRes;
    float lip = 0.05 * shadowEnv * exp(-lipPx * 0.8);
    outCol.rgb = clamp(outCol.rgb + vec3(lip), 0.0, 1.0);
  }

  fragColor = clamp(mix(inCol, outCol, outMask), 0.0, 1.0);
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

class SplitRevealTransition extends TransitionProcessor {
  async initialize(ctx) {
    ctx.compileShader({ id: "split_reveal", fragmentShader: SPLIT_REVEAL_FRAG });
  }

  render(ctx) {
    const rawAxis = ctx.properties ? ctx.properties.axis : undefined;
    const isVertical = rawAxis === "vertical" ? 1.0 : 0.0;

    const p = Math.min(1, Math.max(0, ctx.progress));
    const reveal = solveCubicBezier(p, 0.65, 0.0, 0.12, 1.0);

    let velocity = 0;
    if (p > 0.0001 && p < 0.9999) {
      const eps = 0.004;
      const p0 = Math.max(0, p - eps);
      const p1 = Math.min(1, p + eps);
      const r0 = solveCubicBezier(p0, 0.65, 0.0, 0.12, 1.0);
      const r1 = solveCubicBezier(p1, 0.65, 0.0, 0.12, 1.0);
      const edgeFade = Math.min(1, p / 0.03) * Math.min(1, (1 - p) / 0.03);
      velocity = Math.max(0, ((r1 - r0) / Math.max(p1 - p0, 1e-5)) * edgeFade);
    }

    return ctx.renderPass({
      id: "split_reveal",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: p,
        u_resolution: [ctx.width, ctx.height],
        u_isVertical: isVertical,
        u_reveal: reveal,
        u_velocity: velocity,
      },
    });
  }
}