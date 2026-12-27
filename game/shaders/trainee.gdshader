shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
void fragment(){ float n=texture(bruit,vec2(UV.x*.8,UV.y*.5)).b; float b=pow(1.0-UV.y,2.6); float l=smoothstep(.10,.0,UV.y); ALBEDO=mix(vec3(1.0,.09,.04)*1.8,vec3(3.4,2.2,1.7),l*UV.x); ALPHA=clamp((b*(.25+n*.65)+l*.8)*UV.x*UV.x*.85*COLOR.a,0.0,1.0); }
