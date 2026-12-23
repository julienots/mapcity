shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap; instance uniform float t = 0.0;
void fragment(){ vec2 p=UV*2.0-1.0; float r=length(p); float a=atan(p.y,p.x)/6.2832; float n=texture(bruit,vec2(a*6.0,r*2.0-t)).b; float e=smoothstep(.05,0.0,abs(r-t))*(.7+n)+smoothstep(t-.22,t,r)*step(r,t)*.45*n; ALBEDO=mix(vec3(1.0,.62,.22)*2.6,vec3(4.0,3.4,2.6),smoothstep(.016,.0,abs(r-t))); ALPHA=clamp(e*smoothstep(1.0,.8,t),0.0,1.0); }
