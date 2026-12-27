shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, blend_premul_alpha;
// Passe de profondeur : ombres de contact (tout touche le sol pour de vrai) et nappe de brume qui suit le relief.
uniform highp sampler2D prof : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
#include "commun.gdshaderinc"
uniform float relief = 0.0; // 1 : sol lu dans la carte de hauteur, 0 : dalle à y=0
uniform int taps = 6; uniform float occ = 1.0; uniform float rayon = .55;
uniform vec3 brume : source_color = vec3(.2); uniform float nappe = .5; uniform float haut_nappe = 1.5; uniform vec3 vers_astre = vec3(0.0,1.0,0.0); uniform vec3 halo : source_color = vec3(1.0,.35,.2); uniform float halo_f = .5;
varying mat4 iv;
void vertex(){ POSITION=vec4(VERTEX.xy,1.0,1.0); iv=INV_VIEW_MATRIX; }
vec3 vue(vec2 u,mat4 ip){ float z=textureLod(prof,u,0.0).r; vec4 p=ip*vec4(u*2.0-1.0,z,1.0); return p.xyz/p.w; }
void fragment(){
	float z=textureLod(prof,SCREEN_UV,0.0).r; vec3 dirv=(INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.0-1.0,.5,1.0)).xyz; dirv/=-dirv.z; bool ciel=z<=.0000001;
	vec3 P=ciel?dirv*400.0:vue(SCREEN_UV,INV_PROJECTION_MATRIX); float d=-P.z; float g=fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
	float ao=0.0;
	if(!ciel && d<70.0){
		vec2 px=1.0/VIEWPORT_SIZE; vec3 dx1=vue(SCREEN_UV+vec2(px.x,0.0),INV_PROJECTION_MATRIX)-P; vec3 dx2=P-vue(SCREEN_UV-vec2(px.x,0.0),INV_PROJECTION_MATRIX); vec3 dy1=vue(SCREEN_UV+vec2(0.0,px.y),INV_PROJECTION_MATRIX)-P; vec3 dy2=P-vue(SCREEN_UV-vec2(0.0,px.y),INV_PROJECTION_MATRIX);
		vec3 N=normalize(cross(abs(dx1.z)<abs(dx2.z)?dx1:dx2,abs(dy1.z)<abs(dy2.z)?dy1:dy2)); if(dot(N,P)>0.0) N=-N;
		float R=rayon*(1.0+d*.035); float e=clamp(R*PROJECTION_MATRIX[1][1]/d*.5,4.0*px.y,.22); float asp=VIEWPORT_SIZE.y/VIEWPORT_SIZE.x;
		for(int i=0;i<taps;i++){ float t=(float(i)+.5+(g-.5)*.5)/float(taps); float a=(float(i)*2.399963+g*1.1); vec2 o=vec2(cos(a)*asp,sin(a))*e*mix(.10,1.0,t*t+.12*t); vec3 v=vue(SCREEN_UV+o,INV_PROJECTION_MATRIX)-P; float l=length(v); float f=max(0.0,dot(v,N)/max(l,.001)-.12-.0025*d); ao+=f*smoothstep(R*1.6,R*.35,l); }
		ao=clamp(ao/float(taps)*2.5*occ,0.0,.74)*smoothstep(70.0,38.0,d);
	}
	// nappe : intégrale exacte de la densité entre quatre points du regard, sans tramage
	float B=0.0; vec3 cam=iv[3].xyz; vec3 W=(iv*vec4(P,1.0)).xyz; vec3 dw=W-cam; float L=length(dw); dw/=max(L,.001); float M=min(L,110.0); float T=TIME*.35; float h0=max(cam.y-(relief>.5?max(haut(cam.xz),0.0):0.0),0.0); float t0=0.0;
	for(int i=1;i<4;i++){ float t=float(i)/3.0; t*=t; vec3 q=cam+dw*M*t; float s=relief>.5?max(haut(q.xz),0.0):0.0; float h=max(q.y-s,0.0); vec3 c=cam+dw*M*mix(t0,t,.6); vec2 u=c.xz; float n=textureLod(bruit,u*.0065+vec2(T*.011+c.y*.022,T*.006),0.0).r*.75+textureLod(bruit,vec2(u.x+u.y*.4,c.y*1.7+u.y*.3)*.021-vec2(T*.015,0.0),0.0).r*.45; float a=h0/haut_nappe; float b=h/haut_nappe; float m=abs(b-a)<.02?exp(-a):(exp(-a)-exp(-b))/(b-a); B+=m*(.30+.75*smoothstep(.40,.90,n))*M*(t-t0)*smoothstep(6.0,30.0,M*t); h0=h; t0=t; }
	B=1.0-exp(-B*nappe*.040);
	float s=pow(max(dot(dw,normalize(vers_astre)),0.0),6.0)*halo_f; vec3 c=mix(brume,halo*.6,s*.45)*(1.0+s*.5);
	ALBEDO=c*B; ALPHA=1.0-(1.0-ao)*(1.0-B);
}
