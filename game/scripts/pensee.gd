class_name Pensee extends Niveau
## Chapitre 1. Dans la tête de l'Umna : une pensée rallume cinq synapses, fuit le Silence et casse la pierre de l'intérieur.
const S:=[[0,8,-78],[58,30,-138],[8,58,-206],[-66,72,-150],[-24,100,-76]]; const YEUX:=Vector3(0,138,-178)
var lum:=PackedVector4Array(); var mat:ShaderMaterial; var mat_v:ShaderMaterial; var noeuds:Array=[]; var etape:=0; var silences:Array=[]; var etincelles_:Array=[]; var mv:MultiMeshInstance3D; var yeux:Array=[]; var myeux:ShaderMaterial; var holo:ShaderMaterial; var souvenir_n:Node3D; var fini_:=false; var naissance:=0.0; var occupe:=false; var phase_eveil:=0
func ressources()->Array:
	var r:=["res://assets/tex/bruit.png","res://assets/decor/coeur.glb"]; for n in ["iskara","othmar","vespre","tanhel","korvane"]: r.append("res://assets/chars/%s.glb"%n)
	r.append("res://assets/anims/anims.res"); return r
func sol(_p:Vector3)->float: return -400.0
func construire()->void:
	mus_calme="pensee"; mus_combat="pensee"; cinema.brume(Color.BLACK,0.0); we=WorldEnvironment.new(); env=Environment.new(); we.environment=env; env.background_mode=Environment.BG_COLOR; env.background_color=Color(.012,.003,.004); env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color=Color(.22,.20,.25); env.ambient_light_energy=.5; env.tonemap_mode=Environment.TONE_MAPPER_AGX; env.tonemap_white=6; env.glow_enabled=true; env.glow_intensity=.8; env.glow_bloom=.04; env.glow_hdr_threshold=1.0; env.glow_blend_mode=Environment.GLOW_BLEND_MODE_SCREEN; env.set_glow_level(3,.8); env.set_glow_level(5,.6); env.fog_enabled=true; env.fog_light_color=Color(.030,.020,.026); env.fog_density=.0085; var fr:=DirectionalLight3D.new(); fr.light_color=Color(.50,.66,.80); fr.light_energy=.55; fr.rotation_degrees=Vector3(-58,40,0); add_child(fr); env.adjustment_enabled=true; env.adjustment_contrast=1.08; add_child(we)
	lum.resize(6); lum.fill(Vector4.ZERO); mat=Fx._sm("neurone"); mat_v=Fx._sm("voute"); holo=Fx._sm("souvenir"); for i in 5: lum[i]=Vector4(S[i][0],S[i][1],S[i][2],0.0)
	var r:=RandomNumberGenerator.new(); r.seed=21; var st:=SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var pts:=[Vector3(0,-6,14)]; for q in S: pts.append(Vector3(q[0],q[1],q[2]))
	pts.append(YEUX+Vector3(0,0,14)); await get_tree().process_frame
	for i in pts.size()-1: # faisceaux tressés d'une synapse à l'autre : le couloir
		var a:Vector3=pts[i]; var b:Vector3=pts[i+1]; var d:=(b-a).normalized(); var u:=d.cross(Vector3.UP).normalized(); var w:=u.cross(d); var L:=a.distance_to(b)
		for k in 7:
			var ph:=k*TAU/7+r.randf(); var P:=PackedVector3Array(); var Q:=PackedFloat32Array(); var N:=int(L/5)
			for j in N+1: var t:=float(j)/N; var rr:=(7.0+6.5*sin(PI*t)**.6)*(1+.25*sin(t*9+k*2)); var an:=ph+t*2.6*(1 if k%2==0 else -1); P.append(a.lerp(b,t)+(u*cos(an)+w*sin(an))*rr+Vector3(sin(t*13+k),cos(t*11+k*3),sin(t*7))*1.1); Q.append((.22+.34*absf(t-.5)*2)*(1.0 if k%3 else 1.7)*(1+.18*sin(t*40+k)))
			_tube(st,P,Q,8)
			for m in 3: var j:=r.randi_range(3,N-3) if i<pts.size()-2 else r.randi_range(3,N/3); _branche(st,r,P[j],(P[j]-a.lerp(b,float(j)/N)).normalized()+d*r.randf_range(-.6,.6),r.randf_range(14,46),Q[j]*.7,2)
	for i in 5: # corps cellulaires : dendrites rayonnantes
		var c:=Vector3(S[i][0],S[i][1],S[i][2]); for k in 14: var v:=Vector3(r.randfn(),r.randfn(),r.randfn()).normalized(); _branche(st,r,c+v*2.9,v,r.randf_range(12,34),.42,2)
	for k in 90:
		var v:=Vector3(r.randfn(),r.randfn(),r.randfn()).normalized(); var p:=Vector3(0,56,-120)+v*Vector3(128,108,138);
		if p.distance_to(YEUX)>78: _branche(st,r,p,-v+Vector3(r.randfn(),r.randfn(),r.randfn())*.35,r.randf_range(30,80),r.randf_range(.6,1.9),2)
	var mi:=MeshInstance3D.new(); mi.mesh=st.commit(); mi.material_override=mat; mi.cast_shadow=0; add_child(mi); await get_tree().process_frame
	var vo:=MeshInstance3D.new(); var sp:=SphereMesh.new(); sp.radius=1; sp.height=2; sp.radial_segments=64; sp.rings=40; vo.mesh=sp; vo.scale=Vector3(150,128,160); vo.position=Vector3(0,56,-120); vo.material_override=mat_v; vo.cast_shadow=0; add_child(vo)
	var mc:=Fx._sm("synapse"); for i in 5: var m:=MeshInstance3D.new(); var s:=SphereMesh.new(); s.radius=3.4; s.height=6.8; m.mesh=s; m.material_override=mc; m.cast_shadow=0; add_child(m); m.position=Vector3(S[i][0],S[i][1],S[i][2]); m.set_instance_shader_parameter("vie",0.0); noeuds.append(m)
	# les yeux, clos, vus du dedans
	myeux=ShaderMaterial.new(); myeux.shader=load("res://shaders/oeil_dedans.gdshader"); myeux.set_shader_parameter("bruit",Fx.bruit)
	for s_ in [-1,1]: var m:=MeshInstance3D.new(); var q:=QuadMesh.new(); q.size=Vector2(38,22); m.mesh=q; m.material_override=myeux; m.position=YEUX+Vector3(21*s_,0,-6); m.rotation=Vector3(.10,-.22*s_,-.12*s_); m.cast_shadow=0; add_child(m); yeux.append(m)
	# étincelles-guides le long du couloir
	var tr:=[]; for i in pts.size()-1: var L:float=pts[i].distance_to(pts[i+1]); var n:=int(L/9); for j in range(1,n): var t:=float(j)/n; var p:Vector3=pts[i].lerp(pts[i+1],t)+Vector3(sin(j*1.7+i)*2.6,cos(j*1.3)*2.2,sin(j*.9)*2.0); etincelles_.append([p,false]); tr.append(Transform3D(Basis().scaled(Vector3.ONE*.55),p))
	var ms:ShaderMaterial=Fx._sm("coeur"); mv=Decor.semis(self,Fx.eclat_mesh(),tr); mv.material_override=ms; mv.custom_aabb=AABB(Vector3(-400,-400,-400),Vector3(800,800,800))
	joueur=Esprit.new(); Jeu.niveau=self; add_child(joueur); joueur.global_position=Vector3(0,0,8); camr=CameraJeu.new(); camr.hauteur=.6; add_child(camr); camr.suivi=joueur; joueur.camr=camr; camr.lacet=0; camr.tangage=.05; camr.poser(); reapparition=joueur.global_position; joueur.mort.connect(_mort_joueur); Jeu.hud.masque={"verrou":true,"descente":false,"carte":true}
	_maj_lum()
