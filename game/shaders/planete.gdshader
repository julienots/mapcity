shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap; uniform vec3 soleil = vec3(-.6,.5,.45); uniform float fend = 0.0; uniform float emprise = 0.0; varying vec3 op; varying vec3 wn;
void vertex(){ op=normalize(VERTEX); wn=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz); }
vec4 tri(vec3 p,vec3 w){ return texture(bruit,p.zy)*w.x+texture(bruit,p.xz+.37)*w.y+texture(bruit,p.xy+.71)*w.z; }
void fragment(){
	vec3 w=pow(abs(op),vec3(3.0)); w/=w.x+w.y+w.z; float c=tri(op*.42,w).r*.56+tri(op*1.1,w).r*.28+tri(op*3.1,w).r*.16; float te=smoothstep(.505,.525,c); float dt=tri(op*2.3,w).b; float nj=dot(wn,normalize(soleil)); float jour=smoothstep(-.12,.30,nj);
	vec3 V=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.0)).xyz); float f=1.0-clamp(dot(wn,V),0.0,1.0); vec3 H=normalize(V+normalize(soleil));
	vec3 oc=mix(vec3(.004,.020,.045),vec3(.012,.07,.10),smoothstep(.40,.51,c)); float sp=pow(max(dot(wn,H),0.0),70.0)*(1.0-te)*.7; vec3 tr=mix(vec3(.035,.055,.022),vec3(.16,.115,.065),smoothstep(.42,.60,dt)); tr=mix(tr,vec3(.55,.58,.60),smoothstep(.72,.84,abs(op.y)+dt*.15)); vec3 s=mix(oc,tr,te);
	float nu=smoothstep(.50,.74,tri(op*.9+vec3(TIME*.0010,0.0,0.0),w).r*.6+tri(op*2.6-vec3(TIME*.0014),w).r*.4); s=mix(s,vec3(.62,.64,.66),nu*.85);
	vec3 col=s*(jour*1.9+.012)+vec3(1.0,.9,.75)*sp*jour; float vi=smoothstep(.62,.80,tri(op*8.0,w).b)*te*(1.0-jour)*(1.0-nu); col+=vec3(1.0,.62,.28)*vi*.9;
	col+=mix(vec3(.16,.42,.72),vec3(.75,.05,.02),emprise)*pow(f,3.0)*(.10+jour*1.1);
	float cr=abs(tri(op*.75+.2,w).r-.5); float cr2=abs(tri(op*1.5+.6,w).r-.5); float la=smoothstep(.060*fend,.0,cr)+.7*smoothstep(.030*fend,.0,cr2); col=mix(col,vec3(0.02,.004,.003),clamp(fend*.6,0.0,.75)); col+=(vec3(1.0,.085,.012)*la*1.5+vec3(1.0,.42,.10)*pow(clamp(la,0.0,1.0),5.0)*1.25)*min(1.0,fend*2.0);
	float ve=smoothstep(.020,.0,abs(tri(op*1.3,w).r-.5)); float on=.55+.45*sin(op.y*7.0-TIME*1.2); col+=vec3(1.0,.07,.03)*(ve*1.6*on+pow(f,3.5)*.7)*emprise; col*=mix(vec3(1.0),vec3(1.0,.72,.70),emprise);
	col=mix(mix(vec3(dot(col,vec3(.3,.5,.2))),col,.30)*vec3(.30,.25,.27)*(1.0-.75*pow(f,2.0))+vec3(.42,.035,.012)*pow(f,4.5)*(.15+jour*.8),col,clamp(max(fend,emprise)*2.0,0.0,1.0)); // la Terre sous l'éclipse
	ALBEDO=col;
}
