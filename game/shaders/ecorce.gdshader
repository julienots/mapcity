shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D ta : source_color, filter_linear_mipmap, repeat_enable; uniform sampler2D tn : hint_normal, filter_linear_mipmap, repeat_enable; uniform float nk = 1.0; uniform vec3 teinte : source_color = vec3(.30,.23,.17); varying float o;
void vertex(){ o=COLOR.b; vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; float k=COLOR.r*COLOR.r; VERTEX.x+=sin(TIME*1.1+w.x*.12+w.z*.1)*.28*k; VERTEX.z+=sin(TIME*.9+w.z*.14)*.18*k; }
void fragment(){ vec3 c=texture(ta,UV).rgb; float l=dot(c,vec3(.3,.5,.2)); ALBEDO=mix(vec3(l),c,.35)*vec3(.80,.74,.72)*(.45+.55*o); if(nk>.5){ NORMAL_MAP=texture(tn,UV).rgb; NORMAL_MAP_DEPTH=1.5; } ROUGHNESS=.86-.25*l; SPECULAR=.35; }
