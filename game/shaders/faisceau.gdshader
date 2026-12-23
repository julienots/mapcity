shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 couleur : source_color = vec3(1.0,.6,.2);
void vertex(){ vec3 c=MODEL_MATRIX[3].xyz; vec3 v=CAMERA_POSITION_WORLD-c; v.y=0.0; v=normalize(v); float d=distance(CAMERA_POSITION_WORLD.xz,c.xz); vec3 p=c+vec3(v.z,0.0,-v.x)*VERTEX.x*length(MODEL_MATRIX[0].xyz)*(1.0+d*.0022)+vec3(0.0,VERTEX.y*length(MODEL_MATRIX[1].xyz),0.0); POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.0); }
void fragment(){ float x=abs(UV.x*2.0-1.0); float a=pow(1.0-x,3.0)*.55+smoothstep(.12,.0,x)*.9; a*=pow(UV.y,1.2)*(.8+.2*sin(TIME*2.0+UV.y*30.0)); ALBEDO=mix(couleur*1.8,vec3(2.4),smoothstep(.10,.0,x)*.6); ALPHA=clamp(a*.75,0.0,1.0); }
