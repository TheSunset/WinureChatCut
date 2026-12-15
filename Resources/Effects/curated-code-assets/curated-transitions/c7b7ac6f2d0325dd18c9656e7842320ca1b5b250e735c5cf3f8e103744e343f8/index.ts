const DIR_BLUR_PASS1_FRAG = `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform vec2 u_axis;
uniform float u_strength;

in vec2 v_texCoord;
out vec4 fragColor;

vec2 mirrorUv(vec2 uv) {
  vec2 m = mod(uv, 2.0);
  return clamp(min(m, vec2(2.0) - m), vec2(0.0005), vec2(0.9995));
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

  float bell = sin(p * 3.14159265);
  float blurAmt = pow(max(bell, 0.0), 1.65) * clamp(u_strength, 0.2, 1.5);
  float mixAB = smoothstep(0.35, 0.65, p);

  float minDim = max(min(u_resolution.x, u_resolution.y), 1.0);
  vec2 axisScale = u_axis * (minDim / max(u_resolution, vec2(1.0)));
  vec2 stride = axisScale * (0.0052 * blurAmt);

  vec4 sum = vec4(0.0);
  float totalWeight = 0.0;

  for (int i = -5; i <= 5; i++) {
    float fi = float(i);
    float t = fi / 5.0;
    float w = exp(-2.0 * t * t);
    vec2 sampleUv = mirrorUv(v_texCoord + stride * fi);

    vec4 col;
    if (mixAB <= 0.0001) {
      col = texture(u_outgoing, sampleUv);
    } else if (mixAB >= 0.9999) {
      col = texture(u_incoming, sampleUv);
    } else {
      col = mix(texture(u_outgoing, sampleUv), texture(u_incoming, sampleUv), mixAB);
    }

    sum += col * w;
    totalWeight += w;
  }

  fragColor = sum / max(totalWeight, 1e-5);
}
`;

const DIR_BLUR_PASS2_FRAG = `#version 300 es
precision highp float;

uniform sampler2D u_source;
uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform vec2 u_axis;
uniform float u_strength;

in vec2 v_texCoord;
out vec4 fragColor;

vec2 mirrorUv(vec2 uv) {
  vec2 m = mod(uv, 2.0);
  return clamp(min(m, vec2(2.0) - m), vec2(0.0005), vec2(0.9995));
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

  float bell = sin(p * 3.14159265);
  float blurAmt = pow(max(bell, 0.0), 1.65) * clamp(u_strength, 0.2, 1.5);

  float minDim = max(min(u_resolution.x, u_resolution.y), 1.0);
  vec2 axisScale = u_axis * (minDim / max(u_resolution, vec2(1.0)));
  vec2 stride = axisScale * (0.0225 * blurAmt);

  vec4 sum = vec4(0.0);
  float totalWeight = 0.0;

  for (int i = -5; i <= 5; i++) {
    float fi = float(i);
    float t = fi / 5.0;
    float w = exp(-2.15 * t * t);
    vec2 sampleUv = mirrorUv(v_texCoord + stride * fi);
    sum += texture(u_source, sampleUv) * w;
    totalWeight += w;
  }

  fragColor = clamp(sum / max(totalWeight, 1e-5), 0.0, 1.0);
}
`;

class DirectionalBlurTransition extends TransitionProcessor {
  async initialize(ctx) {
    ctx.compileShader({ id: "dir_blur_pass1", fragmentShader: DIR_BLUR_PASS1_FRAG });
    ctx.compileShader({ id: "dir_blur_pass2", fragmentShader: DIR_BLUR_PASS2_FRAG });
  }

  render(ctx) {
    const rawAxis = ctx.properties ? ctx.properties.axis : undefined;
    const rawStrength = ctx.properties ? ctx.properties.strength : undefined;
    const axis = rawAxis === "horizontal" ? [1.0, 0.0] : [0.0, 1.0];
    const strengthNum = typeof rawStrength === "number" ? rawStrength : Number(rawStrength);
    const strength = Number.isFinite(strengthNum) ? Math.min(1.5, Math.max(0.2, strengthNum)) : 0.85;

    const uniforms = {
      u_progress: ctx.progress,
      u_resolution: [ctx.width, ctx.height],
      u_axis: axis,
      u_strength: strength,
    };

    const pass1Tex = ctx.renderPass({
      id: "dir_blur_pass1",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms,
    });

    try {
      return ctx.renderPass({
        id: "dir_blur_pass2",
        textures: {
          u_source: { texture: pass1Tex, filter: "linear", wrap: "clamp" },
          u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
          u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
        },
        uniforms,
      });
    } finally {
      ctx.releaseTexture?.(pass1Tex);
    }
  }
}