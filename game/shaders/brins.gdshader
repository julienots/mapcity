shader_type spatial;
render_mode cull_disabled, shadows_disabled, skip_vertex_transform, diffuse_lambert_wrap, specular_schlick_ggx;
// Herbe en vrais brins, sans découpe : serrée, inégale, couchée par le vent et par les pas. Les carreaux sont rangés autour de la caméra par terre.gd.
// VERTEX : brin dressé (hauteur 1) ; UV : côté, hauteur ; UV2 : pied du brin dans le carreau ; COLOR : hasards du brin.
#include "commun.gdshaderinc"
uniform sampler2D biomes : filter_linear, repeat_disable; uniform sampler2D relief : filter_linear, repeat_disable; uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform vec3 centre; uniform vec3 pied; uniform float portee = 14.0; uniform float debut = 0.0; uniform float taille = .42;
varying float t; varying float cote; varying vec3 teinte;
void vertex(){
	highp vec2 w=MODEL_MATRIX[3].xz; vec2 o=mod(floor(w),97.0); mat2 R=mat2(MODEL_MATRIX[0].xz,MODEL_MATRIX[2].xz); highp vec2 p=w+R*UV2;
	vec2 av=-INV_VIEW_MATRIX[2].xz; float d=length(p-centre.xz); float bord=d/portee; vec3 q=vec3(0.0,-9999.0,0.0); vec3 N=vec3(0.0,1.0,0.0); t=UV.y; cote=UV.x*2.0-1.0; teinte=vec3(0.0);
	float id=fract(COLOR.r+fract(sin(dot(o,vec2(12.99,78.23)))*4375.5)); float ap=debut>0.0?smoothstep(debut-1.6,debut+.6,d+id-.5):1.0;
	if(bord<1.0 && ap>.02 && dot(p-CAMERA_POSITION_WORLD.xz,av)>-1.5){ // derrière la caméra : rien à calculer
		vec2 uv=(p+1024.0)/2048.0; vec4 b=textureLod(biomes,uv,0.0); vec4 r=textureLod(relief,uv,0.0); vec4 n=textureLod(bruit,p*.017,0.0); vec4 n2=textureLod(bruit,p*.13,0.0); vec2 nn=r.rg*2.0-1.0; float h=haut(p);
		float de=(1.0-smoothstep(.10,.30,b.a))*(1.0-smoothstep(.12,.50,r.b+r.a))*smoothstep(1.5,2.7,h)*(1.0-smoothstep(.38,.56,length(nn))); float vi=smoothstep(.05,.40,b.b);
		de*=mix(.80+.75*n.r+.35*n2.b-.16*b.r-.16*b.g,smoothstep(.40,.56,n2.r*.6+n.g*.4)*.9,vi);
		if(id<de){
			float lon=taille*(.60+.8*COLOR.g)*(.62+.80*n.r)*(.70+.6*n2.r)*mix(1.0,.45,vi)*(1.0-smoothstep(.70,1.0,bord+.15*COLOR.b))*ap*smoothstep(0.0,.35,de-id+.12);
			vec3 v=VERTEX; v.xz=R*v.xz; float gr=1.0+.075*max(d-3.0,0.0); v.xz=mix(v.xz*gr,v.xz*lon,smoothstep(0.0,1.0,t)*.6); v.y*=lon;
			float ra=textureLod(bruit,p*.012-vec2(TIME*.040,TIME*.026),0.0).r; float ve=(ra-.30)*.65+sin(TIME*(2.0+COLOR.b)+p.x*.9+p.y*.6+id*6.0)*.06; vec2 pl=vec2(ve,ve*.55)*t*t*lon; // rafales qui courent dans le pré
			vec2 pj=p-pied.xz; float lp=length(pj); float ec=smoothstep(.80,.18,lp)*step(abs(pied.y-h),1.2); pl+=pj/max(lp,.06)*ec*t*.7*lon; v.y*=1.0-.75*ec; v.y-=dot(pl,pl)/max(lon,.05)*.45*t; v.xz+=pl;
			float ny=sqrt(max(.05,1.0-dot(nn,nn))); q=vec3(p.x+v.x,h-(nn.x*v.x+nn.y*v.z)/ny+v.y-.015,p.y+v.z);
			vec3 nb=NORMAL; nb.xz=R*nb.xz; N=normalize(vec3(nn.x,ny,nn.y)*1.1+nb*.7);
			float sec=clamp(b.g*.8+(n.b-.45)*1.2+(COLOR.b-.5)*.8,0.0,1.0); teinte=mix(vec3(.094,.108,.048),vec3(.215,.180,.096),sec); teinte=mix(teinte,vec3(.32,.27,.17),step(.88,fract(id*53.1))*.8); teinte*=(.62+.70*COLOR.g)*(.72+.55*n.r);
		}
	}
	VERTEX=(VIEW_MATRIX*vec4(q,1.0)).xyz; NORMAL=normalize((VIEW_MATRIX*vec4(N,0.0)).xyz);
}
void fragment(){
	vec3 c=teinte*mix(.22,1.15,smoothstep(0.0,.70,t)); c*=mix(vec3(1.0),vec3(1.30,1.10,.78),smoothstep(.65,1.0,t)); c*=.80+.25*smoothstep(0.0,.35,abs(cote)); // nervure
	ALBEDO=c; ROUGHNESS=.60; SPECULAR=.25*smoothstep(.2,.9,t); AO=mix(.35,1.0,t); AO_LIGHT_AFFECT=.6; BACKLIGHT=c*.6*t; if(!FRONT_FACING) NORMAL=-NORMAL;
}
