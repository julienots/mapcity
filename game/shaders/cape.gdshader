shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Cape de l'Umna : une étoffe taillée dans la nuit. Étoiles et nébuleuse à l'intérieur, braise qui ronge le bord.
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform vec3 couleur : source_color = vec3(1.0,0.075,0.03);
uniform float energie = 1.0; uniform float symbiote = 0.0; uniform float apparition = 1.0; uniform float touche = 0.0;
void fragment(){
	float t=UV.y; vec4 a=texture(bruit,UV*vec2(1.4,2.2)); vec4 b=texture(bruit,UV*vec2(3.7,5.1)+a.rg*.12);
	float trou=smoothstep(.45,1.0,t)*.78+abs(UV.x-.5)*.10; float r=a.r*.55+b.b*.45; float bord=r-trou*.62; if(bord<.0) discard;
	float pli=texture(bruit,vec2(UV.x*2.6,UV.y*.35)).r; vec3 al=mix(vec3(.014,.011,.017),vec3(.060,.040,.050),pli*pli);
	float f=pow(1.0-abs(dot(NORMAL,VIEW)),3.0);
	vec2 e=SCREEN_UV*vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.0)*3.2+VIEW.xy*.15; float neb=texture(bruit,e*.32+TIME*.006).r; vec2 c=floor(e*26.0); vec2 q=fract(e*26.0)-.5; float h=fract(sin(dot(c,vec2(12.98,78.23)))*43758.5);
	float et=smoothstep(.10,.0,length(q-(vec2(fract(h*13.7),fract(h*71.3))-.5)*.6))*step(.93,h)*(.6+.4*sin(TIME*2.0+h*40.0));
	float dedans=(FRONT_FACING?.35:1.0)*smoothstep(.05,.5,t);
	float br=smoothstep(.055,.0,bord)*(.55+.45*sin(TIME*3.0+a.g*20.0)); float br2=smoothstep(.14,.0,bord);
	EMISSION=couleur*(br*3.4+br2*.35)*energie+vec3(1.0,.55,.3)*pow(br,3.0)*1.6*energie+couleur*smoothstep(.50,.85,neb)*.42*dedans+vec3(1.0,.86,.80)*et*.7*dedans+couleur*f*.10+vec3(1.0,.16,.08)*touche*(.03+f*.4);
	NORMAL=normalize(NORMAL*(FRONT_FACING?1.0:-1.0)+vec3((pli-.5)*.75+(b.b-.5)*.22,(b.r-.5)*.40,0.0)); al*=.70+.6*b.b; ALBEDO=al; ROUGHNESS=.62+.26*b.r; SPECULAR=.35; if(apparition<.999&&a.r*.8+a.b*.2>apparition) discard;
}
