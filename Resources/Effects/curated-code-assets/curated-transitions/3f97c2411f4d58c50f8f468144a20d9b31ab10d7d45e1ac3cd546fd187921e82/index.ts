class GalleryGridTransition extends TransitionProcessor {
  async initialize(ctx) {
    ctx.compileShader({
      id: "gallery-grid",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform float u_direction;
uniform float u_columns;

in vec2 v_texCoord;
out vec4 fragColor;

float smootherstep(float edge0, float edge1, float x) {
  float t = clamp((x - edge0) / max(edge1 - edge0, 1e-5), 0.0, 1.0);
  return t * t * t * (t * (t * 6.0 - 15.0) + 10.0);
}

vec2 hash22(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.xx + p3.yz) * p3.zy);
}

vec4 fetchTileClip(bool useIncoming, vec2 uv, float dofBlur, vec2 scale) {
  if (dofBlur <= 0.0005) {
    return useIncoming
      ? texture(u_incoming, clamp(uv, 0.0, 1.0))
      : texture(u_outgoing, clamp(uv, 0.0, 1.0));
  }
  vec2 d = (vec2(dofBlur) / scale);
  vec4 c0 = useIncoming ? texture(u_incoming, clamp(uv, 0.0, 1.0)) : texture(u_outgoing, clamp(uv, 0.0, 1.0));
  vec4 c1 = useIncoming ? texture(u_incoming, clamp(uv + vec2(d.x, d.y), 0.0, 1.0)) : texture(u_outgoing, clamp(uv + vec2(d.x, d.y), 0.0, 1.0));
  vec4 c2 = useIncoming ? texture(u_incoming, clamp(uv + vec2(-d.x, d.y), 0.0, 1.0)) : texture(u_outgoing, clamp(uv + vec2(-d.x, d.y), 0.0, 1.0));
  vec4 c3 = useIncoming ? texture(u_incoming, clamp(uv + vec2(d.x, -d.y), 0.0, 1.0)) : texture(u_outgoing, clamp(uv + vec2(d.x, -d.y), 0.0, 1.0));
  vec4 c4 = useIncoming ? texture(u_incoming, clamp(uv + vec2(-d.x, -d.y), 0.0, 1.0)) : texture(u_outgoing, clamp(uv + vec2(-d.x, -d.y), 0.0, 1.0));
  return c0 * 0.28 + (c1 + c2 + c3 + c4) * 0.18;
}

vec4 evalGridWall(
  vec2 uv,
  float zoom,
  float zoomEnv,
  vec2 camCenter,
  vec2 heroInId,
  vec2 panDir,
  vec2 scale,
  float minDim
) {
  // Grid-space coordinates where tile (0, 0) spans [0, 1] x [0, 1] at zoom = 1, camCenter = (0, 0).
  vec2 gridPos = (uv - 0.5) * zoom + camCenter + 0.5;
  vec2 tileId = floor(gridPos);
  vec2 localUv = fract(gridPos);

  // Metric borderless editorial gutter & subtle micro-rounded corners (identical px width in 16:9 & 9:16).
  vec2 halfSize = 0.5 * scale;
  vec2 metricLocal = (localUv - 0.5) * scale;
  float gutter = 0.019 * zoomEnv;
  float cornerR = 0.020 * zoomEnv;
  vec2 innerHalf = max(halfSize - vec2(gutter), vec2(0.002));
  float radius = min(cornerR, min(innerHalf.x, innerHalf.y) * 0.45);
  vec2 q = abs(metricLocal) - (innerHalf - vec2(radius));
  float sdf = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
  float aa = max(1.15 * zoom / minDim, 0.0012);
  float rawTileMask = 1.0 - smoothstep(-aa, aa, sdf);
  float tileMask = mix(1.0, rawTileMask, smoothstep(0.0, 0.03, zoomEnv));

  vec3 gutterColor = vec3(0.048, 0.050, 0.056);
  if (tileMask <= 0.001) {
    return vec4(gutterColor, 1.0);
  }

  bool isHeroOut = length(tileId) < 0.25;
  bool isHeroIn = length(tileId - heroInId) < 0.25;

  // Remap inner tile UVs cleanly so video content fills right to the gutter edge.
  vec2 contentScale = halfSize / max(innerHalf, vec2(0.002));
  vec2 tileUv = clamp((localUv - 0.5) * contentScale + 0.5, 0.0, 1.0);

  bool useIncoming = false;
  vec2 sampleUv = tileUv;
  float gradeGain = 1.0;
  float desat = 0.0;

  if (isHeroOut) {
    useIncoming = false;
    sampleUv = tileUv;
  } else if (isHeroIn) {
    useIncoming = true;
    sampleUv = tileUv;
  } else {
    vec2 rnd = hash22(tileId + vec2(17.3, 41.9));
    // Progressively transition neighboring wall tiles from outgoing to incoming along travel axis.
    float progressAlong = dot(tileId, panDir);
    float bias = smoothstep(-0.6, 2.6, progressAlong);
    useIncoming = (rnd.x + bias * 0.55) > 0.78;

    // Subtle varied editorial crops so surrounding contact-sheet tiles feel cohesive and alive.
    float cropZoom = mix(1.08, 1.28, rnd.y);
    float panSlack = (1.0 - 1.0 / cropZoom) * 0.5;
    vec2 cropOffset = (rnd - 0.5) * 2.0 * panSlack;
    sampleUv = clamp((tileUv - 0.5) / cropZoom + 0.5 + cropOffset, 0.0, 1.0);
    gradeGain = mix(0.84, 0.98, rnd.x);
    desat = mix(0.06, 0.20, rnd.y) * zoomEnv;
  }

  // Subtle peripheral depth-of-field blur & editorial spotlight falloff on non-center tiles.
  float distFromCam = length(tileId - camCenter);
  float periph = smoothstep(0.32, 1.65, distFromCam) * zoomEnv;
  float dofBlur = (isHeroOut || isHeroIn) ? (periph * 0.0045) : (periph * 0.0115);

  vec4 tileCol = fetchTileClip(useIncoming, sampleUv, dofBlur, scale);
  vec3 rgb = tileCol.rgb * gradeGain;
  float luma = dot(rgb, vec3(0.2126, 0.7152, 0.0722));
  rgb = mix(rgb, vec3(luma), desat);

  // Soft peripheral darkening keeps the eye anchored on the gliding hero center.
  float focusFalloff = mix(1.0, 0.62, periph);
  rgb *= focusFalloff;

  vec3 composed = mix(gutterColor, rgb, tileMask);
  float alpha = mix(1.0, tileCol.a, tileMask);
  return vec4(clamp(composed, 0.0, 1.0), clamp(alpha, 0.0, 1.0));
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

  // Direction: 0 = Pan Left (camera moves +X), 1 = Pan Right (camera moves -X), 2 = Pan Up (camera moves +Y).
  vec2 panDir = vec2(1.0, 0.0);
  if (u_direction > 0.5 && u_direction < 1.5) {
    panDir = vec2(-1.0, 0.0);
  } else if (u_direction >= 1.5) {
    panDir = vec2(0.0, 1.0);
  }

  float gridCols = u_columns > 3.5 ? 4.0 : 3.0;
  vec2 heroInId = panDir * 2.0;

  // Phase 1 (0.0 -> 0.32): Pull back into clean editorial grid.
  // Phase 2 (0.23 -> 0.77): Smoothly glide 2 tiles across the storyboard wall.
  // Phase 3 (0.68 -> 1.0): Settle back to exact 1:1 full-frame incoming.
  float pullOut = smootherstep(0.0, 0.32, p);
  float settleIn = 1.0 - smootherstep(0.68, 1.0, p);
  float zoomEnv = pullOut * settleIn;
  float zoom = mix(1.0, gridCols, zoomEnv);

  float panT = smootherstep(0.23, 0.77, p);
  vec2 camCenter = heroInId * panT;

  // Analytical glide velocity for subtle, silk-smooth directional motion blur.
  float panU = clamp((p - 0.23) / 0.54, 0.0, 1.0);
  float panVel = (panU > 0.001 && panU < 0.999)
    ? (30.0 * panU * panU * (1.0 - panU) * (1.0 - panU))
    : 0.0;

  if (panVel <= 0.02) {
    fragColor = evalGridWall(uv, zoom, zoomEnv, camCenter, heroInId, panDir, scale, minDim);
    return;
  }

  // Symmetric 7-tap directional motion blur along glide axis during active pan.
  float blurSpan = panVel * 0.048;
  vec4 accum = vec4(0.0);
  float weightSum = 0.0;
  for (int i = -3; i <= 3; i++) {
    float fi = float(i) / 3.0;
    float w = 1.0 - 0.42 * abs(fi);
    vec2 tapCam = camCenter + panDir * (fi * blurSpan);
    accum += evalGridWall(uv, zoom, zoomEnv, tapCam, heroInId, panDir, scale, minDim) * w;
    weightSum += w;
  }

  fragColor = accum / max(weightSum, 1e-5);
}`,
    });
  }

  render(ctx) {
    const props = ctx.properties || {};
    const dirStr = typeof props.direction === "string" ? props.direction : "left";
    const dirIndex = dirStr === "right" ? 1 : dirStr === "up" ? 2 : 0;

    const colsStr = typeof props.columns === "string" ? props.columns : "3";
    const columns = colsStr === "4" ? 4 : 3;

    const progress =
      typeof ctx.progress === "number" && Number.isFinite(ctx.progress)
        ? Math.max(0, Math.min(1, ctx.progress))
        : 0;

    return ctx.renderPass({
      id: "gallery-grid",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: progress,
        u_resolution: [Math.max(1, ctx.width), Math.max(1, ctx.height)],
        u_direction: dirIndex,
        u_columns: columns,
      },
    });
  }
}