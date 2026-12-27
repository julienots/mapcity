class_name Monde extends Niveau
## Chapitre 3 et après : la Terre, ouverte.
const R_AR:={"iskara":34.0,"vespre":30.0,"othmar":36.0}; const DON:={"iskara":"temps","othmar":"meteore","vespre":""}
const PHRASES:={"peur":["Ne me faites pas de mal… j'ai des enfants.","Je ferai ce que vous voudrez. Mais partez.","Mes jambes ne bougent plus.","Je n'ai rien vu. Je ne dirai rien."],"fier":["Cette terre est à ma famille. Dégage.","J'ai vu pire que toi. Enfin… je crois.","Personne ne me donne d'ordre ici.","Tu saignes, au moins ?"],"croyant":["Les Juges nous ont promis la paix. Vous venez d'eux ?","Je prie les Cinq tous les soirs. Ils ne répondent jamais.","C'est écrit que le ciel s'ouvrirait.","Êtes-vous la fin, ou le début ?"]}
const REPONSES:=[["fidele","Promettre","« Plus de peur. Plus de choix. »","peur"],["juge","Ordonner","« À genoux. Maintenant. »","fier"],["regard","Révéler","« Tes Juges t'ont menti. »","croyant"],["saut","Laisser partir","« Fuis, alors. Raconte-leur. »",""]]
var terre:Terre; var info:Dictionary; var sceaux:Dictionary={}; var peuple:={}; var camps:={}; var faille=null; var objets:Array=[]; var pose_t:=0.0; var peu:=0.0; var villes:Array=[]; var comete:Node3D; var symb:MeshInstance3D; var portail:Node3D; var siege:=0; var siege_e:Array=[]; var attaque:Array=[]; var revenu:=0.0; var nuit_faite:=false; var errant=null; var jour_n:=0; var brul:Array=[]; var bi:=0; var barriere:=0.0; var arene:=""; var occupe:=false; var piliers:={}; var alerte_v:=0.0; var auto:=0.0; var meteo:=0.0; var armee:Array=[]; var failles_n:={}
func ressources()->Array:
	var r:=["res://assets/anims/anims.res","res://assets/tex/sol_a.png","res://assets/tex/sol_n.png","res://assets/monde/biomes.png","res://assets/monde/relief.png","res://assets/veg/herbe.png","res://assets/veg/bouquet.png","res://assets/veg/branche_sapin.png"]
	for n in ["maison_a","maison_b","maison_c","chapelle","covered_car","street_lamp_01","sceau","coeur","oeil","pilier","arche","namaqualand_boulder_02","namaqualand_boulder_05","fern_02","lame","stone_fire_pit","concrete_road_barrier","Barrel_01","wooden_crate_01","moon_rock_01","moon_rock_03","anneau"]: r.append("res://assets/decor/%s.glb"%n)
	for n in ["umna","sentinelle","soldat","civil_h1","civil_h2","civil_f1","civil_f2","maelle","iskara","vespre","othmar","colosse"]:
		r.append("res://assets/chars/%s.glb"%n); r.append("res://assets/chars/%s_n.png"%n); if n!="umna": r.append("res://assets/chars/%s_a.png"%n)
	for t in 6: r.append("res://assets/tex/fac%d_a.jpg"%t); r.append("res://assets/tex/fac%d_n.jpg"%t)
	return r
# --- terrain
func sol(p:Vector3)->float: return maxf(.02,terre.sol(p.x,p.z))
func pousser(p:Vector3,r:float)->Vector3: return terre.pousser(p,r)
func qualite(q:int)->void: terre.qualite(q)
func limites(j)->void:
	var p:Vector3=j.global_position; var d:=Vector2(p.x,p.z).length(); if d>1080: var v:=Vector2(p.x,p.z)/d*1080; j.global_position.x=v.x; j.global_position.z=v.y; _dis("","Il n'y a rien là-bas. Pas encore.")
	if p.y>330: j.global_position.y=330; j.velocity.y=minf(0,j.velocity.y)
	if boss and is_instance_valid(boss) and boss.vivant and boss.alerte: # on ne quitte pas un jugement
		var c:Vector3=boss.centre_arene; var v:=Vector2(p.x-c.x,p.z-c.z); var R:float=boss.rayon_arene+8
		if v.length()>R: v=v.normalized()*R; j.global_position.x=c.x+v.x; j.global_position.z=c.z+v.y; barriere-=.02; if barriere<=0: barriere=.5; Fx.onde(j.centre(),4,Fx.OR,.4,Vector3(-v.x,0,-v.y).normalized())
		if p.y>sol(p)+34: j.global_position.y=sol(p)+34
var _dt:=0.0
func _dis(a:String,b:String,d:=1.6)->void: if Time.get_ticks_msec()-_dt>4000: _dt=Time.get_ticks_msec(); Jeu.message.emit(a,b,d)
func brulure(p:Vector3,r:float)->void:
	if brul.size()<10: var d:=Decal.new(); var g:=Gradient.new(); g.set_color(0,Color(.02,.015,.015,.95)); g.set_color(1,Color(.02,.015,.015,0)); g.add_point(.55,Color(.03,.02,.02,.8)); var t:=GradientTexture2D.new(); t.gradient=g; t.fill=GradientTexture2D.FILL_RADIAL; t.fill_from=Vector2(.5,.5); t.fill_to=Vector2(1,.5); d.texture_albedo=t; d.upper_fade=.3; d.lower_fade=.3; add_child(d); brul.append(d)
	var d2:Decal=brul[bi%brul.size()]; bi+=1; d2.size=Vector3(r*2.4,10,r*2.4); d2.global_position=Vector3(p.x,sol(p),p.z)
func frapper(p:Vector3,r:float,d:float)->bool:
	var n:=terre.frapper(p,r,d)
	if n>0 and d>20: Fx.fumee(p,1.0,Color(.42,.38,.34)); Fx.debris(p,.6,1.2); alerte_v=30
	for k in sceaux:
		var s=sceaux[k]; if s.mort: continue
		var v:Vector3=s.p-p; v.y=0; if v.length()<r+3.4 and p.y<s.p.y+13: s.pv-=d; n+=1; s.barre=3.0; Fx.etincelles(p,Fx.OR,1.0); Fx.boule(s.p+Vector3(0,5,0),4,Fx.OR,.2); if s.pv<=0: _sceau_tombe(k)
	return n>0
