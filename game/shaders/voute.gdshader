shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled, fog_disabled;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform vec4 lum[6]; uniform vec3 esprit; varying vec3 wp; varying vec3 lp;
void vertex(){ lp=VERTEX; wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){ vec2 u=vec2(atan(lp.x,lp.z)*1.2,lp.y*2.2); float n=texture(bruit,u*.8,1.0).r*.74+texture(bruit,u*2.1,1.5).r*.26; float m=texture(bruit,u*1.7+.2,1.5).b; float e=0.0; for(int i=0;i<5;i++) e+=lum[i].w*exp(-distance(wp,lum[i].xyz)*.015); float v=smoothstep(.022,.0,abs(n-.5))+.25*smoothstep(.03,.0,abs(m-.5)); float d=exp(-distance(wp,esprit)*.03); ALBEDO=mix(vec3(.010,.008,.012),vec3(.040,.018,.022),m*m*1.5)+vec3(.85,.055,.03)*v*(.035+e*.55+d*.25)+vec3(.12,.008,.006)*e*(n*.8+.1); }
