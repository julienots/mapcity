shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
// Feu de camp : un seul plan tourné vers la caméra, des langues qui montent et se déchirent.
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
varying float g;
void vertex(){ vec3 c=MODEL_MATRIX[3].xyz; vec3 v=CAMERA_POSITION_WORLD-c; v.y=0.0; v=normalize(v+vec3(.0001,0.0,0.0)); vec3 x=vec3(v.z,0.0,-v.x); g=fract(c.x*.37+c.z*.61)*7.0; vec3 p=c+x*VERTEX.x+vec3(0.0,VERTEX.y,0.0)+v*.25; POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.0); }
void fragment(){
	vec2 u=vec2(UV.x-.5,1.0-UV.y); float t=TIME*.9+g; float n=texture(bruit,vec2(u.x*.55+g,u.y*.38-t*.42)).r; float n2=texture(bruit,vec2(u.x*1.3-g,u.y*.8-t*.85)).b;
	u.x+=(n-.5)*.34*u.y+(n2-.5)*.10*u.y; float l=.36*pow(max(1.0-u.y,0.0),.75)*smoothstep(-.02,.13,u.y); float d=1.0-abs(u.x)/max(l,.001); float f=smoothstep(.0,.75,d)*smoothstep(1.0,.35,u.y+(1.0-n)*.55+(n2-.5)*.35);
	vec3 c=mix(vec3(.75,.05,.01),vec3(2.6,.55,.08),smoothstep(.08,.5,f)); c=mix(c,vec3(4.2,2.1,.75),smoothstep(.55,1.0,f*(1.15-u.y*.8))); ALBEDO=c*f; }
