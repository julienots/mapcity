shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled, shadows_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap; varying float k;
void vertex(){ vec3 c=MODEL_MATRIX[3].xyz; float e=length(MODEL_MATRIX[0].xyz); vec3 v=CAMERA_POSITION_WORLD-c; vec3 q=normalize(v); v.y=0.0; v=normalize(v); vec3 up=normalize(vec3(0.0,1.0,0.0)-q*q.y*.75); vec3 x=vec3(v.z,0.0,-v.x); k=fract(c.x*.37+c.z*.61); vec3 p=c+x*VERTEX.x*e*(k>.5?1.0:-1.0)+up*VERTEX.y*e*(1.0-.25*q.y); POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.0); VERTEX=(inverse(MODEL_MATRIX)*vec4(p,1.0)).xyz; NORMAL=normalize((inverse(MODEL_MATRIX)*vec4(v*.6+vec3(0.0,.8,0.0),0.0)).xyz); }
void fragment(){ vec4 c=texture(tex,UV); ALPHA=c.a; ALPHA_SCISSOR_THRESHOLD=.42; ALBEDO=mix(vec3(dot(c.rgb,vec3(.3,.5,.2))),c.rgb,.22)*vec3(.70,.50,.43)*(.80+.35*k); ROUGHNESS=1.0; if(!FRONT_FACING) NORMAL=-NORMAL; }
