shader_type spatial;
render_mode cull_disabled;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap; uniform float fissure = 0.0; uniform float proche = 0.0; varying vec3 p;
void vertex(){ p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){ if(length(VERTEX)<proche) discard; vec3 q=p*.42; vec4 a=texture(bruit,q.xy+q.z*.3); vec4 b=texture(bruit,q.zy*1.2+q.x*.35); float e=min(a.g,b.g); float cr=smoothstep(.10*fissure+.001,.0,e)*step(.001,fissure); float av=smoothstep(1.05-fissure*1.3,1.0-fissure*1.3+.25,1.0-abs(p.y-1.5)*.45+a.r*.2);
	ALBEDO=mix(vec3(.012,.010,.014),vec3(.045,.038,.045),b.b); ROUGHNESS=.12+.35*a.b; SPECULAR=.8; EMISSION=vec3(1.0,.09,.03)*cr*av*(5.0+3.0*sin(TIME*9.0))+vec3(1.0,.05,.02)*pow(1.0-abs(dot(NORMAL,VIEW)),3.0)*fissure*.6; }
