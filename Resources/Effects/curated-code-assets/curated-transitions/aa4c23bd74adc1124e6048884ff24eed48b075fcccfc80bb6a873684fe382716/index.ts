const CHROMATIC_TWIST_FRAG = `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform float u_distortion;
uniform float u_dispersion;

in vec2 v_texCoord;
out vec4 fragColor;

vec2 mirrorUv(vec2 uv) {
  vec2 m = mod(uv, 2.0);
  return clamp(min(m, vec2(2.0) - m), vec2(0.0005), vec2(0.9995));
}

vec4 sampleSpectral(sampler2D tex, vec2 baseUv, vec2 dispVec) {
  vec4 s0 = texture(tex, mirrorUv(baseUv - dispVec));
  vec4 s1 = texture(tex, mirrorUv(baseUv - dispVec * 0.5));
  vec4 s2 = texture(tex, mirrorUv(baseUv));
  vec4 s3 = texture(tex, mirrorUv(baseUv + dispVec * 0.5));
  vec4 s4 = texture(tex, mirrorUv(baseUv + dispVec));

  // Energy-conserving 5-band visible spectrum weights (each RGB channel sums to 1.0)
  float r = 0.60 * s0.r + 0.40 * s1.r;
  float g = 0.28 * s1.g + 0.44 * s2.g + 0.28 * s3.g;
  float b = 0.40 * s3.b + 0.60 * s4.b;
  float a = 0.15 * s0.a + 0.22 * s1.a + 0.26 * s2.a + 0.22 * s3.a + 0.15 * s4.a;

  return vec4(r, g, b, a);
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

  float distortion = clamp(u_distortion, 0.1, 1.0);
  float dispersion = clamp(u_dispersion, 0.1, 1.0);

  float bell = sin(p * 3.14159265);
  float env = bell * bell;

  float minDim = max(min(u_resolution.x, u_resolution.y), 1.0);
  vec2 aspectScale = u_resolution / minDim;
  vec2 centered = (v_texCoord - vec2(0.5)) * aspectScale;
  float radius = length(centered);

  // Subtle optical glass wave + gentle curved lens twist (smooth slow phase, no wobble)
  float phase = p * 4.8;
  vec2 ripple = vec2(
    sin(centered.y * 5.0 + phase) + 0.42 * cos(centered.x * 3.5 - phase * 0.7),
    cos(centered.x * 4.6 + phase * 0.85) + 0.42 * sin(centered.y * 3.3 + phase * 0.6)
  );
  vec2 tangent = vec2(-centered.y, centered.x);
  float swirl = 0.15 * distortion * env * (0.45 + 0.55 * exp(-radius * 1.35));
  vec2 glassOffset = (ripple * (0.015 * distortion) + tangent * (swirl * 0.26)) * env;

  vec2 invAspect = vec2(1.0) / max(aspectScale, vec2(1e-5));
  vec2 baseUv = v_texCoord + glassOffset * invAspect;

  // Spectral prism dispersion aligned with glass curvature and radial lens axis
  vec2 rawDispDir = glassOffset * 18.0 + centered * 0.55 + vec2(0.16, 0.04);
  vec2 dispDir = rawDispDir / max(length(rawDispDir), 1e-5);
  float dispAmp = (0.005 + 0.022 * dispersion) * env * (0.55 + 0.45 * smoothstep(0.0, 0.8, radius));
  vec2 dispVec = (dispDir * dispAmp) * invAspect;

  float mixAB = smoothstep(0.22, 0.78, p);
  vec4 color;
  if (mixAB <= 0.0001) {
    color = sampleSpectral(u_outgoing, baseUv, dispVec);
  } else if (mixAB >= 0.9999) {
    color = sampleSpectral(u_incoming, baseUv, dispVec);
  } else {
    vec4 outSpec = sampleSpectral(u_outgoing, baseUv, dispVec);
    vec4 inSpec = sampleSpectral(u_incoming, baseUv, dispVec);
    color = mix(outSpec, inSpec, mixAB);
  }

  // Delicate optical caustic sheen along glass wave crests
  float caustic = pow(max(0.0, 0.5 + 0.5 * sin(centered.x * 4.6 + centered.y * 5.0 + phase)), 5.0);
  color.rgb += vec3(0.032) * caustic * env * distortion;

  fragColor = clamp(color, 0.0, 1.0);
}
`;

class ChromaticTwistTransition extends TransitionProcessor {
  async initialize(ctx) {
    ctx.compileShader({ id: "chromatic_twist", fragmentShader: CHROMATIC_TWIST_FRAG });
  }

  render(ctx) {
    const rawDistortion = ctx.properties ? ctx.properties.distortion : undefined;
    const rawDispersion = ctx.properties ? ctx.properties.dispersion : undefined;
    const distNum = typeof rawDistortion === "number" ? rawDistortion : Number(rawDistortion);
    const dispNum = typeof rawDispersion === "number" ? rawDispersion : Number(rawDispersion);
    const distortion = Number.isFinite(distNum) ? Math.min(1, Math.max(0.1, distNum)) : 0.45;
    const dispersion = Number.isFinite(dispNum) ? Math.min(1, Math.max(0.1, dispNum)) : 0.55;

    return ctx.renderPass({
      id: "chromatic_twist",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: ctx.progress,
        u_resolution: [ctx.width, ctx.height],
        u_distortion: distortion,
        u_dispersion: dispersion,
      },
    });
  }
}