func _tube(st:SurfaceTool,P:PackedVector3Array,Q:PackedFloat32Array,c:int)->void:
	var up:=Vector3.UP; var pr:=[]; var lon:=0.0
	for i in P.size():
		var t:=(P[mini(i+1,P.size()-1)]-P[maxi(i-1,0)]).normalized(); if absf(t.dot(up))>.95: up=Vector3.RIGHT
		var u:=t.cross(up).normalized(); up=u.cross(t).normalized(); if i>0: lon+=P[i].distance_to(P[i-1])
		var an:=[]; for k in c: var a:=k*TAU/c; an.append(u*cos(a)+up*sin(a))
		if i>0:
			for k in c:
				var k2:=(k+1)%c
				for z in [[pr,i-1,k,0],[an,i,k2,1],[an,i,k,1],[pr,i-1,k,0],[pr,i-1,k2,0],[an,i,k2,1]]: var n:Vector3=z[0][z[2]]; st.set_normal(n); st.set_uv(Vector2(float(z[2])/c,(lon if z[3]==1 else lon-P[i].distance_to(P[i-1]))*.12)); st.add_vertex(P[z[1]]+n*Q[z[1]])
		pr=an
func _branche(st:SurfaceTool,r:RandomNumberGenerator,p:Vector3,d:Vector3,L:float,q:float,prof:int)->void:
	var n:=maxi(4,int(L/4.5)); var P:=PackedVector3Array([p]); var Q:=PackedFloat32Array([q]); d=d.normalized()
	for i in n: d=(d+Vector3(r.randfn(),r.randfn(),r.randfn())*.20).normalized(); p+=d*L/n; P.append(p); Q.append(q*pow(1.0-float(i+1)/n,.8)+.03)
	_tube(st,P,Q,5)
	if prof>0: for k in 2: var i:=r.randi_range(1,n-1); _branche(st,r,P[i],d+Vector3(r.randfn(),r.randfn(),r.randfn())*.8,L*.5,Q[i]*.7,prof-1)
