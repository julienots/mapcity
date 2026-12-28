class_name Juge extends Etre
## Les cinq Juges. Un répertoire d'attaques commun, un rythme et des phases propres à chacun.
const J:={
"korvane":{"nom":"Korvane, le Geôlier","pv":1200,"ech":1.85,"vit":5.0,"deg":10,"calme":1.7,"elan":.9,"dist":5.0,"ess":320,"flotte":false,"seuils":[.5],"mots":["c10"],"actes":[["combo","charge","onde_sol","volee"],["combo2","charge","onde_sol","piliers","volee"]]},
"iskara":{"nom":"Iskara, la Balance","pv":3300,"ech":1.9,"vit":7.5,"deg":17,"dist":15.0,"ess":700,"flotte":true,"seuils":[.66,.33],"mots":["c11"],"actes":[["volee","piliers","lames","onde_sol"],["volee3","piliers","rayon","lames","renfort"],["volee3","croix","rayon","piliers","lames","onde_sol3"]]},
"vespre":{"nom":"Vespre, l'Aiguille","pv":2900,"ech":1.7,"vit":13.0,"deg":15,"dist":9.0,"ess":700,"flotte":false,"seuils":[.66,.33],"mots":["c13"],"actes":[["dash3","aiguilles","combo"],["dash3","aiguilles","cage","combo3","clones"],["dash5","cage","aiguilles3","combo3","clones"]]},
"othmar":{"nom":"Othmar, le Poids","pv":4300,"ech":3.1,"vit":4.4,"deg":25,"dist":9.0,"ess":900,"flotte":false,"seuils":[.66,.33],"mots":["c12"],"actes":[["ecrase","rocs","onde_sol"],["ecrase","rocs","gravite","onde_sol3","combo"],["ecrase3","pluie","gravite","rocs","onde_sol3"]]},
"tanhel":{"nom":"Tanhel, Premier Juge","pv":5600,"ech":2.5,"vit":9.0,"deg":18,"dist":18.0,"ess":2500,"flotte":true,"seuils":[.75,.5,.25],"mots":["c14"],"actes":[["volee","piliers","rayon"],["croix","volee3","lames","gravite","onde_sol"],["pluie","rayon","renfort","piliers","volee3","dash3"],["croix","pluie","rayon2","volee3","gravite","onde_sol3","lames"]]}}
var B:Dictionary; var qui:=""; var seuils:Array=[]; var phase:=0; var occupe:=false; var attente:=1.6; var invul_:=false; var sonne:=0.0; var choc:=0.0; var ordre:Array=[]; var centre_arene:=Vector3.ZERO; var rayon_arene:=30.0; var haut:=0.0; var haut_v:=0.0; var actif_:=false; var col:MeshInstance3D; var renforts:Array=[]; var jeton_:=0; var aura:OmniLight3D; var vit_dash:=Vector3.ZERO; var tr:Trainee; var tr_on:=0.0
signal phase_change(n:int)
signal vaincu
var fige_t:=0.0
func _process(dt:float)->void: # garde-fou : un juge que rien n'atteint depuis 30 s revient au centre de son arène
	if not vivant or not actif_ or Jeu.en_cine or not is_instance_valid(Jeu.joueur) or not Jeu.joueur.vivant: fige_t=0.0; return
	fige_t+=dt
	if fige_t>30.0: fige_t=0.0; jeton_+=1; occupe=false; attente=.8; menace=0; invul_=false; sonne=0; haut_v=0; vit_dash=Vector3.ZERO; frappes.clear(); _rayon_off(); Fx.explosion(centre(),3.0,Fx.OR); global_position=origine; _repos()
