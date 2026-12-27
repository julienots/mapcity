class_name Prison extends Niveau
## Chapitre 2. Îles de pierre au bord d'un trou noir : éveil, premiers pouvoirs, Korvane, le Cœur, l'évasion.
const G:=[ # x, y, z, rayon utile, modèle
[0,0,0,12.6,"ile_moyenne"],[-6,3,-52,25.8,"ile_grande"],[38,9,-104,12.6,"ile_moyenne"],[2,15,-160,25.8,"ile_grande"],[-46,22,-212,25.8,"ile_grande"],[4,30,-282,25.8,"ile_grande"]]
const TX:=["Quitte la cellule.","Détruis les Sentinelles.","Brûle les Veilleurs du regard.","Ouvre le vide au milieu d'eux.","Fais tomber le Colosse.","Affronte Korvane, le Geôlier."]
var sols:Array=[]; var etape:=0; var pierres:={}; var pierres_m:={}; var ds_ile:=-1; var ciel_m:ShaderMaterial; var coque:Node3D; var coeur:Node3D; var korv:Juge; var vague:Array=[]; var evasion:=false; var breche:Node3D; var anneaux:Array=[]; var chaines:Array=[]; var lum_c:OmniLight3D; var porte:Node3D; var gardes_vus:=false; var chute:=false
func ressources()->Array:
	var r:=["res://assets/anims/anims.res"]; for n in ["ile_grande","ile_moyenne","ile_petite","pilier","arche","chaine","coque","coeur","anneau","oeil","gothic_statue","lame","moon_rock_01","moon_rock_03","caillou_a","gravats_a"]: r.append("res://assets/decor/%s.glb"%n)
	for n in ["umna","sentinelle","colosse","korvane"]: r.append("res://assets/chars/%s.glb"%n); r.append("res://assets/chars/%s_n.png"%n); r.append("res://assets/chars/%s_m.png"%n); if n!="umna": r.append("res://assets/chars/%s_a.png"%n)
	return r
