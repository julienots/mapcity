shader_type sky;
// Ciel de la Terre : le soleil s'est éclipsé quand l'Umna est revenu. Nuages de cendre, étoiles en plein jour, et la menace qui monte.
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform vec3 dir_soleil = vec3(0.3,.5,.2); uniform float jour = 1.0; uniform float couche = 0.0; uniform float menace = 0.0; uniform float couvert = .45;
void sky(){
	vec3 d=EYEDIR; float y=max(d.y,0.0); vec3 S=normalize(dir_soleil); float s=max(dot(d,S),0.0);
	vec3 zen=mix(vec3(.010,.013,.030),vec3(.022,.026,.040),jour); vec3 hor=mix(vec3(.020,.025,.044),vec3(.064,.060,.068),jour); hor=mix(hor,vec3(.50,.10,.035),couche*(.45+.55*pow(s,2.0))); zen=mix(zen,vec3(.060,.030,.050),couche*.6);
	vec3 c=mix(hor,zen,pow(clamp(y*1.25,0.0,1.0),.52)); c+=vec3(1.0,.20,.08)*(pow(s,8.0)*.09+pow(s,90.0)*.30)*(jour*.7+couche); 
	if(!AT_CUBEMAP_PASS){ if(s>.9){ vec3 X=normalize(cross(S,vec3(0.0,1.0,0.0))); vec2 p=vec2(dot(d,X),dot(d,cross(X,S)))/.062; float r=length(p); float an=atan(p.y,p.x); float fl=texture(bruit,vec2(an*.955,r*.05-TIME*.006)).r; float vu=clamp(jour*.9+couche,0.0,1.0)*smoothstep(-.02,.03,d.y); float de=smoothstep(.985,1.01,r); c=mix(c*vec3(.02),c,mix(1.0,de,vu)); c+=vu*de*(vec3(2.6,1.55,1.1)*exp(-(r-1.0)*22.0)+vec3(1.5,.30,.10)*exp(-(r-1.0)*(2.2+3.2*fl))*(.25+fl*fl*1.9)); }
		{ vec2 g=vec2(atan(d.x,d.z)*36.0,asin(d.y)*44.0); vec2 i=floor(g); vec2 f=fract(g)-.5; float h=fract(sin(dot(i,vec2(12.98,78.23)))*43758.5); c+=smoothstep(.10,.0,length(f-(vec2(fract(h*13.7),fract(h*71.3))-.5)*.7))*step(.70,h)*(h-.55)*2.4*(1.0-jour*.72)*smoothstep(.02,.25,d.y)*step(s,.9955); }
		vec3 L=-S; float lu=dot(d,L); if(lu>.99){ vec3 X=normalize(cross(L,vec3(0.0,1.0,0.0))); vec2 p=vec2(dot(d,X),dot(d,cross(X,L)))/.030; float r=length(p); float cr=texture(bruit,p*.22+.3).r; c=mix(c,vec3(.95,.90,.84)*(.55+.6*cr)*(1.0-jour*.75)+c*.4,smoothstep(1.0,.94,r)); } c+=vec3(.5,.55,.7)*pow(max(lu,0.0),90.0)*.10*(1.0-jour); }
	if(d.y>.015){ vec2 u=d.xz/(d.y+.10)*.22; float t=TIME*.0022; float n=texture(bruit,u*.55+t).r*.6+texture(bruit,u*1.35-t*.6).r*.28+texture(bruit,u*3.6+t).b*.14; float k=smoothstep(1.0-(.30+couvert*.62),1.32-(.22+couvert*.48),n+.22); float om=texture(bruit,(u+S.xz*.05)*.55+t).r; vec3 cl=mix(vec3(.028,.030,.042),mix(vec3(.050,.050,.060),vec3(.200,.185,.190),clamp((n-om)*2.2+.55,0.0,1.0)),max(jour,.0)); cl=mix(cl,vec3(.42,.075,.030)*(.35+.9*pow(s,3.0)),couche*.7); cl+=vec3(.55,.10,.035)*pow(s,14.0)*jour*(.3+om); cl=mix(cl,vec3(.42,.03,.02),menace*.7); k*=1.0-.86*smoothstep(.965,.995,s); c=mix(c,cl,k*smoothstep(.015,.16,d.y)*.92);
		if(menace>.0){ float e=texture(bruit,u*.8+vec2(TIME*.006,0.0)).g; e+=(texture(bruit,u*3.1).b-.5)*.07; float q=min(1.0,menace*1.7)*smoothstep(.02,.3,d.y); c=mix(c,vec3(.16,.008,.010),smoothstep(.11,.02,e)*q*.92); c+=vec3(1.0,.11,.035)*(smoothstep(.055,.0,e)*1.15+pow(smoothstep(.022,.0,e),2.0)*1.4)*q*(.75+.25*sin(TIME*1.7+e*30.0)); } }
	else c=mix(c,hor*.8,smoothstep(.0,-.22,d.y));
	c=mix(c,c*vec3(.85,.32,.28)+vec3(.10,.008,.004),menace*.65); COLOR=c;
}