static func naitre(q:String)->Juge:
	var j:=Juge.new(); j.qui=q; j.B=J[q]; j.type=q; j.nom=j.B.nom; j.K={"m":q,"pv":j.B.pv,"vit":j.B.vit,"deg":j.B.deg,"por":4.0,"ess":j.B.ess,"ech":j.B.ech,"r":.55*j.B.ech,"att":["Sword_Regular_A"],"tenace":true,"masse":9.0,"boss":true}; j.pv=j.B.pv*(1.0+.09*(Jeu.d.niv-1)); j.pv_max=j.pv; j.rayon=j.K.r; j.masse=9; j.force_=1.0+.05*(Jeu.d.niv-1); j.seuils=j.B.seuils; j.fixe=true; return j
func _ready()->void:
	super(); perso.jouer("Juge_Flotte" if B.flotte else "Idle"); aura=OmniLight3D.new(); aura.light_color=Fx.OR; aura.omni_range=6*B.ech; aura.light_energy=1.6; aura.position.y=1.6*B.ech; add_child(aura); tr=Trainee.new(); tr.top_level=true; add_child(tr)
func calmer()->void:
	jeton_+=1; pv=pv_max*(seuils[phase-1] if phase>0 else 1.0); occupe=false; attente=2.0; menace=0; frappes.clear(); invul_=false; haut_v=0; _rayon_off(); global_position=origine; choc=0; sonne=0
	for r in renforts: if is_instance_valid(r) and r.vivant: r.queue_free()
	renforts.clear(); _repos()
func reveiller()->void: actif_=true; alerte=true; attente=1.0
func centre()->Vector3: return global_position+Vector3(0,1.1*B.ech,0)
func _repos()->void: _jouer("Juge_Flotte" if B.flotte else ("Sword_Idle" if qui!="othmar" else "Idle"),.3,1.0 if qui!="othmar" else .7)
func _bouger(dt:float)->void:
	haut=lerpf(haut,haut_v+(.9+sin(Time.get_ticks_msec()*.0015)*.25 if B.flotte and vivant else 0.0),minf(1,dt*3)); var p:=global_position; var l:=(vit_dash if vit_dash!=Vector3.ZERO else vel); p.x+=l.x*dt; p.z+=l.z*dt; var d:=Vector2(p.x-centre_arene.x,p.z-centre_arene.z); if d.length()>rayon_arene-2: d=d.normalized()*(rayon_arene-2); p.x=centre_arene.x+d.x; p.z=centre_arene.z+d.y
	p.y=lerpf(p.y,Jeu.niveau.sol(p)+haut,minf(1,dt*(10 if haut_v==0 else 5))); global_position=p; tr_on-=dt; var h:=perso.os_pos("hand_r"); tr.avancer(h+global_basis.y*2.2*B.ech*.6,h,tr_on>0,dt)
func penser(dt:float)->void:
	if etat==E.MORT:
		if tps<-0.5:
			cendre=(0.0 if cendre<0 else cendre)+dt*.45; perso.param("cendre",cendre)
			if cendre>=1: queue_free()
		return
	if not actif_ or Jeu.en_cine: vel=Vector3.ZERO; return
	var j=Jeu.joueur; if not is_instance_valid(j) or not j.vivant: vel=vel.lerp(Vector3.ZERO,dt*4); return
	cible=j; choc=maxf(0,choc-dt*pv_max*.012)
	if sonne>0:
		sonne-=dt; vel=vel.lerp(Vector3.ZERO,dt*6); if sonne<=0: _repos(); attente=.4
		return
	if occupe: vel=vel.lerp(Vector3.ZERO,dt*5); return
	attente-=dt; var v:Vector3=j.global_position-global_position; v.y=0; var d:=v.length(); _face(j.global_position,dt*.7)
	if d>B.dist+2: vel=vel.lerp(v.normalized()*B.vit,dt*3)
	elif d<B.dist*.45: vel=vel.lerp(-v.normalized()*B.vit*.7,dt*3)
	else: vel=vel.lerp(v.normalized().cross(Vector3.UP)*B.vit*.45*(1 if int(Time.get_ticks_msec()/4000)%2==0 else -1),dt*3)
	if B.flotte: _repos()
	else:
		var s=vel.length()/B.ech; _jouer("Mo_Marche" if s<2.2 else ("Mo_Course" if s<5 else "Mo_Sprint"),.3,clampf(s/(1.45 if s<2.2 else (2.19 if s<5 else 2.55)),.5,2.2))
	if attente<=0: _choisir(d)