# --- construction
func construire()->void:
	mus_calme="terre"; mus_combat="combat"; mus_boss="boss"; var cm:=ciel("ciel_terre"); env.fog_enabled=true; env.fog_sky_affect=0.0; env.fog_aerial_perspective=.75; env.fog_sun_scatter=.05; env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	cinema.pf.set_shader_parameter("relief",1.0); terre=Terre.new(); terre.env=env; terre.ciel=cm; add_child(terre); await terre.construire(); info=terre.info; cinema.pf.set_shader_parameter("hauteurs",terre.ter.tex)
	for q in ["iskara","vespre","othmar"]:
		var i:=0
		for s in info.sceaux[q]:
			var k:="%s%d"%[q,i]; i+=1; var p:=Vector3(s[0],terre.sol(s[0],s[1])-.4,s[1]); var o:={"p":p,"q":q,"pv":420.0,"pvm":420.0,"mort":Jeu.d.sceaux.has(k),"barre":0.0,"gardes":[],"f":null,"n":null}; sceaux[k]=o; if not o.mort: o.n=Decor.pose(self,"sceau",p,i*1.1,1.25,Vector3(7,3,7),4.0); o.n.set_meta("c",get_child(get_child_count()-1)); o.f=_faisceau(p,Fx.OR,1.6)
		var c=info.points[q]; var y:=terre.sol(c[0],c[1]); var R:float=R_AR[q]; var l:=[]; var a:=Decor.pose(self,"anneau",Vector3(c[0],y+.02,c[1]),0,R/4.2,Vector3.ZERO,2.4); a.scale.y*=.35
		for j in 10: var an:=j*TAU/10; var p:=Vector3(c[0]+cos(an)*(R+4),0,c[1]+sin(an)*(R+4)); p.y=terre.sol(p.x,p.z)-.2; var o:=Decor.pose(self,"pilier" if j%5!=0 else "arche",p,-an+(PI/2 if j%5==0 else 0.0),1.15 if j%5!=0 else 1.0,Vector3.ZERO if j%5==0 else Vector3(3,14,3),3.0); o.position.y-=(3.0 if j%3==1 else 0.0); l.append(o)
		piliers[q]=l; if not Jeu.d.juges.has(q): var f:=_faisceau(Vector3(c[0],y,c[1]),Color(1,.8,.5),4.0); f.visible=false; piliers[q+"_f"]=f
	for i in info.camps.size(): _camp_decor(i)
	for i in info.failles.size():
		var s=info.failles[i]; var p:=Vector3(s[0],terre.sol(s[0],s[1]),s[1]); var q:=MeshInstance3D.new(); var m:=QuadMesh.new(); m.size=Vector2(4.5,9); var sm:=ShaderMaterial.new(); sm.shader=load("res://shaders/faille.gdshader"); sm.set_shader_parameter("bruit",Fx.bruit); m.material=sm; q.mesh=m; add_child(q); q.position=p+Vector3(0,4.6,0); q.cast_shadow=0; q.visibility_range_end=500; for k in 5: var a:=k*TAU/5; Decor.pose(self,"moon_rock_03",p+Vector3(cos(a)*4,-.2,sin(a)*4),a,2.4)
		failles_n[i]=q; q.visible=not Jeu.d.failles.has(i) or Jeu.d.fin!=""
	var mc:=ShaderMaterial.new(); mc.shader=load("res://shaders/coeur.gdshader"); mc.set_shader_parameter("bruit",Fx.bruit)
	for i in info.souvenirs.size():
		if not Jeu.d.souvenirs.has(i): var s=info.souvenirs[i]; _objet("souvenir",i,Vector3(s[0],terre.sol(s[0],s[1])+1.6,s[1]),mc,Vector3(2.6,3.4,2.6))
	for i in info.coffres.size():
		if not Jeu.d.coffres.has(i): var s=info.coffres[i]; _objet("coffre",i,Vector3(s[0],terre.sol(s[0],s[1])+.9,s[1]),mc,Vector3(1.7,2.0,1.7))
	for v in info.villages: if Jeu.d.villages.get(v,0)>=8: _soumis(v)
	var dep:=Vector3(info.points.arrivee[0],0,info.points.arrivee[1]); if Jeu.d.pos.size()==3: dep=Vector3(Jeu.d.pos[0],Jeu.d.pos[1],Jeu.d.pos[2])
	dep.y=maxf(sol(dep),dep.y); creer_joueur(dep)
	if int(Jeu.d.etape)>=5 and not Jeu.d.symbiote: _poser_comete()
	if int(Jeu.d.etape)==9: _poser_portail()
func _objet(t:String,i:int,p:Vector3,m:Material,e:Vector3)->void: var o:=MeshInstance3D.new(); o.mesh=Fx.eclat_mesh(); o.material_override=m; o.scale=e*1.4; add_child(o); o.position=p; o.visibility_range_end=260; objets.append({"t":t,"i":i,"n":o,"p":p}); var f:=_faisceau(p-Vector3(0,1,0),Fx.ROUGE,.22 if t=="coffre" else .5,26.0 if t=="coffre" else 90.0); f.visibility_range_end=240 if t=="coffre" else 420; objets[-1]["f"]=f
func _faisceau(p:Vector3,c:Color,r:float,h:=260.0)->MeshInstance3D:
	var m:=MeshInstance3D.new(); var q:=QuadMesh.new(); q.size=Vector2(2,1); var s:=ShaderMaterial.new(); s.shader=load("res://shaders/faisceau.gdshader"); s.set_shader_parameter("couleur",c); q.material=s; m.mesh=q; m.scale=Vector3(r,h,r); m.position=p+Vector3(0,h*.5,0); m.cast_shadow=0; m.custom_aabb=AABB(Vector3(-2,-1,-2),Vector3(4,2,4)); add_child(m); return m
static var _tn:ArrayMesh
func _tente()->ArrayMesh: # toile tendue sur deux mâts : elle creuse entre les piquets, l'entrée bâille
	if _tn: return _tn
	var st:=SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var pan:=func(f:Callable,nu:int,nv:int)->void:
		for i in nu: for j in nv:
			for q in [[0,0],[1,0],[1,1],[0,0],[1,1],[0,1]]: var u:float=(i+q[0])/float(nu); var v:float=(j+q[1])/float(nv); st.set_uv(Vector2(u,v)); st.add_vertex(f.call(u,v))
	for s in [-1.0,1.0]:
		pan.call(func(u:float,v:float)->Vector3: var pi_:float=absf(sin(u*PI*4.0)); return Vector3(s*(2.25*v-.24*sin(PI*v)*(.55+.45*pi_)),2.75*(1.0-v)-.16*sin(PI*u)*(1.0-v)-.10-.10*v*(1.0-pi_)*-1.0,(u-.5)*6.0*(1.0+.05*v)),24,8)
		pan.call(func(u:float,v:float)->Vector3: return Vector3(s*2.25*v*u,2.75*(1.0-v)-.10,-3.0-.15*v-.10*sin(PI*u)*v),6,6)
		pan.call(func(u:float,v:float)->Vector3: var o:=lerpf(.12+.62*v,1.0,u); return Vector3(s*2.25*v*o,2.75*(1.0-v)-.10,3.0+.15*v+.16*sin(u*PI*2.5)*v),8,6)
	st.index(); st.generate_normals(); _tn=st.commit(); return _tn
func _camp_decor(i:int)->void:
	var c=info.camps[i]; var p:=Vector3(c[0],0,c[1]); p.y=terre.sol(p.x,p.z); var mt:=ShaderMaterial.new(); mt.shader=load("res://shaders/toile.gdshader"); mt.set_shader_parameter("bruit",Fx.bruit)
	for k in 3: var a:=k*TAU/3+i; var t:=MeshInstance3D.new(); t.mesh=_tente(); t.material_override=mt; add_child(t); var q:=p+Vector3(cos(a)*8,0,sin(a)*8); q.y=terre.sol(q.x,q.z); t.position=q; t.rotation.y=a+.35; var n:=terre.ter.normale(q.x,q.z); t.basis=Basis(Quaternion(Vector3.UP,n))*t.basis; t.visibility_range_end=300; for u in [-1.5,1.5]: var w:=t.to_global(Vector3(0,0,u)); terre._inscrire(w.x,w.z,2.6,{"rond":true,"x":w.x,"z":w.z,"r":1.9}) # on contourne la tente
	for k in 8: var a:=k*TAU/8+.3; var q:=p+Vector3(cos(a)*15,0,sin(a)*15); q.y=terre.sol(q.x,q.z)-.05; var b:=Decor.pose(self,"concrete_road_barrier",q,-a+PI/2,1.5,Vector3(2.2,1.2,1)); for m in b.find_children("*","MeshInstance3D",true,false): m.visibility_range_end=200
	for k in 3: var q:=p+Vector3(randf_range(-4,4),0,randf_range(-4,4)); q.y=terre.sol(q.x,q.z); Decor.pose(self,"Barrel_01" if k<2 else "wooden_crate_01",q,k,1.2)
	if not Jeu.d.camps.has(i): camps[i]={"f":_faisceau(p,Color(.95,.95,1),.5,70),"p":p,"l":[],"on":false}
# --- départ
func demarrer()->void:
	actif=true; joueur.apparence(); for t in Jeu.d.fideles: _suivant(t,joueur.global_position+Vector3(randf_range(-4,4),0,randf_range(-4,4)))
	var e:=int(Jeu.d.etape)
	if e==0: await _arrivee()
	else:
		if e==3: Jeu.d.etape=2
		if e==8: Jeu.d.etape=7
		Jeu.hud.voile(0,1.0); _maj()
		if e==10 and Jeu.d.fin!="" and not Jeu.d.get("apres_vu",false): Jeu.d["apres_vu"]=true; Jeu.hud.titre("Le monde est à toi","Les Failles se rouvrent, plus profondes chaque fois")
	Jeu.hud.montre(true)
func _suivant(t:String,p:Vector3)->Etre: var e:=apparait(t,p,0,false); e.suit=true; e.rang_suite=fideles.size(); fideles.append(e); return e
func _mort_etre(e)->void:
	super(e)
	if e.camp==0 and e.suit: Jeu.d.fideles.erase(e.type)
	if e.camp==2: alerte_v=40; for o in Jeu.etres: if o.camp==2: o.fuir(e.global_position)
	if e.camp==2: Son.parfois("c17",25)
