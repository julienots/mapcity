shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
void vertex(){ vec3 c=MODEL_MATRIX[3].xyz; vec3 v=CAMERA_POSITION_WORLD-c; v.y=0.0; v=normalize(v); vec3 p=c+vec3(v.z,0.0,-v.x)*VERTEX.x+vec3(0.0,VERTEX.y,0.0); POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.0); }
void fragment(){ vec2 p=UV*2.0-1.0; float n=texture(bruit,vec2(UV.y*.9,TIME*.05)).r-.5; float n2=texture(bruit,vec2(UV.y*2.3,TIME*.09+.5)).b-.5; float x=abs(p.x+n*.5+n2*.16); float l=.16*(1.0-pow(abs(p.y),2.0)); float c=smoothstep(l,l*.3,x); float h=smoothstep(.62,.0,x)*(1.0-pow(abs(p.y),3.0)); float q=texture(bruit,vec2(p.x*.6,p.y*.4+TIME*.25)).r; ALBEDO=mix(vec3(1.0,.55,.2)*1.9,vec3(3.4,3.0,2.5),c); ALPHA=clamp(c+h*(.18+q*.5),0.0,1.0); }