func _choisir(d:float)->void:
	if ordre.is_empty(): ordre=B.actes[phase].duplicate(); ordre.shuffle()
	var a:String=ordre.pop_front(); occupe=true; jeton_+=1; var g:=jeton_; if randf()<.22: Son.parfois(B.mots[0],25)
	var n:=int(a[-1]) if a[-1].is_valid_int() else 1; if a[-1].is_valid_int(): a=a.left(-1)
	await call("a_"+a,n,g)
	if not _ok(g): return
	occupe=false; attente=[1.35,1.05,.8,.6][phase]*float(B.get("calme",1.0)); _repos()
func _ok(g:int)->bool: return is_inside_tree() and vivant and g==jeton_ and actif_
func w(s:float)->void: # attente qui respecte pause, temps figé et ralenti
	var t:=0.0
	while t<s and is_inside_tree():
		await get_tree().physics_frame; if not(Jeu.temps_fige>0) and is_inside_tree(): t+=get_physics_process_delta_time()
func _blesse(p:Vector3,r:float,d:float,rec:=10.0,h:=3.0)->bool:
	var ok:=false
	for o in [Jeu.joueur]+Jeu.proches(p,r+3,1):
		if o.camp!=0 or not o.vivant: continue
		var v:Vector3=o.global_position-p; var y:=v.y; v.y=0; if v.length()<r+o.rayon and y<h and y>-3: o.subir(d*force_,v.normalized()*rec+Vector3(0,5,0),self); ok=true
	return ok
# --- attaques
func a_combo(n:int,g:int)->void:
	for i in 2+n:
		if not _ok(g): return
		var v:Vector3=Jeu.joueur.global_position-global_position; v.y=0; var L:=v.length(); _face(Jeu.joueur.global_position,9); vit_dash=v.normalized()*clampf((L-2.2*B.ech*.6)*3.2,0,26); var a:String=["Sword_Regular_A","Sword_Regular_B","Sword_Regular_C","Sword_Heavy_Combo","Sword_Regular_A"][i%5]; _jouer(a,.1,.85 if qui!="vespre" else 1.2,true); menace=.42; portee_menace=6+rayon; tr_on=.8; Son.ici("grogne",global_position,-2,1.0)
		await w(.26); vit_dash=Vector3.ZERO; await w(.14); if not _ok(g): return
		Son.ici("lame",centre(),1,.7); var z=global_position+avant()*2.0*B.ech*.6; if _blesse(z,2.5*B.ech*.62,B.deg,9,3.5*B.ech*.6): Fx.impact(Jeu.joueur.centre(),Fx.OR,1.3)
		await w(.34)
func a_charge(_n:int,g:int)->void:
	_face(Jeu.joueur.global_position,9); _jouer("Sword_Idle",.1); Fx.boule(centre(),1.6*B.ech,Fx.OR,.5); Son.ici("charge",global_position,2); var el:float=B.get("elan",.62); menace=el+.08; portee_menace=40; await w(el); if not _ok(g): return
	var v:Vector3=Jeu.joueur.global_position-global_position; v.y=0; _face(Jeu.joueur.global_position,99); _jouer("Sword_Dash",.05,1.0,true); vit_dash=v.normalized()*46; tr_on=.6; var t:=0.0; var du:=clampf((v.length()+4)/46.0,.2,.8); var fait:=false
	while t<du and _ok(g):
		await get_tree().physics_frame; t+=get_physics_process_delta_time()
		if not fait and _blesse(global_position+avant()*1.5,1.7*B.ech,B.deg*1.25,17,4): fait=true; Fx.arret(60)
		if int(t*30)%4==0: Fx.debris(global_position,.4,.7)
	vit_dash=Vector3.ZERO; Fx.fumee(global_position,1.4); await w(.55)