func _maj_lum()->void: for m in [mat,mat_v]: m.set_shader_parameter("lum",lum); m.set_shader_parameter("esprit",joueur.global_position if joueur else Vector3.ZERO)
func demarrer()->void:
	actif=true; joueur.actif=false; var c:=Cine.lancer(self); var p:=joueur.global_position; Jeu.hud.fond.color=Color(0,0,0,1); joueur.vis.scale=Vector3.ONE*.02; Son.musique("pensee",3); await c.attendre(1.0); Jeu.hud.voile(0,2.5); joueur.create_tween().tween_property(joueur.vis,"scale",Vector3.ONE,4.5).set_trans(Tween.TRANS_SINE); Son.joue("souvenir",-4,.7); c.dire("m01"); await c.plan(p+Vector3(2.4,.7,5.5),p,p+Vector3(.6,.4,3.6),p,6.6,40,46); c.dire("m02"); await c.plan(p+Vector3(.6,.4,3.6),p,p+Vector3(0,1.6,9),p+Vector3(0,2,-20),4.6,46,66)
	joueur.vis.scale=Vector3.ONE; c.fin(); camr.lacet=0; camr.tangage=.08; joueur.actif=true; Jeu.hud.montre(true); _but(); Jeu.hud.tuto="Glisse le pouce gauche pour voler et tourner. Le droit oriente le regard."; await get_tree().create_timer(9).timeout; if is_inside_tree() and etape==0: Jeu.hud.tuto=""
func _but()->void:
	if etape<5: objectif="Rallume les synapses (%d/5)."%etape; repere=Vector3(S[etape][0],S[etape][1],S[etape][2])
	else: objectif="Monte derrière les yeux."; repere=YEUX
