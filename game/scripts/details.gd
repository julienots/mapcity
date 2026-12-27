class_name Details
## Ce qui fait qu'un lieu a été habité : bois empilé, clôtures, poubelles, gravats, branches mortes. Tout en MultiMesh, coupé de près.
const PORTEE:=[.55,1.0,1.35]
var t:Terre; var r:=RandomNumberGenerator.new(); var tas:={}; var lots:Array=[]
func _init(terre:Terre)->void: t=terre; r.seed=77
func _met(n:String,p:Vector3,ry:float,e:=1.0,pen:=0.0,enf:=0.0,incl:=true)->void:
	p.y=t.sol(p.x,p.z)-enf; var b:=Basis(Vector3.UP,ry)*Basis(Vector3.RIGHT,pen)
	if incl: b=Basis(Quaternion(Vector3.UP,t.ter.normale(p.x,p.z)))*b
	if not tas.has(n): tas[n]=[]
	tas[n].append(Transform3D(b.scaled_local(Vector3.ONE*e),p))
func _pose_tout(cote:float,portees:Dictionary,ombre:Array)->void:
	for n in tas: var v:float=portees.get(n,60.0); for m in t._tuiles("res://assets/decor/",n,tas[n],cote,v*PORTEE[int(Jeu.reglages.qualite)],n in ombre and Jeu.reglages.qualite>0): lots.append([m,v])
	tas={}
func qualite(q:int)->void: for l in lots: l[0].visibility_range_end=l[1]*PORTEE[q]
func _libre(p:Vector3,ray:float)->bool: return t.pousser(p,ray).distance_to(p)<.01
# --- villages : les abords de chaque maison
func villages()->void:
	for m in t.maisons:
		var k:int=m.t; if k==3: continue
		var w:float=[8.5,9.5,7.2][k]*.5; var d:float=[6.2,7.0,6.0][k]*.5; var o:Node3D=m.n; var ry:float=o.rotation.y; var L:=func(x:float,z:float)->Vector3: return o.position+Vector3(x,0,z).rotated(Vector3.UP,ry)
		# façade : la porte est au milieu, le reste vit autour
		var s:=1.0 if r.randf()<.5 else -1.0
		match r.randi()%3:
			0: _met("banc",L.call(s*2.3,d+.42),ry,1.15)
			1: _met("tonneau",L.call(s*2.5,d+.62),r.randf()*6,1.0); _met("tonneau",L.call(s*3.35,d+.58),r.randf()*6,.94)
			2: _met("barrique",L.call(s*2.6,d+.62),r.randf()*6,1.0); _met("panier",L.call(s*2.0,d+.75),r.randf()*6,1.1)
		_met("seau",L.call(-s*1.65,d+.5),r.randf()*6,1.05)
		if r.randf()<.5: _met("beche",L.call(-s*2.2,d+.23),ry,1.05,-.20,.05,false)
		else: _met("hache",L.call(-s*2.2,d+.20),ry,1.2,-.22,.03,false)
		# pignon libre : bûcher ou échelle
		var g:=-1.0
		_met("bucher",L.call(g*(w+.48),-.4),ry+PI/2,1.0,0,.02,false)
		if r.randf()<.6: _met("souche",L.call(g*(w+1.9),1.4),r.randf()*6,.55,0,.03); _met("hache",L.call(g*(w+1.95),1.35),r.randf()*6,1.15,2.5,-.62,false)
		for i in 3: _met("branche_b",L.call(g*(w+1.0+r.randf()*1.6),r.randf_range(-1.5,2.2)),r.randf()*6,1.0,0,.02)
		if k!=2: _met("echelle",L.call(w+.55,.4),ry-PI/2,1.35,0,.02,false)
		# cour arrière, clôture dont il manque des pans
		var cx:=w+1.4; var cz:=-d-6.6; var n:=int(cx*2/3.05)
		for i in n: if r.randf()<.78: _met("cloture",L.call(-cx+1.5+i*3.05,cz),ry+PI,1.0,0,.06,false)
		for q in [-1,1]: for i in 2: if r.randf()<.8: _met("cloture",L.call(q*(cx+.1),-d-1.9-i*3.05),ry+q*PI/2,1.0,0,.06,false)
		if r.randf()<.42: var p:Vector3=L.call(r.randf_range(-1.6,1.6),-d-3.4); _met("charrette",p,ry+r.randf_range(-.5,.5)+PI/2); t._inscrire(p.x,p.z,1.3,{"rond":true,"x":p.x,"z":p.z,"r":1.0})
		else: _met("tonneau_casse",L.call(r.randf_range(-2,2),-d-2.8),r.randf()*6,1.1); _met("cageot",L.call(r.randf_range(-3,3),-d-1.2),r.randf()*6,1.1)
		# mauvaises herbes et pierres au pied des murs
		for i in 16:
			var c:=r.randi()%4; var a:=r.randf_range(-1,1); var e:=r.randf_range(.12,.45); var x:=0.0; var z:=0.0
			match c:
				0: x=a*w; z=-d-e
				1: x=-w-e; z=a*d
				2: x=w+e; z=a*d
				3: x=signf(a)*(1.5+absf(a)*(w-1.5)); z=d+e
			if i<10: _met("ortie",L.call(x,z),r.randf()*6,r.randf_range(2.2,4.4))
			else: _met("caillou_a" if i%2 else "caillou_b",L.call(x+r.randf_range(-.4,.4),z),r.randf()*6,r.randf_range(.8,1.9),0,.03)
	for v in t.info.villages:
		var c=t.info.villages[v]
		for f in t.feux: # bancs, billots et panier autour du foyer
			if Vector2(f.x-c[0],f.z-c[1]).length()>c[2]: continue
			for i in 4: var a:=i*TAU/4+.5; _met("banc" if i%2 else "tronc",f+Vector3(cos(a),0,sin(a))*2.35,-a+(-PI/2 if i%2 else PI/2),1.1 if i%2 else .62,0,.02)
			_met("panier",f+Vector3(1.5,0,1.9),1.0,1.2); _met("seau",f+Vector3(-1.7,0,1.6),2.0,1.05); _met("hache",f+Vector3(2.0,0,-1.4),1.0,1.2,1.5,-.05); for i in 7: _met("branche_b",f+Vector3(r.randf_range(-2.6,2.6),0,r.randf_range(-2.6,2.6)),r.randf()*6,r.randf_range(.8,1.3),0,.01)
		for i in 10:
			var a:=r.randf()*TAU; var q:float=c[2]*r.randf_range(.55,1.05); var p:=Vector3(c[0]+cos(a)*q,0,c[1]+sin(a)*q); if not _libre(p,1.6): continue
			_met(["gravats_b","charrette","tronc","mousse_b","gravats_b"][i%5],p,r.randf()*6,r.randf_range(.85,1.15),0,.05)
	_pose_tout(96,{"bucher":95,"cloture":105,"charrette":105,"echelle":75,"tonneau":75,"barrique":75,"banc":75,"gravats_b":100,"tronc":95,"mousse_b":130,"ortie":38,"caillou_a":26,"caillou_b":26,"seau":45,"panier":45,"hache":36,"beche":45,"branche_b":38},["bucher","cloture","charrette","tonneau","barrique","banc","echelle"])
