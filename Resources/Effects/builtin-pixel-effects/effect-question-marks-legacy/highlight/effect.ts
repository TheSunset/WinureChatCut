import { faceFrame } from "../face-frame.js";

const spans = `#version 300 es
precision highp float;
uniform sampler2D u_matte;
uniform float u_vertical;
in vec2 v_texCoord;
out vec4 fragColor;
void main() {
  float low=1.;float high=0.;
  for(int i=0;i<192;++i) {
    float position=(float(i)+.5)/192.;
    vec2 uv=u_vertical>.5 ? vec2(v_texCoord.x,position) : vec2(position,v_texCoord.y);
    if(texture(u_matte,uv).r>.65) {low=min(low,position);high=max(high,position);}
  }
  fragColor=vec4(low,high,0.,1.);
}`;

const blur = `#version 300 es
precision highp float;
uniform sampler2D u_mask;
uniform sampler2D u_rows;
uniform sampler2D u_columns;
uniform vec2 u_step;
uniform float u_encoded;
in vec2 v_texCoord;
out vec4 fragColor;
void main() {
  float a = 0.;
  float weight = 0.;
  for (int i = -9; i <= 9; ++i) {
    float w = exp(-float(i*i)/18.);
    vec2 uv=clamp(v_texCoord + float(i)*u_step, 0., 1.);
    vec2 sampleValue = texture(u_mask,uv).rg;
    float alpha = u_encoded > .5 ? sampleValue.r + sampleValue.g/255. : smoothstep(.4,.8,sampleValue.r);
    if(u_encoded<.5) {
      vec2 row=texture(u_rows,vec2(.5,uv.y)).rg;
      vec2 column=texture(u_columns,vec2(uv.x,.5)).rg;
      // Bridge enclosed background in the drawing only; keep the original matte for light occlusion.
      if(uv.x>row.x && uv.x<row.y && uv.y>column.x && uv.y<column.y) alpha=1.;
    }
    a += alpha*w;
    weight += w;
  }
  float value=a/weight*255.;
  fragColor = vec4(floor(value)/255.,fract(value),0.,1.);
}`;

const bounds = `#version 300 es
precision highp float;
uniform sampler2D u_mask;
out vec4 fragColor;
void main() {
  vec2 low=vec2(1.);vec2 high=vec2(0.);float count=0.;
  for(int y=0;y<16;++y) for(int x=0;x<24;++x) {
    vec2 uv=(vec2(x,y)+.5)/vec2(24.,16.);
    if(dot(texture(u_mask,uv).rg,vec2(1.,1./255.))>.5) {low=min(low,uv);high=max(high,uv);count+=1.;}
  }
  fragColor=vec4((low+high)*.5,count/384.,1.);
}`;

const composite = `#version 300 es
precision highp float;
uniform sampler2D u_input;
uniform sampler2D u_matte;
uniform sampler2D u_shape;
uniform sampler2D u_bounds;
uniform vec2 u_resolution;
uniform vec2 u_center;
uniform vec3 u_glow;
uniform vec3 u_outline;
uniform float u_width;
uniform float u_intensity;
in vec2 v_texCoord;
out vec4 fragColor;
float normalDistance(float probability) {
  float p=clamp(min(probability,1.-probability),.00001,.5);
  float t=sqrt(-2.*log(p));
  float z=t-(2.515517+.802853*t+.010328*t*t)/(1.+1.432788*t+.189269*t*t+.001308*t*t*t);
  return probability<.5 ? z : -z;
}
void main() {
  vec4 base=texture(u_input,v_texCoord);
  vec3 info=texture(u_bounds,vec2(.5)).rgb;
  if(info.z<.002 || info.z>.985) {fragColor=base;return;}
  float unit=min(u_resolution.x,u_resolution.y)/540.;
  vec2 center=u_center.x<0. ? info.xy : u_center;
  vec2 p=(v_texCoord-center)*u_resolution;
  float probability=dot(texture(u_shape,v_texCoord).rg,vec2(1.,1./255.));
  float d=normalDistance(probability)*8.*unit;
  float radius=length(p)/length(u_resolution);
  float theta=atan(p.y,p.x);
  float phase=theta*16.+.8*sin(theta*5.)+.3*sin(theta*9.);
  float rays=pow(.5+.5*cos(phase),2.2)*(.7+.3*sin(theta*3.));
  float halo=exp(-dot(p,p)/pow(420.*unit,2.));
  vec3 gold=mix(u_glow,vec3(1.,.87,.025),.8);
  vec3 grade=base.rgb*mix(vec3(1.),vec3(.92,.84,.65),min(u_intensity,1.));
  float light=clamp((.8*halo+.42*rays*exp(-radius*1.4))*u_intensity,0.,.95);
  vec3 background=mix(grade,gold*base.a,light);
  float matte=texture(u_matte,v_texCoord).r;
  vec3 color=mix(background,base.rgb,matte);
  float offset=16.*unit;
  float line=1.-smoothstep(max(0.,u_width*.5-.6),u_width*.5+.6,abs(d-offset));
  if(u_width<=0.) line=0.;
  color=mix(color,u_outline*base.a,line);
  fragColor=vec4(color,base.a);
}`;