func construire()->void:
	mus_calme="prison"; mus_combat="combat"; mus_boss="boss"; ciel_m=ciel("ciel_prison"); env.ambient_light_energy=.60; ciel_m.set_shader_parameter("force",.62); env.fog_enabled=true; env.fog_light_color=Color(.085,.018,.014); env.fog_density=.0030; env.fog_sky_affect=0.0; env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color=Color(.36,.29,.34)
	soleil=DirectionalLight3D.new(); soleil.light_color=Color(1,.52,.34); soleil.light_energy=1.35; soleil.rotation_degrees=Vector3(-32,158,0); cinema.rais(soleil.basis.z,Color(1,.34,.16),.6); cinema.brume(Color(.24,.055,.035),1.0,1.1); cinema.ton(Vector3(.006,-.004,.022),Vector3(1.07,.97,.90),1.30,.90,.52); soleil.shadow_enabled=true; soleil.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL; soleil.directional_shadow_max_distance=48; soleil.shadow_opacity=.9; add_child(soleil)
	var f:=DirectionalLight3D.new(); f.light_color=Color(1,.16,.08); f.light_energy=.42; f.rotation_degrees=Vector3(-12,-25,0); add_child(f)
	for i in G.size():
		var g=G[i]; var p:=Vector3(g[0],g[1],g[2]); Decor.pose(self,g[4],p,i*1.3); sols.append([p,g[3],true])
		var n:=7 if g[3]>20 else 5
		for k in n:
			var a:=k*TAU/n+i*.7; var q=p+Vector3(cos(a),0,sin(a))*(g[3]-2.6)
			if _vers(i,q)>(10 if g[3]>20 else 6): Decor.pose(self,"pilier",q,a,1.0 if g[3]>20 else .7,Vector3(2.6,12,2.6),2.6)
	for i in G.size()-1: _chemin(i)
	# cellule : quatre chaînes tendues, statues brisées
	for k in 4: var a:=k*TAU/4+.78; var c:=Decor.pose(self,"chaine",Vector3(cos(a)*9,7.5,sin(a)*9)); c.basis=Basis(Quaternion(Vector3.UP,(Vector3(cos(a)*.6,2.4,sin(a)*.6)-Vector3(cos(a)*9,9.5,sin(a)*9)).normalized())).scaled(Vector3(1,.5,1)); chaines.append(c)
	for s in [[1,-14,6],[1,12,-9],[3,15,10],[3,-16,-4],[4,12,12],[4,-15,-3],[5,16,8],[5,-16,8]]: var g=G[s[0]]; Decor.pose(self,"gothic_statue",Vector3(g[0]+s[1],g[1],g[2]+s[2]),randf()*6,2.3,Vector3(2.4,4,2.4))
	for i in [1,3,5]: var g=G[i]; var v:=Vector3(G[i-1][0]-g[0],0,G[i-1][2]-g[2]).normalized(); Decor.pose(self,"arche",Vector3(g[0],g[1],g[2])+v*(g[3]-3.0),atan2(v.x,v.z),.85,Vector3.ZERO,3.0); _pieds(Vector3(g[0],g[1],g[2])+v*(g[3]-3.0),atan2(v.x,v.z))
	var r:=RandomNumberGenerator.new(); r.seed=4; var tr:=[]; var tr2:=[]
	for i in 170: var a:=r.randf()*TAU; var d:=r.randf_range(70,420); var p:=Vector3(cos(a)*d,r.randf_range(-90,120),-140+sin(a)*d); var e:=r.randf_range(3,26)*(.5+d/300.0); (tr if i%2==0 else tr2).append(Transform3D(Basis.from_euler(Vector3(r.randf()*6,r.randf()*6,r.randf()*6)).scaled(Vector3(e,e*r.randf_range(.8,1.8),e)),p))
	var mr:=StandardMaterial3D.new(); mr.albedo_texture=load("res://assets/tex/dark_rock_02_diff.jpg"); mr.normal_enabled=true; mr.normal_texture=load("res://assets/tex/dark_rock_02_nor_gl.jpg"); mr.uv1_triplanar=true; mr.uv1_scale=Vector3.ONE*1.5; mr.roughness=.8; mr.albedo_color=Color(.6,.5,.5)
	Decor.semis(self,Decor.maillage("moon_rock_01"),tr).material_override=mr; Decor.semis(self,Decor.maillage("moon_rock_03"),tr2).material_override=mr
	for k in 3: var a:=Decor.pose(self,"anneau",Vector3(0,30,-420),0,34+k*13,Vector3.ZERO,1.8); a.rotation=Vector3(1.2+k*.25,k*.5,0); anneaux.append(a)
	# sommet : le Cœur sous sa cage d'anneaux
	var s:=Vector3(G[5][0],G[5][1],G[5][2]-13); coeur=Decor.pose(self,"coeur",s+Vector3(0,3.4,0),0,.95); for k in 3: var a:=Decor.pose(self,"anneau",s+Vector3(0,3.6,0),0,.52+.1*k,Vector3.ZERO,4.0); a.rotation=Vector3(k*1.1,0,k*.7); anneaux.append(a)
	Decor.pose(self,"sceau",s+Vector3(0,-1.2,0),0,.42); lum_c=OmniLight3D.new(); lum_c.light_color=Fx.ROUGE; lum_c.omni_range=20; lum_c.light_energy=4; add_child(lum_c); lum_c.position=s+Vector3(0,3.6,0)
	var mc:=ShaderMaterial.new(); mc.shader=load("res://shaders/coeur.gdshader"); mc.set_shader_parameter("bruit",Fx.bruit); for m in coeur.find_children("*","MeshInstance3D",true,false): m.material_override=mc
	_gravats(); Decor.patiner(self,{"flaque":1.0,"cendre":Color(.17,.10,.09),"gain":1.25,"ciel":Vector3(.62,.13,.07)},"p")
	etape=clampi(int(Jeu.d.etape),0,6); creer_joueur(Vector3(0,0,0) if etape==0 else _p(mini(etape,5))+Vector3(0,0,8)); camr.lacet=0.0
	for i in 5: if i<etape: _lever(i,true)
	if Jeu.d.coeur: coeur.visible=false; lum_c.visible=false