func a_dash(n:int,g:int)->void:
	for i in n:
		if not _ok(g): return
		var a:=randf()*TAU; var p:Vector3=Jeu.joueur.global_position+Vector3(cos(a),0,sin(a))*12; Fx.boule(centre(),1.4*B.ech,Fx.OR,.25); Son.ici("esquive",global_position,2,1.3); global_position=p; _borne(); _face(Jeu.joueur.global_position,99); Fx.boule(centre(),1.4*B.ech,Fx.OR,.3); _jouer("Sword_Idle",.05); menace=.42; portee_menace=20; await w(.36); if not _ok(g): return
		var v:Vector3=Jeu.joueur.global_position-global_position; v.y=0; _face(Jeu.joueur.global_position,99); vit_dash=v.normalized()*62; tr_on=.4; _jouer("Sword_Dash",.03,1.5,true); var t:=0.0; var fait:=false; Son.ici("lame",centre(),2,1.3)
		while t<.30 and _ok(g):
			await get_tree().physics_frame; t+=get_physics_process_delta_time()
			if not fait and _blesse(global_position,1.5*B.ech,B.deg*.9,10,4): fait=true
		vit_dash=Vector3.ZERO; await w(.18)
	await w(.6)
func _borne()->void: var d:=Vector2(global_position.x-centre_arene.x,global_position.z-centre_arene.z).limit_length(rayon_arene-2.5); global_position.x=centre_arene.x+d.x; global_position.z=centre_arene.z+d.y; global_position.y=Jeu.niveau.sol(global_position)+haut
func a_volee(n:int,g:int)->void:
	_jouer("Juge_Verdict",.2,1.4,true); Fx.boule(centre()+Vector3(0,B.ech,0),1.2,Fx.OR,.6); await w(.55)
	for k in n:
		for i in (7 if n==1 else 9):
			if not _ok(g): return
			var c:int=(7 if n==1 else 9); var a:=(i-(c-1)*.5)*.17*(1.0+.25*k); var o:=centre()+Vector3(0,B.ech*.9,0)+global_basis.x*a*2.4; var d:Vector3=(Jeu.joueur.centre()-o).normalized().rotated(Vector3.UP,a*(1 if k%2==0 else .5)); menace=.3; portee_menace=60; Projectile.lancer("or",o,d*(24+4*k),1,B.deg*.62*force_,Jeu.joueur,self); if i%2==0: Son.ici("lance",o,-4)
			await w(.035)
		await w(.42)
	await w(.3)
func a_aiguilles(n:int,g:int)->void:
	for k in n+1:
		_jouer("OverhandThrow",.08,1.5,true); await w(.26); if not _ok(g): return
		for i in 5: var o:=centre()+Vector3(0,.6,0)+global_basis.x*(i-2)*.5; Projectile.lancer("aiguille",o,(Jeu.joueur.centre()-o).normalized().rotated(Vector3.UP,(i-2)*.07)*46,1,B.deg*.55*force_,Jeu.joueur,self)
		Son.ici("lance",centre(),0,1.4); menace=.35; portee_menace=60; await w(.30)
	await w(.3)
func a_piliers(_n:int,g:int)->void:
	_jouer("Juge_Pointe",.2,1.0,true); Son.ici("charge",global_position,0,1.2)
	for i in 4+2*phase:
		if not _ok(g): return
		var j=Jeu.joueur; var p:Vector3=j.global_position+j.velocity*.45*(1 if i%2==0 else 0)+Vector3(randf_range(-1,1),0,randf_range(-1,1))*(0.0 if i%3==0 else 6.0); _pilier(p,3.2,.85); await w(.24)
	await w(.7)
