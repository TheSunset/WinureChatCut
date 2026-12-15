class CrtSignalGlitchTransition extends TransitionProcessor {
  initialize(ctx) {
    ctx.compileShader({
      id: "crt-signal-glitch",
      fragmentShader: `#version 300 es
precision highp float;

uniform sampler2D u_outgoing;
uniform sampler2D u_incoming;
uniform float u_progress;
uniform vec2 u_resolution;
uniform float u_style;
uniform float u_intensity;
uniform float u_scanlines;

in vec2 v_texCoord;
out vec4 fragColor;

const float PI = 3.14159265359;

float hash11(float p) {
  p = fract(p * 0.1031);
  p *= p + 33.33;
  p *= p + p;
  return fract(p);
}

float hash12(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

// Authentic 7-column SMPTE broadcast color bars + reverse castellated sub-bars + lower PLUGE strip.
vec3 smpteColorBars(vec2 uv) {
  float x = fract(uv.x);
  int col = int(floor(x * 7.0));

  if (uv.y < 0.68) {
    // Top 68%: 75% intensity broadcast bars (Silver, Yellow, Cyan, Green, Magenta, Red, Blue).
    if (col == 0) return vec3(0.75, 0.75, 0.75);
    if (col == 1) return vec3(0.75, 0.75, 0.06);
    if (col == 2) return vec3(0.06, 0.75, 0.75);
    if (col == 3) return vec3(0.06, 0.72, 0.08);
    if (col == 4) return vec3(0.75, 0.07, 0.75);
    if (col == 5) return vec3(0.76, 0.06, 0.08);
    return vec3(0.07, 0.08, 0.76);
  }
  if (uv.y < 0.77) {
    // Middle castellated sub-bars (Blue, Black, Magenta, Black, Cyan, Black, Silver).
    if (col == 0) return vec3(0.07, 0.08, 0.76);
    if (col == 2) return vec3(0.75, 0.07, 0.75);
    if (col == 4) return vec3(0.06, 0.75, 0.75);
    if (col == 6) return vec3(0.75, 0.75, 0.75);
    return vec3(0.06, 0.06, 0.07);
  }
  // Lower 23%: PLUGE reference strip (-I, White, +Q, Black, Superblack/Gray).
  if (x < 0.18) return vec3(0.04, 0.14, 0.28);
  if (x < 0.36) return vec3(0.92, 0.92, 0.92);
  if (x < 0.54) return vec3(0.22, 0.05, 0.36);
  if (x < 0.78) return vec3(0.05, 0.05, 0.06);
  return vec3(0.11, 0.11, 0.12);
}

vec4 sampleCrt(sampler2D tex, vec2 uv, float rgbSplit) {
  vec2 gUv = vec2(fract(uv.x), clamp(uv.y, 0.001, 0.999));
  vec4 cG = texture(tex, gUv);
  float r = texture(tex, vec2(fract(uv.x + rgbSplit), clamp(uv.y, 0.001, 0.999))).r;
  float b = texture(tex, vec2(fract(uv.x - rgbSplit), clamp(uv.y, 0.001, 0.999))).b;
  return vec4(r, cG.g, b, cG.a);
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

  float env = smoothstep(0.0, 0.10, p) * (1.0 - smoothstep(0.90, 1.0, p));
  float bell = pow(max(sin(PI * p), 0.0), 0.92);
  float frameStep = floor(p * 24.0);

  // 1. Authentic analog CRT horizontal sync loss & vertical-hold rolling drift.
  float bandLarge = floor(v_texCoord.y * 14.0);
  float bandFine = floor(v_texCoord.y * 120.0);
  float syncWave = sin(v_texCoord.y * 26.0 + frameStep * 2.3) * 0.022
    + (hash12(vec2(bandLarge, frameStep + 3.1)) - 0.5) * 0.18 * step(0.42, hash12(vec2(bandLarge, frameStep + 17.0)))
    + (hash12(vec2(bandFine, frameStep + 7.9)) - 0.5) * 0.028;

  // Brief CRT vertical-hold jump right around channel switch.
  float vHold = (hash11(frameStep * 3.7 + 1.2) - 0.5) * 0.16 * pow(bell, 1.6) * min(u_intensity, 1.3);
  vec2 crtUv = vec2(v_texCoord.x + syncWave * bell * u_intensity, fract(v_texCoord.y + vHold));

  // Subtle black blanking bar when vertical hold drifts.
  float vBlankBar = smoothstep(0.045, 0.0, abs(crtUv.y - 0.02)) * smoothstep(0.22, 0.55, bell) * 0.65;

  // 2. RGB phosphor convergence split across the channel loss.
  float rgbSplit = (0.012 + 0.018 * bell) * u_intensity * bell;
  float cutMix = smoothstep(0.45, 0.55, p);

  vec4 outCol = cutMix < 0.999 ? sampleCrt(u_outgoing, crtUv, rgbSplit) : vec4(0.0);
  vec4 inCol = cutMix > 0.001 ? sampleCrt(u_incoming, crtUv, -rgbSplit * 0.85) : vec4(0.0);
  vec4 videoCol = mix(outCol, inCol, cutMix);

  vec3 col = videoCol.rgb;

  // 3. Mid-switch broadcast SMPTE color-bar flash (Style 0: Broadcast Bars) or monochrome RF static burst (Style 1).
  float barWindow = smoothstep(0.24, 0.40, p) * (1.0 - smoothstep(0.60, 0.76, p));
  float barPulse = barWindow * (0.72 + 0.28 * hash11(frameStep * 5.3 + 0.8));

  if (u_style < 0.5 && barPulse > 0.005) {
    // Sample SMPTE bars with matching horizontal sync tear + phosphor RGB convergence offset.
    vec2 barUv = vec2(crtUv.x + 0.03 * sin(v_texCoord.y * 18.0 + frameStep), v_texCoord.y);
    float barCa = 0.010 * u_intensity * bell;
    vec3 smpte = vec3(
      smpteColorBars(barUv + vec2(barCa, 0.0)).r,
      smpteColorBars(barUv).g,
      smpteColorBars(barUv - vec2(barCa, 0.0)).b
    );
    // Slightly desaturate & add analog phosphor softness so bars look photographed off a real CRT monitor.
    float smpteLum = dot(smpte, vec3(0.299, 0.587, 0.114));
    smpte = mix(vec3(smpteLum), smpte, 0.86) * 0.96;

    // Band-gated signal lock dropout mixes bars organically while letting torn video bands bleed through.
    float bandKeep = hash12(vec2(bandLarge, frameStep + 11.1));
    float barGate = smoothstep(0.26, 0.84, barPulse * (0.58 + 0.55 * bandKeep));
    col = mix(col, smpte, clamp(barGate * min(u_intensity, 1.10), 0.0, 0.86));
  }

  // 4. Fine monochrome RF snow static + sporadic bright horizontal interference lines.
  vec2 snowGrid = floor(v_texCoord * vec2(min(u_resolution.x, 480.0), min(u_resolution.y, 270.0)));
  float rfSnow = hash12(snowGrid + vec2(frameStep * 13.7, frameStep * 7.3));
  float snowAmt = u_style < 0.5
    ? (0.11 * bell + 0.15 * barWindow) * u_intensity
    : (0.26 * bell + 0.44 * barWindow) * u_intensity;
  col = mix(col, vec3(rfSnow), clamp(snowAmt * env, 0.0, 0.78));

  // Crisp bright horizontal RF interference tear streaks.
  float streakRow = floor(v_texCoord.y * 160.0);
  float streakSeed = hash12(vec2(streakRow, frameStep * 2.1));
  if (streakSeed > (1.0 - 0.08 * bell * u_intensity)) {
    float segX = hash11(streakRow * 3.7 + frameStep);
    float segLen = 0.12 + 0.45 * hash11(streakRow * 7.1 + frameStep * 1.3);
    float inStreak = step(segX, v_texCoord.x) * step(v_texCoord.x, segX + segLen);
    col = mix(col, vec3(0.92, 0.94, 0.96), inStreak * 0.58 * bell);
  }

  // 5. Authentic interlaced CRT scanlines + subtle aperture grille + tube edge darkening.
  float scanPhase = v_texCoord.y * min(u_resolution.y * 0.5, 240.0) * 2.0 * PI;
  float scanWave = 0.5 + 0.5 * sin(scanPhase);
  float scanDarken = (0.24 + 0.18 * barWindow) * u_scanlines * env;
  col *= 1.0 - scanDarken * scanWave;

  // Apply subtle vertical blanking bar & CRT glass vignette during active glitch.
  col *= 1.0 - vBlankBar;
  vec2 vigUv = (v_texCoord - 0.5) * 2.0;
  float crtVig = 1.0 - dot(vigUv, vigUv) * 0.14 * bell * env;
  col = clamp(col * clamp(crtVig, 0.72, 1.0), 0.0, 1.0);

  fragColor = vec4(col, videoCol.a);
}
`,
    });
  }

  render(ctx) {
    const p = ctx.properties || {};
    const style = p.style === "static" ? 1 : 0;
    const intensity = Math.min(1.5, Math.max(0.3, Number(p.intensity ?? 0.9)));
    const scanlines = Math.min(1.0, Math.max(0, Number(p.scanlines ?? 0.65)));
    const w = Math.max(1, Number(ctx.width) || 1);
    const h = Math.max(1, Number(ctx.height) || 1);
    const progress = Number.isFinite(ctx.progress) ? Math.min(1, Math.max(0, ctx.progress)) : 0;

    return ctx.renderPass({
      id: "crt-signal-glitch",
      textures: {
        u_outgoing: { texture: ctx.outgoingTexture, filter: "linear", wrap: "clamp" },
        u_incoming: { texture: ctx.incomingTexture, filter: "linear", wrap: "clamp" },
      },
      uniforms: {
        u_progress: progress,
        u_resolution: [w, h],
        u_style: style,
        u_intensity: Number.isFinite(intensity) ? intensity : 0.9,
        u_scanlines: Number.isFinite(scanlines) ? scanlines : 0.65,
      },
    });
  }
}