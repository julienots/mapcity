shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
void vertex(){ float n=textureLod(bruit,UV*2.0+TIME*.35,0.0).r; VERTEX+=NORMAL*(n-.45)*.22; }
void fragment(){ float f=clamp(dot(NORMAL,VIEW),0.0,1.0); float n=texture(bruit,UV*2.0-TIME*.4).r; ALBEDO=mix(vec3(2.2,.22,.06),vec3(4.2,3.4,2.9),smoothstep(.35,.85,f+n*.35-.2)); }
