shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Immeuble pré-fracturé : chaque morceau tombe à son heure.
uniform sampler2D fa : source_color, filter_linear_mipmap, repeat_enable; uniform sampler2D fn : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D fm : filter_linear_mipmap, repeat_enable; uniform sampler2D beton : source_color, filter_linear_mipmap, repeat_enable; uniform float nuit = 0.0; uniform vec4 grille = vec4(6.0,6.0,0.0,0.0); uniform float signe = 1.0;
float hach(vec2 p){ return fract(sin(dot(p,vec2(12.98,78.23)))*43758.5); }
instance uniform float chute = 0.0; instance uniform vec3 choc = vec3(0.0); instance uniform float graine = 0.0; instance uniform float haut_ = 30.0;
varying vec3 NORMAL_W; varying float kind; varying float br; varying vec3 wp; varying float pr; varying float pied_;
mat3 rot(vec3 a,float t){ float s=sin(t),c=cos(t),o=1.0-c; return mat3(vec3(o*a.x*a.x+c,o*a.x*a.y+a.z*s,o*a.z*a.x-a.y*s),vec3(o*a.x*a.y-a.z*s,o*a.y*a.y+c,o*a.y*a.z+a.x*s),vec3(o*a.z*a.x+a.y*s,o*a.y*a.z-a.x*s,o*a.z*a.z+c)); }
void vertex(){ kind=COLOR.r; vec4 c=CUSTOM0; br=c.w; pr=0.0;
	if(chute>0.0){ float d=distance(c.xyz,choc); float dep=d*.035+c.w*.5+c.y*.012; float t=max(0.0,chute-dep); pr=smoothstep(0.0,.3,t); vec3 ex=normalize(c.xyz-choc*vec3(1.0,.6,1.0)+vec3(0.0,.5,0.0))*(5.0+9.0*c.w)*exp(-d*.045); float tas=(c.w*.9+fract(c.w*7.3)*.5)*min(haut_*.085,4.0)*(1.0-smoothstep(4.0,16.0,length(c.xz)))+.4; vec3 dp=ex*min(t,1.8)*.7+vec3(0.0,-.5*17.0*t*t,0.0); float yb=c.y+dp.y; float sol=step(yb,tas); dp.y=max(dp.y,tas-c.y); vec3 ax=normalize(vec3(c.w-.5,fract(c.w*5.7)-.5,fract(c.w*11.3)-.5)+.001); float an=t*(1.5+3.0*c.w)*(1.0-sol)+sol*(c.w*3.0+1.0)*step(.01,t); mat3 R=rot(ax,an); VERTEX=c.xyz+R*(VERTEX-c.xyz)+dp; NORMAL=R*NORMAL; }
	NORMAL_W=mat3(MODEL_MATRIX)*NORMAL; wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; pied_=wp.y-MODEL_MATRIX[3].y; }
