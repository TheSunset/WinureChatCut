import type { FaceAnalysisContextResult } from "../../../../sdk/src/contracts/processing-results.js";
import { redFaceGeometry } from "./geometry.ts";
const FRAGMENT_SHADER: ShaderDefinition = {
  id: "red-face-fragment",
  source: `#version 300 es
precision highp float;
uniform sampler2D u_input;
uniform vec2 u_resolution;
uniform vec2 u_source_center;
uniform vec2 u_destination_center;
uniform float u_radius;
uniform float u_scale;
uniform float u_feather;
uniform float u_intensity;
uniform vec2 u_contour[36];
uniform vec4 u_bounds;
uniform vec3 u_color;
in vec2 v_texCoord;
out vec4 fragColor;
float faceDistance(vec2 p) {
  float squaredDistance=dot(p-u_contour[0],p-u_contour[0]);
  float sign=1.0;
  for(int i=0,j=35;i<36;j=i,i++) {
    vec2 edge=u_contour[j]-u_contour[i],relative=p-u_contour[i];
    vec2 nearest=relative-edge*clamp(dot(relative,edge)/max(dot(edge,edge),0.0001),0.0,1.0);
    squaredDistance=min(squaredDistance,dot(nearest,nearest));
    bvec3 crossing=bvec3(p.y>=u_contour[i].y,p.y<u_contour[j].y,edge.x*relative.y>edge.y*relative.x);
    if(all(crossing)||all(not(crossing))) sign=-sign;
  }
  return sign*sqrt(squaredDistance);
}
void main(){
  vec2 pixel=v_texCoord*u_resolution;
  vec2 offset=pixel-u_destination_center;
  float influence=1.0-smoothstep(u_radius*.8,u_radius*1.55,length(offset));
  float magnification=1.0+(u_scale-1.0)*influence;
  vec2 sourcePoint=pixel+offset*(1.0/magnification-1.0)+(u_source_center-u_destination_center)*influence;
  vec2 uv=sourcePoint/u_resolution;
  if(any(lessThan(uv,vec2(0)))||any(greaterThan(uv,vec2(1)))) {uv=v_texCoord;sourcePoint=pixel;}
  vec4 color=texture(u_input,uv);
  if(sourcePoint.x<u_bounds.x-u_feather || sourcePoint.y<u_bounds.y-u_feather || sourcePoint.x>u_bounds.z+u_feather || sourcePoint.y>u_bounds.w+u_feather) {fragColor=color;return;}
  float mask=1.0-smoothstep(-u_feather,u_feather,faceDistance(sourcePoint));
  vec3 tint=color.rgb*mix(vec3(1),u_color*vec3(1.1,1.0,1.2),clamp(mask*u_intensity*.65,0.0,1.0));
  fragColor=vec4(clamp(tint,0.0,1.0),color.a);
}`,
};
function tintColor(value: unknown): number[] {
  if (typeof value === "string" && /^#[0-9a-f]{6}$/i.test(value))
    return [1, 3, 5].map(
      (index) => Number.parseInt(value.slice(index, index + 2), 16) / 255,
    );
  return [244 / 255, 90 / 255, 58 / 255];
}
export class RedFaceProcessor extends EffectProcessor {
  async initialize(ctx: ShaderInitContext): Promise<void> {
    ctx.compileShader({ id: "red-face", fragmentShader: FRAGMENT_SHADER });
  }
  protected render(ctx: EffectRenderContext): WebGLTexture {
    const analysis = ctx.faceAnalysis as FaceAnalysisContextResult | undefined;
    const data = analysis;
    const geometry = redFaceGeometry(
      data?.landmarks?.[0],
      ctx.width,
      ctx.height,
      ctx.properties,
    );
    if (!geometry) return ctx.inputTexture;
    return ctx.renderPass({
      id: "red-face",
      uniforms: {
        u_resolution: [ctx.width, ctx.height],
        u_source_center: geometry.center,
        u_destination_center: geometry.destinationCenter,
        u_radius: geometry.radius,
        u_scale: geometry.scale,
        u_feather: geometry.feather,
        u_intensity: geometry.intensity,
        u_contour: geometry.contour,
        u_bounds: geometry.bounds,
        u_color: tintColor(ctx.properties.color),
      },
      textures: { u_input: { texture: ctx.inputTexture, filter: "linear" } },
    });
  }
}