# --- cité : trottoirs encombrés, barrages, gravats
func cite()->void:
	var c=t.info.cite
	for a in range(-4,5): for b in range(-4,5):
		var x:float=c[0]+a*56.0; var z:float=c[1]+b*56.0
		for cote in 4:
			var ry:float=cote*PI/2; var L:=func(u:float,e:float)->Vector3: return Vector3(x,0,z)+Vector3(u,0,e).rotated(Vector3.UP,ry)
			var u:=r.randf_range(-15,15)
			_met("borne",L.call(r.randf_range(-19,19),22.25),ry,1.05); if r.randf()<.6: _met("coffret",L.call(-u,21.75),ry+PI,1.1); if r.randf()<.5: _met("plaque_egout",L.call(u*.8,25.4),r.randf()*6,1.25,0,.045)
			_met("poubelle",L.call(u,21.9),r.randf()*6,1.1); for i in 2+r.randi()%4: _met("sac",L.call(u+.7+i*.52,21.9+r.randf_range(-.35,.45)),r.randf()*6,r.randf_range(.9,1.3),r.randf_range(-.2,.2),.03)
			for i in r.randi()%4: _met("carton",L.call(u-1.0-i*.6,21.9+r.randf_range(-.4,.8)),r.randf()*6,r.randf_range(.9,1.35),0,.02)
			for i in r.randi()%3: _met("pneu",L.call(r.randf_range(-20,20),r.randf_range(22.9,24.6)),r.randf()*6,1.05,PI/2,-.09)
			if r.randf()<.5: _met("jante",L.call(r.randf_range(-20,20),r.randf_range(22.9,25)),r.randf()*6,1.1,PI/2,-.08)
			if r.randf()<.55: _met("gravats_a",L.call(r.randf_range(-19,19),r.randf_range(23.2,25.6)),r.randf()*6,r.randf_range(.7,1.25),0,.06)
			if r.randf()<.28: var v:=r.randf_range(-16,16); for i in 3: var p:Vector3=L.call(v+r.randf_range(-.3,.3),23.6+i*1.75); _met("barriere",p,ry+PI/2+r.randf_range(-.25,.25),1.1); t._inscrire(p.x,p.z,1.1,{"rond":true,"x":p.x,"z":p.z,"r":.75})
			for i in 4: _met("caillou_a" if i%2 else "caillou_b",L.call(r.randf_range(-22,22),r.randf_range(22.5,27)),r.randf()*6,r.randf_range(.6,1.6),0,.02)
		if (a+b)%2==0 and r.randf()<.62: # bidon où brûle ce qui reste
			var p:=Vector3(x+22.0*(1 if r.randf()<.5 else -1),0,z+r.randf_range(-8,8)); p.y=t.sol(p.x,p.z); _met("bidon_feu",p,r.randf()*6,1.15); t._flamme(p+Vector3(0,.93,0),.62); t.feux.append(p)
	tas["Barrel_01"]=tas.get("bidon_feu",[]); tas.erase("bidon_feu")
	_pose_tout(112,{"Barrel_01":110,"gravats_a":130,"barriere":130,"poubelle":80,"coffret":85,"borne":75,"sac":70,"carton":60,"pneu":60,"jante":45,"plaque_egout":45,"caillou_a":26,"caillou_b":26},["gravats_a","barriere","poubelle","coffret"])
