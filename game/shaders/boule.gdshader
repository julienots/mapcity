shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_never, shadows_disabled;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap; instance uniform float t = 0.0; instance uniform vec4 teinte : source_color = vec4(1.0,.12,.05,1.0);
void vertex(){ VERTEX*=1.0+.25*(textureLod(bruit,UV*2.0+t*.3,0.0).r-.5); }
void fragment(){ float f=1.0-clamp(dot(NORMAL,VIEW),0.0,1.0); float n=texture(bruit,UV*vec2(3.0,2.0)+vec2(t*.4,-t*.7)).r; float d=smoothstep(t*1.15-.25,t*1.15+.02,n); float ch=clamp((1.0-t*1.3)*(n*1.9-.25)*(1.0-f*.7),0.0,1.0); ALBEDO=mix(teinte.rgb*(.55+1.5*n),mix(teinte.rgb*2.6,vec3(3.4,2.3,1.25),ch),smoothstep(.15,.75,ch+.25)); ALBEDO*=mix(1.0,.18,smoothstep(.35,1.0,t)*(1.0-n)); ALPHA=clamp(d*(.25+pow(f,2.0)*1.2+(1.0-t)*.5)*(1.0-t*t),0.0,1.0); }