func _gravats()->void: # chaînes rompues, éclats de colonne et gravier au pied de chaque pilier
	var r:=RandomNumberGenerator.new(); r.seed=9; var gr:=[]; var ca:=[]; var bl:=[]
	for i in G.size():
		var g=G[i]; var p:=_p(i)
		for k in int(g[3]*g[3]*.55): var a:=r.randf()*TAU; var d:float=g[3]*pow(r.randf(),.42)*.97; var e:=r.randf_range(.35,1.5); ca.append(Transform3D(Basis.from_euler(Vector3(r.randf()*.6,r.randf()*6,r.randf()*.6)).scaled(Vector3.ONE*e),p+Vector3(cos(a)*d,-.02,sin(a)*d)))
		for k in int(g[3]*.7):
			var a:=r.randf()*TAU; var d:float=g[3]-r.randf_range(.8,3.0); var q:=p+Vector3(cos(a)*d,-.10,sin(a)*d); if _vers(i,q)<6: continue
			gr.append(Transform3D(Basis(Vector3.UP,r.randf()*6).scaled(Vector3.ONE*r.randf_range(.45,.95)),q)); for u in 3: var e:=r.randf_range(.15,.62); bl.append(Transform3D(Basis.from_euler(Vector3(r.randf()*6,r.randf()*6,r.randf()*6)).scaled(Vector3(e,e*.8,e*1.2)),q+Vector3(r.randf_range(-1.4,1.4),e*.18,r.randf_range(-1.4,1.4))))
	var mr:=StandardMaterial3D.new(); mr.albedo_texture=load("res://assets/tex/dark_rock_02_diff.jpg"); mr.normal_enabled=true; mr.normal_texture=load("res://assets/tex/dark_rock_02_nor_gl.jpg"); mr.uv1_triplanar=true; mr.uv1_scale=Vector3.ONE*2.0; mr.roughness=.85; mr.albedo_color=Color(.55,.42,.40)
	for x in [["caillou_a",ca,30.0],["gravats_a",gr,70.0],["moon_rock_01",bl,70.0]]: var m:=Decor.semis(self,Decor.maillage(x[0]),x[1],x[0]!="caillou_a",0,0); m.material_override=mr
func _p(i:int)->Vector3: return Vector3(G[i][0],G[i][1],G[i][2])
func _vers(i:int,q:Vector3)->float:
	var d:=INF
	if i>0: var v:=(_p(i-1)-_p(i)); v.y=0; d=minf(d,q.distance_to(_p(i)+v.normalized()*G[i][3]))
	if i<5: var v:=(_p(i+1)-_p(i)); v.y=0; d=minf(d,q.distance_to(_p(i)+v.normalized()*G[i][3]))
	return d
func _chemin(i:int)->void:
	var a:=_p(i); var b:=_p(i+1); var v:=b-a; v.y=0; var L:=v.length(); v/=L; var d0:float=G[i][3]; var d1:float=G[i+1][3]; var esp:=L-d0-d1; var n:=maxi(1,int(round(esp/8.6))); pierres[i]=[]; pierres_m[i]=[]
	for k in n: var f:=(k+.5)/n; var p:=a+v*(d0+esp*f)+v.cross(Vector3.UP)*sin(k*2.1)*1.2; p.y=lerpf(a.y,b.y,f); var o:=Decor.pose(self,"ile_petite",p-Vector3(0,45,0),k*1.7+i,.62); o.visible=false; pierres[i].append(p); pierres_m[i].append(o)
