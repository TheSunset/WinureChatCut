const STACK_SLIDE_FRAG = `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform vec2 u_dir;
uniform float u_shadow;
uniform float u_slidePos;
uniform float u_velocity;

in vec2 v_texCoord;
out vec4 fragColor;

vec4 sampleSoftBackdrop(vec2 uv) {
  vec2 clamped = clamp(uv, vec2(0.001), vec2(0.999));
  vec2 stepUv = vec2(6.0) / max(u_resolution, vec2(1.0));
  vec4 c = texture(u_outgoing, clamped) * 0.4;
  c += texture(u_outgoing, clamp(clamped + vec2(stepUv.x, 0.0), vec2(0.001), vec2(0.999))) * 0.15;
  c += texture(u_outgoing, clamp(clamped - vec2(stepUv.x, 0.0), vec2(0.001), vec2(0.999))) * 0.15;
  c += texture(u_outgoing, clamp(clamped + vec2(0.0, stepUv.y), vec2(0.001), vec2(0.999))) * 0.15;
  c += texture(u_outgoing, clamp(clamped - vec2(0.0, stepUv.y), vec2(0.001), vec2(0.999))) * 0.15;
  return vec4(c.rgb * 0.24, c.a);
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

  float t = clamp(u_slidePos, 0.0, 1.0);
  float shadowAmt = clamp(u_shadow, 0.0, 1.0);
  float minDim = max(min(u_resolution.x, u_resolution.y), 1.0);
  float axisRes = max(dot(abs(u_dir), u_resolution), 1.0);
  float axisLengthInMinDim = axisRes / minDim;
  float edgePx = 0.85 / axisRes;

  // Unified travel coordinate [0, 1] along u_dir
  float coord = dot(v_texCoord, u_dir) + max(0.0, -(u_dir.x + u_dir.y));
  float ahead = coord - t;

  // Outgoing receding card (~0.94x scale down + gentle depth dimming)
  float depth = smoothstep(0.0, 1.0, t);
  float outScale = mix(1.0, 0.94, depth);
  vec2 outUv = vec2(0.5) + (v_texCoord - vec2(0.5)) / max(outScale, 1e-5);
  vec2 edgeDistUv = min(outUv, vec2(1.0) - outUv);
  vec2 pxSize = vec2(1.0) / max(u_resolution, vec2(1.0));
  float insideCard = smoothstep(-pxSize.x, pxSize.x, edgeDistUv.x)
    * smoothstep(-pxSize.y, pxSize.y, edgeDistUv.y);

  vec4 outCard = texture(u_outgoing, clamp(outUv, vec2(0.0), vec2(1.0)));
  outCard.rgb *= mix(1.0, 0.80, depth);
  vec4 outCol = insideCard >= 0.999
    ? outCard
    : mix(sampleSoftBackdrop(outUv), outCard, insideCard);

  // Soft multi-falloff contact + ambient drop shadow cast ahead of the sliding card
  float shadowPresence = smoothstep(0.0, 0.08, t) * (1.0 - smoothstep(0.92, 1.0, t)) * shadowAmt;
  float distMinDim = max(ahead, 0.0) * axisLengthInMinDim;
  float contactShadow = 0.42 * exp(-distMinDim / 0.012);
  float ambientShadow = 0.34 * exp(-distMinDim / 0.075);
  float castShadow = clamp((contactShadow + ambientShadow) * shadowPresence, 0.0, 0.76);
  outCol.rgb *= (1.0 - castShadow);

  // Incoming sliding card with subtle velocity-linked directional motion blur
  vec4 inCol = vec4(0.0);
  float cardMask = (1.0 - smoothstep(-edgePx, edgePx, ahead)) * smoothstep(0.0, edgePx * 2.0, t);
  cardMask = mix(cardMask, 1.0, smoothstep(1.0 - edgePx * 2.0, 1.0, t));
  if (cardMask > 0.0001) {
    vec2 baseInUv = v_texCoord + u_dir * (1.0 - t);
    float blurSpan = clamp(u_velocity * 0.011 * (minDim / axisRes), 0.0, 0.042);
    vec2 blurStep = u_dir * blurSpan;

    vec4 sum = vec4(0.0);
    float weightSum = 0.0;
    for (int i = -3; i <= 3; i++) {
      float f = float(i) / 3.0;
      float w = exp(-2.0 * f * f);
      vec2 sampleUv = clamp(baseInUv + blurStep * f, vec2(0.0), vec2(1.0));
      sum += texture(u_incoming, sampleUv) * w;
      weightSum += w;
    }
    inCol = sum / max(weightSum, 1e-5);

    // Whisper-subtle leading-edge specular lip for crisp card separation
    float lipDistPx = max(-ahead, 0.0) * axisRes;
    float lipHighlight = 0.055 * shadowPresence * exp(-lipDistPx * 0.75);
    inCol.rgb = clamp(inCol.rgb + vec3(lipHighlight), 0.0, 1.0);
  }

  fragColor = clamp(mix(outCol, inCol, cardMask), 0.0, 1.0);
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

class StackSlideTransition extends TransitionProcessor {
  async initialize(ctx) {
    ctx.compileShader({ id: "stack_slide", fragmentShader: STACK_SLIDE_FRAG });
  }

  render(ctx) {
    const rawDir = ctx.properties ? ctx.properties.direction : undefined;
    const rawShadow = ctx.properties ? ctx.properties.shadow : undefined;

    let dir = [0.0, 1.0];
    if (rawDir === "up") dir = [0.0, -1.0];
    else if (rawDir === "left") dir = [-1.0, 0.0];
    else if (rawDir === "right") dir = [1.0, 0.0];

    const shadowNum = typeof rawShadow === "number" ? rawShadow : Number(rawShadow);
    const shadow = Number.isFinite(shadowNum) ? Math.min(1, Math.max(0, shadowNum)) : 0.5;

    const p = Math.min(1, Math.max(0, ctx.progress));
    const slidePos = solveCubicBezier(p, 0.22, 0.86, 0.20, 1.0);

    let velocity = 0;
    if (p > 0.0001 && p < 0.9999) {
      const eps = 0.004;
      const p0 = Math.max(0, p - eps);
      const p1 = Math.min(1, p + eps);
      const s0 = solveCubicBezier(p0, 0.22, 0.86, 0.20, 1.0);
      const s1 = solveCubicBezier(p1, 0.22, 0.86, 0.20, 1.0);
      const edgeFade = Math.min(1, p / 0.04) * Math.min(1, (1 - p) / 0.04);
      velocity = Math.max(0, ((s1 - s0) / Math.max(p1 - p0, 1e-5)) * edgeFade);
    }

    return ctx.renderPass({
      id: "stack_slide",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: p,
        u_resolution: [ctx.width, ctx.height],
        u_dir: dir,
        u_shadow: shadow,
        u_slidePos: slidePos,
        u_velocity: velocity,
      },
    });
  }
}