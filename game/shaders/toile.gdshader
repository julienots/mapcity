shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Toile de tente : trame serrée, coutures, coulures de boue et de suie, lumière qui traverse un peu.
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform vec3 teinte : source_color = vec3(.30,.31,.24);
varying vec3 pl;
void vertex(){ pl=VERTEX; VERTEX.x+=sin(TIME*1.6+VERTEX.z*1.3+MODEL_MATRIX[3].x)*.018*UV.y*(1.0-UV.y)*4.0; }
void fragment(){ vec4 a=texture(bruit,UV*vec2(1.3,.7)); vec4 b=texture(bruit,vec2(UV.x*5.0,UV.y*.35)); float tr=mix(1.0,.86+.14*sin(UV.x*1500.0)*sin(UV.y*760.0),smoothstep(9.0,3.0,length(VERTEX))); float co=smoothstep(.012,.004,abs(fract(UV.x*3.0)-.5)/3.0);
	vec3 c=teinte*(.45+.75*a.r)*tr*(1.0-.35*co); c=mix(c,vec3(.050,.042,.036),smoothstep(.50,1.0,UV.y+(a.b-.5)*.5)*.85); c*=1.0-.45*smoothstep(.45,.75,b.r)*(1.0-UV.y*.5);
	float h=a.b*.03+b.b*.02+co*.006; vec3 dx=dFdx(VERTEX); vec3 dy=dFdy(VERTEX); vec3 r1=cross(dy,NORMAL); vec3 r2=cross(NORMAL,dx); float de=dot(dx,r1); vec3 g=sign(de)*(dFdx(h)*r1+dFdy(h)*r2); NORMAL=normalize(abs(de)*NORMAL-g);
	if(!FRONT_FACING) c*=.35; ALBEDO=c; ROUGHNESS=.95; SPECULAR=.15; BACKLIGHT=teinte*.12; }