func _maj()->void: # objectif et repère
	var e:=int(Jeu.d.etape); repere=Vector3.INF; var P:=func(a)->Vector3: return Vector3(a[0],terre.sol(a[0],a[1]),a[1])
	match e:
		1: objectif="Marche vers Valombre, le village."; repere=P.call(info.villages.Valombre)
		2: objectif="Parle aux habitants et ensorcelles-en trois (%d/3)."%mini(3,int(Jeu.d.envoutes)); _repere_civil()
		3: objectif="La Légion attaque. Ne laisse personne debout."
		4,6: _objectif_juges()
		5: objectif="Quelque chose est tombé au sud. Ça t'appelle."; repere=P.call(info.points.comete)
		7: var n:=maxi(1,12-int(Jeu.d.envoutes)); objectif="Lève ton armée : ensorcelle encore %d âme%s."%[n,"s" if n>1 else ""]; _repere_civil()
		8: objectif="Prends la Cité."
		9: objectif="Le ciel est ouvert. Monte au Tribunal."; repere=P.call([info.cite[0],info.cite[1]])
		10: objectif=_libre()
	Jeu.quete_change.emit()
func _libre()->String:
	var n:=0; for i in info.failles.size(): if failles_n[i].visible: var p:=Vector3(info.failles[i][0],0,info.failles[i][1]); if repere==Vector3.INF or p.distance_to(joueur.global_position)<repere.distance_to(joueur.global_position): p.y=sol(p); repere=p
	n=int(Jeu.d.faille_max); return "Ouvre une première Faille." if n==0 else "Failles : profondeur %d atteinte. Ouvre la suivante."%n
func _repere_civil()->void:
	var b=null; var bd:=INF
	for x in Jeu.etres: if x.vivant and x.camp==2 and x.K.get("civil",false): var d:float=x.global_position.distance_to(joueur.global_position); if d<bd: bd=d; b=x
	if b and bd<140: repere=b.global_position; return
	for v in info.villages: var c=info.villages[v]; if int(Jeu.d.villages.get(v,0))<12: var p:=Vector3(c[0],sol(Vector3(c[0],0,c[1])),c[1]); var d:=p.distance_to(joueur.global_position); if d<bd: bd=d; repere=p
func _objectif_juges()->void:
	var b:=""; var bd:=INF
	for q in ["iskara","vespre","othmar"]:
		if Jeu.d.juges.has(q): continue
		var n:=0; for i in 3: if sceaux["%s%d"%[q,i]].mort: n+=1
		piliers[q+"_f"].visible=n==3
		if n==3: var c=info.points[q]; var p:=Vector3(c[0],terre.sol(c[0],c[1]),c[1]); var d:=p.distance_to(joueur.global_position)*.6; if d<bd: bd=d; b="Les Sceaux %s sont brisés. Va %s chercher."%[_de(q),"la" if q=="iskara" else "le"]; repere=p
		if n<3: for i in 3: var s=sceaux["%s%d"%[q,i]]; if not s.mort: var d:float=s.p.distance_to(joueur.global_position); if d<bd: bd=d; b="Brise les Sceaux %s (%d/3)."%[_de(q),n]; repere=s.p
	objectif=b
func _de(q:String)->String: return ("de " if q=="vespre" else "d'")+q.capitalize()
func _etape(n:int)->void: Jeu.d.etape=n; Jeu.sauver(); _maj()
# --- boucle
func _process(dt:float)->void:
	super(dt)
	if not is_instance_valid(joueur): return
	if actif: Jeu.d.heure=fposmod(Jeu.d.heure+dt/960.0,1.0)
	meteo+=dt; terre.couvert=lerpf(terre.couvert,clampf(.45+.42*sin(meteo*.0071)+.22*sin(meteo*.0193+2),.1,1.0),dt*.05); terre.heure(Jeu.d.heure,dt); joueur.noeud_lumiere.light_energy=.45+.45*terre.nuit; Son.boucle("pluie",-14.0 if terre.couvert>.80 else -60.0); Son.boucle("nature",(-27.0 if terre.nuit<.5 else -60.0)-clampf(joueur.global_position.y-sol(joueur.global_position),0,40)*.6); Son.boucle("grillons",-19.0 if terre.nuit>=.5 else -60.0)
	if mus_calme in ["terre","terre_nuit"]: mus_calme="terre_nuit" if terre.nuit>.5 else "terre"
	for o in objets: o.n.rotation.y+=dt*1.3
	if not actif or Jeu.en_cine: return
	var p:=joueur.global_position; pose_t-=dt; peu-=dt; alerte_v=maxf(0,alerte_v-dt); revenu+=dt; auto+=dt
	if peu<=0: peu=.5; _peupler(p); _declencher(p); _ramasser(p)
	if pose_t<=0 and not occupe: pose_t=1.2; _maj()
	if revenu>10:
		revenu=0; var n:=0
		for v in Jeu.d.villages: if int(Jeu.d.villages[v])>=8: n+=1
		if n>0: Jeu.gagner(n)
	if auto>45: auto=0; if en_combat<=0 and joueur.vivant: Jeu.sauver()
	if joueur.vivant and en_combat<=0 and joueur.etat==Joueur.SOL and not(boss and is_instance_valid(boss)): reapparition=p
	for k in sceaux: sceaux[k].barre=maxf(0,sceaux[k].barre-dt)
func _ramasser(p:Vector3)->void:
	for o in objets.duplicate():
		if o.p.distance_to(joueur.centre())<3.6+(2.0 if joueur.etat==Joueur.VOL else 0.0):
			objets.erase(o); o.n.queue_free(); o.f.queue_free(); Fx.explosion(o.p,2.5,Fx.ROUGE); Fx.orbes(o.p,8); Jeu.d[o.t+"s"].append(o.i)
			if o.t=="coffre": var n:=35+6*int(Jeu.d.niv); Jeu.gagner(n); Jeu.message.emit("","Éclat d'essence : +%d   (%d/24)"%[n,Jeu.d.coffres.size()],2.4); Son.joue("coffre")
			else: Jeu.gagner(90); Son.joue("souvenir"); Son.dire("r0%d"%Jeu.d.souvenirs.size(),true); Jeu.message.emit("Souvenir %d sur 8"%Jeu.d.souvenirs.size(),"Un morceau de toi te revient. +90 essence.",4.0)
			if Jeu.d.coffres.size()==24 and o.t=="coffre": Jeu.gagner(600); Jeu.message.emit("Tous les éclats","L'essence du monde entier est à toi. +600.",4.0)
			Jeu.sauver()
