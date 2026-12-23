shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 couleur : source_color; uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
instance uniform float t = 0.0; instance uniform vec4 teinte : source_color = vec4(1.0,.1,.04,1.0);
void fragment(){ vec2 p=UV*2.0-1.0; float r=length(p); float a=atan(p.y,p.x)/6.2832; float n=texture(bruit,vec2(a*3.0,r*.6-t)).r; float R=t*.92; float w=.05+.10*(1.0-t);
	float e=smoothstep(w,0.0,abs(r-R)-.02*n)*(.4+n*1.3)+.35*smoothstep(R,R-.45,r)*step(r,R)*pow(r/max(R,.01),3.0)*n; ALBEDO=mix(teinte.rgb,vec3(1.0),smoothstep(.02,0.0,abs(r-R))*.6)*3.0; ALPHA=clamp(e*(1.0-t)*(1.0-t)*1.8,0.0,1.0)*step(r,1.0); }