func _process(dt:float)->void:
	super(dt); if not is_instance_valid(joueur): return
	_maj_lum(); for i in 5: noeuds[i].rotate_y(dt*.2)
	if not actif: return
	var p:=joueur.global_position
	# la voûte repousse
	var e:=(p-Vector3(0,56,-120))/Vector3(136,114,146); if e.length()>1: var no:=(e/Vector3(136,114,146)).normalized(); joueur.global_position=Vector3(0,56,-120)+e.normalized()*Vector3(136,114,146); joueur.velocity-=no*maxf(0,joueur.velocity.dot(no)) # on glisse le long, sans coller
	if Jeu.en_cine or occupe or not joueur.vivant: return
	for i in etincelles_.size():
		var q=etincelles_[i]
		if not q[1] and q[0].distance_squared_to(p)<14: q[1]=true; mv.multimesh.set_instance_transform(i,Transform3D(Basis().scaled(Vector3.ONE*.0001),q[0])); Jeu.gagner(1); joueur.energie=minf(Jeu.energie_max(),joueur.energie+8); joueur.vie=minf(Jeu.vie_max(),joueur.vie+3); Fx.etincelles(q[0],Fx.ROUGE,.5); Son.joue("essence",-9,.8+.02*(i%12),0)
	if etape<5 and p.distance_to(Vector3(S[etape][0],S[etape][1],S[etape][2]))<6.5: _synapse(etape)
	elif etape==5 and p.distance_to(YEUX)<26: _eveil()
	_silence(dt)
func _synapse(i:int)->void:
	occupe=true; etape=i+1; joueur.invul=99; var c:=Vector3(S[i][0],S[i][1],S[i][2]); reapparition=c+camr.avant_plat()*7; Fx.explosion(c,9); Fx.onde(c,34,Fx.ROUGE,1.6,(camr.avant())); Fx.secousse(.8,.6); Son.joue("yeux",2); Son.joue("coeur_battement",4); joueur.vie=Jeu.vie_max(); create_tween().tween_method(func(v): lum[i].w=v; noeuds[i].set_instance_shader_parameter("vie",v),0.0,1.0,2.2); env.ambient_light_energy=.5+.12*etape; Jeu.gagner(15)
	for s in silences.duplicate(): _dissipe(s)
	if i==0: Son.dire("m03",true)
	var k:=Cine.lancer(self); _montrer(i,c); var d:=camr.avant_plat(); k.dire(["m04","m06","m07","m08","m09"][i]); var v:=souvenir_n.position; joueur.vis.visible=false; await k.plan(c-d*13+Vector3(0,4,0),c+Vector3(0,1,0),c-d*9+Vector3(0,5,0),v+Vector3(0,4,0),1.5,62,56); await k.plan(c+d*5+Vector3(0,3,0),v+Vector3(0,3.5,0),c+d*11+Vector3(0,3.5,0),v+Vector3(0,4,0),[4.0,4.6,4.8,6.4,4.4][i],54,46); joueur.vis.visible=true; joueur.global_position=c+d*7; k.fin()
	if is_instance_valid(souvenir_n): var sn:=souvenir_n; sn.create_tween().tween_method(func(x): holo.set_shader_parameter("force",x),1.0,0.0,1.4).finished.connect(sn.queue_free)
	occupe=false; joueur.invul=1.5; _but(); if etape<5: var w:=Vector3(S[etape][0],S[etape][1],S[etape][2])-joueur.global_position; camr.lacet=atan2(-w.x,-w.z); camr.tangage=atan2(w.y,Vector2(w.x,w.z).length())
	if etape==1:
		_bulle("Bouton des flèches : élan. Il traverse le Silence sans te blesser.",8); await get_tree().create_timer(2.5).timeout; if is_inside_tree(): Son.dire("m05"); _surgir(3)
	elif etape==2: _bulle("Le grand bouton : éclat de colère. Il disperse le Silence.",8); _surgir(4)
	elif etape<5: _surgir(3+etape)
	elif etape==5: var w:=YEUX-joueur.global_position; camr.lacet=atan2(-w.x,-w.z); camr.tangage=.5; Son.dire("m10",true); create_tween().tween_method(func(x): myeux.set_shader_parameter("ouvre",x),0.0,.10,3.0); _surgir(8)
