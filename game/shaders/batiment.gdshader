shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Immeuble pré-fracturé : chaque morceau tombe à son heure.
uniform sampler2D fa : source_color, filter_linear_mipmap, repeat_enable; uniform sampler2D fn : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D fm : filter_linear_mipmap, repeat_enable; uniform sampler2D beton : source_color, filter_linear_mipmap, repeat_enable; uniform float nuit = 0.0;
instance uniform float chute = 0.0; instance uniform vec3 choc = vec3(0.0); instance uniform float graine = 0.0; instance uniform float haut_ = 30.0;
varying float kind; varying float br; varying vec3 wp; varying float pr;
mat3 rot(vec3 a,float t){ float s=sin(t),c=cos(t),o=1.0-c; return mat3(vec3(o*a.x*a.x+c,o*a.x*a.y+a.z*s,o*a.z*a.x-a.y*s),vec3(o*a.x*a.y-a.z*s,o*a.y*a.y+c,o*a.y*a.z+a.x*s),vec3(o*a.z*a.x+a.y*s,o*a.y*a.z-a.x*s,o*a.z*a.z+c)); }
void vertex(){ kind=COLOR.r; vec4 c=CUSTOM0; br=c.w; pr=0.0;
	if(chute>0.0){ float d=distance(c.xyz,choc); float dep=d*.035+c.w*.5+c.y*.012; float t=max(0.0,chute-dep); pr=smoothstep(0.0,.3,t); vec3 ex=normalize(c.xyz-choc*vec3(1.0,.6,1.0)+vec3(0.0,.5,0.0))*(5.0+9.0*c.w)*exp(-d*.045); float tas=(c.w*.9+fract(c.w*7.3)*.5)*min(haut_*.085,4.0)*(1.0-smoothstep(4.0,16.0,length(c.xz)))+.4; vec3 dp=ex*min(t,1.8)*.7+vec3(0.0,-.5*17.0*t*t,0.0); float yb=c.y+dp.y; float sol=step(yb,tas); dp.y=max(dp.y,tas-c.y); vec3 ax=normalize(vec3(c.w-.5,fract(c.w*5.7)-.5,fract(c.w*11.3)-.5)+.001); float an=t*(1.5+3.0*c.w)*(1.0-sol)+sol*(c.w*3.0+1.0)*step(.01,t); mat3 R=rot(ax,an); VERTEX=c.xyz+R*(VERTEX-c.xyz)+dp; NORMAL=R*NORMAL; }
	wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){ vec3 a; float ro=.85; vec3 em=vec3(0.0);
	if(kind<.25){ a=texture(fa,UV).rgb; vec3 m=texture(fm,UV).rgb; ro=clamp(m.r,.12,1.0); NORMAL_MAP=texture(fn,UV).rgb; float fe=m.g; vec2 id=floor(UV*vec2(11.0,11.0)); float h=fract(sin(dot(id+graine*17.0,vec2(12.98,78.23)))*43758.5); float al=step(.52,h); em=mix(vec3(1.0,.62,.30),vec3(.75,.85,1.0),step(.86,h))*fe*al*nuit*(1.0-pr)*1.7; a=mix(a,a*vec3(.45,.52,.58),fe*.4); METALLIC=fe*.25; a*=.84+.32*fract(graine*5.1); a=mix(a,vec3(.12),pr*.35); }
	else if(kind<.75){ a=texture(beton,wp.xz*.2+wp.y*.17).rgb*vec3(.72,.70,.68); }
	else { a=texture(beton,wp.xz*.16+wp.y*.13).rgb*vec3(.42,.41,.42); ro=.95; }
	ALBEDO=a; ROUGHNESS=ro; EMISSION=em; SPECULAR=.45; if(!FRONT_FACING) NORMAL=-NORMAL; }
