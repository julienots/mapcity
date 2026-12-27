shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap; uniform vec3 teinte : source_color = vec3(1.0); varying vec3 vc; varying float h;
void vertex(){ vc=COLOR.rgb; vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; h=fract(sin(dot(floor(MODEL_MATRIX[3].xz),vec2(12.98,78.23)))*43758.5); float k=COLOR.r*COLOR.r; VERTEX.x+=(sin(TIME*1.1+w.x*.12+w.z*.1)*.28+sin(TIME*2.7+w.x*.9+w.y)*.05)*k; VERTEX.z+=sin(TIME*.9+w.z*.14)*.18*k; }
void fragment(){ vec4 c=texture(tex,UV); vec2 q=UV*vec2(textureSize(tex,0)); vec2 a=dFdx(q); vec2 b=dFdy(q); float ni=max(0.0,.5*log2(max(dot(a,a),dot(b,b)))); vec3 gn=normalize(cross(dFdx(VERTEX),dFdy(VERTEX))); ALPHA=c.a*(1.0+min(ni,3.0)*.17)*smoothstep(.06,.26,abs(dot(gn,normalize(VERTEX)))); ALPHA_SCISSOR_THRESHOLD=.42; // les brindilles ne fondent pas au loin
	float l=dot(c.rgb,vec3(.3,.5,.2)); ALBEDO=mix(vec3(l),c.rgb,.45)*mix(vec3(1.0),mix(vec3(.92,.74,.60),vec3(.95,.60,.46),h),smoothstep(.02,.10,c.g-c.b*.9))*teinte*(.40+.55*vc.b); ROUGHNESS=.95; BACKLIGHT=vec3(.045,.028,.020)*vc.g; if(!FRONT_FACING) NORMAL=-NORMAL; }