func _bulle(s:String,d:float)->void: Jeu.hud.tuto=s; await get_tree().create_timer(d).timeout; if is_inside_tree() and Jeu.hud.tuto==s: Jeu.hud.tuto=""
func _montrer(i:int,c:Vector3)->void: # le souvenir se dresse, en braises
	souvenir_n=Node3D.new(); add_child(souvenir_n); var d:=camr.avant_plat(); souvenir_n.position=c+d*30+Vector3(0,-2,0); souvenir_n.rotation.y=atan2(d.x,d.z)+PI; holo.set_shader_parameter("force",0.0); holo.set_shader_parameter("astre",1.0 if i in [0,3] else 0.0); holo.set_shader_parameter("couleur",Color(1,.10,.04) if i!=3 else Color(.08,.32,.85)); var tw:=create_tween(); tw.tween_interval(1.0); tw.tween_method(func(x): holo.set_shader_parameter("force",x),0.0,1.0,1.6)
	var per:=func(n:String,p:Vector3,e:float)->void: var q:=Perso.creer(n,e); souvenir_n.add_child(q); q.position=p; q.rotation.y=PI; q.jouer("Juge_Flotte" if n in ["iskara","vespre","tanhel"] else "Idle",0); for m in q.maillages: m.material_override=holo; m.cast_shadow=0
	match i:
		0,3: var m:=MeshInstance3D.new(); var s:=SphereMesh.new(); s.radius=6; s.height=12; s.radial_segments=48; s.rings=24; m.mesh=s; m.material_override=holo; m.cast_shadow=0; souvenir_n.add_child(m); m.position.y=5; m.create_tween().set_loops().tween_property(m,"rotation:y",TAU,20).as_relative()
		1: for k in 5: per.call(["vespre","iskara","tanhel","othmar","korvane"][k],Vector3((k-2)*5.2,-1.5+(2 if k==2 else 0),absf(k-2)*1.6),3.0 if k!=2 else 3.8)
		2: per.call("korvane",Vector3(0,-2,0),4.4)
		4: var h:=Decor.pose(souvenir_n,"coeur",Vector3(0,4,0),0,3.4); for m in h.find_children("*","MeshInstance3D",true,false): m.material_override=holo; m.cast_shadow=0
# --- le Silence : des ombres qui veulent t'éteindre
func _surgir(n:int)->void:
	for i in n:
		if not is_inside_tree(): return
		var v:=(repere-joueur.global_position).normalized(); var p:=joueur.global_position+v*randf_range(26,44)+Vector3(randfn(0,1),randfn(0,1),randfn(0,1))*13; var m:=MeshInstance3D.new(); var s:=SphereMesh.new(); s.radius=1.5; s.height=3; s.radial_segments=28; s.rings=16; m.mesh=s; m.material_override=Fx._sm("silence"); m.cast_shadow=0; add_child(m); m.global_position=p; m.scale=Vector3.ONE*.01; m.create_tween().tween_property(m,"scale",Vector3.ONE*randf_range(.9,1.5),.8); silences.append({"n":m,"v":Vector3.ZERO,"t":randf()*9,"pv":1,"etourdi":0.0}); Son.ici("murmure",p,2,.6); await get_tree().create_timer(.45).timeout
func _silence(dt:float)->void:
	var p:=joueur.global_position
	for s in silences:
		s.t+=dt; s.etourdi=maxf(0,s.etourdi-dt); var q:Vector3=s.n.global_position; var v:=p-q; var d:=v.length(); var vm:=(11.5+etape*1.1)*(1+.35*sin(s.t*1.3)); if d>70: vm*=2.2
		var but:=v.normalized()*vm+Vector3(sin(s.t*2.1),cos(s.t*1.7),sin(s.t*1.3))*4.5; for o in silences: if o!=s: var w:Vector3=q-o.n.global_position; if w.length()<5: but+=w.normalized()*6
		if s.etourdi>0: but=-v.normalized()*16
		s.v=s.v.lerp(but,minf(1,dt*1.7)); s.n.global_position=q+s.v*dt; var l:float=s.v.length(); if l>1: s.n.basis=(Basis.looking_at(s.v/l,Vector3.UP if absf(s.v.y/l)<.97 else Vector3.RIGHT)).scaled_local(Vector3(1,1,1+l*.09)*1.2)
		if d<2.3 and s.etourdi<=0: joueur.subir(17,-v.normalized()*-3.0); s.etourdi=1.8
	if silences.size()>0 and silences.size()<2+etape and randf()<dt*.10: _surgir(1)
