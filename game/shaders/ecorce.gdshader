shader_type spatial;
uniform sampler2D ta : source_color, filter_linear_mipmap, repeat_enable; uniform vec3 teinte : source_color = vec3(.30,.23,.17); varying float o;
void vertex(){ o=COLOR.b; vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; float k=COLOR.r*COLOR.r; VERTEX.x+=sin(TIME*1.1+w.x*.12+w.z*.1)*.28*k; VERTEX.z+=sin(TIME*.9+w.z*.14)*.18*k; }
void fragment(){ vec3 c=texture(ta,UV*vec2(2.0,1.0)).rgb; ALBEDO=teinte*vec3(.62,.60,.64)*(.35+1.5*c.g)*(.4+.6*o); ROUGHNESS=.95; }
