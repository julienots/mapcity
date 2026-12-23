shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
void fragment(){ vec2 p=UV*2.0-1.0; float r=length(p); float a=atan(p.y,p.x)/6.2832; float n=texture(bruit,vec2(a*3.0,r*.5+TIME*.12)).r; float c=smoothstep(.92,.2,r+n*.25); ALBEDO=mix(vec3(1.0,.35,.15)*2.0,vec3(3.2,3.0,2.8),c); ALPHA=clamp(c+smoothstep(.95,.6,r)*n*.7,0.0,1.0)*step(r,1.0); }
