shader_type sky;
// Ciel de la prison : vide rouge sombre, étoiles, trou noir et son disque.
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform vec3 axe = vec3(0.0,0.18,-1.0);
uniform vec3 teinte : source_color = vec3(1.0,.24,.08);
uniform float taille = 0.30;
uniform float force = 1.0;
vec3 etoiles(vec3 d){ vec2 u=vec2(atan(d.x,d.z)*.9549,asin(clamp(d.y,-1.0,1.0))*1.2); vec3 c=vec3(0.0); for(int k=0;k<2;k++){ vec2 g=u*(38.0+44.0*float(k)); vec2 i=floor(g); vec2 f=fract(g)-.5; float h=fract(sin(dot(i,vec2(12.98,78.23))+float(k))*43758.5); vec2 o=vec2(fract(h*13.7),fract(h*71.3))-.5; float s=smoothstep(.09,.0,length(f-o*.7))*step(.72,h); c+=s*mix(vec3(1.0,.72,.6),vec3(.85,.9,1.0),fract(h*7.0))*(h-.6)*2.6; } return c; }
void sky(){
	vec3 A=normalize(axe); vec3 d=EYEDIR; float ca=dot(d,A); float r=acos(clamp(ca,-1.0,1.0)); float R=taille;
	vec3 X=normalize(cross(A,vec3(0.18,1.0,0.0))); vec3 Y=cross(X,A);
	vec3 dl=normalize(d-A*(R*R*.55/max(r,.02))*step(R*.4,r)); 
	vec2 u=vec2(atan(dl.x,dl.z)*.32,dl.y*.6); float n=texture(bruit,u*1.4+TIME*.0008).r; float n2=texture(bruit,u*3.1-TIME*.001).r;
	vec3 c=vec3(.010,.006,.010)+teinte*vec3(.7,.35,.45)*pow(n,3.6)*.26*(.4+n2)+vec3(.10,.07,.12)*pow(n2,5.0)*.8;
	if(!AT_CUBEMAP_PASS) c+=etoiles(dl)*(1.0-n*.6);
	// disque vu presque par la tranche, relevé derrière l'horizon par la lentille
	vec2 p=vec2(dot(d,X),dot(d,Y))/R; float dev=step(0.0,ca);
	float rp=length(p); float an=atan(p.y,p.x);
	float rd=length(vec2(p.x,p.y*5.2)); float t1=texture(bruit,vec2(atan(p.y*5.2,p.x)*.955+TIME*.022/max(rd*.4,.5),rd*.42)).r; float dq=smoothstep(1.12,1.5,rd)*smoothstep(4.6,1.4,rd)*(.25+t1*1.6);
	float arc=smoothstep(.34,.0,abs(rp-1.30))*(.35+.9*texture(bruit,vec2(an*.64-TIME*.02,rp*.5)).r); float ph=smoothstep(.05,.0,abs(rp-1.06))*1.6;
	float dopp=1.0-.55*clamp(p.x*.35,-1.0,1.0);
	vec3 ch=mix(teinte*1.1,vec3(2.3,1.5,.9),clamp(1.45-rd*.5,0.0,1.0)); float trou=smoothstep(1.03,.97,rp);
	float avant=dq*step(p.y,.0+.02); float arr=dq*(1.0-trou);
	vec3 bh=mix(c,vec3(0.0),trou)+ch*(max(avant,arr)*.62+arc*.42*(1.0-trou))*dopp+vec3(1.9,1.3,.9)*ph*(1.0-trou*.5);
	c=mix(c,bh,dev); c+=teinte*exp(-r*2.6)*.09*dev;
	COLOR=c*force;
}
