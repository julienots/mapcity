shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Peau de l'Umna : obsidienne fêlée, lumière qui circule, symbiote qui la recouvre.
uniform sampler2D tn : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D tm : filter_linear_mipmap; // R fêlure, G rugosité, B occlusion
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform vec3 couleur : source_color = vec3(1.0,0.075,0.03);
uniform float energie = 1.0;
uniform float coeur = 0.0;
uniform float symbiote : hint_range(0,1) = 0.0;
uniform float touche = 0.0;
uniform float apparition : hint_range(0,1) = 1.0;
varying vec3 pl;
void vertex(){
	pl=VERTEX;
	float n=textureLod(bruit,UV*2.0+vec2(TIME*.05,-TIME*.08),0.0).b;
	float s=smoothstep(0.0,.35,symbiote*1.4-textureLod(bruit,UV*1.3,0.0).r);
	float oe=smoothstep(.020,.036,distance(vec2(abs(UV.x-.1496),UV.y),vec2(.0357,.1768))); // le symbiote contourne les yeux blancs (zone repérée sur la texture)
	VERTEX+=NORMAL*s*oe*(.006+.016*n*n);
}
void fragment(){
	vec3 m=texture(tm,UV).rgb; vec4 b=texture(bruit,UV*2.2); vec4 b2=texture(bruit,UV*1.1+vec2(0.0,-TIME*.07));
	float pouls=.55+.45*sin(TIME*2.3+b.r*7.0)+1.4*smoothstep(.62,.80,b2.r);
	float f=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),4.0);
	NORMAL_MAP=texture(tn,UV).rgb; NORMAL_MAP_DEPTH=1.15;
	vec3 al=mix(vec3(.018,.015,.020),vec3(.055,.045,.050),b.b*.6);
	float ro=clamp(m.g*.85+.04,.06,.7);
	vec3 em=couleur*pow(m.r,1.25)*energie*(1.3+2.6*pouls)+vec3(1.0,.45,.25)*pow(m.r,5.0)*energie*2.2*pouls;
	float dc=length(pl-vec3(0.03,1.36,.10)); em+=couleur*coeur*exp(-dc*dc*70.0)*(1.6+1.2*sin(TIME*5.2)*sin(TIME*5.2))*(.25+m.r*4.0);
	em+=couleur*f*.35*energie;
	// symbiote : huile noire vivante
	float s=smoothstep(0.0,.18,symbiote*1.35-b.r*.9-.12*texture(bruit,UV*5.0).b); float oe=smoothstep(.020,.036,distance(vec2(abs(UV.x-.1496),UV.y),vec2(.0357,.1768))); s*=oe; float bord=s*(1.0-s)*4.0*oe;
	float nv=textureLod(bruit,UV*2.6+vec2(TIME*.02,TIME*.03),clamp(log2(length(VERTEX)*.35),0.0,2.0)).r; float ve=smoothstep(.034,.0,abs(nv-.5))*mix(1.0,.5,smoothstep(4.0,16.0,length(VERTEX)));
	al=mix(al,vec3(.004,.004,.006),s); ro=mix(ro,.10+.18*b.b,s); em=mix(em,couleur*(ve*.75*energie+f*.55),s*.93)+couleur*bord*.9;
	NORMAL_MAP_DEPTH=mix(1.15,.5,s);
	ALBEDO=al; ROUGHNESS=ro; METALLIC=mix(.10,.45,s); SPECULAR=.36; AO=m.b; AO_LIGHT_AFFECT=.4;
	EMISSION=em+vec3(1.0,.6,.5)*touche*(.2+f);
	if(apparition<.999){ float d=b.r*.8+b.b*.2-apparition; if(d>0.0) discard; EMISSION+=couleur*smoothstep(-.06,0.0,d)*8.0; }
}
