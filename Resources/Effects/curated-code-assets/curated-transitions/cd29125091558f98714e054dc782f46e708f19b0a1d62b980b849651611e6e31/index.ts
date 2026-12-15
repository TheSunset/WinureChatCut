class SeamlessCrisscrossTransition extends TransitionProcessor {
  initialize(ctx) {
    ctx.compileShader({
      id: "seamless-crisscross",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform float u_dirSign;

in vec2 v_texCoord;
out vec4 fragColor;

const float PI = 3.14159265359;

vec2 mirrorUV(vec2 uv) {
  return clamp(1.0 - abs(mod(uv, 2.0) - 1.0), 0.0, 1.0);
}

float easeQuint(float t) {
  float s = clamp(t, 0.0, 1.0);
  return s * s * s * (s * (s * 6.0 - 15.0) + 10.0);
}

float velocityQuint(float t) {
  float s = clamp(t, 0.0, 1.0);
  return 30.0 * s * s * (1.0 - s) * (1.0 - s);
}

vec4 sampleGaussianBlur9(sampler2D tex, vec2 uv, vec2 blurStep) {
  vec4 acc = texture(tex, mirrorUV(uv)) * 0.2156;
  acc += (texture(tex, mirrorUV(uv + blurStep * 1.0)) + texture(tex, mirrorUV(uv - blurStep * 1.0))) * 0.1833;
  acc += (texture(tex, mirrorUV(uv + blurStep * 2.0)) + texture(tex, mirrorUV(uv - blurStep * 2.0))) * 0.1238;
  acc += (texture(tex, mirrorUV(uv + blurStep * 3.0)) + texture(tex, mirrorUV(uv - blurStep * 3.0))) * 0.0666;
  acc += (texture(tex, mirrorUV(uv + blurStep * 4.0)) + texture(tex, mirrorUV(uv - blurStep * 4.0))) * 0.0285;
  return acc;
}

vec4 evaluatePlane(vec2 uv, vec2 glideVec, float e, float vel, float mixB) {
  vec2 blurStep = glideVec * min(vel * 0.017, 0.036);
  vec4 outCol = vec4(0.0);
  vec4 inCol = vec4(0.0);

  if (mixB < 0.999) {
    outCol = sampleGaussianBlur9(u_outgoing, uv + glideVec * e, blurStep);
  }
  if (mixB > 0.001) {
    inCol = sampleGaussianBlur9(u_incoming, uv + glideVec * (e - 1.0), blurStep);
  }
  return mix(outCol, inCol, mixB);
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

  float e = easeQuint(p);
  float vel = velocityQuint(p);
  float midBell = sin(PI * p);

  float refSize = sqrt(max(u_resolution.x * u_resolution.y, 1.0));

  vec2 diag = normalize(vec2(u_dirSign, 1.0));
  vec2 perp = vec2(-diag.y, diag.x);

  // Aspect-normalized coordinates so the diagonal plane split is balanced at 16:9 and 9:16
  vec2 centeredNorm = (v_texCoord - vec2(0.5)) * vec2(u_resolution.x / max(refSize, 1.0), u_resolution.y / max(refSize, 1.0));
  float diagDist = dot(centeredNorm, perp);

  // Aspect-compensated UV glide vector matching the 45-degree diagonal plane
  vec2 glideUV = diag * vec2(refSize / max(u_resolution.x, 1.0), refSize / max(u_resolution.y, 1.0)) * 0.72;

  float feather = 0.065 + 0.165 * midBell;
  float planeMix = smoothstep(-feather, feather, diagDist);
  float mixB = smoothstep(0.36, 0.64, p);

  vec4 planeNeg = vec4(0.0);
  vec4 planePos = vec4(0.0);
  if (planeMix < 0.999) {
    planeNeg = evaluatePlane(v_texCoord, -glideUV, e, vel, mixB);
  }
  if (planeMix > 0.001) {
    planePos = evaluatePlane(v_texCoord, glideUV, e, vel, mixB);
  }

  vec4 col = mix(planeNeg, planePos, planeMix);

  // Subtle optical prism sheen right across the feathered diagonal crossing
  float seamSheen = exp(-(diagDist * diagDist) / max(feather * feather * 0.45, 1e-4)) * midBell * 0.045;
  col.rgb = clamp(col.rgb + vec3(seamSheen), 0.0, 1.0);
  fragColor = col;
}
`,
    });
  }

  render(ctx) {
    const rawDir = ctx.properties?.direction;
    const dirSign = rawDir === "reverse" ? -1.0 : 1.0;

    const width = Number.isFinite(ctx.width) && ctx.width > 0 ? ctx.width : 1920;
    const height = Number.isFinite(ctx.height) && ctx.height > 0 ? ctx.height : 1080;
    const progress = Number.isFinite(ctx.progress)
      ? Math.min(1, Math.max(0, ctx.progress))
      : 0;

    return ctx.renderPass({
      id: "seamless-crisscross",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: progress,
        u_resolution: [width, height],
        u_dirSign: dirSign,
      },
    });
  }
}