func eclat(p:Vector3,r:float)->void: for s in silences.duplicate(): if s.n.global_position.distance_to(p)<r: _dissipe(s)
func _dissipe(s)->void: silences.erase(s); var m:MeshInstance3D=s.n; Fx.fumee(m.global_position,1.4,Color(.05,.02,.025)); Son.ici("cendres",m.global_position,0,1.2); Jeu.gagner(3); var t:=m.create_tween(); t.tween_property(m,"scale",Vector3.ONE*.01,.35); t.tween_callback(m.queue_free)
func reprise()->void: for s in silences.duplicate(): _dissipe(s)
# --- l'éveil : frapper la pierre
func _eveil()->void:
	occupe=true; fini_=true; for s in silences.duplicate(): _dissipe(s)
	joueur.invul=999; joueur.actif=false; var c:=Cine.lancer(self,false); var p:=YEUX+Vector3(0,-2,34); joueur.create_tween().tween_property(joueur,"global_position",YEUX+Vector3(0,-3,14),1.6).set_trans(Tween.TRANS_SINE); Son.musique("coeur",2.5); c.dire("m11"); await c.plan(c.cam.global_position,joueur.global_position,p,YEUX+Vector3(0,1,-6),2.4,62,58)
	var h=Jeu.hud; h.jauge=0.0; h.jauge_txt="Frappe la pierre"; var f:=0.0; var tot:=0.0; var ph:=0; var t0=h.tap_total
	while f<1.0 and is_inside_tree():
		await get_tree().process_frame; var dt:=get_process_delta_time(); tot+=dt; var n:int=h.tap_total-t0; t0=h.tap_total
		if n>0:
			f+=.040*n; Fx.secousse(.35+f*.9,.25); Son.joue("coup",-1+f*3,.55+f*.25); Fx.lumiere(YEUX+Vector3(0,0,4),Fx.ROUGE,10+20*f,60,.3); Fx.onde(YEUX+Vector3(randf_range(-9,9),randf_range(-4,4),2),8+f*14,Fx.ROUGE,.5,Vector3.BACK); joueur.velocity=Vector3(0,0,-14); Input.vibrate_handheld(25) if Jeu.reglages.vibration else null
		f=maxf(float(ph)*.33,f-dt*.045); h.jauge=clampf(f,0,1); myeux.set_shader_parameter("ouvre",.10+f*.42); myeux.set_shader_parameter("fend",f); for i in 5: lum[i].w=1+f*2.2
		c.cam.global_position=p+Vector3(sin(tot*1.1)*.5,cos(tot*.9)*.35,-f*5)+Fx.decalage()*.7; c.cam.look_at(YEUX+Vector3(0,1,-6)); c.cam.fov=58-f*9
		if ph==0 and f>.34: ph=1; Son.dire("m12",true); h.jauge_txt="Encore"
		if ph==1 and f>.67: ph=2; Son.joue("rugissement",0,.8); h.jauge_txt="Brise tout"
		if tot>45: f+=dt*.4
	if not is_inside_tree(): return
	h.jauge=-1; Son.musique("",.4); c.dire("m13"); await c.attendre(.2); create_tween().tween_method(func(x): myeux.set_shader_parameter("ouvre",x),.52,1.0,2.6); create_tween().tween_method(func(x): myeux.set_shader_parameter("fend",x),1.0,2.4,2.8); await c.plan(c.cam.global_position,YEUX,YEUX+Vector3(0,0,17),YEUX+Vector3(0,0,-6),3.0,49,70); Son.joue("explosion",4,.8); Son.joue("eclat",3,.6); h.fond.color=Color(1,.97,.94,0); await h.voile(1,.35); Jeu.en_cine=false; h.masque={}; Jeu.d.chapitre=2; Jeu.d.etape=0; Jeu.sauver(); termine.emit(2)
func bot(j,t)->void:
	var v=repere-j.global_position; camr.lacet=atan2(-v.x,-v.z); camr.tangage=clampf(atan2(v.y,Vector2(v.x,v.z).length()),-1.2,.95); j.entree=Vector2(0,-1); for s in silences: if s.n.global_position.distance_to(j.global_position)<9: j.attaquer(); if randf()<.03: j.esquiver()
