class LightScanTransition extends TransitionProcessor {
  async initialize(ctx) {
    ctx.compileShader({
      id: "light-scan",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform float u_direction;
uniform float u_temperature;
uniform float u_intensity;

in vec2 v_texCoord;
out vec4 fragColor;

const float PI = 3.14159265359;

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

  // Aspect-consistent directional scan coordinate strictly in [0, 1].
  vec2 axisDir = vec2(1.0, 0.0);
  if (u_direction > 0.5 && u_direction < 1.5) {
    axisDir = vec2(-1.0, 0.0);
  } else if (u_direction >= 1.5 && u_direction < 2.5) {
    axisDir = vec2(0.0, 1.0);
  } else if (u_direction >= 2.5) {
    axisDir = normalize(vec2(1.0, 0.62));
  }
  vec2 perpDir = vec2(-axisDir.y, axisDir.x);

  float halfSpan = 0.5 * (abs(axisDir.x) * scale.x + abs(axisDir.y) * scale.y);
  float halfPerp = 0.5 * (abs(perpDir.x) * scale.x + abs(perpDir.y) * scale.y);
  float coord = clamp(dot(pos, axisDir) / max(2.0 * halfSpan, 1e-5) + 0.5, 0.0, 1.0);
  float perpCoord = dot(pos, perpDir) / max(halfPerp, 1e-5);

  float intensity = clamp(u_intensity, 0.3, 1.5);
  float pe = p * p * (3.0 - 2.0 * p);
  float env = smoothstep(0.0, 0.12, p) * (1.0 - smoothstep(0.88, 1.0, p));

  float revealW = 0.048;
  float beamPos = mix(-revealW - 0.015, 1.0 + revealW + 0.015, pe);
  float dist = coord - beamPos;

  // Optical glass refraction & RGB dispersion right along the sweeping beam crest.
  float refractBend = -dist * exp(-pow(dist / 0.055, 2.0)) * 0.22 * env * intensity;
  float dispAmt = (u_temperature < 0.5 ? 0.015 : 0.0065) * exp(-pow(dist / 0.075, 2.0)) * env * intensity;
  vec2 uvAxis = axisDir / scale;

  vec2 uvR = clamp(uv + uvAxis * (refractBend - dispAmt), 0.0, 1.0);
  vec2 uvG = clamp(uv + uvAxis * refractBend, 0.0, 1.0);
  vec2 uvB = clamp(uv + uvAxis * (refractBend + dispAmt), 0.0, 1.0);

  float channelShift = (u_temperature < 0.5 ? 0.014 : 0.005) * env;
  float revR = 1.0 - smoothstep(beamPos - revealW, beamPos + revealW, coord - channelShift);
  float revG = 1.0 - smoothstep(beamPos - revealW, beamPos + revealW, coord);
  float revB = 1.0 - smoothstep(beamPos - revealW, beamPos + revealW, coord + channelShift);

  vec4 outSamp = texture(u_outgoing, uvG);
  vec4 inSamp = texture(u_incoming, uvG);
  vec3 outRgb = vec3(texture(u_outgoing, uvR).r, outSamp.g, texture(u_outgoing, uvB).b);
  vec3 inRgb = vec3(texture(u_incoming, uvR).r, inSamp.g, texture(u_incoming, uvB).b);
  vec3 baseRgb = vec3(
    mix(outRgb.r, inRgb.r, revR),
    mix(outRgb.g, inRgb.g, revG),
    mix(outRgb.b, inRgb.b, revB)
  );

  // Subtle natural lens vignette attenuation during the scan so HDR highlights breathe.
  float cornerR = length((uv - 0.5) * 2.0);
  float vignette = mix(1.0, 1.0 - 0.14 * env, smoothstep(0.55, 1.38, cornerR));
  baseRgb *= vignette;

  // Natural optical falloff along the beam length + delicate glass-sheen modulation.
  float beamEdgeFalloff = mix(1.0, 0.52, clamp(perpCoord * perpCoord * 0.85, 0.0, 1.0));
  float glassSheen = 0.90 + 0.10 * cos(perpCoord * 5.2 + pe * 3.0);

  // Asymmetric luminous trail: crisp leading edge, silky volumetric wake behind the scan.
  float asymDist = dist < 0.0 ? dist * 0.62 : dist * 1.18;
  float coreLobe = exp(-pow(dist / 0.010, 2.0));
  float midLobe = exp(-pow(asymDist / 0.046, 2.0));
  float wideLobe = exp(-pow(asymDist / 0.165, 2.0));

  vec3 beamHdr;
  if (u_temperature < 0.5) {
    // Prism: spectral chromatic fringe separating across the optical crest.
    float specR = exp(-pow((asymDist + 0.020) / 0.040, 2.0));
    float specG = exp(-pow(asymDist / 0.036, 2.0));
    float specB = exp(-pow((asymDist - 0.020) / 0.040, 2.0));
    vec3 prismMid = vec3(specR * 1.12, specG * 1.02, specB * 1.24);
    vec3 prismWide = vec3(0.76, 0.86, 1.0) * wideLobe * 0.34 + vec3(1.0, 0.72, 0.88) * exp(-pow((asymDist + 0.055) / 0.12, 2.0)) * 0.24;
    beamHdr = vec3(1.0, 0.99, 0.98) * coreLobe * 1.65 + prismMid * 0.85 + prismWide;
  } else if (u_temperature < 1.5) {
    // Warm: incandescent amber-gold optical sweep.
    beamHdr =
      vec3(1.00, 0.97, 0.88) * coreLobe * 1.65 +
      vec3(1.00, 0.66, 0.26) * midLobe * 0.92 +
      vec3(0.92, 0.36, 0.12) * wideLobe * 0.44;
  } else {
    // Cool: crisp ice-cyan optical scan.
    beamHdr =
      vec3(0.95, 0.99, 1.00) * coreLobe * 1.65 +
      vec3(0.30, 0.82, 1.00) * midLobe * 0.92 +
      vec3(0.14, 0.44, 0.95) * wideLobe * 0.44;
  }

  beamHdr *= intensity * env * beamEdgeFalloff * glassSheen;

  // Filmic highlight rolloff + soft-shoulder screen composite (exact identity at beamHdr = 0).
  float luma = dot(beamHdr, vec3(0.2126, 0.7152, 0.0722));
  vec3 rolledHdr = mix(beamHdr, max(beamHdr, vec3(luma * 0.94)), clamp(luma * 0.30, 0.0, 0.85));
  vec3 bloom = vec3(1.0) - exp(-rolledHdr * 1.22);
  vec3 finalRgb = vec3(1.0) - (vec3(1.0) - clamp(baseRgb, 0.0, 1.0)) * (vec3(1.0) - bloom);

  float outAlpha = clamp(mix(outSamp.a, inSamp.a, revG), 0.0, 1.0);
  fragColor = vec4(clamp(finalRgb, 0.0, 1.0), outAlpha);
}`,
    });
  }

  render(ctx) {
    const props = ctx.properties || {};
    const dirStr = typeof props.direction === "string" ? props.direction : "left-to-right";
    const dirIndex =
      dirStr === "right-to-left"
        ? 1
        : dirStr === "top-to-bottom"
          ? 2
          : dirStr === "diagonal"
            ? 3
            : 0;

    const tempStr = typeof props.temperature === "string" ? props.temperature : "prism";
    const tempIndex = tempStr === "warm" ? 1 : tempStr === "cool" ? 2 : 0;

    const rawIntensity = props.intensity;
    const intensity =
      typeof rawIntensity === "number" && Number.isFinite(rawIntensity)
        ? Math.max(0.3, Math.min(1.5, rawIntensity))
        : 0.9;

    const progress =
      typeof ctx.progress === "number" && Number.isFinite(ctx.progress)
        ? Math.max(0, Math.min(1, ctx.progress))
        : 0;

    return ctx.renderPass({
      id: "light-scan",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: progress,
        u_resolution: [Math.max(1, ctx.width), Math.max(1, ctx.height)],
        u_direction: dirIndex,
        u_temperature: tempIndex,
        u_intensity: intensity,
      },
    });
  }
}