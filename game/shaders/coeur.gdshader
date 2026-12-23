shader_type spatial;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap; varying vec3 p;
void vertex(){ p=VERTEX; float b=pow(max(0.0,sin(TIME*3.4-VERTEX.y*.8)),6.0); VERTEX+=NORMAL*b*.05; }
void fragment(){ vec3 q=p*.55; float n=texture(bruit,q.xy+q.z*.5).r; float v=smoothstep(.05,.0,abs(texture(bruit,q.zy*1.3+q.x*.4).r-.5)); float b=.6+.6*pow(max(0.0,sin(TIME*3.4-p.y*.8)),6.0); float f=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),3.0);
	ALBEDO=mix(vec3(.05,.01,.012),vec3(.22,.015,.012),n); ROUGHNESS=.22; METALLIC=.15; SPECULAR=.7; EMISSION=vec3(1.0,.07,.03)*(v*3.4*b+f*1.1+.10)+vec3(1.0,.5,.3)*pow(v,4.0)*b*2.0; }