func _pilier(p:Vector3,r:float,du:float)->void:
	p.y=Jeu.niveau.sol(p); if p.y<-90: return
	Fx.cercle(p,r,du); await w(du); if not is_inside_tree() or not vivant: return
	Colonne.jaillir(p,r*.8,Fx.OR); _blesse(p,r,B.deg*.95,8,14); Fx.etincelles(p+Vector3.UP,Fx.OR,1.2,Vector3.UP); Fx.secousse(.16); Son.ici("pilier",p,1)
func a_croix(_n:int,g:int)->void:
	_jouer("Juge_Verdict",.2,1.0,true); Son.ici("charge",global_position,2,.8); var c:Vector3=Jeu.joueur.global_position; var a0:=randf()*TAU
	for k in 5:
		if not _ok(g): return
		if k==0: _pilier(c,3,.9)
		else: for b in 4: var a:=a0+b*PI/2+k*.12; _pilier(c+Vector3(cos(a),0,sin(a))*k*5.0,3,.9)
		await w(.13)
	await w(1.1)
func a_onde_sol(n:int,g:int)->void:
	for i in n:
		if not _ok(g): return
		_jouer("Ecrase",.12,.85,true); menace=.72; portee_menace=22; await w(.70); if not _ok(g): return
		OndeSol.partir(global_position,rayon_arene*.95,B.deg*.9*force_,self); Fx.debris(global_position,1.5,1.6); Fx.fumee(global_position,2); Fx.secousse(.6); Son.ici("impact_sol",global_position,5); _blesse(global_position,2.2*B.ech*.7,B.deg*1.2,16,4); await w(.55)
	await w(.3)
func a_ecrase(n:int,g:int)->void:
	for i in n:
		if not _ok(g): return
		_jouer("Jump_Start",.1,.8,true); await w(.3); haut_v=16; Son.ici("envol",global_position,2,.6); await w(.55); var c:Vector3=Jeu.joueur.global_position; c.y=Jeu.niveau.sol(c); Fx.cercle(c,7.5,.75); global_position.x=c.x; global_position.z=c.z; _borne2(); menace=.75; portee_menace=10; await w(.6); if not _ok(g): haut_v=0; return
		haut_v=0; haut=0; global_position.y=Jeu.niveau.sol(global_position); _jouer("Ecrase",.04,1.4,true); Fx.explosion(global_position,7,Fx.OR); Fx.debris(global_position,1.8,2.2); _blesse(global_position,7.8,B.deg*1.3,18,4); OndeSol.partir(global_position,rayon_arene*.8,B.deg*.7*force_,self); await w(.8)
func _borne2()->void: var y:=global_position.y; _borne(); global_position.y=y
func a_rocs(_n:int,g:int)->void:
	for i in 3+phase:
		if not _ok(g): return
		_jouer("OverhandThrow",.12,1.0,true); await w(.42); if not _ok(g): return
		var b:=centre()+Vector3(0,1.4*B.ech,0); var c:Vector3=Jeu.joueur.global_position+Jeu.joueur.velocity*.5; var ti:=clampf(b.distance_to(c)/30.0,.5,1.6); var v:=(c-b)/ti; v.y+=.5*17*ti; Fx.cercle(Vector3(c.x,Jeu.niveau.sol(c),c.z),5,ti); Projectile.lancer("roc",b,v,1,B.deg*force_,null,self); Son.ici("swing",b,3,.6); await w(.35)
	await w(.4)
func a_gravite(_n:int,g:int)->void:
	_jouer("Deux_Mains",.2,.9,true); await w(.6); if not _ok(g): return
	var p:=centre_arene.lerp(Jeu.joueur.centre(),.75); p.y=Jeu.niveau.sol(p)+3; Singularite.ouvrir(p,5.5,B.deg*1.4*force_,3.0,true); await w(1.0); if not _ok(g): return
	await a_volee(1,g)
