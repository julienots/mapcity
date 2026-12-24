shader_type spatial;
render_mode cull_disabled, shadows_disabled, specular_disabled, diffuse_lambert_wrap;
#include "commun.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap; uniform sampler2D biomes : filter_linear, repeat_disable; uniform sampler2D relief : filter_linear, repeat_disable; uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform vec3 centre; uniform vec3 pied; uniform float portee = 38.0;
varying vec3 co; varying float ha;
void vertex(){ highp vec2 o=MODEL_MATRIX[3].xz; float T=portee*2.0; highp vec2 w=centre.xz+mod(o-centre.xz+portee,T)-portee; vec2 uv=(w+1024.0)/2048.0; vec4 b=textureLod(biomes,uv,0.0); vec4 r=textureLod(relief,uv,0.0); vec4 n=textureLod(bruit,w*.017,0.0); float h=haut(w); float dd=length(w-centre.xz)/portee; vec2 nn=r.rg*2.0-1.0;
	float de=(1.0-smoothstep(.05,.35,b.b))*step(b.a,.12)*(1.0-smoothstep(.10,.40,r.b+r.a))*smoothstep(1.6,3.0,h)*(1.0-smoothstep(.36,.52,length(nn))); float al=fract(sin(dot(o,vec2(12.99,78.2)))*43758.5); de*=step(al,.30+.95*n.r-.38*b.r-.45*b.g); float e=de*(1.0-smoothstep(.78,1.0,dd))*(.65+.75*fract(al*7.3))*(.7+.6*n.b); e*=mix(.12,1.0,smoothstep(.9,3.2,length(vec3(w.x,h,w.y)-centre)));
	vec3 v=mat3(MODEL_MATRIX)*VERTEX*e; ha=clamp(VERTEX.y,0.0,1.0); float ve=sin(TIME*1.8+w.x*.35+w.y*.28)*.10+sin(TIME*3.9+w.x*1.3)*.04; v.xz+=vec2(ve,ve*.6)*ha*ha*e*1.6; vec2 pj=w-pied.xz; float lp=length(pj); v.xz+=pj/max(lp,.1)*smoothstep(1.4,.2,lp)*ha*.55*step(abs(pied.y-h),1.6); VERTEX=(inverse(MODEL_MATRIX)*vec4(w.x+v.x,h+v.y-.03,w.y+v.z,1.0)).xyz; NORMAL=normalize((inverse(MODEL_MATRIX)*vec4(nn.x*.6,1.0,nn.y*.6,0.0)).xyz);
	co=mix(vec3(.80,.86,.50),vec3(1.35,1.02,.50),clamp(b.g*1.1+(n.b-.5)*.8,0.0,1.0))*(.75+.5*n.r); if(e<.05) VERTEX=vec3(0.0,-999.0,0.0); }
void fragment(){ vec4 c=texture(tex,UV); ALPHA=c.a; ALPHA_SCISSOR_THRESHOLD=.38; ALBEDO=c.rgb*co*(.35+.75*ha); ROUGHNESS=.95; if(!FRONT_FACING) NORMAL=-NORMAL; BACKLIGHT=vec3(.10,.14,.03)*ha; }
