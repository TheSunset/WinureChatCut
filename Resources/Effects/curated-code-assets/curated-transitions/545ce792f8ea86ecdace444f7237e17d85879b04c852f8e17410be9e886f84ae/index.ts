class InkWashTransition extends TransitionProcessor {
  async initialize(ctx) {
    ctx.compileShader({
      id: "ink-wash",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform float u_style;
uniform float u_feather;

in vec2 v_texCoord;
out vec4 fragColor;

const mat2 ROT = mat2(0.8, -0.6, 0.6, 0.8);

float hash12(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

float valueNoise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
  float a = hash12(i + vec2(0.0, 0.0));
  float b = hash12(i + vec2(1.0, 0.0));
  float c = hash12(i + vec2(0.0, 1.0));
  float d = hash12(i + vec2(1.0, 1.0));
  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm5(vec2 p) {
  float sum = 0.0;
  float amp = 0.5;
  float norm = 0.0;
  for (int i = 0; i < 5; i++) {
    sum += amp * valueNoise(p);
    norm += amp;
    p = ROT * p * 2.04 + vec2(13.7, 29.3);
    amp *= 0.5;
  }
  return sum / max(norm, 1e-5);
}

float fbm3(vec2 p) {
  float sum = 0.0;
  float amp = 0.5;
  float norm = 0.0;
  for (int i = 0; i < 3; i++) {
    sum += amp * valueNoise(p);
    norm += amp;
    p = ROT * p * 2.02 + vec2(5.1, 17.9);
    amp *= 0.5;
  }
  return sum / max(norm, 1e-5);
}

float smin(float a, float b, float k) {
  float h = max(k - abs(a - b), 0.0) / max(k, 1e-5);
  return min(a, b) - h * h * k * 0.25;
}

void main() {
  float p = clamp(u_progress, 0.0, 1.0);
  vec2 uv = v_texCoord;

  if (p <= 0.0001) {
    fragColor = texture(u_outgoing, uv);
    return;
  }
  if (p >= 0.9999) {
    fragColor = texture(u_incoming, uv);
    return;
  }

  float minDim = max(min(u_resolution.x, u_resolution.y), 1.0);
  vec2 scale = u_resolution / minDim;
  vec2 pos = (uv - 0.5) * scale;
  float maxRadius = length(0.5 * scale);

  // Xuan-paper fiber weave & fine capillary grain shared across both ink styles.
  float fiberA = fbm3(pos * vec2(26.0, 62.0) + vec2(1.4, 3.7));
  float fiberB = fbm3(pos * vec2(62.0, 26.0) + vec2(8.2, 5.1));
  float paperFiber = fiberA * 0.55 + fiberB * 0.45;
  float microCapillary = valueNoise(pos * 92.0 + vec2(fiberA * 1.8, fiberB * 1.8));

  float field = 0.0;
  float extraDryTooth = 0.0;

  if (u_style < 0.5) {
    // Drop Spread: 3 organic offset ink droplets bloom and coalesce on textured paper.
    vec2 warp1 = vec2(
      fbm5(pos * 2.55 + vec2(1.3, 4.2)),
      fbm5(pos * 2.55 + vec2(6.8, 2.5))
    ) - 0.5;
    vec2 warp2 = vec2(
      fbm3(pos * 5.6 + warp1 * 1.9 + vec2(3.1, 7.4)),
      fbm3(pos * 5.6 + warp1 * 1.9 + vec2(9.2, 1.6))
    ) - 0.5;

    vec2 inkPos = pos + warp1 * 0.24 + warp2 * 0.075;
    float capillaryEdge = (fbm5(pos * 8.2 + warp1 * 1.6) - 0.5) * 0.16 + (paperFiber - 0.5) * 0.085;

    // 3 staggered drop centers scaled safely for both 16:9 and 9:16 frames.
    vec2 c1 = vec2(-0.14, -0.04) * scale;
    vec2 c2 = vec2(0.22, -0.14) * scale;
    vec2 c3 = vec2(0.06, 0.21) * scale;

    float d1 = length(inkPos - c1);
    float d2 = length(inkPos - c2) + 0.11;
    float d3 = length(inkPos - c3) + 0.17;

    float merged = smin(smin(d1, d2, 0.22), d3, 0.24) + capillaryEdge;
    float minBound = -0.14;
    float maxBound = maxRadius * 1.24 + 0.24;
    field = clamp((merged - minBound) / max(maxBound - minBound, 1e-4), 0.0, 1.0);
  } else {
    // Brush Sweep: dynamic sweeping calligraphy stroke with anisotropic bristle streaks.
    vec2 strokeDir = normalize(vec2(1.0, 0.13));
    vec2 strokePerp = vec2(-strokeDir.y, strokeDir.x);

    float halfAlong = 0.5 * (abs(strokeDir.x) * scale.x + abs(strokeDir.y) * scale.y);
    float along = dot(pos, strokeDir);
    float across = dot(pos, strokePerp);
    float alongNorm = clamp(along / max(2.0 * halfAlong, 1e-5) + 0.5, 0.0, 1.0);

    // Anisotropic directional calligraphy bristles (stretched along stroke, fine across).
    float bristleBundle = fbm5(vec2(along * 1.15, across * 9.8) + vec2(0.0, 2.3));
    float dryTail = fbm5(vec2(along * 1.9, across * 28.0) + vec2(4.2, 8.7));
    float fineHair = valueNoise(vec2(along * 3.0, across * 64.0) + vec2(bristleBundle * 2.2, 0.0));
    float spatter = smoothstep(0.76, 0.94, valueNoise(pos * 34.0 + vec2(bristleBundle * 1.5, dryTail * 1.5)));

    // Gentle arched brush pressure profile (center leads, tapered feathered flanks).
    float pressureArc = smoothstep(0.0, 0.65, abs(across)) * 0.12;
    float streakOffset = (bristleBundle - 0.5) * 0.24 + (dryTail - 0.5) * 0.14 + (fineHair - 0.5) * 0.055;

    field = clamp(alongNorm * 0.76 + 0.12 + streakOffset + pressureArc - spatter * 0.045 + (paperFiber - 0.5) * 0.035, 0.0, 1.0);
    extraDryTooth = clamp((1.0 - dryTail) * 0.55 + (1.0 - fineHair) * 0.45, 0.0, 1.0);
  }

  float feather = clamp(u_feather, 0.2, 1.0);
  float edgeW = mix(0.026, 0.14, feather);
  float pe = p * p * (3.0 - 2.0 * p);
  float thresh = mix(-edgeW - 0.005, 1.0 + edgeW + 0.005, pe);

  float reveal = 1.0 - smoothstep(thresh - edgeW, thresh + edgeW, field);
  float env = smoothstep(0.0, 0.09, p) * (1.0 - smoothstep(0.91, 1.0, p));

  // Subtle paper-absorption texture modulation right inside the advancing transition seam.
  float seam = 4.0 * reveal * (1.0 - reveal);
  float fiberShift = (paperFiber - 0.5) * 0.0045 * seam * env;
  vec4 outCol = texture(u_outgoing, clamp(uv + vec2(fiberShift), 0.0, 1.0));
  vec4 inCol = texture(u_incoming, clamp(uv - vec2(fiberShift), 0.0, 1.0));
  vec4 baseCol = mix(outCol, inCol, reveal);

  // Rich wet sumi-ink charcoal rim + subtle leading xuan-paper capillary bleed.
  float distToFront = field - thresh;
  float rimWidth = max(edgeW * 0.78, 0.024);
  float wetRim = exp(-pow(distToFront / rimWidth, 2.0)) * env;
  float fiberTooth = mix(0.62, 1.18, paperFiber) * (1.0 - extraDryTooth * 0.35);

  float bleedWidth = max(edgeW * 1.15, 0.036);
  float capillaryBleed = exp(-pow((distToFront - edgeW * 0.62) / bleedWidth, 2.0)) * (0.45 + 0.55 * microCapillary) * env;

  // Soft water-bleed dampening just ahead of the ink edge.
  vec3 dampened = baseCol.rgb * (1.0 - capillaryBleed * 0.18);

  // Velvety dark sumi-ink carbon-slate pigment pooled along the absorption rim.
  vec3 sumiPigment = mix(vec3(0.030, 0.034, 0.042), vec3(0.11, 0.12, 0.14), clamp(microCapillary * 0.6 + extraDryTooth * 0.4, 0.0, 1.0));
  float rimOpacity = clamp(wetRim * fiberTooth * mix(0.84, 0.58, feather), 0.0, 0.88);
  vec3 finalRgb = mix(dampened, sumiPigment, rimOpacity);

  fragColor = vec4(clamp(finalRgb, 0.0, 1.0), clamp(baseCol.a, 0.0, 1.0));
}`,
    });
  }

  render(ctx) {
    const props = ctx.properties || {};
    const styleStr = typeof props.style === "string" ? props.style : "drop-spread";
    const styleIndex = styleStr === "brush-sweep" ? 1 : 0;

    const rawFeather = props.feather;
    const feather =
      typeof rawFeather === "number" && Number.isFinite(rawFeather)
        ? Math.max(0.2, Math.min(1.0, rawFeather))
        : 0.55;

    const progress =
      typeof ctx.progress === "number" && Number.isFinite(ctx.progress)
        ? Math.max(0, Math.min(1, ctx.progress))
        : 0;

    return ctx.renderPass({
      id: "ink-wash",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: progress,
        u_resolution: [Math.max(1, ctx.width), Math.max(1, ctx.height)],
        u_style: styleIndex,
        u_feather: feather,
      },
    });
  }
}