shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Peau de l'Umna : obsidienne fêlée, lumière qui circule, symbiote qui la recouvre.
uniform sampler2D tn : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D tm : filter_linear_mipmap; // R fêlure, G rugosité, B occlusion
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform sampler2D roche : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable; // grain minéral de près
uniform vec3 couleur : source_color = vec3(1.0,0.075,0.03);
uniform float energie = 1.0; uniform vec3 lisere = vec3(.36,.39,.50);
uniform float coeur = 0.0;
uniform float symbiote : hint_range(0,1) = 0.0;
uniform float touche = 0.0;
uniform float apparition : hint_range(0,1) = 1.0;
varying vec3 pl;
void vertex(){
	pl=CUSTOM0.xyz;
}
void fragment(){
	vec3 m=texture(tm,UV).rgb; float ch=m.r; float fl=max(fwidth(ch),.02); m.r=clamp(smoothstep(.65-fl,.65+fl,ch)*.95+pow(smoothstep(.25,.80,ch),2.0)*.20,0.0,1.0); vec4 b=texture(bruit,UV*2.2); vec4 b2=texture(bruit,UV*1.1+vec2(0.0,-TIME*.07));
	float pouls=.55+.45*sin(TIME*2.3+b.r*7.0)+1.4*smoothstep(.62,.80,b2.r);
	float nv0=dot(NORMAL,VIEW); float f=pow(1.0-clamp(nv0,0.0,1.0),4.0)*smoothstep(-.05,.22,nv0);
	NORMAL_MAP=texture(tn,UV).rgb; NORMAL_MAP_DEPTH=1.15;
	vec3 al=mix(vec3(.012,.011,.015),vec3(.050,.044,.052),b.b*.6);
	float ro=clamp(m.g*.75+.10+.38*smoothstep(.40,.72,b.b)+.16*(b.r-.5),.12,.82); al+=vec3(.040,.036,.038)*smoothstep(.35,.95,(INV_VIEW_MATRIX*vec4(NORMAL,0.0)).y)*smoothstep(.35,.7,b.r); // cendre posée dessus
	float te=clamp(m.r*(.52+.55*smoothstep(.28,.66,texture(bruit,UV*3.3+.4).r)+.30*pouls),0.0,1.25); // température : croûte sombre, rouge, orange, cœur blond
	vec3 em=(couleur*vec3(.55,.35,.3)*smoothstep(.05,.45,te)*1.5+couleur*smoothstep(.35,.85,te)*2.6+vec3(1.0,.36,.07)*pow(smoothstep(.60,1.15,te),1.6)*3.6)*energie; al=mix(al,vec3(.020,.010,.008),smoothstep(.02,.4,m.r));
	float dc=length(pl-vec3(0.03,1.36,.10)); em+=couleur*coeur*exp(-dc*dc*190.0)*(.55+.7*sin(TIME*5.2)*sin(TIME*5.2))*(.035+m.r*3.4);
	// grain de l'obsidienne : cassures en vagues, éclats, poussière ; net même de tout près
	vec3 ng=normalize(cross(dFdx(pl),dFdy(pl))+vec3(1e-9)); vec3 q=abs(ng); vec2 pu=q.x>q.y&&q.x>q.z?pl.zy:(q.y>q.z?pl.xz:pl.xy); float dc2=length(VERTEX); vec4 g1=texture(bruit,pu*2.1+.3); vec4 g2=texture(bruit,pu*7.3); vec4 g3=texture(bruit,pu*21.0); float pg=smoothstep(14.0,2.5,dc2); float ecl=smoothstep(.05,.30,g2.g);
	float h=(sin((g1.r*9.0+g2.r*2.2)*6.2831)*.10+g2.b*.55+g3.r*.22+ecl*.35)*.0042*pg; { vec3 dx=dFdx(VERTEX); vec3 dy=dFdy(VERTEX); vec3 r1=cross(dy,NORMAL); vec3 r2=cross(NORMAL,dx); float de=dot(dx,r1); vec3 gd=sign(de)*(dFdx(h)*r1+dFdy(h)*r2); NORMAL=normalize(abs(de)*NORMAL-gd); }
	al*=mix(1.0,.55+.9*g2.b,pg); al+=vec3(.022,.020,.022)*(1.0-ecl)*pg; ro=clamp(ro+(g3.b-.5)*.35*pg+(1.0-ecl)*.22*pg,.10,.9);
	float rl=mix(1.0,.18+1.25*smoothstep(.30,.75,g2.r*.6+g3.b*.4),pg); em+=(couleur*f*.10*energie+lisere*f*(.35+.65*clamp(NORMAL.y,0.0,1.0)))*rl;
	// symbiote : huile noire vivante
	float qs=symbiote*1.35-b.r*.9-.12*texture(bruit,UV*5.0).b; float lq=max(fwidth(qs)*1.5,.007); float s=smoothstep(0.0,lq,qs); float bord=exp(-pow(qs/lq,2.0))*step(.001,symbiote);
	float nv=textureLod(bruit,UV*2.6+vec2(TIME*.02,TIME*.03),clamp(log2(length(VERTEX)*.35),0.0,2.0)).r; float ve=smoothstep(.016,.0,abs(nv-.5))*mix(1.0,.5,smoothstep(4.0,16.0,length(VERTEX)));
	al=mix(al,vec3(.004,.004,.006),s); ro=mix(ro,.10+.18*b.b,s); em=mix(em,couleur*(ve*1.1*energie*pouls+f*.35)+vec3(.10,.11,.16)*f,s*.93)+couleur*bord*(.35+.9*pouls);
	NORMAL_MAP_DEPTH=mix(1.15,.5,s);
	ALBEDO=al; ROUGHNESS=ro; METALLIC=mix(.10,.45,s); SPECULAR=.55; AO=mix(.38,1.0,m.b); AO_LIGHT_AFFECT=.4;
	EMISSION=em+vec3(1.0,.16,.08)*touche*(.05+f*1.3);
	if(apparition<.999){ float d=b.r*.8+b.b*.2-apparition; if(d>0.0) discard; EMISSION+=couleur*smoothstep(-.06,0.0,d)*8.0; }
}