func _peupler(p:Vector3)->void:
	for v in info.villages:
		var c=info.villages[v]; var d:=Vector2(p.x-c[0],p.z-c[1]).length()
		if d<165 and not peuple.has(v):
			var l:=[]; var n:=int(Jeu.d.villages.get(v,0))
			for i in 12: var a:=i*2.4; var r:float=c[2]*(.24+.05*(i%6)); var q:=pousser(Vector3(c[0]+cos(a)*r,0,c[1]+sin(a)*r),1.0); var e:=apparait(["civil_h1","civil_f1","civil_h2","civil_f2"][i%4],q,0 if i<n else 2,false); e.village=v; e.set_meta("temp",["peur","fier","croyant"][(i*7+v.length())%3]); e.rotation.y=randf()*6; l.append(e)
			peuple[v]=l; if n<8 and not Jeu.d.has("vu_"+v): Jeu.d["vu_"+v]=true; Jeu.hud.titre(v,"Douze âmes libres")
		elif d>240 and peuple.has(v):
			for e in peuple[v]: if is_instance_valid(e) and not e.suit: e.queue_free()
			peuple.erase(v)
	# la Cité : passants et patrouilles autour de toi
	var c2=info.cite
	if absf(p.x-c2[0])<250 and absf(p.z-c2[1])<250 and siege==0:
		villes=villes.filter(func(e): return is_instance_valid(e) and e.vivant); var nc:=0; var ns:=0
		for e in villes: 
			if e.suit: continue
			if e.camp==1: ns+=1
			else: nc+=1
			if e.global_position.distance_to(p)>150: e.queue_free()
		if nc<8 or ns<(3 if alerte_v<=0 else 7):
			var a:=randf()*TAU; var q:=p+Vector3(cos(a),0,sin(a))*randf_range(42,85); if randf()<.5: q.x=c2[0]+roundf((q.x-c2[0]-28)/56.0)*56.0+28+randf_range(-4,4)
			q=pousser(q,1.2)
			if absf(q.x-c2[0])<245 and absf(q.z-c2[1])<245:
				var t:String="roquettier" if alerte_v>0 and randf()<.3 else "soldat"
				if nc<8 and (ns>=3 or randf()<.6): t=["civil_h1","civil_f1","civil_h2","civil_f2"].pick_random()
				var e:=apparait(t,q,2 if "civil" in t else 1,false); e.set_meta("temp",["peur","fier","croyant"].pick_random()); villes.append(e)
	for i in camps.keys():
		var k=camps[i]; var d:float=k.p.distance_to(p)
		if d<150 and not k.on:
			k.on=true; var n:=5+mini(4,int(Jeu.d.niv)/4); for j in n: var a:=j*TAU/n; k.l.append(apparait("roquettier" if j==0 or j==5 else "soldat",k.p+Vector3(cos(a),0,sin(a))*randf_range(4,12),1,false))
		elif d>260 and k.on:
			k.on=false
			for e in k.l: if is_instance_valid(e): e.queue_free()
			k.l.clear()
		if k.on:
			k.l=k.l.filter(func(e): return is_instance_valid(e) and e.vivant and e.camp==1)
			if k.l.is_empty(): k.f.queue_free(); camps.erase(i); Jeu.d.camps.append(i); Jeu.gagner(120+10*int(Jeu.d.niv)); Jeu.message.emit("Avant-poste rasé","La Légion recule. %d sur 8."%Jeu.d.camps.size(),3.5); Son.joue("victoire"); Jeu.sauver(); if Jeu.d.camps.size()==8: Jeu.gagner(500)
	for k in sceaux:
		var s=sceaux[k]; if s.mort: continue
		var d:float=s.p.distance_to(p)
		if d<120 and s.gardes.is_empty() and int(Jeu.d.etape)>=4:
			var n:=0
			for i in 3: if sceaux[s.q+str(i)].mort: n+=1
			var l:=["sentinelle","lancier","sentinelle","veilleur","veilleur"]; if n>=1: l.append("sentinelle"); l.append("lancier"); 
			if n>=2 or Jeu.d.juges.size()>=2: l.append("elite")
			if Jeu.d.juges.size()>=1 and n==2: l.append("colosse")
			for i in l.size(): var a:=i*TAU/l.size(); s.gardes.append(apparait(l[i],s.p+Vector3(cos(a),0,sin(a))*9,1,false))
		elif d>240 and s.gardes.size()>0:
			for e in s.gardes: if is_instance_valid(e): e.queue_free()
			s.gardes=[]
	# la nuit, un colosse erre
	if terre.nuit>.8 and not nuit_faite and int(Jeu.d.etape)>=4 and en_combat<=0 and not occupe: nuit_faite=true; var a:=randf()*TAU; var q:=p+Vector3(cos(a),0,sin(a))*75; if terre.sol(q.x,q.z)>2 and absf(q.x-info.cite[0])>260: errant=apparait("colosse",q); errant.vue=80; errant.alerte=true; apparait("sentinelle",q+Vector3(4,0,0)); apparait("sentinelle",q-Vector3(4,0,0)); Jeu.message.emit("Colosse errant","Les Juges l'envoient la nuit. Il t'a vu.",3.5)
	if terre.nuit<.2: nuit_faite=false
func _declencher(p:Vector3)->void:
	if occupe or not joueur.vivant: return
	var e:=int(Jeu.d.etape)
	if e==1 and Vector2(p.x-info.villages.Valombre[0],p.z-info.villages.Valombre[1]).length()<48: _valombre(); return
	if e==2 and int(Jeu.d.envoutes)>=3: _legion_attaque(); return
	if e==4 and Jeu.d.juges.size()>=2 and not Jeu.d.symbiote and en_combat<=0: _comete_tombe(); return
	if e==7 and int(Jeu.d.envoutes)>=12: _siege_debut(); return
	if e==8 and siege==0: _siege_debut(); return
	if e in [4,6] and boss==null:
		for q in R_AR:
			if Jeu.d.juges.has(q): continue
			var c=info.points[q]
			if Vector2(p.x-c[0],p.z-c[1]).length()<R_AR[q]*.8 and p.y<terre.sol(c[0],c[1])+40:
				if sceaux[q+"0"].mort and sceaux[q+"1"].mort and sceaux[q+"2"].mort: _juge(q); return
				else: _dis("","L'arène est scellée. Trois Sceaux la protègent.",2.5)
# --- dialogues et ensorcellement
func interactions()->Array:
	var o:=[]; if occupe or not joueur.vivant: return o
	for e in Jeu.etres:
		if e.dist_j>5 or not e.vivant: continue
		if e.camp==2 and e.etat!=Etre.E.PARLE and int(Jeu.d.etape)>=2: o.append({"pos":e.global_position,"texte":"Parler","rayon":3.8,"id":"civil","e":e,"ic":"parler"})
		elif e.camp==1 and e.type in ["soldat","roquettier"] and e.pv<e.pv_max*.45: o.append({"pos":e.global_position,"texte":"Briser sa volonté","rayon":4.5,"id":"soldat","e":e,"ic":"fidele"})
	if faille==null: for i in failles_n: if failles_n[i].visible: o.append({"pos":failles_n[i].position-Vector3(0,4.6,0),"texte":"Ouvrir la Faille","rayon":7.0,"id":"faille","i":i,"ic":"faille"})
	if symb: o.append({"pos":symb.global_position-Vector3(0,1.2,0),"texte":"Toucher","rayon":6.0,"id":"symbiote","ic":"vrilles"})
	if portail and int(Jeu.d.etape)==9: o.append({"pos":portail.position,"texte":"Monter au Tribunal","rayon":11.0,"id":"portail","ic":"juge"})
	return o
func interagir(i:Dictionary)->void:
	if occupe: return
	match i.id:
		"civil": _parler(i.e)
		"soldat": if is_instance_valid(i.e) and i.e.vivant: _prendre(i.e); Son.parfois("t08",30)
		"faille": _faille(i.i)
		"symbiote": _symbiote()
		"portail": _monter()
func _parler(e)->void:
	occupe=true; var j:=joueur; e.etat=Etre.E.PARLE; e._jouer("Idle_Talking",.3); var v:Vector3=e.global_position-j.global_position; v.y=0; v=v.normalized() if v.length()>.1 else j.avant(); j.velocity=Vector3.ZERO; j.etat=Joueur.SOL; j.vis.rotation.y=atan2(-v.x,-v.z); if v.length()>0 and e.global_position.distance_to(j.global_position)<1.7: j.global_position=e.global_position-v*1.9; j.global_position.y=sol(j.global_position)
	var c:=Cine.lancer(self,false); var s:=v.cross(Vector3.UP); var tete:Vector3=e.global_position+Vector3(0,1.55,0); var vj:=j.global_position+Vector3(0,2.1,0); var t:String=e.get_meta("temp","peur"); Son.sous_titre.emit("villageoise" if "_f" in e.type else "villageois",PHRASES[t].pick_random()); Son.joue("murmure",-6,1.15 if "_f" in e.type else .85)
	_cam_fixe(c,vj-v*.10+s*.98+Vector3(0,-.34,0),tete-Vector3(0,.20,0),31); var r:int=await Jeu.hud.demander("Que lui dis-tu ?",REPONSES); if not is_inside_tree(): return
	Son.sous_titre.emit("",""); if not is_instance_valid(e) or not e.vivant: c.fin(); occupe=false; return
	if r==3: Son.dire("t19",true) if randf()<.3 else null; c.fin(); e.etat=Etre.E.FUITE; e.but=j.global_position; e.tps=9; occupe=false; return
	var juste:bool=REPONSES[r][3]==t or e.has_meta("vu") or randf()<.18*int(Jeu.d.passifs.voix)
	if juste:
		j.anim("Envoute",1.0); Son.dire(["t05","t18","t21"][r] if int(Jeu.d.envoutes)<3 or randf()<.4 else "c03",true); create_tween().tween_method(func(x): j.perso.p_umna("energie",x),3.2,1.35,1.8); _prendre(e); if not e.has_meta("vu"): Jeu.gagner(14); Jeu.message.emit("","Mots justes : +14 essence",1.6)
		await c.plan(tete-v*.2+s*1.5+Vector3(0,.35,0)-v*2.6,vj-Vector3(0,.2,0),tete-v*.4+s*1.0+Vector3(0,.2,0)-v*2.1,tete.lerp(vj,.35),1.7,40,34); Son.parfois("t07" if "_f" in e.type else "t06",20)
		var ray:float=[0.0,0.0,5.0,9.0][int(Jeu.d.passifs.voix)]; if ray>0: for o in Jeu.proches(e.global_position,ray,0): if o.camp==2: _prendre(o)
	else:
		e.set_meta("vu",true); Jeu.message.emit("","Ces mots-là ne prennent pas. Rattrape-le.",2.2); e.etat=Etre.E.FUITE; e.but=j.global_position; e.tps=4.5; e._jouer("Hit_Chest",.1); await c.attendre(.5)
	c.fin(); camr.lacet=j.vis.rotation.y; occupe=false; _maj()
