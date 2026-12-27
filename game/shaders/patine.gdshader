shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Le temps passe sur la pierre, le bois et la tuile : grain de près, fissures, coulures, cendre sur les replats, eau dans les creux.
uniform sampler2D ta : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D tn : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform vec3 teinte : source_color = vec3(1.0); uniform float rug = .85; uniform float metal = 0.0; uniform float flaque = 0.0; uniform float pied = 0.0; uniform vec3 cendre : source_color = vec3(.30,.27,.26); uniform float echelle = 1.0; uniform float gain = 1.0; uniform vec3 ciel = vec3(.10,.09,.09);
varying vec3 wp; varying vec3 nw; varying float yl;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; nw=normalize(mat3(MODEL_MATRIX)*NORMAL); yl=wp.y-MODEL_MATRIX[3].y; }
void fragment(){
	float dv=length(VERTEX); float pr=smoothstep(22.0,3.0,dv); vec3 an=abs(nw); vec2 s=an.y>.7?wp.xz:(an.x>an.z?wp.zy:wp.xy); s*=echelle;
	vec3 a=texture(ta,UV).rgb; float l=dot(a,vec3(.3,.5,.2)); a*=teinte; vec4 g0=texture(bruit,s*.045+.17); vec4 g1=texture(bruit,s*.33); vec4 g2=texture(bruit,s*1.9); vec4 g3=texture(bruit,s*7.3);
	float lb=dot(textureLod(ta,UV,5.0).rgb,vec3(.3,.5,.2)); float re=clamp((l-lb)*3.0,-1.0,1.0);
	float ze=smoothstep(.50,.66,g0.b*.5+g1.r*.5); float fi=smoothstep(.055,.0,g1.g+(g2.r-.5)*.10)*ze; // fissures par zones
	float h=(g2.r*.006+g3.b*.0022+g3.r*.0016)*pr+re*.004*pr-fi*.012*smoothstep(40.0,8.0,dv);
	a*=(.62+.72*g0.r)*(.80+.40*g1.b); a*=mix(1.0,(.62+.50*g2.b)*(.70+.62*g3.b),pr); a*=1.0-.78*fi;
	float haut=smoothstep(.55,.95,nw.y); float mur=1.0-smoothstep(.2,.5,an.y);
	float cou=texture(bruit,vec2(s.x*.55,s.y*.035)).r; a*=mix(1.0,.48+.92*cou,mur*.75); // coulures
	a*=mix(1.0,.45+.55*smoothstep(.0,1.7,yl+g1.r*1.1-.3),pied*mur); a=mix(a,a*vec3(.62,.72,.50),pied*mur*smoothstep(1.2,.0,yl+g2.r*.8)*.5); // pied humide, verdi
	float ce=haut*smoothstep(.42,.70,g1.r*.55+g2.b*.45-re*.25); a=mix(a,cendre*(.45+.55*g3.b),ce*.42);
	float r=clamp(rug+(g2.r-.5)*.34*pr-re*.10,.16,1.0);
	float bas=g0.r*.60+g1.r*.40-re*.05; float mou=smoothstep(.44,.58,bas)*haut*flaque; float fl=smoothstep(.585,.612,bas)*haut*flaque; a*=1.0-.45*mou; r=mix(r,.38,mou*.8); a=mix(a,a*.25,fl); r=mix(r,.05,fl); h*=1.0-fl;
	NORMAL_MAP=texture(tn,UV).rgb; NORMAL_MAP_DEPTH=1.25*(1.0-fl*.92);
	{ vec3 dx=dFdx(VERTEX); vec3 dy=dFdy(VERTEX); vec3 r1=cross(dy,NORMAL); vec3 r2=cross(NORMAL,dx); float de=dot(dx,r1); vec3 gd=sign(de)*(dFdx(h)*r1+dFdy(h)*r2); vec3 N=normalize(abs(de)*NORMAL-gd+vec3(1e-9)); NORMAL=N; }
	{ float fr=pow(1.0-clamp(abs(dot(NORMAL,VIEW)),0.0,1.0),2.2); vec2 on=texture(bruit,s*.12+vec2(TIME*.006,TIME*.004)).rb; EMISSION=ciel*.62*fl*(.04+1.15*fr)*(.55+.9*on.x*on.y*2.0)+ciel*mou*(1.0-fl)*fr*.16; } // le ciel dans l'eau
	ALBEDO=a*gain; ROUGHNESS=r; METALLIC=metal; SPECULAR=mix(.35,.65,fl); AO=mix(1.0,.55+.45*smoothstep(-.5,.3,re),pr); AO_LIGHT_AFFECT=.4;
}
