shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Tous les autres : Juges, gardes, soldats, civils. La matière de chaque pièce vient du modèle (UV3), le grain fin est calculé sur la position de repos : net de tout près, collé au corps.
uniform sampler2D ta : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D tn : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D tm : hint_default_white, filter_linear_mipmap; // R lueur, G rugosité, B occlusion
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; // R nuage, G bord de cellule, B grain, A cellule
uniform bool civil = false; uniform bool camo = false;
uniform vec3 teinte : source_color = vec3(1.0);
uniform vec3 lueur : source_color = vec3(1.0,.68,.28);
uniform float energie = 1.0;
instance uniform float envoute = 0.0;
instance uniform float touche = 0.0;
instance uniform float cendre = 0.0; // 0 vivant, 1 réduit en cendres
instance uniform float fige = 0.0;
instance uniform float juges = 0.0; // 1 : du camp des Juges, cerné d'or pour rester lisible dans le noir
instance uniform vec3 habit_t = vec3(1.0); // chaque habitant a ses vêtements
varying float haut; varying vec3 pr; varying flat int cl;
void vertex(){
	haut=VERTEX.y; float k=civil?0.0:COLOR.r; pr=vec3(UV2.x,1.0-UV2.y,CUSTOM0.x); cl=int(round((1.0-CUSTOM0.y)*10.0));
	VERTEX+=k*k*vec3(sin(TIME*1.7+VERTEX.y*3.0+VERTEX.x*4.0),0.0,sin(TIME*1.3+VERTEX.y*2.6)*1.4+.5)*.07;
}
float trame(vec2 p,float f,float w){ vec2 q=p*f; float s=mod(floor(q.x)+floor(q.y),2.0); vec2 c=abs(fract(q)-.5); return mix(.5,(s>.5?1.0-c.x*c.x*3.0:1.0-c.y*c.y*3.0),w); }
void fragment(){
	vec4 a=texture(ta,UV); vec3 m=civil?vec3(0.0,.72,1.0):texture(tm,UV).rgb; vec3 al=a.rgb*teinte; vec4 b=texture(bruit,UV*2.5); float dc=length(VERTEX);
	vec3 V0=NORMAL; vec3 ng=normalize(cross(dFdx(pr),dFdy(pr))+vec3(1e-9)); vec3 q=abs(ng); vec2 pu=q.x>q.y&&q.x>q.z?pr.zy:(q.y>q.z?pr.xz:pr.xy); float px=max(fwidth(pu.x),fwidth(pu.y)); float pg=smoothstep(16.0,2.0,dc);
	vec2 pc=vec2(pr.x+pr.z*.62,pr.y+pr.z*.41); float fin=smoothstep(.0016,.0005,px); vec4 g1=texture(bruit,pc*1.7+.13); vec4 g2=texture(bruit,pc*7.0); vec4 g3=texture(bruit,pu*31.0); float h=0.0; float metal=civil?0.0:clamp(a.a*1.02-.02,0.0,1.0); float spec=.5; vec3 back=vec3(0.0); vec3 em0=vec3(0.0); float nd=1.0;
	if(civil && (cl==2||cl==5||cl==6) && a.a<(cl==2?.28:.18)+(cl==2?.34:.55)*texture(bruit,UV*vec2(23.0,17.0)).b) discard;
	if(cl==0 && civil){ // peau : pores, sang sous la surface, sueur et suie
		vec4 po=texture(bruit,pu*74.0); float w=smoothstep(.0007,.0002,px); h=(smoothstep(.02,.40,po.g)*.75+g3.b*.6)*.00013*w; float l=dot(al,vec3(.3,.5,.2)); al=mix(al,al*vec3(1.06,.86,.80),smoothstep(.35,.85,g1.r)*.45); al*=.80+.30*g2.b; al*=mix(1.0,.86+.14*smoothstep(.0,.3,po.g),w); al=mix(al,vec3(.075,.060,.052),smoothstep(.52,.80,g1.b*.55+g2.r*.45)*.45);
		m.g=.40+.26*g2.r+.10*po.b*w; spec=.42; back=al*vec3(.15,.035,.018); al*=.86; }
	else if(cl==4){ m.g=.06; spec=.9; al*=vec3(.62,.60,.58); vec3 r=reflect(-VIEW,NORMAL); em0=vec3(.75,.78,.85)*(pow(max(dot(r,normalize(vec3(.35,.55,.75))),0.0),240.0)*.9+pow(max(dot(r,normalize(vec3(-.5,.3,.8))),0.0),90.0)*.10); nd=0.0; }
	else if(cl==2||cl==5||cl==6){ // cheveux : mèches, reflet qui glisse
		float me=texture(bruit,vec2(UV.x*26.0,UV.y*3.0)).b; float l=dot(al,vec3(.33)); al=mix(vec3(l),al,.75)*(.42+.75*me)*(cl==2?1.25:.7); m.g=.52+.30*me; spec=.16; vec3 t=normalize(cross(NORMAL,vec3(1.0,.15,0.0))); float an=dot(t,normalize(VIEW+vec3(0.0,.8,.3))); em0=al*pow(1.0-an*an,14.0)*.35; nd=1.4; if(cl!=2) al=al*.6+vec3(.030,.020,.014); }
	else if(cl==1||cl==11){ // étoffe
		float w=smoothstep(.0008,.00025,px); h=trame(pu,cl==1?900.0:620.0,w)*.00020*w+g3.b*.00030*fin+(cl==11?g2.r*.0016*pg:g2.r*.0007*pg);
		if(civil){ float l=dot(al,vec3(.3,.5,.2)); al=mix(vec3(l),al,.42)*habit_t*vec3(.70,.66,.62)*(.60+.62*g1.r); if(camo){ float c1=texture(bruit,pc*1.5+.4).r; float c2=texture(bruit,pc*2.3+.7).r; float c3=texture(bruit,pc*3.7).r; vec3 c=vec3(.150,.140,.098); c=mix(c,vec3(.070,.080,.044),smoothstep(.49,.51,c1)); c=mix(c,vec3(.085,.058,.036),smoothstep(.55,.57,c2)); c=mix(c,vec3(.020,.020,.016),smoothstep(.61,.63,c3)); al=c*(.55+1.6*l)*(.75+.5*g2.b); }
			al=mix(al,vec3(.085,.068,.052),smoothstep(.75,.05,haut+(g1.b-.5)*.5)*.75); }
		else al*=.62+.70*g1.r;
		al*=mix(1.0,.80+.24*trame(pu,cl==1?900.0:620.0,1.0),w); al*=.86+.28*g3.b; m.g=.90; spec=.22; float fz=1.0-clamp(dot(NORMAL,VIEW),0.0,1.0); em0=al*pow(fz,3.0)*.06; }
	else if(cl==3){ float l=dot(al,vec3(.33)); al=mix(vec3(l),al,.35)*.55*(.7+.6*g2.b); al=mix(al,vec3(.080,.064,.048),smoothstep(.10,.0,haut+(g2.r-.5)*.10)*.8+.25*g2.r); h=(g3.g*.5+g2.b)*.0004*pg; m.g=.62+.25*g2.r; }
	else if(cl==7||cl==10){ // toile technique du soldat : gilet, casque, gants
		float w=smoothstep(.0014,.0004,px); h=trame(pu,420.0,w)*.00035*w+g2.r*.0010*fin; vec3 c=cl==10?vec3(.034,.032,.028):vec3(.118,.104,.074); if(cl==7 && haut>1.56){ float c1=texture(bruit,pc*1.5+.4).r; float c2=texture(bruit,pc*2.3+.7).r; c=mix(vec3(.140,.130,.090),vec3(.066,.074,.042),smoothstep(.49,.51,c1)); c=mix(c,vec3(.080,.055,.035),smoothstep(.55,.57,c2)); }
		al=c*(.55+.60*g1.r+.35*g2.b)*mix(1.0,.75+.30*trame(pu,420.0,1.0),w); al=mix(al,vec3(.080,.066,.050),smoothstep(.45,.8,g1.b)*.5); m.g=.90; spec=.25; }
	else if(cl==8){ // métal noir : usé aux arêtes, rayé
		float ry=texture(bruit,vec2(pu.x*3.0+pu.y*2.0,pu.y*90.0)).b; al=vec3(.030,.031,.033)*(.7+.7*g2.b); float us=smoothstep(.62,.78,g2.r*.5+g3.b*.5); al=mix(al,vec3(.16,.155,.15),us*.55); metal=.55; m.g=.36+.25*g2.b+.15*(ry-.5); h=g3.b*.00012*pg; }
	else if(cl==9){ al=vec3(.012,.010,.010); m.g=.05; spec=.95; metal=.3; }
	else if(cl==14){ // métal des Juges : martelé, rayé, encrassé dans les creux
		float ry=texture(bruit,vec2(pu.x*2.0+pu.y*1.3,pu.y*70.0+pu.x*20.0)).b; float ma=g2.r; h=(ma*.0016+g3.b*.00030+g3.r*.0004)*fin; float cr=smoothstep(.35,.78,g1.r*.5+g2.b*.35+(1.0-m.b)*.6); al*=mix(1.0,.30,cr*.85); al*=.80+.35*ma; m.g=clamp(m.g*.75+.10+.34*cr+(ry-.5)*.28*pg+(g3.b-.5)*.12,.14,.9); metal*=1.0-cr*.35; }
	else if(cl==15){ // cotte de mailles : anneaux imbriqués
		vec2 u=pu*vec2(118.0,104.0); u.x+=.5*mod(floor(u.y),2.0); vec2 f=fract(u)-.5; float w=smoothstep(.006,.0018,px); float r=length(f*vec2(1.0,1.15)); float an=smoothstep(.17,.05,abs(r-.34)); float an2=smoothstep(.17,.05,abs(length((f-vec2(.5*sign(f.x),.5*sign(f.y)))*vec2(1.0,1.15))-.34)); float mm=max(an,an2*.8); h=mm*.0016*w; al=mix(vec3(.050,.048,.050),mix(vec3(.006),vec3(.115,.108,.104),mm)*(.7+.6*g2.b),w); metal=.85*mix(1.0,mm,w*.7); m.g=.38+.25*g2.r; nd=.7; }
	else if(cl==12){ // pierre : grain, éclats, veines, poussière
		float ec=mix(1.0,smoothstep(.0,.16,g2.g+(g3.r-.5)*.10),smoothstep(.46,.62,g1.r)); h=(g2.r*.0048+ec*.0010)*pg+(g3.b*.0012+g3.r*.0010)*fin; al*=.45+.70*g2.b+.35*g3.r*pg; al=mix(al,al*vec3(1.25,1.10,.92),smoothstep(.5,.7,g1.r)); al*=mix(1.0,.55+.45*ec,pg); al=mix(al,vec3(.17,.155,.145),smoothstep(.35,.95,(INV_VIEW_MATRIX*vec4(NORMAL,0.0)).y)*smoothstep(.35,.65,g1.b)*.55); m.g=clamp(.72+.25*g3.b,0.0,1.0); spec=.35; }
	else if(cl==13){ // ivoire : craquelures fines, jaunissement
		float cq=1.0-smoothstep(.0,.050,texture(bruit,pu*5.0+(g2.rb-.5)*.03).g); h=(g3.b*.00012-cq*.0005)*pg; al*=mix(1.0,.42,cq*pg*.8); al=mix(al,al*vec3(.92,.74,.50),smoothstep(.40,.75,g1.r)*.75); al*=.82+.25*g2.b; m.g=.30+.28*g2.r+.3*cq; back=al*vec3(.12,.08,.05); }
	NORMAL_MAP=texture(tn,UV).rgb; NORMAL_MAP_DEPTH=nd; if(!FRONT_FACING) NORMAL=-NORMAL; float f=pow(1.0-clamp(abs(dot(NORMAL,VIEW)),0.0,1.0),3.0);
	{ vec3 dx=dFdx(VERTEX); vec3 dy=dFdy(VERTEX); vec3 r1=cross(dy,NORMAL); vec3 r2=cross(NORMAL,dx); float de=dot(dx,r1); vec3 gd=sign(de)*(dFdx(h)*r1+dFdy(h)*r2); NORMAL=normalize(abs(de)*NORMAL-gd+vec3(1e-9)); }
	METALLIC=metal; ROUGHNESS=m.g; SPECULAR=spec; AO=m.b; AO_LIGHT_AFFECT=.35; BACKLIGHT=back;
	vec3 em=lueur*m.r*energie*(3.2+1.2*sin(TIME*2.0+b.r*6.0));
	// envoûtement : veines rouges, yeux vides, peau grise
	if(envoute>0.001){ float v=smoothstep(.055,.0,abs(b.r-.5))*(.5+.5*sin(TIME*2.0+haut*5.0)); al=mix(al,vec3(dot(al,vec3(.33)))*vec3(.62,.50,.52),envoute*.75); em+=vec3(1.0,.06,.03)*envoute*(v*(cl==0||!civil?1.5:.35)+f*.5); if(cl==4) em+=vec3(1.0,.05,.02)*envoute*2.2; if(!civil) em=mix(em,vec3(1.0,.08,.03)*m.r*4.0,envoute); }
	{ float c=1.0-clamp(abs(dot(V0,VIEW)),0.0,1.0); em+=vec3(1.0,.44,.11)*juges*(civil?.8:.22)*(c*c*(.12+.54*smoothstep(3.0,30.0,dc))+.010)+vec3(.05,.055,.07)*f*(1.0-juges)*(civil?.35:1.0); }
	al=mix(al,vec3(.45,.40,.42)*dot(al,vec3(.6)),fige*.8); em+=vec3(.55,.5,.6)*f*fige;
	if(cendre>0.001){ float d=b.r*.75+b.b*.35-1.12*(1.0-cendre)+.12; if(d>0.12) discard; float e=smoothstep(-.12,.12,d); al=mix(al,vec3(.02),smoothstep(-.35,.0,d)); em+=vec3(1.0,.16,.04)*e*e*7.0; }
	ALBEDO=al; EMISSION=em+em0+vec3(1.0,.35,.25)*touche*(.12+f*1.4);
}
