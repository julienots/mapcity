shader_type spatial;
render_mode blend_mix, depth_draw_never;
// Incrustations d'or du sol du Tribunal, et leurs fissures.
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap; uniform float force = .4; uniform float fend = 0.0; varying vec3 lp;
float l(float x,float e){ return smoothstep(e,e*.35,abs(x)); }
void vertex(){ lp=VERTEX; }
void fragment(){ float r=length(lp.xz); float a=atan(lp.z,lp.x); float n=texture(bruit,lp.xz*.05).r; float m=0.0; m=max(m,l(r-5.0,.12)); m=max(m,l(r-5.6,.05)); m=max(m,l(r-13.0,.10)); m=max(m,l(r-21.5,.16)); m=max(m,l(r-22.3,.05)); m=max(m,l(r-31.0,.12));
	float k5=mod(a+1.5708+.62832,1.25664)-.62832; m=max(m,l(k5*r,.07)*step(5.6,r)*step(r,21.5)); float k40=mod(a,.15708)-.07854; m=max(m,l(k40*r,.05)*step(21.5,r)*step(r,22.3)); float k20=mod(a,.31416)-.15708; m=max(m,l(length(vec2(k20*r,r-17.2))-.75,.045)); m=max(m,l(abs(k20*r)+abs(r-9.3)*.6-.8,.05)*step(5.6,r)); m=max(m,l(length(lp.xz-vec2(0.0))-2.2-.5*cos(a*5.0),.07));
	float u=smoothstep(.30,.52,n+.12); float f=smoothstep(.030*fend,.0,abs(texture(bruit,lp.xz*.022).r-.5))*fend; ALBEDO=mix(vec3(.60,.41,.17),vec3(.02,.01,.01),clamp(f,0.0,1.0)); METALLIC=1.0-f; ROUGHNESS=.32; EMISSION=vec3(1.0,.66,.30)*m*force*(.6+.4*sin(r*.6-TIME*1.6))+vec3(1.0,.10,.03)*f*2.4; ALPHA=clamp(max(m*u,f),0.0,1.0); }
