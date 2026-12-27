shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Immeuble pré-fracturé : chaque morceau tombe à son heure.
uniform sampler2D fa : source_color, filter_linear_mipmap, repeat_enable; uniform sampler2D fn : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D fm : filter_linear_mipmap, repeat_enable; uniform sampler2D beton : source_color, filter_linear_mipmap, repeat_enable; uniform float nuit = 0.0; uniform vec4 grille = vec4(6.0,6.0,0.0,0.0); uniform float signe = 1.0;
float hach(vec2 p){ return fract(sin(dot(p,vec2(12.98,78.23)))*43758.5); }
instance uniform float chute = 0.0; instance uniform vec3 choc = vec3(0.0); instance uniform float graine = 0.0; instance uniform float haut_ = 30.0;
varying float kind; varying float br; varying vec3 wp; varying float pr; varying float pied_;
mat3 rot(vec3 a,float t){ float s=sin(t),c=cos(t),o=1.0-c; return mat3(vec3(o*a.x*a.x+c,o*a.x*a.y+a.z*s,o*a.z*a.x-a.y*s),vec3(o*a.x*a.y-a.z*s,o*a.y*a.y+c,o*a.y*a.z+a.x*s),vec3(o*a.z*a.x+a.y*s,o*a.y*a.z-a.x*s,o*a.z*a.z+c)); }
void vertex(){ kind=COLOR.r; vec4 c=CUSTOM0; br=c.w; pr=0.0;
	if(chute>0.0){ float d=distance(c.xyz,choc); float dep=d*.035+c.w*.5+c.y*.012; float t=max(0.0,chute-dep); pr=smoothstep(0.0,.3,t); vec3 ex=normalize(c.xyz-choc*vec3(1.0,.6,1.0)+vec3(0.0,.5,0.0))*(5.0+9.0*c.w)*exp(-d*.045); float tas=(c.w*.9+fract(c.w*7.3)*.5)*min(haut_*.085,4.0)*(1.0-smoothstep(4.0,16.0,length(c.xz)))+.4; vec3 dp=ex*min(t,1.8)*.7+vec3(0.0,-.5*17.0*t*t,0.0); float yb=c.y+dp.y; float sol=step(yb,tas); dp.y=max(dp.y,tas-c.y); vec3 ax=normalize(vec3(c.w-.5,fract(c.w*5.7)-.5,fract(c.w*11.3)-.5)+.001); float an=t*(1.5+3.0*c.w)*(1.0-sol)+sol*(c.w*3.0+1.0)*step(.01,t); mat3 R=rot(ax,an); VERTEX=c.xyz+R*(VERTEX-c.xyz)+dp; NORMAL=R*NORMAL; }
	wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; pied_=wp.y-MODEL_MATRIX[3].y; }
void fragment(){ vec3 a; float ro=.85; vec3 em=vec3(0.0);
	if(kind<.25){
		a=texture(fa,UV).rgb; vec3 m=texture(fm,UV).rgb; ro=clamp(m.r,.12,1.0); NORMAL_MAP=texture(fn,UV).rgb; float fe=m.g;
		vec2 q=UV*grille.xy-grille.zw+.5; vec2 id=floor(q); vec2 f=q-id; float h=hach(id+graine*17.0); float h2=hach(id*1.7+graine*31.0+3.1);
		float al=step(.60,mix(h,hach(vec2(id.y*3.1,graine*9.0)),.35))*(1.0-pr);
		if(fe*al*nuit>.01){
			vec3 v=-VIEW; vec3 d=vec3(dot(v,TANGENT),dot(v,BINORMAL)*signe,max(dot(v,-NORMAL),.05)); f.y=mix(1.0-f.y,f.y,step(signe,0.0)); d.y*=mix(1.0,-1.0,step(0.0,signe)); // f.y : 0 au sol, 1 au plafond
			vec2 tx=(step(0.0,d.xy)-f)/(d.xy+vec2(.0001)); float tz=.85/d.z; float k=min(min(tx.x,tx.y),tz); vec3 r=vec3(f,0.0)+d*k; float fond=step(tz,k+.0005); float haut=step(.98,r.y); float bas=step(r.y,.02);
			vec3 mur=mix(vec3(.62,.44,.28),mix(vec3(.50,.55,.60),vec3(.62,.38,.24),step(.55,h2)),step(.45,h2)); vec2 lp=r.xz-vec2(.5,.42); float lampe=exp(-dot(lp,lp)*9.0);
			vec3 c=mur*(.35+.65*exp(-distance(r,vec3(.5,.95,.42))*1.6)); c=mix(c,vec3(1.0,.86,.62)*(.35+1.9*lampe),haut); c=mix(c,mur*.22,bas);
			float mb=step(r.y,.22+.34*hach(vec2(floor(r.x*4.0),h*91.0)))*fond; c*=1.0-.78*mb; // meubles en contre-jour
			float rid=step(.70,h2)*smoothstep(.32,.22,min(f.x,1.0-f.x)); c=mix(c,mur*(.40+.22*sin(f.x*70.0)),rid); float st=step(h2,.16)*step(.35+.4*h,f.y); c=mix(c,vec3(.75,.62,.44)*(.45+.25*step(.5,fract(f.y*16.0))),st);
			float loin=smoothstep(.10,.45,max(fwidth(q.x),fwidth(q.y))); c=mix(c,mur*.62,loin); em=c*fe*al*nuit*(.34+.60*h2);
		}
		a=mix(a,a*vec3(.45,.52,.58),fe*.4); METALLIC=fe*.25; a*=.84+.32*fract(graine*5.1); a=mix(a,vec3(.12),pr*.35); }
	else if(kind<.75){ a=texture(beton,wp.xz*.2+wp.y*.17).rgb*vec3(.72,.70,.68); }
	else { a=texture(beton,wp.xz*.16+wp.y*.13).rgb*vec3(.42,.41,.42); ro=.95; }
	{ float dv=length(VERTEX); float y=pied_; vec2 s=vec2(wp.x+wp.z,wp.y); float cou=texture(beton,vec2(s.x*.31,s.y*.020)).g; float g=texture(beton,s*vec2(.9,.9)).g; float pr2=smoothstep(28.0,4.0,dv); // coulures, suie, pied de mur humide
		a*=mix(1.0,.55+1.1*g,pr2*.8)*mix(1.0,.50+1.05*cou,.75); a*=.62+.38*smoothstep(.0,5.0,y+g*2.0); a*=vec3(.80,.77,.76); ro=clamp(ro+(g-.5)*.35*pr2,.08,1.0); }
	ALBEDO=a; ROUGHNESS=ro; EMISSION=em; SPECULAR=.45; if(!FRONT_FACING) NORMAL=-NORMAL; }
