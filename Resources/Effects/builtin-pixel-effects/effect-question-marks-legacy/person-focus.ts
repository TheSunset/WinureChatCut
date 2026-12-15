import { faceFrame, numberProperty } from "./face-frame.js";

const shader: ShaderDefinition = {
  id: "person-focus-fragment",
  source: `#version 300 es
precision highp float;
uniform sampler2D u_input;
uniform vec2 u_resolution;
uniform vec2 u_center;
uniform float u_radius;
uniform float u_feather;
uniform float u_intensity;
uniform float u_atmosphere;
in vec2 v_texCoord;
out vec4 fragColor;
float gaussianCoverage(float distanceFromEdge) {
  float z = distanceFromEdge / max(u_feather,0.5);
  float t = 1. / (1. + 0.2316419 * abs(z));
  float tail = 0.39894228 * exp(-0.5*z*z) * t *
    (0.31938153 + t * (-0.35656378 + t * (1.78147794 +
    t * (-1.82125598 + t * 1.33027443))));
  return z >= 0. ? 1.-tail : tail;
}
void main() {
  vec4 color = texture(u_input,v_texCoord);
  float distanceToCenter = length(v_texCoord*u_resolution-u_center);
  float outside = gaussianCoverage(distanceToCenter-u_radius);
  color.rgb *= mix(u_intensity,u_atmosphere,outside);
  fragColor = color;
}`,
};

export class PersonFocusProcessor extends EffectProcessor {
  async initialize(ctx: ShaderInitContext): Promise<void> {
    ctx.compileShader({ id: "person-focus", fragmentShader: shader });
  }

  protected render(ctx: EffectRenderContext): WebGLTexture {
    const face = faceFrame(ctx.faceTracking?.faces, ctx.width, ctx.height);
    const intensity = numberProperty(ctx.properties, "intensity", 100) / 100;
    const atmosphere = numberProperty(ctx.properties, "atmosphere", 20) / 100;
    if (!face || (intensity === 1 && atmosphere === 1)) return ctx.inputTexture;
    const x =
      0.05 +
      (numberProperty(ctx.properties, "horizontalOffset", 60) - 60) * 0.04;
    const y =
      0.04 + (numberProperty(ctx.properties, "verticalOffset", 60) - 60) * 0.04;
    return ctx.renderPass({
      id: "person-focus",
      textures: { u_input: { texture: ctx.inputTexture, filter: "linear" } },
      uniforms: {
        u_resolution: [ctx.width, ctx.height],
        u_center: [
          face.center[0] + face.scale * (face.axis[0] * x - face.axis[1] * y),
          face.center[1] + face.scale * (face.axis[1] * x + face.axis[0] * y),
        ],
        u_radius:
          face.scale *
          (0.05 + numberProperty(ctx.properties, "size", 50) * 0.0177),
        u_feather: Math.max(0.5, face.scale * 0.025),
        u_intensity: intensity,
        u_atmosphere: atmosphere,
      },
    });
  }
}
