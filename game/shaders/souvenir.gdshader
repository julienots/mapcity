shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform vec3 couleur : source_color = vec3(1.0,.1,.04); uniform float force = 1.0; uniform float astre = 0.0; varying vec3 op; varying vec3 lp;
void vertex(){ op=normalize(VERTEX); lp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; VERTEX+=NORMAL*(textureLod(bruit,VERTEX.xy*.6+TIME*.15,0.0).r-.5)*.10*(2.0-force); }
void fragment(){ float f=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),1.8); float n=texture(bruit,lp.xy*.09+vec2(lp.z*.05,-TIME*.05)).r; float g=texture(bruit,lp.xy*.45+vec2(0.0,-TIME*.12)).b; float d=smoothstep(1.0-force*1.15,1.12-force*1.15+.12,n*.8+.1); float r=mix(.7+.3*sin(lp.y*9.0-TIME*3.0),1.0,astre); if(astre>.5){ vec2 q=vec2(atan(op.x,op.z)*.5,op.y*.8); float c=texture(bruit,q*.9+.3).r*.55+texture(bruit,q*2.3).r*.28+texture(bruit,q*5.1).r*.17; float te=smoothstep(.50,.54,c); g=mix(.55,.85,te)+.1*texture(bruit,q*4.0+TIME*.01).b; f=f*1.2+.10+te*.18; } ALBEDO=(couleur*(f*1.25+.05+smoothstep(.62,.8,g)*.55)+vec3(1.0,.8,.7)*pow(f,5.0)*.8)*r; ALPHA=clamp(d*force,0.0,1.0); }