func a_pluie(_n:int,g:int)->void:
	_jouer("Juge_Ouvre",.2,1.0,true); Son.ici("charge",global_position,3,.6)
	for i in 7+2*phase:
		if not _ok(g): return
		var c:Vector3=Jeu.joueur.global_position+(Vector3.ZERO if i%3==0 else Vector3(randf_range(-12,12),0,randf_range(-12,12))); c.y=Jeu.niveau.sol(c); Meteore.appeler(c,4.6,B.deg*1.05*force_,1); await w(.28)
	await w(1.0)
func a_lames(_n:int,g:int)->void: # couronne de lames qui se referme
	_jouer("Juge_Pointe",.2,1.0,true); var c:Vector3=Jeu.joueur.centre(); var n:=10+2*phase; var a0:=randf()*TAU; var l:=[]
	for i in n: var a:=a0+i*TAU/n; l.append(c+Vector3(cos(a)*13,1.5,sin(a)*13)); Fx.boule(l[i],.55,Fx.OR,.8) if i<9 else null
	Son.ici("charge",c,0,1.5); menace=.85; portee_menace=60; await w(.8); if not _ok(g): return
	for i in n:
		if i%(4 if phase<2 else 6)!=0: Projectile.lancer("aiguille",l[i],(Jeu.joueur.centre()-l[i]).normalized()*36,1,B.deg*.6*force_,null,self)
	Son.ici("lance",c,2,1.0); await w(.6)
func a_cage(_n:int,g:int)->void:
	for k in 3:
		if not _ok(g): return
		var c:Vector3=Jeu.joueur.global_position; for i in 8: var a:=i*TAU/8+k*.4; _pilier(c+Vector3(cos(a),0,sin(a))*6.0,2.2,.7)
		_jouer("Juge_Pointe",.1,1.6,true); await w(.75)
	_pilier(Jeu.joueur.global_position,4.5,.6); await w(.9)
func a_clones(_n:int,g:int)->void: await a_renfort(1,g)
func a_renfort(_n:int,g:int)->void:
	renforts=renforts.filter(func(r): return is_instance_valid(r) and r.vivant); if renforts.size()>=5: await a_volee(1,g); return
	_jouer("Juge_Ouvre",.2,1.1,true); await w(.6); if not _ok(g): return
	for i in 3: var a:=randf()*TAU; var p:=centre_arene+Vector3(cos(a),0,sin(a))*rayon_arene*.6; var e:Etre=Jeu.niveau.apparait((["sentinelle","lancier","sentinelle"] if i<2 or phase<2 else ["elite"]).pick_random(),p); e.alerte=true; e.vue=90; renforts.append(e); Colonne.jaillir(p,1.2,Fx.OR)
	Son.ici("pilier",global_position,2,.8); await w(.7)
func a_chaines(_n:int,g:int)->void: await a_croix(1,g)
func a_rayon(n:int,g:int)->void:
	_jouer("Rayon",.2,1.0,true); Son.ici("charge",global_position,4,.7); Fx.boule(centre()+Vector3(0,B.ech*.8,0),2.2,Fx.OR,.9); _face(Jeu.joueur.global_position,99); await w(.85); if not _ok(g): return
	if col==null: col=MeshInstance3D.new(); var cy:=CylinderMesh.new(); cy.top_radius=.45; cy.bottom_radius=.45; cy.height=1; cy.radial_segments=16; cy.rings=12; cy.cap_top=false; cy.cap_bottom=false; cy.material=Fx._sm("rayon"); col.mesh=cy; col.top_level=true; col.cast_shadow=0; add_child(col); col.set_instance_shader_parameter("teinte",Fx.OR)
	for k in n:
		var o:=centre()+Vector3(0,B.ech*.8,0); var v:Vector3=Jeu.joueur.global_position-o; var a:=atan2(v.x,v.z); var s:=(1.0 if randf()<.5 else -1.0); a-=s*1.0; var t:=0.0; var tk:=0.0; col.visible=true
		while t<2.3 and _ok(g):
			var dt:=get_physics_process_delta_time(); await get_tree().physics_frame; if Jeu.temps_fige>0: continue
			t+=dt; tk-=dt; o=centre()+Vector3(0,B.ech*.8,0); var vv:Vector3=Jeu.joueur.centre()-o; a+=s*dt*.95; var h:=Vector2(vv.x,vv.z).length(); var but:=o+Vector3(sin(a)*maxf(h,6),vv.y,cos(a)*maxf(h,6)); var d:=(but-o).normalized(); var L:=70.0
			for i in 35: if (o+d*i*2).y<Jeu.niveau.sol(o+d*i*2) and Jeu.niveau.sol(o+d*i*2)>-50: L=i*2.0; break
			var f:=o+d*L; col.global_transform=Transform3D(Basis(Quaternion(Vector3.UP,d)).scaled_local(Vector3(1,L,1)),(o+f)*.5); rotation.y=atan2(-d.x,-d.z); Son.boucle("rayon",-3,.8)
			if tk<=0: tk=.12; Fx.etincelles(f,Fx.OR,.9,-d); Fx.fumee(f,.5)
			var pj:Vector3=Geometry3D.get_closest_point_to_segment(Jeu.joueur.centre(),o,f); if pj.distance_to(Jeu.joueur.centre())<1.0 and Jeu.joueur.invul<=0: Jeu.joueur.subir(B.deg*.9*force_,d*9,self); Jeu.joueur.invul=maxf(Jeu.joueur.invul,.4)
	_rayon_off(); await w(.5)
