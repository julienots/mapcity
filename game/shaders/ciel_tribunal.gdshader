shader_type sky;
// Le Tribunal : le vide, et une lumière blanche qui regarde.
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap; uniform float colere = 0.0; uniform vec3 axe = vec3(0.0,.62,-1.0);
vec3 etoiles(vec3 d){ vec2 u=vec2(atan(d.x,d.z)*.9549,asin(clamp(d.y,-1.0,1.0))*1.2); vec3 c=vec3(0.0); for(int k=0;k<2;k++){ vec2 g=u*(42.0+44.0*float(k)); vec2 i=floor(g); vec2 f=fract(g)-.5; float h=fract(sin(dot(i,vec2(12.98,78.23))+float(k))*43758.5); vec2 o=vec2(fract(h*13.7),fract(h*71.3))-.5; c+=smoothstep(.08,.0,length(f-o*.7))*step(.66,h)*mix(vec3(1.0,.86,.7),vec3(.8,.9,1.0),fract(h*7.0))*(h-.55)*2.4; } return c; }
void sky(){
	vec3 A=normalize(axe); vec3 d=EYEDIR; float r=acos(clamp(dot(d,A),-1.0,1.0)); vec3 X=normalize(cross(A,vec3(0.0,1.0,0.0))); vec3 Y=cross(X,A); vec2 p=vec2(dot(d,X),dot(d,Y)); float an=atan(p.y,p.x);
	vec2 u=vec2(atan(d.x,d.z)*.32,d.y*.6); float n=texture(bruit,u*1.2+TIME*.0006).r; float n2=texture(bruit,u*2.7-TIME*.0008).r; vec3 or=mix(vec3(1.0,.74,.42),vec3(1.0,.16,.06),colere);
	vec3 c=vec3(.006,.008,.014)+or*vec3(.55,.42,.36)*pow(n,3.8)*.30*(.4+n2)+vec3(.05,.09,.13)*pow(n2,4.0)*.7; if(!AT_CUBEMAP_PASS) c+=etoiles(d)*(1.0-n*.6);
	// l'œil de lumière : fente verticale cerclée d'or
	float av=step(0.0,dot(d,A)); float R=.17; vec2 q=p/R; float fe=length(vec2(q.x*2.6,q.y)); float iris=smoothstep(1.0,.86,length(q)); float fib=texture(bruit,vec2(an*.95,length(q)*.35-TIME*.01)).r; float t=smoothstep(.95,.45,fe);
	vec3 o=mix(or*(.15+fib*fib*1.3)*iris*(.4+length(q)*.9),vec3(3.2,2.9,2.5)*mix(vec3(1.0),vec3(1.0,.45,.35),colere),t); float an1=smoothstep(.045,.0,abs(length(q)-1.12))+.6*smoothstep(.03,.0,abs(length(q)-1.34)); float cr=pow(abs(sin(an*12.0)),40.0)*smoothstep(1.34,1.4,length(q))*smoothstep(1.95,1.5,length(q));
	float ray=pow(texture(bruit,vec2(an*.64+TIME*.004,.3)).r,2.5)*exp(-r*2.2)*.9;
	c=mix(c,o,max(iris,0.0)*av); c+=av*or*(an1*1.3+cr*1.1)+or*(exp(-r*4.0)*.50+ray*.45*av);
	if(AT_CUBEMAP_PASS) c=c*2.2+vec3(.10,.085,.07); COLOR=c;
}
