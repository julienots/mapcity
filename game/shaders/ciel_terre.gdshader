shader_type sky;
// Ciel de la Terre : jour, nuit, nuages, étoiles, et la menace qui monte.
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform vec3 dir_soleil = vec3(0.3,.5,.2); uniform float jour = 1.0; uniform float couche = 0.0; uniform float menace = 0.0; uniform float couvert = .45;
void sky(){
	vec3 d=EYEDIR; float y=max(d.y,0.0); vec3 S=normalize(dir_soleil); float s=max(dot(d,S),0.0);
	vec3 zen=mix(vec3(.010,.013,.030),vec3(.085,.21,.46),jour); vec3 hor=mix(vec3(.030,.036,.060),vec3(.50,.61,.70),jour); hor=mix(hor,vec3(.95,.38,.14),couche*(.45+.55*pow(s,2.0))); zen=mix(zen,vec3(.16,.13,.26),couche*.6);
	vec3 c=mix(hor,zen,pow(clamp(y*1.25,0.0,1.0),.52)); c+=vec3(1.0,.72,.42)*(pow(s,6.0)*.16+pow(s,64.0)*.4)*(jour*.7+couche); 
	if(!AT_CUBEMAP_PASS){ c+=vec3(9.0,7.6,5.8)*smoothstep(.99935,.9996,s)*(jour*.8+couche)*step(0.0,d.y);
		if(jour<.6){ vec2 g=vec2(atan(d.x,d.z)*36.0,asin(d.y)*44.0); vec2 i=floor(g); vec2 f=fract(g)-.5; float h=fract(sin(dot(i,vec2(12.98,78.23)))*43758.5); c+=smoothstep(.10,.0,length(f-(vec2(fract(h*13.7),fract(h*71.3))-.5)*.7))*step(.70,h)*(h-.55)*2.4*(1.0-jour*1.7)*smoothstep(.02,.25,d.y); }
		vec3 L=-S; float lu=dot(d,L); if(lu>.99){ vec3 X=normalize(cross(L,vec3(0.0,1.0,0.0))); vec2 p=vec2(dot(d,X),dot(d,cross(X,L)))/.030; float r=length(p); float cr=texture(bruit,p*.22+.3).r; c=mix(c,vec3(.95,.90,.84)*(.55+.6*cr)*(1.0-jour*.75)+c*.4,smoothstep(1.0,.94,r)); } c+=vec3(.5,.55,.7)*pow(max(lu,0.0),90.0)*.10*(1.0-jour); }
	if(d.y>.015){ vec2 u=d.xz/(d.y+.10)*.22; float t=TIME*.0022; float n=texture(bruit,u*.55+t).r*.6+texture(bruit,u*1.35-t*.6).r*.28+texture(bruit,u*3.6+t).b*.14; float k=smoothstep(1.0-couvert*.92,1.32-couvert*.7,n+.22); float om=texture(bruit,(u+S.xz*.05)*.55+t).r; vec3 cl=mix(vec3(.05,.055,.08),mix(vec3(.60,.63,.68),vec3(1.05,1.0,.95),clamp((n-om)*2.2+.55,0.0,1.0)),max(jour,.0)); cl=mix(cl,vec3(1.0,.46,.24)*(.55+.6*pow(s,2.0)),couche*.75); cl=mix(cl,vec3(.42,.03,.02),menace*.7); c=mix(c,cl,k*smoothstep(.015,.16,d.y)*.90);
		if(menace>.0){ float e=texture(bruit,u*.8+vec2(TIME*.006,0.0)).g; e+=(texture(bruit,u*3.1).b-.5)*.07; float q=min(1.0,menace*1.7)*smoothstep(.02,.3,d.y); c=mix(c,vec3(.16,.008,.010),smoothstep(.11,.02,e)*q*.92); c+=vec3(1.0,.11,.035)*(smoothstep(.055,.0,e)*1.15+pow(smoothstep(.022,.0,e),2.0)*1.4)*q*(.75+.25*sin(TIME*1.7+e*30.0)); } }
	else c=mix(c,hor*.8,1.0);
	c=mix(c,c*vec3(.85,.32,.28)+vec3(.10,.008,.004),menace*.65); COLOR=c;
}
