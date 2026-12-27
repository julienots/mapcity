shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, shadows_disabled;
// Fenêtre habitée : une vraie pièce derrière le verre, lampe, rideaux, meubles. Certaines sont éteintes.
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform float force = 1.0;
varying float id; varying vec3 vt;
float ha(float x){ return fract(sin(x*78.233)*43758.5453); }
void vertex(){ id=ha(floor(MODEL_MATRIX[3].x*.7)+floor(MODEL_MATRIX[3].z*1.3)*3.7+UV2.x*17.0); vec3 T=vec3(-NORMAL.z,0.0,NORMAL.x); vec3 e=VERTEX-(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.0)).xyz; vt=vec3(dot(e,T),e.y,-dot(e,NORMAL)); }
void fragment(){
	float h=id; float h2=ha(id*91.7); float h3=ha(id*37.1); vec4 sale=texture(bruit,UV*.35+id); float allume=step(.24,h);
	vec3 d=normalize(vt); d.z=max(d.z,.05); vec2 f=vec2(UV.x,1.0-UV.y); vec3 taille=vec3(3.4,2.4,3.2); vec3 o=vec3((f.x-.5)*.9+taille.x*(.35+.3*h2),.85+f.y*1.2-.3,0.0);
	vec3 t=(step(vec3(0.0),d)*taille-o)/(d+vec3(.00013)); float k=min(min(t.x,t.y),t.z); vec3 q=o+d*k; vec3 L=vec3(taille.x*(.3+.4*h3),1.35+.5*h2,taille.z*(.45+.3*h));
	float dl=distance(q,L); vec3 mur=mix(vec3(.50,.34,.20),vec3(.42,.36,.28),h2); mur*=.75+.5*texture(bruit,q.xy*.2+q.zz*.13+id).r; if(k==t.y) mur*=d.y>0.0?.75:.35; vec3 c=mur*(.05+1.15/(1.0+dl*dl*1.9));
	// meuble et cadre sur le fond, silhouettes à contre-jour
	if(k==t.z){ float a=taille.x*h3*.6; float m=step(a,q.x)*step(q.x,a+.95)*step(q.y,.9+.9*h2); c*=1.0-.80*m; vec2 ca=abs(q.xy-vec2(taille.x*(1.0-h3*.6)-.4,1.55)); float cd=step(max(ca.x*1.3,ca.y),.24); c*=1.0-.55*cd; }
	vec3 pl=o+d*(L.z/d.z); float r=distance(pl,L); c+=vec3(1.0,.62,.26)*(1.3*smoothstep(.13,.06,r)+.30*exp(-r*r*5.0));
	float feu=.86+.14*texture(bruit,vec2(TIME*.21+id*7.0,id)).r+.06*sin(TIME*7.0+id*40.0); 
	// rideaux
	float ou=mix(.10,.42,h3); float bx=min(f.x,1.0-f.x); float pli=.55+.45*sin(f.x*62.0+sin(f.y*5.0+id*9.0)*1.4); float rid=smoothstep(ou+.02,ou-.02,bx+.05*(1.0-f.y))*step(.35,h2); c=mix(c,vec3(.50,.27,.13)*(.16+.34*pli)*(.6+.5*f.y),rid*.93);
	float gras=.55+.45*smoothstep(.25,.65,sale.r); float bord=smoothstep(.0,.16,min(bx,min(f.y,1.0-f.y))); c*=gras*mix(.45,1.0,bord);
	ALBEDO=vec3(.018,.020,.024); ROUGHNESS=mix(.10,.42,1.0-gras); METALLIC=0.0; SPECULAR=.75; EMISSION=c*vec3(1.0,.80,.56)*allume*force*feu*(.75+.5*h2)+c*.03;
}
