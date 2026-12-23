shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// Annonce au sol : la zone se remplit, puis ça tombe.
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap; instance uniform float t = 0.0; instance uniform vec4 teinte : source_color = vec4(1.0,.62,.2,1.0);
void fragment(){ vec2 p=UV*2.0-1.0; float r=length(p); float a=atan(p.y,p.x); float bd=smoothstep(.035,0.0,abs(r-.96))+.6*smoothstep(.012,0.0,abs(r-.88)); float gl=step(.80,r)*step(r,.88)*step(.55,fract(a*7.0/6.2832*2.0+TIME*.2)); float re=step(r,t)*(.18+.3*texture(bruit,p*.6+TIME*.05).b)+smoothstep(.05,0.0,abs(r-t))*.8; ALBEDO=teinte.rgb*2.2; ALPHA=clamp((bd+gl*.5+re)*step(r,1.0)*(.55+.45*t),0.0,1.0); }
