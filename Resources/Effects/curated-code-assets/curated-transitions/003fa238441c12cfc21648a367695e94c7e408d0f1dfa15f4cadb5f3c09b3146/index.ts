class SlidingStripsTransition extends TransitionProcessor {
  initialize(ctx) {
    ctx.compileShader({
      id: "sliding-strips",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform float u_axis;
uniform float u_style;
uniform float u_strips;

in vec2 v_texCoord;
out vec4 fragColor;

const float PI = 3.14159265359;

vec2 mirrorUV(vec2 uv) {
  return clamp(1.0 - abs(mod(uv, 2.0) - 1.0), 0.0, 1.0);
}

float bandWeight(int i) {
  return 0.45 + 0.55 * (0.5 + 0.5 * sin(float(i) * 2.39996 + 0.7));
}

float bandStaggerRaw(int i) {
  return 0.5 + 0.5 * cos(float(i) * 2.39996 + 1.15);
}

float easePowerInOut(float t, float power) {
  float s = clamp(t, 0.0, 1.0);
  if (s <= 0.0) return 0.0;
  if (s >= 1.0) return 1.0;
  if (s < 0.5) {
    return 0.5 * pow(max(2.0 * s, 1e-6), power);
  }
  return 1.0 - 0.5 * pow(max(2.0 * (1.0 - s), 1e-6), power);
}

float velocityPowerInOut(float t, float power) {
  float s = clamp(t, 0.0, 1.0);
  if (s <= 0.0001 || s >= 0.9999) return 0.0;
  if (s < 0.5) {
    return power * pow(max(2.0 * s, 1e-6), max(power - 1.0, 0.0));
  }
  return power * pow(max(2.0 * (1.0 - s), 1e-6), max(power - 1.0, 0.0));
}

vec4 sampleStripTape(vec2 uv, vec2 dirVec, float offset, float feather) {
  vec2 tape = uv + dirVec * offset;
  vec2 uvA = mirrorUV(tape);
  vec2 uvB = mirrorUV(tape - dirVec);

  float seamVal = 0.0;
  if (dirVec.x > 0.5) seamVal = tape.x - 1.0;
  else if (dirVec.x < -0.5) seamVal = -tape.x;
  else if (dirVec.y > 0.5) seamVal = tape.y - 1.0;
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

  int count = int(clamp(floor(u_strips + 0.5), 4.0, 12.0));
  bool isVertical = u_axis > 0.5;
  bool isIrregular = u_style > 0.5;

  float across = isVertical ? v_texCoord.x : v_texCoord.y;
  float stripIdx = 0.0;
  float bandStart = 0.0;
  float bandEnd = 1.0;
  float staggerNorm = 0.0;
  float power = 3.0;
  float dirSign = 1.0;

  if (!isIrregular) {
    float n = float(count);
    stripIdx = clamp(floor(across * n), 0.0, n - 1.0);
    bandStart = stripIdx / max(n, 1.0);
    bandEnd = (stripIdx + 1.0) / max(n, 1.0);
    staggerNorm = stripIdx / max(n - 1.0, 1.0);
    dirSign = mod(stripIdx, 2.0) < 0.5 ? 1.0 : -1.0;
    power = 3.1;
  } else {
    float totalW = 0.0;
    float minKey = 10.0;
    float maxKey = -10.0;
    for (int i = 0; i < 12; i++) {
      if (i >= count) break;
      totalW += bandWeight(i);
      float k = bandStaggerRaw(i);
      minKey = min(minKey, k);
      maxKey = max(maxKey, k);
    }

    float cursor = 0.0;
    float chosenKey = minKey;
    for (int i = 0; i < 12; i++) {
      if (i >= count) break;
      float nextCursor = i == count - 1 ? 1.0 : cursor + bandWeight(i) / max(totalW, 1e-5);
      if (across >= cursor && (across < nextCursor || i == count - 1)) {
        stripIdx = float(i);
        bandStart = cursor;
        bandEnd = nextCursor;
        chosenKey = bandStaggerRaw(i);
        break;
      }
      cursor = nextCursor;
    }

    staggerNorm = (chosenKey - minKey) / max(maxKey - minKey, 1e-5);
    float dirHash = sin(stripIdx * 4.71239 + 0.6);
    dirSign = dirHash >= 0.0 ? 1.0 : -1.0;
    power = mix(2.3, 3.8, fract(stripIdx * 0.6180339 + 0.2));
  }

  float staggerSpread = isIrregular ? 0.34 : 0.28;
  float delay = staggerNorm * staggerSpread;
  float localP = clamp((p - delay) / max(1.0 - staggerSpread, 1e-5), 0.0, 1.0);

  float offset = easePowerInOut(localP, power);
  float vel = velocityPowerInOut(localP, power);

  vec2 dirVec = isVertical ? vec2(0.0, dirSign) : vec2(dirSign, 0.0);
  float refSize = sqrt(max(u_resolution.x * u_resolution.y, 1.0));
  float alongRes = isVertical ? u_resolution.y : u_resolution.x;
  float acrossRes = isVertical ? u_resolution.x : u_resolution.y;
  float aspectComp = refSize / max(alongRes, 1.0);
  float feather = 1.5 / max(alongRes, 1.0);

  // 9-tap Gaussian directional motion blur per strip proportional to instantaneous strip velocity
  float blurStep = min(vel * 0.015 * aspectComp, 0.032);
  vec4 col;
  if (blurStep < 0.0005) {
    col = sampleStripTape(v_texCoord, dirVec, offset, feather);
  } else {
    col = sampleStripTape(v_texCoord, dirVec, offset, feather) * 0.2156;
    col += (sampleStripTape(v_texCoord, dirVec, offset + blurStep * 1.0, feather) +
            sampleStripTape(v_texCoord, dirVec, offset - blurStep * 1.0, feather)) * 0.1833;
    col += (sampleStripTape(v_texCoord, dirVec, offset + blurStep * 2.0, feather) +
            sampleStripTape(v_texCoord, dirVec, offset - blurStep * 2.0, feather)) * 0.1238;
    col += (sampleStripTape(v_texCoord, dirVec, offset + blurStep * 3.0, feather) +
            sampleStripTape(v_texCoord, dirVec, offset - blurStep * 3.0, feather)) * 0.0666;
    col += (sampleStripTape(v_texCoord, dirVec, offset + blurStep * 4.0, feather) +
            sampleStripTape(v_texCoord, dirVec, offset - blurStep * 4.0, feather)) * 0.0285;
  }

  // Subtle hairline depth shadow between sliding strips only while actively moving
  float edgeDistPx = min(across - bandStart, bandEnd - across) * acrossRes;
  float activeMotion = sin(PI * localP);
  float seamShadow = 1.0 - 0.10 * activeMotion * exp(-max(edgeDistPx, 0.0) / 2.2);
  float sheen = activeMotion * 0.025;
  col.rgb = clamp(col.rgb * seamShadow + vec3(sheen), 0.0, 1.0);

  fragColor = col;
}
`,
    });
  }

  render(ctx) {
    const rawAxis = ctx.properties?.axis;
    const axis = rawAxis === "vertical" ? 1.0 : 0.0;

    const rawStyle = ctx.properties?.style;
    const style = rawStyle === "irregular" ? 1.0 : 0.0;

    const rawStrips = ctx.properties?.strips;
    const parsedStrips =
      typeof rawStrips === "number"
        ? rawStrips
        : typeof rawStrips === "string" && rawStrips.trim() !== ""
          ? Number(rawStrips)
          : NaN;
    const strips = Number.isFinite(parsedStrips)
      ? Math.round(Math.min(12, Math.max(4, parsedStrips)))
      : 7;

    const width = Number.isFinite(ctx.width) && ctx.width > 0 ? ctx.width : 1920;
    const height = Number.isFinite(ctx.height) && ctx.height > 0 ? ctx.height : 1080;
    const progress = Number.isFinite(ctx.progress)
      ? Math.min(1, Math.max(0, ctx.progress))
      : 0;

    return ctx.renderPass({
      id: "sliding-strips",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: progress,
        u_resolution: [width, height],
        u_axis: axis,
        u_style: style,
        u_strips: strips,
      },
    });
  }
}