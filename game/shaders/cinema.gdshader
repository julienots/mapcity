shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Dernière passe : piqué, rais de lumière, étalonnage, vignette. Une seule lecture d'écran, réglée par niveau.
uniform sampler2D ecran : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec3 ombres = vec3(-.012,.0,.022); uniform vec3 lumieres = vec3(1.05,1.0,.94); uniform float contraste = 1.10; uniform float satur = 1.06; uniform float vignette = .38;
uniform vec2 soleil = vec2(.5,.2); uniform float rais = 0.0; uniform vec3 teinte_rais : source_color = vec3(1.0,.8,.5); uniform float pique = .45; uniform float choc = 0.0; uniform float clarte = 1.0; // <1 : ombres ouvertes (réglage du joueur)
void fragment(){
	vec2 u=SCREEN_UV; vec2 p=SCREEN_PIXEL_SIZE*1.6; vec2 d=u-.5; float r2=dot(d,d);
	vec3 c=textureLod(ecran,u,0.0).rgb; vec3 v=.5*(textureLod(ecran,u+vec2(p.x,0.0),0.0).rgb+textureLod(ecran,u-vec2(p.x,0.0),0.0).rgb+textureLod(ecran,u+vec2(0.0,p.y),0.0).rgb+textureLod(ecran,u-vec2(0.0,p.y),0.0).rgb);
	c=max(c+clamp(c-v*.5,-.05,.05)*pique,0.0);
	if(choc>.01){ c.r=mix(c.r,textureLod(ecran,u+d*.007*choc,0.0).r,.9); c.b=mix(c.b,textureLod(ecran,u-d*.007*choc,0.0).b,.9); }
	if(rais>.01){ vec2 s=(soleil-u)*.115; float j=fract(sin(dot(FRAGCOORD.xy,vec2(12.98,78.23)))*43758.5); vec3 a=vec3(0.0); vec2 q=u+s*j; float k=1.0; for(int i=0;i<7;i++){ vec3 t=textureLod(ecran,q,3.0).rgb; a+=t*smoothstep(.62,1.0,dot(t,vec3(.3,.5,.2)))*k; k*=.86; q+=s; } float pr=1.0-smoothstep(.0,.95,length((soleil-u)*vec2(1.0,.6))); c+=a*teinte_rais*rais*.10*(.35+pr); }
	float l=dot(c,vec3(.2126,.7152,.0722)); c=mix(vec3(l),c,satur); c=mix(c+ombres*(1.0-l),c*lumieres,smoothstep(.05,.65,l)); c=mix(c,c*c*(3.0-2.0*clamp(c,0.0,1.0)),contraste-1.0);
	c=pow(max(c,0.0),vec3(clarte)); c*=1.0-vignette*smoothstep(.10,.62,r2); float g=fract(sin(dot(FRAGCOORD.xy+TIME,vec2(41.3,289.1)))*45758.5)-.5; COLOR=vec4(c+g*.012,1.0);
}
