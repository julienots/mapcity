shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx, depth_draw_always;
#include "commun.gdshaderinc"
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform vec3 peu : source_color = vec3(.035,.055,.060); uniform vec3 fond : source_color = vec3(.006,.010,.016); uniform float nuit = 0.0;
varying highp vec3 wp; varying float prof;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; prof=-haut(wp.xz); if(abs(wp.x)>1020.0||abs(wp.z)>1020.0) prof=26.0; }
vec2 pentes(vec2 p,float t){ vec4 a=texture(bruit,p*.031+vec2(t*.012,t*.009)); vec4 b=texture(bruit,p*.083-vec2(t*.021,-t*.013)); return vec2(a.b-.5+b.r-.5,a.r-.5+b.b-.5); }
void fragment(){ float dv=length(VERTEX); vec2 s=pentes(wp.xz,TIME)*mix(.55,.10,smoothstep(30.0,600.0,dv)); vec3 N=normalize(vec3(s.x,1.0,s.y)); NORMAL=normalize((VIEW_MATRIX*vec4(N,0.0)).xyz); float p=clamp(prof/9.0,0.0,1.0); float f=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),4.0);
	float ec=texture(bruit,wp.xz*.06+vec2(TIME*.02,0.0)).r; float ri=smoothstep(1.3,.0,prof+ec*1.1-.35+.25*sin(TIME*.8+prof*5.0))*step(-.5,prof); ALBEDO=mix(mix(peu,fond,sqrt(p)),vec3(.26,.26,.28),clamp(ri*.7,0.0,1.0)); float lo=smoothstep(60.0,500.0,dv); ROUGHNESS=mix(mix(.07,.32,lo),.5,ri); METALLIC=0.0; SPECULAR=mix(.6,.12,lo); ALPHA=clamp(.62+p*.5+f+ri*.3,0.0,1.0)*smoothstep(-.05,.35,prof); }
