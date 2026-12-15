import type { FaceAnalysisContextResult } from "../../../../sdk/src/contracts/processing-results.js";
import { surprisePlanes } from "./geometry.ts";

const BODY = [
  [-6.7, -41],
  [-7.8, -40.8],
  [-8.2, -39.8],
  [-8.2, -38.8],
  [-5.4, 7.8],
  [-5.1, 9.3],
  [-4, 10],
  [-2.6, 10],
  [2.6, 10],
  [4, 10],
  [5.1, 9.3],
  [5.4, 7.8],
  [8.2, -38.8],
  [8.2, -39.8],
  [7.8, -40.8],
  [6.7, -41],
];

const FRAGMENT_SHADER: ShaderDefinition = {
  id: "surprise-fragment",
  source: `#version 300 es
precision highp float;
uniform sampler2D u_input;
uniform vec2 u_resolution;
uniform vec3 u_inverse[6];
uniform vec3 u_color;
in vec2 v_texCoord;
out vec4 fragColor;
const vec2 points[${BODY.length}] = vec2[${BODY.length}](
${BODY.map(([x, y]) => `vec2(${x.toFixed(1)},${y.toFixed(1)})`).join(",")} );
float bodyDistance(vec2 p) {
  float squaredDistance = dot(p-points[0],p-points[0]);
  float sign = 1.0;
  for(int i=0,j=${BODY.length - 1};i<${BODY.length};j=i,i++) {
    vec2 edge=points[j]-points[i], relative=p-points[i];
    vec2 nearest=relative-edge*clamp(dot(relative,edge)/dot(edge,edge),0.0,1.0);
    squaredDistance=min(squaredDistance,dot(nearest,nearest));
    bvec3 crossing=bvec3(p.y>=points[i].y,p.y<points[j].y,
      edge.x*relative.y>edge.y*relative.x);
    if(all(crossing)||all(not(crossing))) sign=-sign;
  }
  return sign*sqrt(squaredDistance);
}
float dotDistance(vec2 p) {
  return (length((p-vec2(0,25))/vec2(6,7.5))-1.0)*6.0;
}
float markDistance(vec2 p) {return min(bodyDistance(p),dotDistance(p));}
float segmentDistance(vec2 p,vec2 a,vec2 b) {
  vec2 edge=b-a;
  return length(p-a-edge*clamp(dot(p-a,edge)/dot(edge,edge),0.0,1.0));
}
vec4 overlayMark(vec4 color,vec2 pixel,int index) {
  vec3 raster=vec3(pixel,1);
  vec3 local=vec3(dot(u_inverse[index],raster),dot(u_inverse[index+1],raster),dot(u_inverse[index+2],raster));
  if(local.z<=0.0) return color;
  vec2 p=local.xy/local.z;
  if(abs(p.x)>16.0 || p.y < -50.0 || p.y>42.0) return color;
  float distance=markDistance(p);
  float aa=max(fwidth(distance),0.15);
  float shadow=(1.0-smoothstep(0.5,4.0,markDistance(p-vec2(0.9,1.6))))*0.32;
  color=vec4(vec3(0.14,0.09,0.05)*shadow,shadow)+color*(1.0-shadow);
  float alpha=1.0-smoothstep(0.9-aa,0.9+aa,distance);
  vec3 ink=vec3(44.0,33.0,25.0)/255.0;
  float vertical=clamp((p.y+41.0)/51.0,0.0,1.0);
  vec3 gold=mix(mix(u_color,vec3(1),0.14),u_color*vec3(0.94,0.90,0.85),vertical);
  float highlight=1.0-smoothstep(0.5-aa,0.8+aa,segmentDistance(p,vec2(-5.05,-34.5),vec2(-2.9,4.6)));
  gold=mix(gold,vec3(1),highlight*0.86);
  float dotHighlight=1.0-smoothstep(0.8,1.1,length((p-vec2(-2.1,22.2))/vec2(1.2,2.5)));
  gold=mix(gold,vec3(1),dotHighlight*0.62);
  ink=mix(ink,gold,1.0-smoothstep(-0.9-aa,-0.9+aa,distance));
  return vec4(ink*alpha,alpha)+color*(1.0-alpha);
}
void main() {
  vec4 color=texture(u_input,v_texCoord);
  vec2 pixel=v_texCoord*u_resolution;
  color=overlayMark(color,pixel,0);
  fragColor=overlayMark(color,pixel,3);
}`,
};

function markColor(value: unknown): number[] {
  if (typeof value === "string" && /^#[0-9a-f]{6}$/i.test(value)) {
    return [1, 3, 5].map(
      (index) => Number.parseInt(value.slice(index, index + 2), 16) / 255,
    );
  }
  return [255 / 255, 211 / 255, 74 / 255];
}

export class SurpriseProcessor extends EffectProcessor {
  async initialize(ctx: ShaderInitContext): Promise<void> {
    ctx.compileShader({ id: "surprise", fragmentShader: FRAGMENT_SHADER });
  }
  protected render(ctx: EffectRenderContext): WebGLTexture {
    const analysis = ctx.faceAnalysis as FaceAnalysisContextResult | undefined;
    const data = analysis;
    const planes = surprisePlanes(
      data?.landmarks?.[0],
      data?.matrices?.[0],
      ctx.width,
      ctx.height,
      ctx.properties,
    );
    if (!planes || planes.some((plane) => !plane)) return ctx.inputTexture;
    return ctx.renderPass({
      id: "surprise",
      uniforms: {
        u_resolution: [ctx.width, ctx.height],
        u_inverse: planes.flatMap((plane) => plane!.inverse),
        u_color: markColor(ctx.properties.color),
      },
      textures: { u_input: { texture: ctx.inputTexture, filter: "linear" } },
    });
  }
}
