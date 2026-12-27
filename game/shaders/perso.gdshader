shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Tous les autres : Juges, gardes, soldats, civils.
uniform sampler2D ta : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D tn : hint_normal, filter_linear_mipmap;
uniform sampler2D tm : hint_default_white, filter_linear_mipmap; // R lueur, G rugosité, B occlusion
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform bool civil = false;
uniform vec3 teinte : source_color = vec3(1.0);
uniform vec3 lueur : source_color = vec3(1.0,.68,.28);
uniform float energie = 1.0;
instance uniform float envoute = 0.0;
instance uniform float touche = 0.0;
instance uniform float cendre = 0.0; // 0 vivant, 1 réduit en cendres
instance uniform float fige = 0.0;
instance uniform float juges = 0.0; // 1 : du camp des Juges, cerné d'or pour rester lisible dans le noir
varying float haut;
void vertex(){
	haut=VERTEX.y; float k=civil?0.0:COLOR.r;
	VERTEX+=k*k*vec3(sin(TIME*1.7+VERTEX.y*3.0+VERTEX.x*4.0),0.0,sin(TIME*1.3+VERTEX.y*2.6)*1.4+.5)*.07;
}
void fragment(){
	vec4 a=texture(ta,UV); if(civil && a.a<.45) discard;
	vec3 m=civil?vec3(0.0,.72,1.0):texture(tm,UV).rgb; vec3 al=a.rgb*teinte; vec4 b=texture(bruit,UV*2.5); float f=pow(1.0-clamp(abs(dot(NORMAL,VIEW)),0.0,1.0),3.0);
	if(civil){ // tissus usés, boue aux jambes ; la peau garde sa chaleur
		float peau=smoothstep(.05,.16,al.r-al.b)*smoothstep(.0,.05,al.r-al.g)*smoothstep(.16,.30,al.r)*smoothstep(.16,.22,haut); float l=dot(al,vec3(.3,.5,.2)); vec3 tis=mix(vec3(l),al,.42)*vec3(.70,.66,.62)*(.62+.62*b.r); tis=mix(tis,vec3(.085,.068,.052),smoothstep(.75,.05,haut+(b.b-.5)*.5)*.75); al=mix(tis,al*vec3(.92,.86,.84)*(.82+.26*b.b),peau); m.g=mix(.92,.52+.2*b.b,peau); }
	NORMAL_MAP=texture(tn,UV).rgb; if(!FRONT_FACING) NORMAL=-NORMAL;
	METALLIC=civil?0.0:clamp(a.a*1.02-.02,0.0,1.0); ROUGHNESS=m.g; SPECULAR=.5; AO=m.b; AO_LIGHT_AFFECT=.35;
	vec3 em=lueur*m.r*energie*(3.2+1.2*sin(TIME*2.0+b.r*6.0));
	// envoûtement : veines rouges, yeux vides, peau grise
	if(envoute>0.001){ float v=smoothstep(.055,.0,abs(b.r-.5))*(.5+.5*sin(TIME*2.0+haut*5.0)); al=mix(al,vec3(dot(al,vec3(.33)))*vec3(.62,.50,.52),envoute*.75); em+=vec3(1.0,.06,.03)*envoute*(v*1.5+f*.8); if(!civil) em=mix(em,vec3(1.0,.08,.03)*m.r*4.0,envoute); }
	{ float c=1.0-clamp(abs(dot(NORMAL,VIEW)),0.0,1.0); em+=vec3(1.0,.44,.11)*juges*(civil?1.0:.22)*(c*c*(.26+.40*smoothstep(3.0,30.0,length(VERTEX)))+.014)+vec3(.05,.055,.07)*f*(1.0-juges)*(civil?.35:1.0); }
	al=mix(al,vec3(.45,.40,.42)*dot(al,vec3(.6)),fige*.8); em+=vec3(.55,.5,.6)*f*fige;
	if(cendre>0.001){ float d=b.r*.75+b.b*.35-1.12*(1.0-cendre)+.12; if(d>0.12) discard; float e=smoothstep(-.12,.12,d); al=mix(al,vec3(.02),smoothstep(-.35,.0,d)); em+=vec3(1.0,.16,.04)*e*e*7.0; }
	ALBEDO=al; EMISSION=em+vec3(1.0,.35,.25)*touche*(.12+f*1.4);
}