func _lever(i:int,vite:=false)->void:
	for k in pierres[i].size():
		var o:Node3D=pierres_m[i][k]; o.visible=true
		if vite: o.position=pierres[i][k]
		else: var t:=create_tween(); t.tween_interval(k*.22); t.tween_property(o,"position",pierres[i][k],1.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_callback(func(): Fx.fumee(o.position,1.0); Son.ici("impact_sol",o.position,-2,.8))
		sols.append([pierres[i][k],3.7,true])
	if not vite: Son.joue("pierre_monte",0)
func sol(p:Vector3)->float:
	var h:=-120.0
	for s in sols:
		if s[0].y>p.y+2.2 or s[0].y<h: continue
		var dx:float=p.x-s[0].x; var dz:float=p.z-s[0].z
		if dx*dx+dz*dz<s[1]*s[1]: h=s[0].y
	return h
func limites(j)->void:
	if evasion: j.global_position.y=clampf(j.global_position.y,-30,170); return
	if j.global_position.y<_p(mini(maxi(ds_ile,0),5)).y-26 and not chute:
		chute=true; await Jeu.hud.voile(1,.25); if not is_inside_tree(): return
		j.velocity=Vector3.ZERO; j.global_position=reapparition; j.etat=Joueur.AIR; j.vie=maxf(1,j.vie-Jeu.vie_max()*.12); camr.poser(); await Jeu.hud.voile(0,.4); chute=false
func demarrer()->void:
	actif=true; Son.musique("prison")
	if etape==0: await _eveil()
	elif etape>=6: etape=5; ds_ile=5; _objectif(); _apres_korvane(); return
	else: ds_ile=etape-1; reapparition=_p(etape)+Vector3(0,0,8); Jeu.hud.voile(0,1.0); _objectif()
	Jeu.hud.montre(true)
func _objectif()->void: objectif=TX[mini(etape,5)]; repere=_p(mini(maxi(etape,1),5))
func _process(dt:float)->void:
	super(dt); var t:=Time.get_ticks_msec()*.001; for i in anneaux.size(): anneaux[i].rotate_y(dt*(.03 if i<3 else .7)*(1 if i%2==0 else -1))
	var b:=1.0+.09*pow(maxf(0,sin(t*3.4)),6)+.05*pow(maxf(0,sin(t*3.4-.5)),6); if coeur: coeur.scale=Vector3.ONE*.95*b; lum_c.light_energy=3+3*(b-1)*12
	if not actif or not is_instance_valid(joueur) or Jeu.en_cine: return
	if evasion: _evasion(dt); return
	for i in range(1,6):
		if i>ds_ile and i==maxi(etape,1) and joueur.etat==Joueur.SOL and joueur.global_position.distance_to(_p(i))<G[i][3]*.82: ds_ile=i; _arrivee(i); break
	if ds_ile>=1 and joueur.etat==Joueur.SOL and joueur.vivant and ds_ile<5 and vague.is_empty(): reapparition=joueur.global_position if sol(joueur.global_position)>-50 and joueur.global_position.distance_to(_p(ds_ile))<G[ds_ile][3]-3 else reapparition
func _pop(l:Array,c:Vector3,r:float)->void:
	for i in l.size(): var a:=i*TAU/l.size()-PI/2; var e:=apparait(l[i],c+Vector3(cos(a),0,sin(a))*r); e.alerte=true; e.vue=70; vague.append(e); Colonne.jaillir(e.global_position,1.0,Fx.OR)
	Son.ici("pilier",c,0)
func _reste()->int: vague=vague.filter(func(e): return is_instance_valid(e) and e.vivant); return vague.size()
func _vide()->void: while is_inside_tree() and _reste()>0: await get_tree().create_timer(.3).timeout
func reprise()->void:
	super(); if korv and is_instance_valid(korv) and korv.vivant: korv.reveiller()
func _cap(n:int)->void: etape=n; Jeu.d.etape=n; Jeu.sauver(); _objectif()
func _arrivee(i:int)->void:
	var c:=_p(i); reapparition=c+(_p(i-1)-c).normalized()*(G[i][3]*.6); reapparition.y=c.y; _cap(i); Jeu.hud.tuto=""; repere=Vector3.INF
	match i:
		1:
			await _cine_gardes(); if not is_inside_tree(): return
			Jeu.hud.tuto="Bouton lame : frappe. Garde-le appuyé pour enchaîner. Flèches : esquive, au dernier moment le temps ralentit."; await _vide(); if not is_inside_tree(): return
			Jeu.hud.tuto=""; Son.dire("p05"); Jeu.debloquer("regard"); Jeu.hud.tuto="Garde l'œil appuyé : ton regard brûle tout ce qu'il touche."; _pop(["sentinelle","lancier","sentinelle","veilleur"],c,14); await _vide()
		2: _pop(["veilleur","veilleur","veilleur"],c,8); await get_tree().create_timer(3).timeout; _pop(["lancier","lancier"],c,9); await _vide()
		3:
			Son.dire("p06"); Jeu.debloquer("singularite"); Jeu.hud.tuto="La Singularité aspire un groupe entier, puis l'écrase. Enchaîne à la lame."; _pop(["sentinelle","sentinelle","sentinelle","sentinelle","lancier","sentinelle"],c,15); await _vide(); if not is_inside_tree(): return
			Jeu.hud.tuto=""; _pop(["elite","veilleur","veilleur"],c,14); await _vide()
		4:
			Jeu.debloquer("onde"); Jeu.hud.tuto="Onde de choc : tout ce qui t'entoure vole. L'icône de visée verrouille une cible."; _pop(["colosse"],c+Vector3(0,0,-6),0.1); await get_tree().create_timer(9).timeout; if not is_inside_tree(): return
			Jeu.hud.tuto=""; _pop(["sentinelle","sentinelle"],c,16); await _vide()
		5: _korvane(); return
	if not is_inside_tree(): return
	Jeu.hud.tuto=""; joueur.vie=Jeu.vie_max(); _lever(i); _cap(i+1)
	if i==4: Son.dire("p02")
# --- mises en scène
func _eveil()->void:
	var c:=Cine.lancer(self); var j:=joueur; j.arbre.active=false; j.perso.jouer("Crucifie",0); j.perso.p_umna("energie",.0); j.perso.regard(0); j.noeud_lumiere.light_energy=0; j.vis.rotation.y=PI; coque=Decor.scene("coque").instantiate(); add_child(coque); coque.scale=Vector3.ONE*1.22; coque.rotation.y=0; var mo:=ShaderMaterial.new(); mo.shader=load("res://shaders/coque.gdshader"); mo.set_shader_parameter("bruit",Fx.bruit); var ec:Array=coque.find_children("*","MeshInstance3D",true,false); for m in ec: m.material_override=mo
	var v:=Vector3(0,1.6,0); Jeu.hud.voile(0,1.6)
	await c.plan(Vector3(26,14,34),v+Vector3(0,3,-20),Vector3(9,4.5,16),v+Vector3(0,.6,0),5.0,58,46)
	var lu:=OmniLight3D.new(); lu.light_color=Fx.ROUGE; lu.omni_range=9; lu.light_energy=0; add_child(lu); lu.position=Vector3(0,1.6,.4); var tw:=lu.create_tween().set_parallel(); tw.tween_method(func(x): mo.set_shader_parameter("fissure",x); lu.light_energy=x*5,0.0,1.0,5.0); Son.joue("coeur_battement",2)
	c.dire("m13"); await c.plan(Vector3(1.2,1.9,4.4),v+Vector3(0,.35,0),Vector3(.35,2.25,2.5),v+Vector3(0,.68,0),3.4,40,34)
	j.perso.regard(9); create_tween().tween_method(func(x): j.perso.p_umna("energie",x),0.0,3.0,1.2); Son.joue("yeux",2); Fx.secousse(.35,1.6)
	var sk:Skeleton3D=j.perso.find_children("*","Skeleton3D",true,false)[0]; var tt:Vector3=(sk.global_transform*sk.get_bone_global_pose(sk.find_bone("Head"))).origin+Vector3(0,.10,.06); mo.set_shader_parameter("proche",1.12)
	await c.plan(tt+Vector3(.42,-.46,1.30),tt,tt+Vector3(.16,-.40,1.12),tt+Vector3(0,.02,0),1.7,38,32); mo.set_shader_parameter("proche",0.0)
	# la pierre éclate
	Son.joue("explosion",5); Son.joue("rugissement",4); Jeu.vibrer(200); Fx.explosion(v,6); Fx.onde(Vector3.ZERO,22,Fx.ROUGE,1.2); Fx.onde(v,14,Fx.BLANC,.7); Fx.secousse(1.1,.8); j.perso.jouer("Cri",.1,.85,true); lu.light_energy=9; lu.create_tween().tween_property(lu,"light_energy",0.0,1.5)
	var vit:=[]; for m in ec: var d:Vector3=(m.get_aabb().get_center()-Vector3(0,1.4,0)); vit.append([d.normalized()*randf_range(7,19)+Vector3(0,randf_range(1,7),0),Vector3(randf(),randf(),randf())*7])
	var an:=func(): 
		var t:=0.0
		while t<3.2 and is_inside_tree():
			var dt:=get_process_delta_time(); t+=dt; for i in ec.size(): if is_instance_valid(ec[i]): vit[i][0].y-=13*dt; ec[i].position+=vit[i][0]*dt; ec[i].rotation+=vit[i][1]*dt
			await get_tree().process_frame
		if is_instance_valid(coque): coque.queue_free()
	an.call(); for ch in chaines: var w=ch.create_tween(); w.tween_property(ch,"position:y",ch.position.y-60,2.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); w.tween_callback(ch.queue_free)
	await c.plan(Vector3(2.4,.9,5.2),v+Vector3(0,.5,0),Vector3(3.6,1.4,8.5),v+Vector3(0,.8,0),2.9,52,58)
	j.perso.jouer("Mo_Repos",.5); create_tween().tween_method(func(x): j.perso.p_umna("energie",x),3.0,.85,1.5); j.perso.regard(5); j.noeud_lumiere.light_energy=1.4; c.dire("p01")
	await c.plan(Vector3(-1.1,1.5,2.9),v+Vector3(0,.4,0),Vector3(-1.6,2.1,3.4),v+Vector3(0,.6,0),5.6,42,42)
	c.dire("p02"); await c.plan(Vector3(3,5,15),Vector3(0,20,-150),Vector3(3,7,12),Vector3(2,34,-282),5.4,55,30)
	if is_instance_valid(lu): lu.queue_free()
	if is_instance_valid(coque) and c.saute: coque.queue_free()
	for ch in chaines: if is_instance_valid(ch) and c.saute: ch.visible=false
	j.perso.p_umna("energie",.85); j.perso.regard(5); j.arbre.active=true; j.vis.rotation.y=0; camr.lacet=0; Jeu.hud.fond.color.a=0; c.fin(); _lever(0); _cap(1); Jeu.hud.titre("La Prison","Cent cinquante milliards d'années plus tard"); Jeu.hud.tuto="Pouce gauche : marcher. Pouce droit : regarder. Saute de pierre en pierre."
func _cine_gardes()->void:
	var c:=_p(1); _pop(["sentinelle","sentinelle","sentinelle"],c+Vector3(0,0,-6),6); for e in vague: e.fixe=true
	var k:=Cine.lancer(self); joueur.vis.rotation.y=atan2(joueur.global_position.x-c.x,joueur.global_position.z-c.z); k.dire("p03"); await k.plan(c+Vector3(-9,1.4,2),c+Vector3(0,2,-6),c+Vector3(7,1.8,1),c+Vector3(0,2,-7),5.4,50,46); var j:=joueur.global_position; var f:=joueur.avant(); k.dire("p04"); await k.plan(j+f*3.2+Vector3(.6,1.5,0),j+Vector3(0,2.0,0),j+f*2.5+Vector3(.3,1.8,0),j+Vector3(0,2.1,0),6.0,40,36); k.fin(); for e in vague: if is_instance_valid(e): e.fixe=false
	camr.lacet=joueur.vis.rotation.y
func _korvane()->void:
	var c:=_p(5); korv=Juge.naitre("korvane"); add_child(korv); korv.global_position=c+Vector3(0,0,-4); korv.origine=korv.global_position; korv.centre_arene=c; korv.rayon_arene=25; korv.meurt.connect(_mort_etre); korv.rotation.y=PI; boss=korv; korv.vaincu.connect(_korvane_mort); korv.phase_change.connect(func(_n): Son.dire("p09",true))
	var k:=Cine.lancer(self); joueur.global_position=c+Vector3(0,0,14); joueur.vis.rotation.y=0; korv.perso.jouer("Sword_Idle"); k.dire("p08"); await k.plan(c+Vector3(1.0,1.9,17.4),c+Vector3(0,3,-4),c+Vector3(1.8,2.4,18.5),c+Vector3(0,2.4,-4),5.6,44,40); korv.perso.jouer("Juge_Pointe",.2); k.dire("p07"); await k.plan(c+Vector3(2.2,1.2,1.5),c+Vector3(0,3.4,-4),c+Vector3(-1.2,1.6,1.8),c+Vector3(0,3.5,-4),4.4,46,40); k.fin(); camr.lacet=0; korv.reveiller(); objectif="Affronte Korvane, le Geôlier."; repere=Vector3.INF; Jeu.hud.titre("Korvane","Le Geôlier")
func _korvane_mort()->void:
	_musique_off(); await get_tree().create_timer(1.6).timeout; var k:=Cine.lancer(self); var p:=korv.global_position; var f:=korv.avant(); joueur.global_position=p+f*4.0; joueur.global_position.y=_p(5).y; joueur.vis.rotation.y=atan2(-(p-joueur.global_position).x,-(p-joueur.global_position).z); joueur.etat=Joueur.SOL
	k.dire("p10"); await k.plan(p+f*3.4+Vector3(1.8,1.2,0),p+Vector3(0,1.6,0),p+f*2.8+Vector3(1.2,1.5,0),p+Vector3(0,1.7,0),7.6,44,36); korv.cendres(); await k.plan(p+f*7+Vector3(3,1.0,2),p+Vector3(0,1.6,0),p+f*8+Vector3(3,2.6,2),p+Vector3(0,2,0),2.6,48,50); k.fin(); _cap(6); joueur.vie=Jeu.vie_max(); _apres_korvane()
func _musique_off()->void: mus_calme=""; Son.musique("",1.5)
func _apres_korvane()->void: Jeu.hud.voile(0,.5); mus_calme="coeur"; objectif="Reprends ton Cœur."; repere=coeur.global_position-Vector3(0,3,0); Son.dire("p11"); pret_coeur=true; Jeu.hud.montre(true)
var pret_coeur:=false
func interactions()->Array: return [{"pos":coeur.global_position-Vector3(0,3.4,0),"texte":"Reprendre le Cœur","rayon":6.5,"id":"coeur","ic":"fusion"}] if pret_coeur else []
func interagir(_i:Dictionary)->void:
	pret_coeur=false; var k:=Cine.lancer(self); var j:=joueur; var c:=_p(5)+Vector3(0,0,-7); j.global_position=c; j.vis.rotation.y=PI; j.etat=Joueur.SOL; j.arbre.active=false; j.perso.jouer("Coeur",.3); var h:=coeur.global_position; coeur.reparent(self); var tw:=create_tween(); tw.tween_interval(.8); tw.tween_property(coeur,"global_position",c+Vector3(0,2.1,1.0),1.7).set_trans(Tween.TRANS_QUAD); 
	for a in anneaux.slice(3): create_tween().tween_property(a,"scale",Vector3.ONE*.01,1.2)
	await k.plan(h+Vector3(3,1,8),h,c+Vector3(2.6,1.6,4.6),c+Vector3(0,1.9,.6),2.6,50,44)
	Son.joue("fusion",3); var t2:=create_tween().set_parallel(); t2.tween_property(coeur,"global_position",c+Vector3(0,1.75,.25),1.1); t2.tween_method(func(x): j.perso.p_umna("coeur",x),0.0,1.6,1.1); t2.tween_method(func(x): j.perso.p_umna("energie",x),.85,3.2,1.4); await k.plan(c+Vector3(1.4,1.8,3.0),c+Vector3(0,1.75,0),c+Vector3(.6,2.0,2.3),c+Vector3(0,1.8,0),1.3,40,34); coeur.visible=false; lum_c.visible=false; Fx.explosion(c+Vector3(0,1.7,0),7); Fx.onde(c,30,Fx.ROUGE,1.4); Fx.secousse(1,.6); j.perso.jouer("Cri",.15,.9,true); Son.joue("rugissement",4); Jeu.vibrer(150)
	await k.plan(c+Vector3(-2.5,.8,5),c+Vector3(0,1.8,0),c+Vector3(-4,1.6,9),c+Vector3(0,2.4,0),2.4,54,60); Jeu.d.coeur=true; k.dire("p12"); j.perso.jouer("Mo_Repos",.5); await k.plan(c+Vector3(.9,2.1,2.5),c+Vector3(0,2,0),c+Vector3(.4,2.2,2.1),c+Vector3(0,2.05,0),5.8,38,34); k.dire("p13"); await k.plan(c+Vector3(-3,3,6),c+Vector3(0,2,0),c+Vector3(-9,9,16),c+Vector3(0,8,-40),6.4,48,60)
	coeur.visible=false; lum_c.visible=false; Jeu.d.coeur=true; j.arbre.active=true; j.vis.rotation.y=0; j.apparence(); j.vie=Jeu.vie_max(); k.fin(); camr.lacet=0; Jeu.sauver(); _lancer_evasion()
func _lancer_evasion()->void:
	evasion=true; mus_calme="evasion"; var c:=_p(5); breche=Node3D.new(); add_child(breche); breche.global_position=c+Vector3(-30,60,-520); var q:=MeshInstance3D.new(); var m:=QuadMesh.new(); m.size=Vector2(60,60); var sm:=ShaderMaterial.new(); sm.shader=load("res://shaders/breche.gdshader"); sm.set_shader_parameter("bruit",Fx.bruit); m.material=sm; q.mesh=m; breche.add_child(q); var a:=Decor.pose(breche,"anneau",Vector3.ZERO,0,7.5,Vector3.ZERO,5); a.rotation.x=PI/2
	objectif="Envole-toi. Traverse la brèche avant que tout s'effondre."; repere=breche.global_position; Jeu.hud.titre("L'Évasion","Le Cœur te rend le ciel"); Jeu.hud.tuto="Garde le doigt sur le saut : tu t'envoles. Joystick à fond pour accélérer."; reapparition=c+Vector3(0,0,6)
	for i in 12: var p:=c.lerp(breche.global_position,(i+1.5)/14.0)+Vector3(randf_range(-26,26),randf_range(-16,16),0); var e:=apparait("veilleur",Vector3(p.x,p.y,p.z),1,false); e.global_position=p; e.origine=p; e.fixe=true; e.set_meta("libre",p)
var ef:=0.0
func _evasion(dt:float)->void:
	ef-=dt
	if ef<=0:
		ef=.9; var i:=randi()%5; var p:=_p(i)+Vector3(randf_range(-20,20),0,randf_range(-20,20)); Fx.explosion(p,8,Fx.OR); var q:=joueur.global_position+Vector3(randf_range(-30,30),randf_range(-14,18),-40-randf()*40); Fx.fumee(q,2.5,Color(.12,.06,.05)); Fx.debris(q,1.6,3); if joueur.etat==Joueur.VOL: Jeu.hud.tuto=""
	if joueur.global_position.distance_to(breche.global_position)<24: evasion=false; _sortie()
func _sortie()->void:
	Jeu.en_cine=true; Son.joue("fusion",2); Jeu.hud.fond.color=Color(1,.96,.92,0); await Jeu.hud.voile(1,.7); Jeu.en_cine=false; Jeu.d.chapitre=3; Jeu.d.etape=0; Jeu.sauver(); termine.emit(3)
func _pieds(p:Vector3,a:float)->void: # les piliers des arches arrêtent le joueur et la caméra
	for s in [-1,1]: Decor.boite(self,p+Basis(Vector3.UP,a)*Vector3(s*4.92,3.4,0),Vector3(2.25,7.2,2.2),a)
