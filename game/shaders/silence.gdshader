shader_type spatial;
render_mode cull_back, shadows_disabled, blend_mix;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
void vertex(){ float n=textureLod(bruit,UV*vec2(2.0,1.0)+vec2(TIME*.10,-TIME*.25),0.0).r; float p=textureLod(bruit,UV*vec2(5.0,2.0)+vec2(0.0,-TIME*.4),0.0).b; VERTEX+=NORMAL*((n-.45)*1.3+pow(p,5.0)*1.8); }
void fragment(){ float f=clamp(dot(NORMAL,VIEW),0.0,1.0); float n=texture(bruit,UV*vec2(3.0,2.0)-TIME*.2).r; ALBEDO=vec3(.002,.001,.003); ROUGHNESS=.6; SPECULAR=.1; EMISSION=vec3(.55,.60,.75)*pow(1.0-f,5.0)*.55+vec3(.75,.8,1.0)*smoothstep(.035,.0,abs(n-.52))*.35; ALPHA=smoothstep(.02,.42,f+n*.25); }
