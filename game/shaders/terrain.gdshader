shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;
#include "commun.gdshaderinc"
uniform sampler2DArray ta : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray tn : filter_linear_mipmap, repeat_enable;
uniform sampler2D biomes : filter_linear, repeat_disable; uniform sampler2D relief : filter_linear, repeat_disable; uniform sampler2D ao : filter_linear, repeat_disable; uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform vec3 cite = vec3(470.0,90.0,250.0);
uniform float ruine = 0.0; // la Terre qui casse
instance uniform float pas = 2.0; instance uniform float demi = 64.0;
varying highp vec3 wp; varying float dv;
void vertex(){
	vec2 l=VERTEX.xz*pas; vec2 al=abs(l); float k=smoothstep(.72,.96,max(al.x,al.y)/demi); vec2 g=l/pas; l-=(fract(g*.5)*2.0)*pas*k;
	highp vec2 w=l+MODEL_MATRIX[3].xz; float h=haut(w); wp=vec3(w.x,h,w.y); VERTEX=vec3(l.x,h,l.y); NORMAL=vec3(0.0,1.0,0.0); dv=distance(CAMERA_POSITION_WORLD,wp);
}
void fragment(){
	vec2 uv=(wp.xz+1024.0)/2048.0+.5/1025.0; vec4 b=texture(biomes,uv); vec4 r=texture(relief,uv); vec3 n=vec3(r.r*2.0-1.0,0.0,r.g*2.0-1.0); n.y=sqrt(max(.04,1.0-n.x*n.x-n.z*n.z)); float pente=1.0-n.y; vec4 br=texture(bruit,wp.xz*.011); vec4 br2=texture(bruit,wp.xz*.0023);
	float g=br.r*.6+br.b*.4;
	float w[8]; w[2]=smoothstep(.16,.34,pente+(g-.5)*.16)*2.2; w[7]=smoothstep(3.2,1.4,wp.y+g*1.2)*1.8; w[4]=smoothstep(.35,.65,r.b+(g-.5)*.5)*1.9*(1.0-smoothstep(.34,.5,pente)); w[5]=b.b*1.5; w[6]=b.a*4.0; w[3]=b.g*1.15; w[1]=b.r*1.05*smoothstep(.30,.62,g+b.r*.25); w[0]=.62+.25*g;
	// deux couches dominantes + la troisième pour un fondu continu
	float kk=0.0; int i1=0; int i2=0; float a1=-1.0; float a2=-1.0; float a3=0.0; for(int i=0;i<8;i++){ if(w[i]>a1){ a3=a2; a2=a1; i2=i1; a1=w[i]; i1=i; } else if(w[i]>a2){ a3=a2; a2=w[i]; i2=i; } else if(w[i]>a3) a3=w[i]; }
	a3=max(a3,0.0); float m=clamp((a2-a3)/max(a1+a2-2.0*a3,.001),0.0,.5);
	vec2 t=wp.xz*.24; if(i1==2){ vec3 an=abs(n); t=(an.x>an.z?wp.zy:wp.xy)*.13; if(n.y>.80) t=wp.xz*.13; } vec2 t2=wp.xz*.24; if(i2==2) t2=(abs(n.x)>abs(n.z)?wp.zy:wp.xy)*.13;
	vec4 c1=texture(ta,vec3(t,float(i1))); vec4 n1=texture(tn,vec3(t,float(i1))); vec4 c=c1; vec4 nn=n1;
	if(i1!=2 && i1>=0){ vec4 cb=texture(ta,vec3(vec2(wp.x*.143-wp.z*.118,wp.x*.118+wp.z*.143)+.37,float(i1))); float kb=smoothstep(.40,.60,texture(bruit,wp.xz*.041).r+(cb.a-c1.a)*.35); c1=mix(c1,cb,kb); c=c1; } // second échantillon tourné : casse la répétition
	if(m>.02){ vec4 c2=texture(ta,vec3(t2,float(i2))); vec4 n2=texture(tn,vec3(t2,float(i2))); float k=smoothstep(-.14,.14,(m-.5)*.9+(c2.a-c1.a)*.55); k*=smoothstep(.02,.10,m); c=mix(c1,c2,k); nn=mix(n1,n2,k); kk=k; }
	if(dv<26.0){ float pk=1.0-smoothstep(9.0,26.0,dv); vec4 dt=texture(ta,vec3(t*4.7,float(i1))); vec4 dn=texture(tn,vec3(t*4.7,float(i1))); float lm=dot(dt.rgb,vec3(.33)); float lb=dot(textureLod(ta,vec3(t*4.7,float(i1)),6.0).rgb,vec3(.33)); c.rgb*=mix(1.0,clamp(lm/max(lb,.02),.45,1.8),pk*.75); nn.rg+=(dn.rg-.5)*pk*.8; nn.a*=mix(1.0,clamp(.55+dt.a,.5,1.0),pk); } // grain de près : le sol reste net sous les pieds
	float loin=smoothstep(24.0,140.0,dv); vec3 cl=mix(texture(ta,vec3(wp.xz*.031,float(i1))).rgb,texture(ta,vec3(wp.xz*.031,float(i2))).rgb,kk); vec3 col=mix(c.rgb,cl,loin*.65)*(.72+.62*br2.r)*(.86+.28*br.r);
	float ro=clamp(nn.b,.45,1.0); vec2 d=(nn.rg*2.0-1.0)*(1.0-loin*.75)*1.55;
	{ float hb=(i1<2?1.0-kk:0.0)+(i2<2?kk:0.0); col*=mix(vec3(1.0),vec3(.80,.80,.72),(1.0-b.g)*.8*hb); }
	col=mix(vec3(dot(col,vec3(.3,.5,.2))),col,.50)*vec3(.56,.50,.48)*(.55+.9*br2.b); // terre de cendre
	{ float ga=(1.0-smoothstep(.10,.30,b.a))*(1.0-smoothstep(.12,.50,r.b+r.a))*smoothstep(1.5,2.7,wp.y)*(1.0-smoothstep(.22,.40,length(n.xz)))*(1.0-smoothstep(.05,.40,b.b)); vec4 h1=texture(bruit,wp.xz*.017); vec4 h2=texture(bruit,wp.xz*vec2(.9,1.3)); ga*=smoothstep(.10,.45,.62+.75*h1.r-.2*b.g-.2*b.r-.35); // sous le pré, le sol est un chaume et non de la boue
	vec3 gz=mix(vec3(.052,.058,.026),vec3(.112,.094,.050),clamp(b.g*.8+(h1.b-.45)*1.2+.25*h2.r,0.0,1.0))*(.55+.5*h2.b+.5*c.a)*(.7+.55*h1.r); vec4 h3=texture(bruit,vec2(wp.x*3.1+wp.z*.4,wp.z*.7)); gz*=mix(1.0,.45+1.1*h3.b,smoothstep(20.0,4.0,dv)); col=mix(col,gz,ga*.92); ro=mix(ro,.92,ga*.6); }
	if(max(w[4],0.0)>.0){ float ne=(i1==4?1.0-kk:0.0)+(i2==4?kk:0.0); col*=mix(vec3(1.0),vec3(.34,.33,.35),ne); } // la neige est grise de cendre
	// rues de la cité
	if(b.a>.5){ vec2 q=mod(wp.xz-cite.xy+28.0,56.0)-28.0; vec2 aq=abs(q); float e=max(aq.x,aq.y); float tro=smoothstep(22.7,22.5,e); float bord=smoothstep(.22,.12,abs(e-22.75)); vec4 us=texture(bruit,wp.xz*.13); vec4 us2=texture(bruit,wp.xz*.71); float use_=smoothstep(.34,.60,us.r*.55+us2.b*.45); vec3 pav=vec3(.215,.202,.196)*(.45+.55*br.b+.45*us.r)*(.80+.35*us2.b); vec2 dl=abs(fract(wp.xz*.5)-.5); pav*=.80+.20*smoothstep(.0,.025,min(dl.x,dl.y)); col=mix(col*1.7,pav*(.7+c.a*.5),tro); col=mix(col,vec3(.20,.19,.18)*(.6+.6*us2.b),bord*.8);
		float lim=min(28.0-aq.x,28.0-aq.y); float ax=aq.x>aq.y?wp.z:wp.x; float li=smoothstep(.13,.07,lim)*step(.5,fract(ax*.18))*(1.0-tro)*step(e,29.0)*step(min(aq.x,aq.y),20.0); col=mix(col,vec3(.24,.225,.20),li*.85*use_); float pp=step(22.9,e)*step(abs(min(aq.x,aq.y)-20.6),1.5)*step(.5,fract((aq.x>aq.y?wp.x:wp.z)*.75)); col=mix(col,vec3(.25,.235,.21),pp*.80*use_); ro=mix(ro*.85,.8,tro); d*=mix(1.0,.35,tro); }
	float br_=r.a*(1.0-smoothstep(.0,.9,abs(g-.5)*.2)); col=mix(col,vec3(.028,.022,.022)*(1.0+c.a),clamp(br_*1.15,0.0,.93));
	col=mix(col,vec3(.10,.085,.06),smoothstep(1.2,.1,wp.y)*.55);
	// sol détrempé : les creux gardent l'eau, les bords restent humides
	float bas=.55*texture(bruit,wp.xz*.019+.21).r+.45*texture(bruit,wp.xz*.0061).r+(.5-c.a)*.16; bas+=b.a>.5?.03:0.0; float plat=smoothstep(.055,.012,pente)*smoothstep(1.6,3.0,wp.y)*(1.0-smoothstep(110.0,170.0,dv)); if(i1==4) plat=0.0;
	float mou=smoothstep(.46,.60,bas)*plat; float fla=smoothstep(.575,.605,bas)*plat*(1.0-smoothstep(.2,.7,br_))*(1.0-smoothstep(38.0,85.0,dv)); col*=1.0-.42*mou; ro=mix(ro,.46,mou*.8); col=mix(col,vec3(.010,.010,.011),fla*.88); ro=mix(ro,.045,fla); vec2 on=(texture(bruit,wp.xz*.35+vec2(TIME*.02,TIME*.013)).rb-.5)*.05; d=mix(d,on,fla); 
	vec3 N=normalize(vec3(n.x*(1.0-fla)+d.x*n.y,n.y,n.z*(1.0-fla)-d.y*n.y)); NORMAL=normalize((VIEW_MATRIX*vec4(N,0.0)).xyz);
	float A=texture(ao,uv).r; ALBEDO=col; ROUGHNESS=ro; SPECULAR=mix(.28,.62,max(fla,mou*.2)); AO=A*mix(mix(.75,1.0,nn.a),1.0,fla); AO_LIGHT_AFFECT=.45;
	if(ruine>0.0){ vec4 q=texture(bruit,wp.xz*.004); float cr=smoothstep(.16*ruine,.0,q.g+texture(bruit,wp.xz*.02).b*.08); EMISSION=vec3(1.0,.13,.03)*cr*ruine*6.0; ALBEDO=mix(col,vec3(.02),clamp(ruine*(.5+cr),0.0,.9)); }
}