func _rayon_off()->void:
	if col: col.visible=false
# --- dégâts, phases, fin
func subir(d:float,recul:=Vector3.ZERO,de=null,leger:=false)->void:
	if not vivant or invul_ or not actif_ or Jeu.en_cine: return
	if sonne>0: d*=1.35
	pv-=d; tv=1.0; perso.param("touche",.7); choc+=d; fige_t=0.0
	if pv<=0: pv=0; _fin_juge(); return
	if phase<seuils.size() and pv<pv_max*seuils[phase]: _phase_suivante(); return
	if choc>pv_max*.11 and sonne<=0 and not invul_: choc=0; sonne=2.4; jeton_+=1; occupe=false; vit_dash=Vector3.ZERO; menace=0; haut_v=0; _rayon_off(); _jouer("Hit_Knockback" if not B.flotte else "Hit_Head",.08,.9,true); Fx.explosion(centre(),2.4*B.ech*.6,Fx.ROUGE); Jeu.message.emit("","Garde brisée",1.2); _genou()
func _genou()->void: await get_tree().create_timer(.6).timeout; if is_inside_tree() and vivant and sonne>0: _jouer("Genoux",.25)
func _phase_suivante()->void:
	phase+=1; jeton_+=1; var g:=jeton_; occupe=true; invul_=true; sonne=0; choc=0; vit_dash=Vector3.ZERO; menace=0; haut_v=0; ordre.clear(); _rayon_off(); phase_change.emit(phase); _jouer("Cri",.12,1.1,true); Son.ici("grogne",global_position,6,.8); await w(.7); if not is_inside_tree(): return
	OndeSol.partir(global_position,rayon_arene,B.deg*.6*force_,self); Fx.explosion(centre(),4*B.ech*.6,Fx.OR); Fx.secousse(.9,.5); await w(1.0); invul_=false; if _ok(g): occupe=false; attente=.3
func _fin_juge()->void:
	vivant=false; actif_=false; jeton_+=1; etat=E.MORT; menace=0; vel=Vector3.ZERO; vit_dash=Vector3.ZERO; haut_v=0; _rayon_off(); Projectile.tout_effacer(); tps=99; _jouer("Mort_Juge",.12,1.0,true); Fx.explosion(centre(),5,Fx.OR); Fx.arret(180); Fx.secousse(1,.6); Son.ici("mort_juge",global_position,5)
	for r in renforts: if is_instance_valid(r) and r.vivant: r.subir(99999,Vector3.ZERO,null)
	meurt.emit(self); vaincu.emit()
func cendres()->void: tps=0; perso.param("cendre",.02); tps=-1
