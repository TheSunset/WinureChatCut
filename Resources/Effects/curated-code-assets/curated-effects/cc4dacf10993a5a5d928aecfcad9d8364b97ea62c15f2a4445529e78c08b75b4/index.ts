class MotionTrailsEffect extends EffectProcessor {
  initialize(ctx) {
    ctx.compileShader({
      id: "motion-trails",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_input;
uniform vec2 u_resolution;
uniform float u_time;
uniform float u_angle;
uniform float u_layers;
uniform float u_distance;
uniform float u_softness;

in vec2 v_texCoord;
out vec4 fragColor;

vec2 mirrorUv(vec2 uv) {
  return 1.0 - abs(1.0 - clamp(abs(uv), 0.0, 2.0));
}

void main() {
  float minDim = max(min(u_resolution.x, u_resolution.y), 1.0);
  float rad = u_angle * 0.01745329252;
  vec2 dir = vec2(cos(rad), sin(rad));
  vec2 aspectDir = dir * (minDim / max(u_resolution, vec2(1.0)));

  // Smooth breathing oscillation so both static thumbnails and playback feel fluid.
  float pulse = 0.72 + 0.28 * sin(u_time * 2.4);
  vec2 maxVec = aspectDir * (u_distance * pulse);

  int count = int(clamp(floor(u_layers + 0.5), 2.0, 10.0));
  float fCount = max(float(count), 1.0);

  vec4 baseTap = texture(u_input, v_texCoord);
  vec3 accRgb = baseTap.rgb;
  float accA = baseTap.a;
  float totalW = 1.0;

  vec3 highlightAcc = vec3(0.0);
  float highlightW = 0.0;

  for (int i = 1; i <= 10; i++) {
    if (i > count) break;
    float fi = float(i);
    float frac = fi / fCount;
    float w = pow(clamp(u_softness, 0.2, 0.95), fi) * 0.74;

    vec2 offset = maxVec * frac;
    vec2 uvA = mirrorUv(v_texCoord + offset);
    vec4 tapA = texture(u_input, uvA);

    // Subtle micro sub-tap along the echo vector to keep trails smooth yet distinct.
    vec2 subShift = maxVec * (0.18 / fCount);
    vec4 tapB = texture(u_input, mirrorUv(v_texCoord + offset - subShift));
    vec4 tap = mix(tapA, tapB, 0.16);

    // Restrained warm-to-cool spectral tint across deeper echo layers.
    vec3 tint = mix(
      vec3(1.05, 0.99, 0.95),
      vec3(0.90, 0.99, 1.12),
      smoothstep(0.1, 1.0, frac)
    );
    vec3 tintedRgb = tap.rgb * mix(vec3(1.0), tint, 0.42 * frac);

    accRgb += tintedRgb * w;
    accA += tap.a * w;
    totalW += w;

    float lum = dot(tap.rgb / max(tap.a, 1e-5), vec3(0.299, 0.587, 0.114));
    float hi = smoothstep(0.55, 0.95, lum) * w;
    highlightAcc += tintedRgb * hi;
    highlightW += hi;
  }

  vec3 premulRgb = accRgb / max(totalW, 1e-5);
  float outA = clamp(accA / max(totalW, 1e-5), 0.0, 1.0);
  vec3 straight = premulRgb / max(outA, 1e-5);

  if (highlightW > 1e-4) {
    vec3 glow = (highlightAcc / max(totalW, 1e-5)) / max(outA, 1e-5);
    straight = clamp(straight + glow * 0.16, 0.0, 1.0);
  }

  fragColor = vec4(clamp(straight, 0.0, 1.0) * outA, outA);
}
`,
    });
  }

  render(ctx) {
    const p = ctx.properties || {};
    const angle = Math.min(360, Math.max(0, Number(p.angle ?? 225)));
    const layers = Math.min(10, Math.max(2, Number(p.layers ?? 5)));
    const distance = Math.min(0.25, Math.max(0.01, Number(p.distance ?? 0.065)));
    const softness = Math.min(0.95, Math.max(0.2, Number(p.softness ?? 0.68)));
    const w = Math.max(1, Number(ctx.width) || 1);
    const h = Math.max(1, Number(ctx.height) || 1);
    const t = Number.isFinite(ctx.time) ? ctx.time : 0;

    return ctx.renderPass({
      id: "motion-trails",
      textures: {
        u_input: { texture: ctx.inputTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_resolution: [w, h],
        u_time: t,
        u_angle: Number.isFinite(angle) ? angle : 225,
        u_layers: Number.isFinite(layers) ? layers : 5,
        u_distance: Number.isFinite(distance) ? distance : 0.065,
        u_softness: Number.isFinite(softness) ? softness : 0.68,
      },
    });
  }
}