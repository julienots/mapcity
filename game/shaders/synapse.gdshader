shader_type spatial;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
instance uniform float vie = 0.0; varying vec3 lp; varying vec3 ln;
vec4 tri(vec3 p,vec3 w){ return texture(bruit,p.zy)*w.x+texture(bruit,p.xz)*w.y+texture(bruit,p.xy)*w.z; }
void vertex(){ lp=VERTEX; ln=NORMAL; vec3 w=abs(NORMAL)/(abs(NORMAL.x)+abs(NORMAL.y)+abs(NORMAL.z)); vec3 q=VERTEX*.11+TIME*.02; float n=textureLod(bruit,q.zy,0.0).r*w.x+textureLod(bruit,q.xz,0.0).r*w.y+textureLod(bruit,q.xy,0.0).r*w.z; float b=pow(abs(sin(TIME*2.0)),8.0)*.07*vie; VERTEX*=1.0+(n-.5)*.40+b; }
void fragment(){ vec3 w=pow(abs(normalize(ln)),vec3(4.0)); w/=w.x+w.y+w.z; vec4 a=tri(lp*.09,w); vec4 b=tri(lp*.30+TIME*.008,w); float f=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),2.5); NORMAL=normalize(NORMAL+(b.rgb-.5)*1.2); float v=smoothstep(.040,.0,abs(a.r-.5))+.6*smoothstep(.05,.0,abs(b.r-.5)); float r=.28+.18*sin(TIME*1.8); ALBEDO=vec3(.028,.009,.011); ROUGHNESS=.25; SPECULAR=.7; EMISSION=vec3(1.0,.06,.025)*(v*(r+vie*1.7)+f*(.25*r+vie*.7)+vie*b.b*.10)+vec3(1.0,.62,.45)*vie*pow(v,2.0)*1.1; }
