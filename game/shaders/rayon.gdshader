shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap; instance uniform vec4 teinte : source_color = vec4(1.0,.12,.05,1.0); instance uniform float force = 1.0;
void vertex(){ float n=textureLod(bruit,vec2(UV.x,UV.y*2.0-TIME*3.0),0.0).b; VERTEX.xz*=.8+.5*n; }
void fragment(){ float f=clamp(abs(dot(NORMAL,VIEW)),0.0,1.0); float n=texture(bruit,vec2(UV.x*1.0,UV.y*3.0-TIME*4.0)).b; float c=pow(f,5.0); ALBEDO=mix(teinte.rgb*3.0,vec3(4.0,3.6,3.3),c); ALPHA=clamp((pow(f,1.6)*(.35+n*.8)+c)*force,0.0,1.0); }
