shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap; uniform vec3 teinte : source_color = vec3(1.0); varying vec3 vc;
void vertex(){ vc=COLOR.rgb; vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; float k=COLOR.r*COLOR.r; VERTEX.x+=(sin(TIME*1.1+w.x*.12+w.z*.1)*.28+sin(TIME*2.7+w.x*.9+w.y)*.05)*k; VERTEX.z+=sin(TIME*.9+w.z*.14)*.18*k; }
void fragment(){ vec4 c=texture(tex,UV); ALPHA=c.a; ALPHA_SCISSOR_THRESHOLD=.56; ALBEDO=mix(vec3(dot(c.rgb,vec3(.3,.5,.2))),c.rgb,.22)*mix(vec3(.58,.52,.50),vec3(.95,.46,.32),smoothstep(.35,.95,vc.b))*teinte*(.42+.75*vc.b)*(.72+.4*vc.g); ROUGHNESS=.9; BACKLIGHT=vec3(.075,.040,.028)*vc.g; if(!FRONT_FACING) NORMAL=-NORMAL; }