function number(
  props: Record<string, unknown>,
  key: string,
  fallback: number,
  min: number,
  max: number,
) {
  const value = props[key];
  return typeof value === "number" && Number.isFinite(value)
    ? Math.max(min, Math.min(max, value))
    : fallback;
}

function color(value: unknown, fallback: number[]): number[] {
  if (typeof value !== "string") return fallback;
  let hex = value.replace(/^#/, "");
  if (hex.length === 3)
    hex = hex
      .split("")
      .map((c) => c + c)
      .join("");
  if (!/^[0-9a-f]{6}$/i.test(hex)) return fallback;
  const n = parseInt(hex, 16);
  return [(n >> 16) / 255, ((n >> 8) & 255) / 255, (n & 255) / 255];
}

export class HighlightProcessor extends EffectProcessor {
  async initialize(ctx: ShaderInitContext): Promise<void> {
    for (const [id, fragmentShader] of Object.entries({
      spans,
      blur,
      bounds,
      composite,
    })) {
      ctx.compileShader({ id, fragmentShader });
    }
  }

  protected render(ctx: EffectRenderContext): WebGLTexture {
    const matte = ctx.portraitMatte;
    if (!matte?.matteTexture || matte.matteWidth <= 0 || matte.matteHeight <= 0)
      return ctx.inputTexture;
    const props = ctx.properties;
    const scale = Math.min(1, 320 / Math.max(ctx.width, ctx.height));
    const width = Math.max(2, Math.round(ctx.width * scale));
    const height = Math.max(2, Math.round(ctx.height * scale));
    const unit = Math.min(ctx.width, ctx.height) / 540;
    const resolution = [ctx.width, ctx.height];
    const face = faceFrame(ctx.faceTracking?.faces, ctx.width, ctx.height);
    const texture = (
      t: WebGLTexture,
      filter: "linear" | "nearest" = "linear",
    ) => ({ texture: t, filter });
    const rows = ctx.renderPass({
      id: "spans",
      width: 1,
      height: 192,
      textures: { u_matte: texture(matte.matteTexture) },
      uniforms: { u_vertical: 0 },
    });
    const columns = ctx.renderPass({
      id: "spans",
      width: 192,
      height: 1,
      textures: { u_matte: texture(matte.matteTexture) },
      uniforms: { u_vertical: 1 },
    });
    // Shape processing is independent of source alpha, which still protects hair and skin.
    const horizontal = ctx.renderPass({
      id: "blur",
      width,
      height,
      textures: {
        u_mask: texture(matte.matteTexture),
        u_rows: texture(rows),
        u_columns: texture(columns),
      },
      uniforms: { u_step: [((8 / 3) * unit) / ctx.width, 0], u_encoded: 0 },
    });
    ctx.releaseTexture(rows);
    ctx.releaseTexture(columns);
    const mask = ctx.renderPass({
      id: "blur",
      width,
      height,
      textures: {
        u_mask: texture(horizontal),
        u_rows: texture(horizontal),
        u_columns: texture(horizontal),
      },
      uniforms: { u_step: [0, ((8 / 3) * unit) / ctx.height], u_encoded: 1 },
    });
    ctx.releaseTexture(horizontal);
    const center = ctx.renderPass({
      id: "bounds",
      width: 1,
      height: 1,
      textures: { u_mask: texture(mask) },
    });
    const result = ctx.renderPass({
      id: "composite",
      textures: {
        u_input: texture(ctx.inputTexture),
        u_matte: texture(matte.matteTexture),
        u_shape: texture(mask),
        u_bounds: texture(center),
      },
      uniforms: {
        u_resolution: resolution,
        u_center: face
          ? [
              face.boxCenter[0] / ctx.width,
              (face.boxCenter[1] + face.faceHeight * 0.15) / ctx.height,
            ]
          : [-1, -1],
        u_glow: color(props.glowColor, [1, 0.824, 0.29]),
        u_outline: color(props.outlineColor, [1, 1, 1]),
        u_width: number(props, "outlineWidth", 14, 0, 30) * unit,
        u_intensity: number(props, "intensity", 1, 0, 2),
      },
    });
    ctx.releaseTexture(mask);
    ctx.releaseTexture(center);
    return result;
  }
}