# --- forêts : bois mort, souches, pierres moussues
func forets()->void:
	var ar:Array=t.info.arbres
	for i in range(0,ar.size(),2):
		var a=ar[i]; var an:=r.randf()*TAU; var q:=r.randf_range(1.2,3.6); var p:=Vector3(a[0]+cos(an)*q,0,a[1]+sin(an)*q); if t.sol(p.x,p.z)<2.6 or not _libre(p,.8): continue
		var h:=r.randf()
		if h<.16: _met("tronc",p,r.randf()*6,r.randf_range(1.0,2.1),0,.08)
		elif h<.30: _met("souche",p,r.randf()*6,r.randf_range(.6,1.1),0,.06)
		elif h<.36: _met("racines",p,r.randf()*6,r.randf_range(.5,.8),0,.35)
		elif h<.62: _met(["mousse_a","mousse_b","mousse_c"][i/2%3],p,r.randf()*6,r.randf_range(.3,.85),0,.18)
		elif h<.86: _met("branche_a",p,r.randf()*6,r.randf_range(1.2,2.2),0,.03); _met("branche_b",p+Vector3(r.randf_range(-1.5,1.5),0,r.randf_range(-1.5,1.5)),r.randf()*6,r.randf_range(1.1,2.0),0,.02)
		else: _met("ecorce",p,r.randf()*6,r.randf_range(1.0,1.6),0,.02); _met("caillou_b",p+Vector3(.8,0,.5),r.randf()*6,r.randf_range(1,2.4),0,.05)
	_pose_tout(64,{"tronc":85,"souche":75,"racines":85,"mousse_a":110,"mousse_b":110,"mousse_c":110,"branche_a":42,"branche_b":38,"ecorce":24,"caillou_b":30},["tronc","mousse_a","mousse_b","mousse_c","racines"])
# --- avant-postes de la Légion
func camps()->void:
	for i in t.info.camps.size():
		var c=t.info.camps[i]; var L:=func(a:float,d:float)->Vector3: return Vector3(c[0]+cos(a)*d,0,c[1]+sin(a)*d)
		for k in 3:
			var a:float=k*TAU/3+i+.62; _met("caisse_longue",L.call(a,6.6),r.randf()*6,1.05); _met("caisse_mil",L.call(a+.16,6.9),r.randf()*6,1.1); _met("munitions",L.call(a+.05,5.9),r.randf()*6,1.25); _met("munitions",L.call(a+.08,5.6),r.randf()*6,1.25); _met("jerrican",L.call(a-.14,6.4),r.randf()*6,1.15); _met("jerrican",L.call(a-.18,6.8),r.randf()*6,1.15); _met("cageot",L.call(a-.30,7.4),r.randf()*6,1.2)
		_met("table_camp",L.call(i*1.3,3.4),r.randf()*6,1.05); _met("projecteur",L.call(i*1.3+1.3,3.1),r.randf()*6,1.6); _met("groupe",L.call(i*1.3+2.2,4.6),r.randf()*6,1.15); _met("compresseur",L.call(i*1.3+3.6,10.8),r.randf()*6,1.15); _met("diable",L.call(i*1.3+3.0,5.0),r.randf()*6,1.1)
		for s in 5: # murets de sacs de sable
			var a:float=s*TAU/5+.7+i; for u in 5: for h in 3-(1 if u in [0,4] else 0): var p:Vector3=L.call(a+(u-2+.5*(h%2))*.062,12.6); _met("sacs",p,-a+r.randf_range(-.12,.12),1.0,0,.03-h*.15,false)
		for s in 7: _met("pneu",L.call(r.randf()*TAU,r.randf_range(9,14)),r.randf()*6,1.1,PI/2,-.09); _met("caillou_a",L.call(r.randf()*TAU,r.randf_range(2,14)),r.randf()*6,r.randf_range(.8,1.8),0,.03)
	_pose_tout(256,{"caisse_longue":95,"caisse_mil":95,"munitions":50,"jerrican":55,"cageot":60,"table_camp":95,"projecteur":65,"groupe":85,"compresseur":110,"diable":70,"sacs":110,"pneu":60,"caillou_a":26},["caisse_longue","caisse_mil","table_camp","compresseur","sacs","groupe"])
