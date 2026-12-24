shader_type spatial;
render_mode cull_disabled;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
void fragment(){ float n=texture(bruit,UV*vec2(1.0,2.0)-vec2(0.0,TIME)).r; float f=pow(1.0-abs(dot(NORMAL,VIEW)),3.0); ALBEDO=vec3(.004); ROUGHNESS=.12; METALLIC=0.0; SPECULAR=.45*(1.0-f); EMISSION=vec3(1.0,.06,.03)*(smoothstep(.06,.0,abs(n-.5))*1.6)+vec3(.36,.005,.010)*f; }