void fragment(){ vec3 a; float ro=.85; vec3 em=vec3(0.0);
	if(kind<.25){
		a=texture(fa,UV).rgb; vec3 m=texture(fm,UV).rgb; ro=clamp(m.r,.12,1.0); NORMAL_MAP=texture(fn,UV).rgb; float fe=m.g;
		vec2 q=UV*grille.xy-grille.zw+.5; vec2 id=floor(q); vec2 f=q-id; float h=hach(id+graine*17.0); float h2=hach(id*1.7+graine*31.0+3.1);
		float al=step(.72,mix(h,hach(vec2(id.y*3.1,graine*9.0)),.35))*(1.0-pr);
		if(fe*al*nuit>.01){
			vec3 v=-VIEW; vec3 d=vec3(dot(v,TANGENT),dot(v,BINORMAL)*signe,max(dot(v,-NORMAL),.05)); f.y=mix(1.0-f.y,f.y,step(signe,0.0)); d.y*=mix(1.0,-1.0,step(0.0,signe)); // f.y : 0 au sol, 1 au plafond
			vec2 tx=(step(0.0,d.xy)-f)/(d.xy+vec2(.0001)); float tz=.85/d.z; float k=min(min(tx.x,tx.y),tz); vec3 r=vec3(f,0.0)+d*k; float fond=step(tz,k+.0005); float haut=step(.98,r.y); float bas=step(r.y,.02);
			vec3 mur=mix(vec3(.62,.44,.28),mix(vec3(.50,.55,.60),vec3(.62,.38,.24),step(.55,h2)),step(.45,h2)); vec2 lp=r.xz-vec2(.5,.42); float lampe=exp(-dot(lp,lp)*9.0);
			vec3 c=mur*(.35+.65*exp(-distance(r,vec3(.5,.95,.42))*1.6)); c=mix(c,vec3(1.0,.86,.62)*(.35+1.9*lampe),haut); c=mix(c,mur*.22,bas);
			float mb=step(r.y,.22+.34*hach(vec2(floor(r.x*4.0),h*91.0)))*fond; c*=1.0-.78*mb; // meubles en contre-jour
			float rid=step(.70,h2)*smoothstep(.32,.22,min(f.x,1.0-f.x)); c=mix(c,mur*(.40+.22*sin(f.x*70.0)),rid); float st=step(h2,.16)*step(.35+.4*h,f.y); c=mix(c,vec3(.75,.62,.44)*(.45+.25*step(.5,fract(f.y*16.0))),st);
			float loin=smoothstep(.10,.45,max(fwidth(q.x),fwidth(q.y))); c=mix(c,mur*.62,loin);
			float vt=texture(beton,f*.37+id*.23).g; float cd=smoothstep(.0,.16,min(min(f.x,1.0-f.x),min(f.y,1.0-f.y))); c*=mix(1.0,(.30+1.05*vt)*(.40+.60*cd),1.0-loin*.6); // vitre sale, pièce qui s'éteint vers les bords
			float cr=min(min(abs(f.x-.5),abs(f.x-.27)),min(abs(f.x-.73),abs(f.y-.58))); c*=mix(1.0,.10+.90*smoothstep(.010,.018,cr),1.0-loin); em=c*fe*al*nuit*(.22+.42*h2);
		}
		if(fe>.05){ // verre : éclats manquants, crasse ; au rez-de-chaussée, planches et rideaux de fer
			float d2=length(VERTEX); float pr3=smoothstep(60.0,14.0,d2); vec2 u=vec2(abs(NORMAL_W.x)>abs(NORMAL_W.z)?wp.z:wp.x,pied_); float ha2=hach(id*2.3+graine*7.0+1.7); float casse=step(.52,ha2)*fe; vec2 pc=f-vec2(.35+.3*h,.45+.25*h2); float an=atan(pc.y,pc.x); float sa=(an+3.14159)*1.7507; float s0=floor(sa); float s1=mod(s0+1.0,11.0); float rr=mix(hach(vec2(s0,h*77.0)),hach(vec2(s1,h*77.0)),fract(sa)); float ra=length(pc); float tr=smoothstep(.012,.0,ra-.05-.42*rr*rr-.10*h)*casse; // éclats : bord droit entre deux fêlures float fel=smoothstep(.022,.0,min(fract(sa),1.0-fract(sa))*ra)*casse*(1.0-tr)*smoothstep(.55,.20,ra)*step(.35,rr+.2*h); a=mix(a,vec3(.004),tr*pr3); em*=1.0-tr*.55; a+=vec3(.10)*fel*pr3*fe; em+=em*fel*pr3; ro=mix(ro,.9,tr);
			if(pied_<4.2){ float hz=hach(vec2(floor(u.x*.30),graine*13.0)); em*=.25;
				if(hz<.45){ float y=u.y*3.6+sin(u.x*.7+hz*30.0)*.35*step(.2,hz); float pl=floor(y); float jo=smoothstep(.03,.09,min(fract(y),1.0-fract(y))); float mq=step(.86,hach(vec2(pl,hz*50.0))); vec3 bo=texture(beton,vec2(u.x*.10+pl*.37,u.y*1.7)).rgb*vec3(.34,.24,.16)*(.6+.7*hach(vec2(pl,3.0+hz))); a=mix(a,bo*jo,fe*(1.0-mq)); ro=mix(ro,.92,fe); em*=mix(1.0-jo,1.0,mq); }
				else if(hz<.80){ float l=sin(u.y*52.0); a=mix(a,vec3(.085,.080,.078)*(.62+.38*l)*(.5+texture(beton,u*.35).g)*mix(vec3(1.0),vec3(1.0,.55,.35),smoothstep(.45,.62,texture(beton,u*.21+.4).g)),fe); em*=0.0; ro=mix(ro,.62,fe); }
			}
		}
		a=mix(a,a*vec3(.45,.52,.58),fe*.4); METALLIC=fe*.25; a*=.84+.32*fract(graine*5.1); a=mix(a,vec3(.12),pr*.35); }
	else if(kind<.75){ a=texture(beton,wp.xz*.2+wp.y*.17).rgb*vec3(.72,.70,.68); }
	else { a=texture(beton,wp.xz*.16+wp.y*.13).rgb*vec3(.42,.41,.42); ro=.95; }
	{ float dv=length(VERTEX); float y=pied_; vec2 s=vec2(wp.x+wp.z,wp.y); float cou=texture(beton,vec2(s.x*.31,s.y*.020)).g; float g=texture(beton,s*vec2(.9,.9)).g; float pr2=smoothstep(28.0,4.0,dv); // coulures, suie, pied de mur humide
		a*=mix(1.0,.55+1.1*g,pr2*.8)*mix(1.0,.50+1.05*cou,.75); a*=.62+.38*smoothstep(.0,5.0,y+g*2.0); a*=vec3(.80,.77,.76); ro=clamp(ro+(g-.5)*.35*pr2,.08,1.0); }
	ALBEDO=a*1.45; ROUGHNESS=ro; EMISSION=em; SPECULAR=.45; if(!FRONT_FACING) NORMAL=-NORMAL; }