func _cam_fixe(c:Cine,p:Vector3,r:Vector3,f:float)->void: c.cam.fov=f; c.cam.global_position=p; c.cam.look_at(r)
func _prendre(e)->void:
	if e.camp==0: return
	e.ensorceler(); Jeu.d.envoutes+=1; Jeu.gagner(6); var v:String=e.village
	if fideles.size()<Jeu.fideles_max(): e.suit=true; e.rang_suite=fideles.size(); fideles.append(e); Jeu.d.fideles.append(e.type)
	if v!="":
		var n:=int(Jeu.d.villages.get(v,0))+1; Jeu.d.villages[v]=n
		if n==8: Jeu.gagner(150); Jeu.hud.titre(v+" est à toi","Huit âmes suffisent. Les autres suivront."); Son.dire("t16"); _soumis(v)
	_maj()
func _soumis(v:String)->void: var c=info.villages[v]; _faisceau(Vector3(c[0],terre.sol(c[0],c[1]),c[1]-c[2]*.16),Fx.ROUGE,1.2,180)
# --- chapitre
func _arrivee()->void:
	Jeu.d.heure=.40; var c:=Cine.lancer(self); var j:=joueur; var p:=Vector3(info.points.arrivee[0],0,info.points.arrivee[1]); p.y=sol(p); j.global_position=p; j.vis.visible=false; Jeu.hud.fond.color=Color(0,0,0,1); Jeu.hud.voile(0,1.2)
	await c.plan(Vector3(-380,250,560),Vector3(40,110,-300),Vector3(-300,170,420),Vector3(-40,70,-100),5.0,62,52); Meteore.appeler(p,9,0); Son.joue("meteore",3)
	await c.plan(p+Vector3(26,9,34),p+Vector3(10,34,10),p+Vector3(24,8,31),p+Vector3(0,2,0),1.5,60,56); j.vis.visible=true; j.arbre.active=false; j.perso.jouer("Genoux",0); Fx.secousse(1.2,1); await c.plan(p+Vector3(18,6,24),p+Vector3(0,2,0),p+Vector3(9,3,12),p+Vector3(0,1.2,0),2.6,54,46)
	j.perso.jouer("Mo_Repos",.9); j.vis.rotation.y=PI*.85; c.dire("t01"); await c.plan(p+Vector3(1.4,1.0,4.4),p+Vector3(0,1.7,0),p+Vector3(.6,1.7,3.2),p+Vector3(0,2.05,0),6.2,44,36); c.dire("t02"); await c.plan(p+Vector3(3,3.2,7),p+Vector3(-60,4,70),p+Vector3(4,5,9),p+Vector3(-110,8,130),6.4,52,46)
	j.vis.visible=true; j.arbre.active=true; j.vis.rotation.y=PI*.75; camr.lacet=PI*.75; c.fin(); _etape(1); Jeu.hud.titre("La Terre","Il a posé le pied. Le soleil s'est caché"); Jeu.hud.tuto="Garde le doigt sur le saut : tu t'envoles. Ouvre la carte en haut à droite."; await get_tree().create_timer(9).timeout; if is_inside_tree(): Jeu.hud.tuto=""
func _valombre()->void:
	occupe=true; var l:Array=peuple.get("Valombre",[]).filter(func(e): return is_instance_valid(e) and e.vivant and e.camp==2); var c:=Cine.lancer(self); var j:=joueur; j.etat=Joueur.SOL; j.global_position.y=sol(j.global_position); var jp:=j.global_position
	if l.size()>1:
		l.sort_custom(func(a,b): return a.global_position.distance_to(jp)<b.global_position.distance_to(jp)); for i in mini(4,l.size()): l[i].etat=Etre.E.PARLE; l[i]._jouer(["Idle_Talking","Idle_FoldArms","Idle","Idle_No"][i],.3); l[i].look_at(Vector3(jp.x,l[i].global_position.y,jp.z))
		var e=l[0]; var a:Vector3=e.global_position; var v:=(jp-a); v.y=0; v=v.normalized(); j.vis.rotation.y=atan2(v.x,v.z); c.dire("t03"); await c.plan(a+v*2.6+v.cross(Vector3.UP)*.8+Vector3(0,1.5,0),a+Vector3(0,1.5,0),a+v*2.0+v.cross(Vector3.UP)*.5+Vector3(0,1.55,0),a+Vector3(0,1.55,0),3.6,40,34)
		await c.plan(jp-v*4+Vector3(0,1.0,0)+v.cross(Vector3.UP)*1.0,jp+Vector3(0,2.0,0),jp-v*3.2+Vector3(0,1.3,0),jp+Vector3(0,2.15,0),3.0,40,34); var b=l[1]; var ap:Vector3=b.global_position; var w:=(jp-ap); w.y=0; w=w.normalized(); c.dire("t04"); await c.plan(ap+w*2.4+Vector3(.5,1.5,0),ap+Vector3(0,1.5,0),ap+w*2.0+Vector3(.3,1.55,0),ap+Vector3(0,1.52,0),3.6,38,34)
		for i in mini(4,l.size()): l[i].etat=Etre.E.REPOS
	c.fin(); occupe=false; _etape(2); Jeu.hud.tuto="Approche quelqu'un et parle-lui. La peur veut des promesses, la fierté veut un ordre, la foi veut la vérité."; await get_tree().create_timer(10).timeout; if is_inside_tree(): Jeu.hud.tuto=""
func _legion_attaque()->void:
	occupe=true; _etape(3); Jeu.hud.tuto=""; var v=info.villages.Valombre; var q:=Vector3(v[0]+70,0,v[1]-25); q.y=sol(q); if joueur.global_position.distance_to(Vector3(v[0],joueur.global_position.y,v[1]))>120: joueur.global_position=Vector3(v[0],sol(Vector3(v[0],0,v[1]+12)),v[1]+12)
	var l:=[]; for i in 6: l.append(apparait("soldat",q+Vector3(randf_range(-2,2),0,(i-2.5)*3.2),1,false)); l[i].fixe=true; l[i].rotation.y=PI/2
	var k:=Perso.creer("maelle",1.0); add_child(k); k.global_position=q+Vector3(-4,0,0); k.rotation.y=PI/2; k.jouer("Idle_FoldArms"); var c:=Cine.lancer(self); c.dire("t09"); await c.plan(q+Vector3(-11,1.4,3),q+Vector3(0,1.4,0),q+Vector3(-7.5,1.6,1.4),q+Vector3(-4,1.55,0),4.8,46,36); c.dire("t12"); var jp:=joueur.global_position; var f:=joueur.avant(); await c.plan(jp+f*3.4+Vector3(.5,1.4,.5),jp+Vector3(0,1.95,0),jp+f*2.7+Vector3(.3,1.7,.3),jp+Vector3(0,2.1,0),4.6,40,35); c.fin(); k.queue_free()
	for e in l: if is_instance_valid(e): e.fixe=false; e.alerte=true; e.vue=120
	Jeu.debloquer("eclats"); attaque=l; repere=q; await _attendre_morts(l); if not is_inside_tree(): return
	var l2:=[]; for i in 7: var a:=i*TAU/7; l2.append(apparait("roquettier" if i%4==0 else "soldat",Vector3(v[0]+cos(a)*52,0,v[1]+sin(a)*52),1,false)); l2[i].alerte=true; l2[i].vue=120
	Son.dire("t11"); await _attendre_morts(l2); if not is_inside_tree(): return
	Jeu.debloquer("legion"); Jeu.gagner(120); occupe=false; await get_tree().create_timer(2.5).timeout; if not is_inside_tree(): return
	Son.dire("t13"); _etape(4); Jeu.hud.tuto="Dépense ton essence dans Pause, Pouvoirs. Les colonnes d'or marquent les Sceaux."; await get_tree().create_timer(9).timeout; if is_inside_tree(): Jeu.hud.tuto=""
