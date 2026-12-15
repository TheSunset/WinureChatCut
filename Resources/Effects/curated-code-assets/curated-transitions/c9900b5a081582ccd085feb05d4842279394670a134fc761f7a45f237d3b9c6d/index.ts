const FILM_FLASHBACK_FRAG = `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform float u_intensity;
uniform float u_warmth;

in vec2 v_texCoord;
out vec4 fragColor;

vec2 mirrorUv(vec2 uv) {
  vec2 m = mod(uv, 2.0);
  return clamp(min(m, vec2(2.0) - m), vec2(0.0005), vec2(0.9995));
}

float hash12(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

float valueNoise1D(float x) {
  float i = floor(x);
  float f = fract(x);
  float u = f * f * (3.0 - 2.0 * f);
  return mix(hash12(vec2(i, 1.37)), hash12(vec2(i + 1.0, 1.37)), u);
}

vec3 filmicShoulder(vec3 x, float knee) {
  float k = clamp(knee, 0.5, 0.999);
  float span = max(1.0 - k, 1e-5);
  vec3 over = max(x - vec3(k), vec3(0.0));
  return min(x, vec3(k)) + span * (over / max(over + vec3(span), vec3(1e-5)));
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

  float intensity = clamp(u_intensity, 0.2, 1.0);
  float warmth = clamp(u_warmth, 0.0, 1.0);

  float bell = sin(p * 3.14159265);
  float pulse = bell * bell;
  float streakEnv = pow(max(bell, 0.0), 2.2);
  float bloomEnv = pow(max(bell, 0.0), 2.8);

  // Gentle optical zoom push (~1.12x at default intensity)
  float zoom = 1.0 + (0.045 + 0.105 * intensity) * pulse;
  vec2 centeredUv = vec2(0.5) + (v_texCoord - vec2(0.5)) / max(zoom, 1e-5);

  // Aspect-ratio-aware horizontal shutter streak span
  float aspect = u_resolution.x / max(u_resolution.y, 1.0);
  float aspectBalance = clamp(sqrt(1.77778 / max(aspect, 0.35)), 0.85, 1.25);
  float blurSpan = (0.035 + 0.145 * intensity) * streakEnv * aspectBalance;

  float mixAB = smoothstep(0.42, 0.58, p);

  // 11-tap Gaussian-weighted horizontal optical shutter blur
  vec4 accum = vec4(0.0);
  vec3 haloAccum = vec3(0.0);
  float weightSum = 0.0;
  float haloWeightSum = 0.0;

  for (int i = -5; i <= 5; i++) {
    float t = float(i) / 5.0;
    float w = exp(-2.15 * t * t);
    float hw = exp(-0.95 * t * t);
    vec2 sampleUv = mirrorUv(centeredUv + vec2(t * blurSpan, 0.0));

    vec4 col;
    if (mixAB <= 0.0001) {
      col = texture(u_outgoing, sampleUv);
    } else if (mixAB >= 0.9999) {
      col = texture(u_incoming, sampleUv);
    } else {
      col = mix(texture(u_outgoing, sampleUv), texture(u_incoming, sampleUv), mixAB);
    }

    accum += col * w;
    weightSum += w;

    float luma = dot(col.rgb, vec3(0.2126, 0.7152, 0.0722));
    vec3 bright = col.rgb * smoothstep(0.32, 0.98, luma);
    haloAccum += bright * hw;
    haloWeightSum += hw;
  }

  vec4 base = accum / max(weightSum, 1e-5);
  vec3 highlightBloom = haloAccum / max(haloWeightSum, 1e-5);

  // Warm amber-cream analog palette
  vec3 flashTint = mix(vec3(0.95, 0.98, 1.02), vec3(1.05, 0.80, 0.50), warmth);
  vec3 halationTint = mix(vec3(0.90, 0.95, 1.02), vec3(1.04, 0.58, 0.26), warmth);

  // Subtle projector-bulb center glow
  vec2 aspectDelta = (v_texCoord - vec2(0.5)) * vec2(min(aspect, 1.0), min(1.0 / max(aspect, 1e-5), 1.0));
  float bulbGlow = exp(-2.4 * dot(aspectDelta, aspectDelta));

  // Delicate organic horizontal projector scratch filaments (resolution-independent)
  float filament = 0.0;
  for (int k = 0; k < 3; k++) {
    float fk = float(k);
    float pos = 0.16 + 0.34 * fk + 0.09 * sin(p * 4.5 + fk * 2.7);
    float distY = abs(v_texCoord.y - pos) * 720.0;
    float widthPx = 0.9 + 0.7 * hash12(vec2(fk, 7.13));
    float line = exp(-(distY * distY) / max(2.0 * widthPx * widthPx, 1e-5));
    float breakMod = smoothstep(0.35, 0.85, valueNoise1D(v_texCoord.x * (18.0 + 7.0 * fk) + p * 6.0 + fk * 11.3));
    filament += line * breakMod;
  }
  float microGrain = (hash12(floor(v_texCoord * vec2(260.0, 180.0)) + floor(p * 24.0)) - 0.5) * 0.045 * bloomEnv * intensity;

  vec3 exposed = base.rgb * (1.0 + (0.28 + 0.42 * intensity) * bloomEnv);
  exposed += highlightBloom * halationTint * (0.36 + 0.38 * intensity) * bloomEnv;
  exposed += flashTint * (0.22 + 0.40 * intensity) * bloomEnv * (0.65 + 0.35 * bulbGlow);
  exposed += flashTint * filament * (0.12 + 0.14 * intensity) * bloomEnv;
  exposed += vec3(microGrain);

  // Smooth filmic highlight roll-off so peak whites bloom cleanly without harsh clipping
  float shoulderBlend = smoothstep(0.0, 0.25, bloomEnv);
  vec3 rolled = mix(clamp(exposed, 0.0, 1.0), filmicShoulder(max(exposed, vec3(0.0)), 0.62), shoulderBlend);

  fragColor = vec4(clamp(rolled, 0.0, 1.0), clamp(base.a, 0.0, 1.0));
}
`;

class FilmFlashbackTransition extends TransitionProcessor {
  async initialize(ctx) {
    ctx.compileShader({ id: "film_flashback", fragmentShader: FILM_FLASHBACK_FRAG });
  }

  render(ctx) {
    const rawIntensity = ctx.properties ? ctx.properties.intensity : undefined;
    const rawWarmth = ctx.properties ? ctx.properties.warmth : undefined;
    const intensityNum = typeof rawIntensity === "number" ? rawIntensity : Number(rawIntensity);
    const warmthNum = typeof rawWarmth === "number" ? rawWarmth : Number(rawWarmth);
    const intensity = Number.isFinite(intensityNum) ? Math.min(1, Math.max(0.2, intensityNum)) : 0.7;
    const warmth = Number.isFinite(warmthNum) ? Math.min(1, Math.max(0, warmthNum)) : 0.55;

    return ctx.renderPass({
      id: "film_flashback",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: ctx.progress,
        u_resolution: [ctx.width, ctx.height],
        u_intensity: intensity,
        u_warmth: warmth,
      },
    });
  }
}