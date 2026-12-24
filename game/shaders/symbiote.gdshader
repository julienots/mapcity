shader_type spatial;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
void vertex(){ float a=textureLod(bruit,UV*vec2(2.0,1.0)+TIME*.06,0.0).r; float b=textureLod(bruit,UV*vec2(5.0,3.0)-TIME*.10,0.0).b; VERTEX+=NORMAL*((a-.5)*.9+pow(b,4.0)*1.2)*smoothstep(.0,.15,UV.y)*smoothstep(1.0,.85,UV.y); }
void fragment(){ float n=texture(bruit,UV*vec2(4.0,2.0)+vec2(TIME*.03,-TIME*.05)).r; float f=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),3.0); ALBEDO=vec3(.004,.003,.005); ROUGHNESS=mix(.12,.5,f); METALLIC=0.0; SPECULAR=.45*(1.0-f); EMISSION=vec3(1.0,.05,.04)*(smoothstep(.045,.0,abs(n-.5))*1.7)+vec3(.34,.004,.010)*f; }