func _attendre_morts(l:Array)->void:
	while is_inside_tree():
		var v=null; for e in l: if is_instance_valid(e) and e.vivant and e.camp==1: v=e
		if v==null: return
		repere=v.global_position if v.global_position.distance_to(joueur.global_position)>30 else Vector3.INF
		if v.global_position.distance_to(joueur.global_position)>190: v.global_position=pousser(joueur.global_position+Vector3(45,0,0),1); v.origine=v.global_position
		await get_tree().create_timer(.4).timeout
func _sceau_tombe(k:String)->void:
	var s=sceaux[k]; s.mort=true; Jeu.d.sceaux.append(k); var p:Vector3=s.p; Fx.explosion(p+Vector3(0,3,0),10,Fx.OR); Fx.onde(p,40,Fx.OR,1.4); Fx.secousse(1,.8); Son.ici("sceau_brise",p,6); Son.ici("effondrement",p,2); s.f.queue_free(); var c=s.n.get_meta("c"); if is_instance_valid(c): c.queue_free()
	var n:Node3D=s.n; var t:=create_tween().set_parallel(); t.tween_property(n,"position:y",p.y-15,1.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.tween_property(n,"rotation:x",.35,1.6); t.chain().tween_callback(n.queue_free)
	Jeu.gagner(90+12*int(Jeu.d.niv)); var m:=0; for i in 3: if sceaux[s.q+str(i)].mort: m+=1
	Jeu.message.emit("Sceau brisé","%d sur 3"%m,3.0); Son.dire("t14" if m<3 else "t15"); Jeu.sauver(); _maj()
func _juge(q:String)->void:
	occupe=true; arene=q; var a=info.points[q]; var c:=Vector3(a[0],terre.sol(a[0],a[1]),a[1]); var b:=Juge.naitre(q); add_child(b); b.global_position=c+Vector3(0,0,-9); b.origine=b.global_position; b.centre_arene=c; b.rayon_arene=R_AR[q]; b.rotation.y=PI; b.meurt.connect(_mort_etre); boss=b; b.vaincu.connect(func(): _juge_mort(q))
	var j:=joueur; j.etat=Joueur.SOL; j.global_position=c+Vector3(0,0,13); j.global_position.y=sol(j.global_position); j.vis.rotation.y=0; reapparition=c+Vector3(0,0,R_AR[q]-4); reapparition.y=sol(reapparition); piliers[q+"_f"].visible=false; var e:float=b.B.ech; var h:=c+Vector3(0,1.75*e,-9); var jt:=j.global_position+Vector3(0,2.0,0); var k:=Cine.lancer(self); Colonne.jaillir(c+Vector3(0,0,-9),3,Fx.OR,1.2); Son.joue("pilier",2); b.perso.jouer("Juge_Flotte" if b.B.flotte else "Idle")
	var pr:String={"iskara":"i","othmar":"o","vespre":"e"}[q]; k.dire(pr+"01"); await k.plan(c+Vector3(5,1.2,0),h-Vector3(0,.8*e,0),c+Vector3(2.6,1.0*e,-9+3.4*e*.7),h,6.4,48,38); k.dire(pr+"02"); await k.plan(jt+Vector3(1.0,-.5,-4),jt,jt+Vector3(.5,-.1,-2.8),jt+Vector3(0,.1,0),4.6,40,34); k.dire(pr+"03"); b.perso.jouer("Juge_Pointe" if q!="othmar" else "Cri",.2,.8); await k.plan(c+Vector3(-3.5,.9,-9+4.4*e*.7),h-Vector3(0,.3*e,0),c+Vector3(-1.6,1.4*e,-9+3.0*e*.7),h,4.0,46,38)
	k.fin(); camr.lacet=0; b.reveiller(); objectif={"iskara":"Fais pencher la Balance.","vespre":"Attrape l'Aiguille.","othmar":"Fais plier le Poids."}[q]; repere=Vector3.INF; Jeu.hud.titre(b.nom.get_slice(",",0),b.nom.get_slice(", ",1)); actif=true
	while is_inside_tree() and is_instance_valid(b) and b.vivant: objectif=objectif; await get_tree().create_timer(1).timeout
func reprise()->void:
	super(); if boss and is_instance_valid(boss) and boss.vivant: boss.reveiller()
	if faille!=null: _faille_fin(false)
func _juge_mort(q:String)->void:
	Son.musique("",1.5); var b:Juge=boss; await get_tree().create_timer(1.5).timeout; if not is_inside_tree(): return
	var k:=Cine.lancer(self); var p:=b.global_position; var f:=b.avant(); var e:float=b.B.ech; k.dire({"iskara":"i04","othmar":"o04","vespre":"e04"}[q]); await k.plan(p+f*3.2*e*.7+Vector3(1.6,1,0),p+Vector3(0,.8*e,0),p+f*2.6*e*.7+Vector3(1.0,1.2,0),p+Vector3(0,.8*e,0),6.0,46,38); b.cendres(); Son.joue("cendres"); await k.plan(p+f*5*e*.6+Vector3(-3,1,1),p+Vector3(0,.9*e,0),p+f*6*e*.6+Vector3(-4,3,1),p+Vector3(0,1.4*e,0),2.8,50,54); k.fin(); boss=null; arene=""; occupe=false
	Jeu.d.juges.append(q); joueur.vie=Jeu.vie_max(); if DON[q]!="": Jeu.debloquer(DON[q])
	else: Jeu.message.emit("Vitesse de l'Aiguille","Ton esquive et ton vol sont plus rapides.",5.0)
	var e2:=int(Jeu.d.etape); if e2==6 and Jeu.d.juges.size()==3: _etape(7)
	else: _etape(e2)
	Son.joue("victoire",2)
# --- la comète
func _comete_tombe()->void:
	occupe=true; var c=info.points.comete; var p:=Vector3(c[0],terre.sol(c[0],c[1]),c[1]); var k:=Cine.lancer(self); var j:=joueur.global_position; j.y=maxf(j.y,sol(j))+3; var v:=(p-j); v.y=0; v=v.normalized(); k.dire("v01"); create_tween().tween_property(terre,"menace",.35,3); var o:=MeshInstance3D.new(); var s:=SphereMesh.new(); s.radius=6; s.height=12; s.material=Vrille_mat(); o.mesh=s; add_child(o); var fe:=MeshInstance3D.new(); var cy:=CylinderMesh.new(); cy.top_radius=1; cy.bottom_radius=7; cy.height=160; cy.cap_top=false; cy.cap_bottom=false; cy.material=Fx._sm("rayon"); fe.mesh=cy; o.add_child(fe); fe.set_instance_shader_parameter("teinte",Color(.7,.05,.12)); var dep:=p+Vector3(-500,620,-300); var di:=(p-dep).normalized(); fe.basis=Basis(Quaternion(Vector3.UP,-di)); fe.position=-di*80; o.global_position=dep; Son.joue("meteore",4,.6)
	var t:=create_tween(); t.tween_interval(2.2); t.tween_property(o,"global_position",p,4.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); await k.plan(j-v*6,j+v*40+Vector3(0,42,0),j-v*4+Vector3(0,1,0),j+v*60+Vector3(0,20,0),6.4,60,52); o.queue_free(); Fx.explosion(p,26,Fx.ROUGE); Fx.fumee(p+Vector3(0,10,0),14,Color(.10,.06,.07)); Fx.secousse(1.3,1.2); Son.joue("explosion",6,.6); await k.plan(p+Vector3(90,40,90),p+Vector3(0,12,0),p+Vector3(74,30,74),p+Vector3(0,6,0),3.4,56,50); k.fin(); occupe=false; _poser_comete(); _etape(5)
func Vrille_mat()->ShaderMaterial: var m:=ShaderMaterial.new(); m.shader=load("res://shaders/symbiote.gdshader"); m.set_shader_parameter("bruit",Fx.bruit); return m
func _poser_comete()->void:
	var c=info.points.comete; var p:=Vector3(c[0],terre.sol(c[0],c[1]),c[1]); symb=MeshInstance3D.new(); var s:=SphereMesh.new(); s.radius=1.5; s.height=2.6; s.radial_segments=48; s.rings=24; s.material=Vrille_mat(); symb.mesh=s; add_child(symb); symb.global_position=p+Vector3(0,1.4,0); comete=_faisceau(p,Color(.8,.04,.10),3.0); for k in 7: var a:=k*TAU/7; Decor.pose(self,"moon_rock_01",p+Vector3(cos(a)*7,-.4,sin(a)*7),a*2,4.0+k%3)
func _symbiote()->void:
	occupe=true; var p:=symb.global_position; var j:=joueur; var g:=p-Vector3(0,1.4,0)+Vector3(0,0,4.6); g.y=sol(g); j.global_position=g; j.vis.rotation.y=0; j.etat=Joueur.SOL; var k:=Cine.lancer(self); j.arbre.active=false; j.perso.jouer("Puissance",.3); mus_calme="symbiote"; Son.musique("symbiote",1.0)
	k.dire("v02"); await k.plan(p+Vector3(3.6,.6,3),p,p+Vector3(2.2,.5,2.4),p,6.6,46,36); var t:=g+Vector3(0,2.05,0); k.dire("v03"); await k.plan(t+Vector3(.9,-.2,-3.4),t,t+Vector3(.6,0,-2.8),t,2.6,40,36); k.dire("v04"); await k.plan(p+Vector3(-2.4,1.4,3.6),p,p+Vector3(-1.4,.8,2.6),p,7.0,42,32); k.dire("v05"); await k.plan(t+Vector3(-.8,0,-2.8),t,t+Vector3(-.5,.05,-2.2),t,3.0,38,33); k.dire("v06"); await k.plan(p+Vector3(1.4,.4,2.6),p,p+Vector3(.9,.3,2.0),p,3.0,38,30)
	Son.joue("fusion",4); j.perso.jouer("Fusion",.2,.85,true); var tw:=create_tween(); tw.tween_property(symb,"scale",Vector3(.7,1.8,.7),.4); tw.tween_property(symb,"global_position",g+Vector3(0,1.3,0),.45).set_ease(Tween.EASE_IN); tw.parallel().tween_property(symb,"scale",Vector3(.9,1.2,.9),.45); tw.tween_property(symb,"scale",Vector3(.05,.05,.05),.9); create_tween().tween_method(func(x): j.perso.p_umna("symbiote",x),0.0,1.0,2.6).set_delay(.7)
	for i in 6: get_tree().create_timer(.6+i*.35).timeout.connect(func(): if is_instance_valid(j): Vrille.jaillir(j,null,0))
	await k.plan(g+Vector3(2.8,1.2,-3.4),g+Vector3(0,1.4,0),g+Vector3(1.6,1.6,-3.0),g+Vector3(0,1.6,0),3.4,46,40); Fx.explosion(g+Vector3(0,1.5,0),9); Fx.onde(g,46,Fx.ROUGE,1.6); Fx.secousse(1.2,.9); Son.joue("rugissement",5,.75); j.perso.jouer("Cri",.1,.8,true); await k.plan(g+Vector3(1.2,.6,-4.6),g+Vector3(0,1.8,0),g+Vector3(2.6,1.0,-8),g+Vector3(0,2.2,0),2.8,54,60); k.dire("v07"); j.perso.jouer("Puissance",.6); await k.plan(t+Vector3(.5,.1,-2.3),t,t+Vector3(.25,.12,-1.9),t+Vector3(0,.03,0),6.4,36,30)
	j.arbre.active=true; Jeu.d.symbiote=true; j.apparence(); j.fusion_j=100; k.fin(); camr.lacet=0
	if symb: symb.queue_free(); symb=null
	if comete: comete.queue_free(); comete=null
	create_tween().tween_property(terre,"menace",.0,6); mus_calme="terre"; occupe=false; Jeu.debloquer("vrilles"); j.vie=Jeu.vie_max(); j.energie=Jeu.energie_max(); Jeu.hud.tuto="Le cœur fendu, en haut des pouvoirs : Fusion. Vhorr se nourrit de chaque mort. Déchaîne-le quand il est plein."; _etape(6 if Jeu.d.juges.size()<3 else 7); await get_tree().create_timer(9).timeout; if is_inside_tree(): Jeu.hud.tuto=""
# --- la Cité
func _siege_debut()->void:
	occupe=true; siege=1; Jeu.d.etape=8; var c=info.cite; var e:=Vector3(c[0]-262,0,c[1]); e.y=sol(e); for x in villes: if is_instance_valid(x) and not x.suit: x.queue_free()
	villes.clear(); await Jeu.hud.voile(1,.5); if not is_inside_tree(): return
	joueur.global_position=e; joueur.etat=Joueur.SOL; joueur.vis.rotation.y=-PI/2; camr.lacet=-PI/2; for i in fideles.size(): if is_instance_valid(fideles[i]): fideles[i].global_position=e+Vector3(-3-i*.6,0,(i-fideles.size()*.5)*2.0)
	for i in 10: var t:String=["civil_h1","soldat","civil_f1","civil_h2","soldat","civil_f2"][i%6]; var x:=apparait(t,e+Vector3(-6-(i/5)*2.4,0,(i%5-2)*2.8),0,false); x.suit=true; x.rang_suite=8+i; x.pv*=1.8; x.pv_max=x.pv; x.rotation.y=-PI/2; armee.append(x)
	Jeu.d.heure=.735; Jeu.hud.voile(0,.8); var k:=Cine.lancer(self); create_tween().tween_property(terre,"menace",.6,8); var g:=Vector3(c[0]-190,0,c[1]); g.y=sol(g); var ke:=Perso.creer("maelle",1.0); add_child(ke); ke.global_position=g; ke.rotation.y=PI/2; ke.jouer("Pistol_Idle"); k.dire("s01"); await k.plan(g+Vector3(-7,1.5,3),g+Vector3(0,1.4,0),g+Vector3(-3.0,1.6,.9),g+Vector3(0,1.55,0),7.6,44,34); k.dire("s02"); await k.plan(e+Vector3(16,2.2,7),e+Vector3(-4,1.6,0),e+Vector3(8,1.5,3.5),e+Vector3(0,1.9,0),7.0,52,42); k.fin(); ke.queue_free(); Jeu.hud.titre("Le Siège","Tes envoûtés marchent derrière toi"); camr.lacet=-PI/2; objectif="Perce la première ligne."
	for v in 3:
		siege=v+1; var q:=Vector3(c[0]-196+v*84,0,c[1]); q.y=sol(q); for b in 5: var bz:=q+Vector3(3,0,(b-2)*3.0); bz.y=sol(bz)-.05; if v>0 or absf(b-2)>0: Decor.pose(self,"concrete_road_barrier",bz,PI/2,1.5)
		var l:=[]; var ty:Array=[["soldat","soldat","roquettier","soldat","soldat","soldat","soldat","soldat","roquettier","soldat"],["soldat","roquettier","soldat","soldat","roquettier","soldat","soldat","soldat","roquettier","soldat","soldat","soldat"],["sentinelle","lancier","elite","sentinelle","veilleur","veilleur","lancier","soldat","roquettier","elite","colosse"]][v]
		for i in ty.size(): var z:=q+Vector3(8+(i%2)*5,0,(i-ty.size()*.5)*1.9); var x:=apparait(ty[i],pousser(z,1),1,false); x.vue=95; l.append(x)
		reapparition=q-Vector3(40,0,0); reapparition.y=sol(reapparition); objectif=["Perce la première ligne.","Prends l'avenue. Laisse l'armée encaisser.","Les Juges ont envoyé leurs gardes. Finis-les."][v]; if v==0: Son.dire("c16")
		await _attendre_morts(l); if not is_inside_tree(): return
		joueur.vie=Jeu.vie_max(); Jeu.gagner(120)
	_kerban()
func _kerban()->void:
	var c=info.cite; var p:=Vector3(c[0]-8,0,c[1]); p.y=sol(p); await Jeu.hud.voile(1,.5); if not is_inside_tree(): return
	var j:=joueur; j.global_position=p-Vector3(3.4,0,0); j.etat=Joueur.SOL; j.vis.rotation.y=-PI/2; var ke:=Perso.creer("maelle",1.0); add_child(ke); ke.global_position=p; ke.rotation.y=PI/2; ke.jouer("Pistol_Aim_Neutral"); Jeu.hud.voile(0,.6); var k:=Cine.lancer(self,true); var a:=p+Vector3(0,1.58,0); var b:=j.global_position+Vector3(0,2.05,0)
	k.dire("s03"); await k.plan(a+Vector3(-2.2,0,.9),a,a+Vector3(-1.6,0,.6),a,4.8,40,34); k.dire("s04"); await k.plan(b+Vector3(3.0,-.4,.9),b,b+Vector3(2.4,-.1,.6),b,4.2,38,34); k.dire("s05"); ke.jouer("Idle",.4); await k.plan(a+Vector3(-1.7,.1,-.7),a,a+Vector3(-1.3,.05,-.5),a,4.4,36,32); Jeu.hud.passer=false; k.saute=false; _cam_fixe(k,p+Vector3(-2,1.9,4.6),p+Vector3(-1.8,1.4,0),46)
	var r:int=await Jeu.hud.demander("Kerban a baissé son arme.",[["fidele","L'ensorceler","Elle commandera ta Légion."],["saut","La laisser partir","Quelqu'un doit raconter."],["onde","L'écraser","Un exemple."]]); if not is_inside_tree(): return
	Jeu.d["kerban"]=["liee","libre","morte"][r]
	match r:
		0: j.anim("Envoute",1.0); create_tween().tween_method(func(x): ke.param("envoute",x),0.0,1.0,1.4); ke.jouer("Genoux",.4); Son.joue("envoute",2); k.dire("t08"); Jeu.d.passifs.voix=mini(3,int(Jeu.d.passifs.voix)+1); Jeu.message.emit("Kerban est à toi","Voix de l'Umna : +1 rang.",4)
		1: k.dire("t19"); ke.rotation.y=-PI/2; ke.jouer("Mo_Course",.3); create_tween().tween_property(ke,"global_position",p+Vector3(26,0,0),5.0); Jeu.gagner(200)
		2: j.anim("Deux_Mains",1.1); await k.attendre(.4); k.dire("c02"); Fx.explosion(p+Vector3(0,1.2,0),4); ke.jouer("Death01",.1); create_tween().tween_method(func(x): ke.param("cendre",x),0.0,1.0,1.8); Jeu.gagner(200)
	await k.attendre(3.2); k.dire("s06"); create_tween().tween_property(terre,"menace",.9,3); _poser_portail(); await k.plan(p+Vector3(-22,1.4,18),p+Vector3(0,30,0),p+Vector3(-26,1.6,22),p+Vector3(0,60,0),5.0,62,66); ke.queue_free(); k.fin(); camr.lacet=-PI/2; siege=0; for x in armee: if is_instance_valid(x): x.suit=false; x.origine=x.global_position
	occupe=false; Jeu.gagner(400); _etape(9)
func _poser_portail()->void:
	if portail: return
	var c=info.cite; var p:=Vector3(c[0],terre.sol(c[0],c[1]),c[1]); portail=Node3D.new(); add_child(portail); portail.position=p; _faisceau(p,Color(1,.85,.6),7.0,330); for i in 4: var a:=Decor.pose(portail,"anneau",Vector3(0,.3+i*9,0),0,1.6+i*.5,Vector3.ZERO,5); a.create_tween().set_loops().tween_property(a,"rotation:y",TAU*(1 if i%2==0 else -1),14.0-i*2).as_relative()
	terre.menace=.9
func _monter()->void:
	occupe=true; Jeu.en_cine=true; joueur.anim("Vol_Boost",1); Son.joue("envol",3); create_tween().tween_property(joueur,"global_position:y",joueur.global_position.y+140,2.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); Jeu.hud.fond.color=Color(1,.95,.88,0); await get_tree().create_timer(1.1).timeout; await Jeu.hud.voile(1,1.0); Jeu.en_cine=false; Jeu.d.chapitre=4; Jeu.d.pos=[info.cite[0]-20.0,14.0,float(info.cite[1])]; Jeu.sauver(); termine.emit(4)
# --- Failles
func _faille(i:int)->void:
	var n:Node3D=failles_n[i]; var p:=n.position-Vector3(0,4.6,0); var inf:bool=Jeu.d.fin!=""; var pr:=int(Jeu.d.faille_max)+1 if inf else 1; faille={"i":i,"v":0,"l":[],"p":p,"pr":pr}; Son.ici("sceau_brise",p,2,.7); Fx.onde(p,20,Fx.OR,1.0); Jeu.message.emit("Faille ouverte","Profondeur %d. Trois vagues."%pr if inf else "Trois vagues. Ne recule pas.",3.0); reapparition=p+Vector3(0,0,14)
	for v in 3:
		var l:=[]; var ty:Array=[["sentinelle","sentinelle","lancier","sentinelle"],["veilleur","lancier","sentinelle","veilleur","sentinelle","lancier"],["elite","sentinelle","sentinelle","veilleur","lancier"]][v].duplicate(); for q in mini(5,pr/3): ty.append(["sentinelle","lancier","elite","veilleur"][q%4])
		if v==2 and pr>=3 and pr%2==1: ty.append("colosse")
		for k in ty.size(): var a:=k*TAU/ty.size(); var e:=apparait(ty[k],p+Vector3(cos(a),0,sin(a))*(8+k%3*2)); e.pv*=1.0+.16*(pr-1); e.pv_max=e.pv; e.force_*=1.0+.07*(pr-1); e.alerte=true; e.vue=70; l.append(e); Colonne.jaillir(e.global_position,1.0,Fx.OR)
		Son.ici("pilier",p,2); if faille==null: return
		faille.l=l
		while is_inside_tree() and faille!=null:
			var r:=0; for e in l: if is_instance_valid(e) and e.vivant and e.camp==1: r+=1
			if r==0: break
			if joueur.global_position.distance_to(p)>150: _faille_fin(false); return
			await get_tree().create_timer(.4).timeout
		if not is_inside_tree() or faille==null: return
		if v<2: Jeu.message.emit("","Vague %d sur 3"%(v+2),1.6); await get_tree().create_timer(1.5).timeout
		if not is_inside_tree() or faille==null: return
	_faille_fin(true)
func _faille_fin(ok:bool)->void:
	var f=faille; faille=null; if f==null: return
	for e in f.l: if is_instance_valid(e) and e.vivant: e.queue_free()
	if not ok: Jeu.message.emit("","La Faille s'est refermée.",2.0); return
	var pr:int=f.pr; if not Jeu.d.failles.has(f.i): Jeu.d.failles.append(f.i)
	Jeu.d.faille_max=maxi(int(Jeu.d.faille_max),pr if Jeu.d.fin!="" else 0); Jeu.gagner(180+90*pr); failles_n[f.i].visible=false; Fx.explosion(f.p+Vector3(0,3,0),9,Fx.OR); Son.joue("victoire",2); Jeu.message.emit("Faille refermée","+%d essence"%(180+90*pr),3.0); Jeu.sauver()
	if Jeu.d.fin!="": _rouvrir(f.i)
	_maj()
func _rouvrir(i:int)->void: # la suivante s'ouvre ailleurs
	var j:int=(i+1+randi()%(failles_n.size()-1))%failles_n.size(); failles_n[j].visible=true
# --- voyage rapide
func voyages()->Array:
	var o:=[]; for v in info.villages: if Jeu.d.villages.get(v,0)>0 or Jeu.d.has("vu_"+v): var c=info.villages[v]; o.append([v,Vector3(c[0],0,c[1]+c[2]*.12),"village",int(Jeu.d.villages.get(v,0))])
	for q in Jeu.d.juges: if info.points.has(q): var c=info.points[q]; o.append(["Arène "+_de(q),Vector3(c[0],0,c[1]),"juge",0])
	if int(Jeu.d.etape)>=9: o.append(["La Cité",Vector3(info.cite[0]-12,0,info.cite[1]),"cite",0])
	return o
func voyager(p:Vector3)->bool:
	if en_combat>0 or occupe or not joueur.vivant: return false
	await Jeu.hud.voile(1,.35); if not is_inside_tree(): return false
	p=pousser(p,1.2); p.y=sol(p); joueur.global_position=p; joueur.velocity=Vector3.ZERO; joueur.etat=Joueur.SOL; camr.poser(); for f in fideles: if is_instance_valid(f): f.global_position=p+Vector3(randf_range(-4,4),0,randf_range(2,6))
	await get_tree().create_timer(.25).timeout; Fx.onde(p,9,Fx.ROUGE,.9); Jeu.hud.voile(0,.6); return true
