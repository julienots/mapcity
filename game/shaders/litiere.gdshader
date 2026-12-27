shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Litière du sol : cailloux, brindilles, feuilles mortes ; semis qui suit la caméra, comme l'herbe.
#include "commun.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap; uniform sampler2D biomes : filter_linear, repeat_disable; uniform sampler2D relief : filter_linear, repeat_disable; uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform vec3 centre; uniform float portee = 20.0; uniform int genre = 0; // 0 caillou, 1 brindille, 2 feuille
varying float al; varying float ch;
void vertex(){ highp vec2 o=MODEL_MATRIX[3].xz; float T=portee*2.0; highp vec2 w=centre.xz+mod(o-centre.xz+portee,T)-portee; vec2 uv=(w+1024.0)/2048.0; vec4 b=textureLod(biomes,uv,0.0); vec4 r=textureLod(relief,uv,0.0); vec4 n=textureLod(bruit,w*.023+.3,0.0); float h=haut(w); float dd=length(w-centre.xz)/portee; vec2 nn=r.rg*2.0-1.0;
	al=fract(sin(dot(o,vec2(41.3,17.9)))*23758.5); ch=n.r; float de=smoothstep(1.4,2.4,h)*step(b.a,genre==0?1.1:.5)*(genre==0?.45+.9*n.r:(genre==1?.12+.95*b.r:.16+1.1*b.r+.3*n.r))*(1.0-step(.62,length(nn))); float e=step(al,de)*(1.0-smoothstep(.72,1.0,dd));
	vec3 N=normalize(vec3(nn.x,sqrt(max(.05,1.0-dot(nn,nn))),nn.y)); vec3 v=mat3(MODEL_MATRIX)*VERTEX*e; vec3 nw=normalize(mat3(MODEL_MATRIX)*NORMAL); v.y+=-(N.x*v.x+N.z*v.z)/N.y;
	VERTEX=(inverse(MODEL_MATRIX)*vec4(w.x+v.x,h+v.y+(genre==0?-.012:.004),w.y+v.z,1.0)).xyz; NORMAL=normalize((inverse(MODEL_MATRIX)*vec4(normalize(nw+N*.4),0.0)).xyz); if(e<.05) VERTEX=vec3(0.0,-999.0,0.0); }
void fragment(){ vec3 c;
	if(genre==2){ vec2 p=UV*2.0-1.0; float bo=.62*sqrt(max(0.0,1.0-p.y*p.y))*(1.0-.25*p.y)*(.88+.12*sin(p.y*26.0)); if(abs(p.x)>bo) discard; float ne=smoothstep(.05,.0,abs(p.x))+.5*smoothstep(.10,.0,abs(fract((p.y+abs(p.x)*.8)*4.0)-.5)*.5); c=mix(vec3(.15,.075,.030),mix(vec3(.085,.055,.035),vec3(.20,.095,.028),fract(al*13.7)),.7)*(1.0-.35*ne)*(.6+.6*texture(bruit,UV*.7+al).r); ROUGHNESS=.72; }
	else { c=texture(tex,UV).rgb; float l=dot(c,vec3(.3,.5,.2)); c=mix(vec3(l),c,.5)*(genre==0?vec3(.52,.48,.47):vec3(.46,.40,.36))*(.7+.6*fract(al*7.7)); ROUGHNESS=.9; }
	ALBEDO=c; SPECULAR=.3; if(!FRONT_FACING) NORMAL=-NORMAL; }
