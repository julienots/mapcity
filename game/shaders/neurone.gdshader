shader_type spatial;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform vec4 lum[6]; uniform vec3 esprit;
varying vec3 wp; varying float ec; varying vec3 wn;
void vertex(){ wp=VERTEX; wn=NORMAL; VERTEX+=NORMAL*(textureLod(bruit,vec2(UV.x*2.0,UV.y*.5),0.0).r-.5)*.5; ec=0.0; for(int i=0;i<5;i++){ float d=distance(wp,lum[i].xyz); ec+=lum[i].w*exp(-d*.024); } }
vec4 tri(vec3 p,vec3 w){ return texture(bruit,p.zy)*w.x+texture(bruit,p.xz)*w.y+texture(bruit,p.xy)*w.z; }
void fragment(){
	float pr=length(VERTEX); if(pr<7.0){ float di=fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715)))); if(di>smoothstep(2.0,7.0,pr)) discard; }
	vec3 w=pow(abs(normalize(wn)),vec3(3.0)); w/=w.x+w.y+w.z; vec4 a=tri(wp*.055,w); vec4 b=tri(wp*.21,w); float f=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),3.0); NORMAL=normalize(NORMAL+(b.rgb-.5)*1.1+(a.rgb-.5)*.5);
	float v=smoothstep(.028,.0,abs(a.r-.5)); float v2=smoothstep(.05,.0,abs(b.r-.5))*smoothstep(.45,.6,a.b); float p=pow(max(0.0,sin(UV.y*1.7-TIME*2.4+a.b*3.0)),30.0); float e=min(ec,1.8); float dl=exp(-distance(wp,esprit)*.10);
	ALBEDO=mix(vec3(.040,.032,.038),vec3(.17,.12,.125),b.b*b.b*1.6); ROUGHNESS=mix(.22,.5,b.r); SPECULAR=.7;
	EMISSION=vec3(1.0,.060,.028)*((v+v2*.5)*(.10+e*.95+dl*.7)+f*(.02+e*.16)+p*e*.35)+vec3(1.0,.55,.38)*p*(v+.10)*e*1.6;
}
