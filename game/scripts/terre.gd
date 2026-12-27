class_name Terre extends Node3D
## La Terre construite : relief, forêts, cité destructible, villages, ciel et heure du jour.
signal progres(f:float)
const DIMS:=[Vector2(18,18),Vector2(19,18),Vector2(18,20),Vector2(20,20),Vector2(16,20),Vector2(20,18)]
const ETAGES:=[5,7,9,12,16,21]; const ARB:=["sapin_a","sapin_b","chene_a","chene_b","mort_a"]; const LARG:=[13.53,10.40,10.95,8.40,8.14]
var info:Dictionary; var ter:Terrain; var bats:Array=[]; var maisons:Array=[]; var grille:={}; var chutes:Array=[]; var mats_bat:Array=[]; var mat_vitre:=ShaderMaterial.new(); var _fen:={}; var herbe:MultiMeshInstance3D; var mat_herbe:ShaderMaterial; var soleil:DirectionalLight3D; var env:Environment; var ciel:ShaderMaterial; var proches_a:Array=[]; var loins_a:Array=[]; var menace:=0.0; var couvert:=.42; var cendres:GPUParticles3D; var pluie:GPUParticles3D; var lampes:Array=[]; var feux:Array=[]; var nuit:=0.0; var forcer_h:=-1.0; var det:Details; var lit:Array=[]; var pre:Array=[]; var _bi:Image; var _ri:Image
func construire()->void:
	info=JSON.parse_string(FileAccess.get_file_as_string("res://assets/monde/monde.json")); ter=Terrain.new(); add_child(ter); ter.charger(); progres.emit(.15); await get_tree().process_frame
	_cite(); progres.emit(.35); await get_tree().process_frame
	_villages(); progres.emit(.5); await get_tree().process_frame
	_arbres(); progres.emit(.75); await get_tree().process_frame
	_rochers(); _herbe(); _brins(); _pluie(); progres.emit(.85); await get_tree().process_frame
	det=Details.new(self); det.villages(); det.cite(); await get_tree().process_frame
	det.forets(); det.camps(); _litiere(); progres.emit(.9); await get_tree().process_frame
	soleil=DirectionalLight3D.new(); soleil.shadow_enabled=true; soleil.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; soleil.directional_shadow_split_1=.18; soleil.directional_shadow_max_distance=95; soleil.directional_shadow_blend_splits=false; soleil.shadow_bias=.06; soleil.shadow_normal_bias=1.4; add_child(soleil)
func sol(x:float,z:float)->float: return ter.hauteur(x,z)
func _case(x:float,z:float)->Vector2i: return Vector2i(floori(x/32.0),floori(z/32.0))
func _inscrire(x:float,z:float,r:float,o)->void:
	for i in range(floori((x-r)/32.0),floori((x+r)/32.0)+1):
		for j in range(floori((z-r)/32.0),floori((z+r)/32.0)+1):
			var k:=Vector2i(i,j)
			if not grille.has(k): grille[k]=[]
			grille[k].append(o)
func _cite()->void:
	for t in 6:
		var m:=ShaderMaterial.new(); m.shader=load("res://shaders/batiment.gdshader"); for k in ["a","n"]: m.set_shader_parameter("f"+k,load("res://assets/tex/fac%d_%s.jpg"%[t,k]))
		m.set_shader_parameter("fm",load("res://assets/tex/fac%d_m.png"%t)); m.set_shader_parameter("grille",[Vector4(6,6,0,0),Vector4(6,6,0,0),Vector4(6,6,0,0),Vector4(16,12,.48,.61),Vector4(14,8,.49,.49),Vector4(12,12,.49,.53)][t]); m.set_shader_parameter("beton",load("res://assets/tex/concrete_pavement_02_diff.jpg")); mats_bat.append(m)
	var i:=0
	for b in info.batiments:
		var t:=int(b[2]); var e:int=ETAGES[0]; for q in ETAGES: if absf(q-b[3])<absf(e-b[3]): e=q
		var q4:=int(b[4]); var d:Vector2=DIMS[t]; if q4%2==1: d=Vector2(d.y,d.x)
		var y:=sol(b[0],b[1])-.3; var o:={"i":i,"x":b[0],"z":b[1],"y":y,"w":d.x,"d":d.y,"h":e*3.2,"pv":55.0+26.0*e,"pvm":55.0+26.0*e,"mort":false,"t":t}; var pr:=MeshInstance3D.new(); pr.mesh=load("res://assets/batiments/b%d_%d.res"%[t,e]); var lo:=MeshInstance3D.new(); lo.mesh=load("res://assets/batiments/l%d_%d.res"%[t,e])
		for m in [pr,lo]: add_child(m); m.material_override=mats_bat[t]; m.position=Vector3(b[0],y,b[1]); m.rotation.y=q4*PI/2; m.set_instance_shader_parameter("graine",b[5]); m.set_instance_shader_parameter("haut_",e*3.2)
		pr.visibility_range_end=170; lo.visibility_range_begin=170; lo.cast_shadow=0; pr.cast_shadow=1; pr.custom_aabb=AABB(Vector3(-24,-1,-24),Vector3(48,e*3.2+16,48)); o["n"]=pr; o["l"]=lo; o["q"]=q4*PI/2; o["corps"]=Decor.boite(self,Vector3(b[0],y+e*1.6,b[1]),Vector3(d.x,e*3.2,d.y)); bats.append(o); _inscrire(b[0],b[1],14,o); i+=1
	for k in Jeu.d.detruits: if int(k)<bats.size(): _ruine(bats[int(k)])
	# rues : lampadaires et voitures
	var c=info.cite; var r:=RandomNumberGenerator.new(); r.seed=8; var la:=[]; var vo:=[]
	for a in range(-4,5):
		for b in range(-4,5):
			var x:float=c[0]+a*56.0; var z:float=c[1]+b*56.0
			for s in [[-22.0,-10.0,0.0],[22.0,10.0,PI],[10.0,-22.0,-PI/2],[-10.0,22.0,PI/2]]: var p:=Vector3(x+s[0],0,z+s[1]); p.y=sol(p.x,p.z); la.append(Transform3D(Basis(Vector3.UP,s[2]).scaled(Vector3.ONE*1.55),p))
			for k in 3: if r.randf()<.6: var v:=r.randf()<.5; var u:=r.randf_range(-18,18); var p:=Vector3(x+(24.2 if v else u),0,z+(u if v else 24.2)); p.y=sol(p.x,p.z); vo.append(Transform3D(Basis(Vector3.UP,(0.0 if v else PI/2)+r.randf_range(-.06,.06)),p)); _inscrire(p.x,p.z,2.5,{"rond":true,"x":p.x,"z":p.z,"r":1.6})
	_tuiles("res://assets/decor/","street_lamp_01",la,128,170,false); _tuiles("res://assets/decor/","covered_car",vo,128,190,false); info["lampes"]=la.map(func(t): return t.origin)
	for k in 6: var o:=OmniLight3D.new(); o.light_color=Color(1,.72,.42); o.omni_range=13; o.light_energy=0; o.shadow_enabled=false; add_child(o); lampes.append(o)
func _tuiles(dos:String,n:String,tr:Array,t:float,vmax:float,ombre:bool,mat:Material=null,vmin:=0.0,mesh:Mesh=null)->Array:
	var g:={}
	for x in tr:
		var k:=Vector2i(floori(x.origin.x/t),floori(x.origin.z/t))
		if not g.has(k): g[k]=[]
		g[k].append(x)
	var o:=[]; var me:Mesh=mesh if mesh else Decor.maillage(n,dos)
	for k in g:
		var c:=Vector3((k.x+.5)*t,g[k][0].origin.y,(k.y+.5)*t); var l:=[]; for x in g[k]: l.append(Transform3D(x.basis,x.origin-c))
		var m:=Decor.semis(self,me,l,ombre,vmin,vmax); m.position=c; if mat: m.material_override=mat
		o.append(m)
	return o
func _villages()->void:
	var noms:=["maison_a","maison_b","maison_c","chapelle"]; var r:=RandomNumberGenerator.new(); r.seed=3; var ca:=[]; var fu:=[]; var bo:=[]
	for m in info.maisons:
		var t:=int(m[2]); var y:=sol(m[0],m[1]); var o:=Decor.pose(self,noms[t],Vector3(m[0],y,m[1]),m[3]+(PI if t!=3 else 0.0)); if t==3: _cadran(o)
		var d:Vector3=[Vector3(8.6,6,7),Vector3(9.6,8,7.8),Vector3(9.5,6,7),Vector3(9,14,19)][t]; var b:=Decor.boite(self,Vector3(m[0],y+d.y*.5-.5,m[1]),d,m[3]); var e:={"rond":true,"x":m[0],"z":m[1],"r":5.4 if t!=3 else 9.0,"n":o,"corps":b,"pv":170.0 if t!=3 else 520.0,"mort":false,"village":m[4],"maison":true,"t":t,"y":y,"h":d.y}; maisons.append(e); _inscrire(m[0],m[1],e.r,e)
		for q in o.find_children("*","MeshInstance3D",true,false):
			_fenetres(q); q.visibility_range_end=520; for s in q.mesh.get_surface_count(): var a=q.mesh.surface_get_material(s); _matiere(a)
		Decor.patiner(o,{"pied":1.0,"gain":1.55},"m")
		for k in 2:
			var an:float=m[3]+r.randf_range(-1,1); var p:=Vector3(m[0]-sin(an)*7.4,0,m[1]-cos(an)*7.4); p.y=sol(p.x,p.z)
			if k==0: info.lampes.append(Vector3(p.x,p.y-3.5,p.z))
			(ca if r.randf()<.5 else fu).append(Transform3D(Basis(Vector3.UP,r.randf()*6).scaled(Vector3.ONE*r.randf_range(1.1,1.7)),p))
	for v in info.villages:
		var c=info.villages[v]
		for k in 3:
			var a:=k*2.1+.6; var p:=Vector3(c[0]+cos(a)*c[2]*.22,0,c[1]+sin(a)*c[2]*.22); p.y=sol(p.x,p.z)
			if k==0: _foyer(p,r); feux.append(p); _flamme(p)
			else: bo.append(Transform3D(Basis(Vector3.UP,a).scaled(Vector3.ONE*1.1),p))
	_tuiles("res://assets/decor/","wooden_crate_01",ca,256,120,false); _tuiles("res://assets/decor/","Barrel_01",fu,256,120,false); _tuiles("res://assets/decor/","tree_stump_01",bo,256,160,false)
func _flamme(p:Vector3,ta:=1.0)->void:
	var f:=MeshInstance3D.new(); var qf:=QuadMesh.new(); qf.size=Vector2(1.7,2.3)*ta; qf.center_offset=Vector3(0,1.05*ta-(.18 if ta<1 else 0.0),0); f.mesh=qf; f.material_override=Fx._sm("flamme"); f.position=p; f.cast_shadow=0; f.visibility_range_end=160; f.custom_aabb=AABB(Vector3(-2,-1,-2),Vector3(4,5,4)); add_child(f)
	var g:=GPUParticles3D.new(); g.amount=14; g.lifetime=2.2; g.visibility_range_end=70; g.visibility_aabb=AABB(Vector3(-3,-1,-3),Vector3(6,8,6)); var m:=ParticleProcessMaterial.new(); m.direction=Vector3.UP; m.spread=22; m.initial_velocity_min=1.0; m.initial_velocity_max=2.6; m.gravity=Vector3(.15,.5,0); m.turbulence_enabled=true; m.turbulence_noise_strength=1.4; m.turbulence_noise_scale=2.0; m.scale_min=.4; m.scale_max=1.1; m.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius=.35; m.color=Color(3.6,.8,.18,1); var cu:=CurveTexture.new(); var c:=Curve.new(); c.add_point(Vector2(0,1)); c.add_point(Vector2(1,0)); cu.curve=c; m.scale_curve=cu; g.process_material=m
	var q:=QuadMesh.new(); q.size=Vector2(.05,.05); var s:=StandardMaterial3D.new(); s.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; s.blend_mode=BaseMaterial3D.BLEND_MODE_ADD; s.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; s.albedo_texture=Fx.point(); s.vertex_color_use_as_albedo=true; s.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES; s.billboard_keep_scale=true; q.material=s; g.draw_pass_1=q; g.position=p+Vector3(0,.5,0); g.cast_shadow=0; add_child(g)
	var l:=OmniLight3D.new(); l.light_color=Color(1,.5,.2); l.omni_range=12; l.light_energy=3.0; l.position=p+Vector3(0,1.4,0); l.distance_fade_enabled=true; l.distance_fade_begin=60; l.distance_fade_length=20; add_child(l)
func _arbres()->void:
	var q:=int(Jeu.reglages.qualite); var ec:=[]; for c in [Color(.36,.27,.20),Color(.34,.25,.19),Color(.38,.33,.26),Color(.46,.42,.36),Color(.42,.38,.33)]: var m:=ShaderMaterial.new(); m.shader=load("res://shaders/ecorce.gdshader"); m.set_shader_parameter("ta",load("res://assets/tex/ecorce_a.jpg")); m.set_shader_parameter("tn",load("res://assets/tex/ecorce_n_nor.jpg")); m.set_shader_parameter("nk",0.0 if ec.size()<2 else 1.0); m.set_shader_parameter("teinte",c); ec.append(m)
	for t in 5:
		var tr:=[]; for a in info.arbres: if int(a[2])==t: tr.append(Transform3D(Basis(Vector3.UP,fmod(a[0]*7.3+a[1],TAU)).scaled(Vector3(a[3],a[3]*(.92+.16*fmod(absf(a[0]*3.7),1)),a[3])),Vector3(a[0],sol(a[0],a[1])-.15,a[1])))
		var me:ArrayMesh=Decor.maillage(ARB[t],"res://assets/veg/"); var fe:=ShaderMaterial.new(); fe.shader=load("res://shaders/feuilles.gdshader"); fe.set_shader_parameter("tex",load("res://assets/veg/%s.png"%("branche_sapin" if t<2 else "rameau"))); fe.set_shader_parameter("teinte",[Color(.66,.70,.62),Color(.60,.68,.62),Color(1.25,1.0,.82),Color(1.2,.96,.80),Color(1.15,1.0,.9)][t])
		for s in me.get_surface_count(): me.surface_set_material(s,fe if s>0 else ec[t])
		proches_a.append_array(_tuiles("","",tr,48,[62,88,125][q],q>0,null,0,me)); var qm:=QuadMesh.new(); var W:float=LARG[t]; qm.size=Vector2(W,W); qm.center_offset=Vector3(0,W*.5,0); var im:=ShaderMaterial.new(); im.shader=load("res://shaders/imposteur.gdshader"); im.set_shader_parameter("tex",load("res://assets/veg/%s_far.png"%ARB[t])); qm.material=im; loins_a.append_array(_tuiles("","",tr,48,[620,850,1100][q],false,null,[62,88,125][q],qm))
func _rochers()->void:
	for t in 2:
		var tr:=[]; for a in info.rochers: if int(a[2])==t: var n:=ter.normale(a[0],a[1]); var e:float=a[3]*(.95 if t==0 else 1.7); var b:=Basis(Quaternion(Vector3.UP,n.lerp(Vector3.UP,.4).normalized()))*Basis(Vector3.UP,fmod(a[0]*5.1,TAU)); tr.append(Transform3D(b.scaled_local(Vector3(e,e*1.35,e)),Vector3(a[0],sol(a[0],a[1])-.12*e,a[1]))); if a[3]>2.4: _inscrire(a[0],a[1],e*.8,{"rond":true,"x":a[0],"z":a[1],"r":e*.62})
		_tuiles("res://assets/decor/",["namaqualand_boulder_02","namaqualand_boulder_05"][t],tr,64,300,Jeu.reglages.qualite>0)
	var r:=RandomNumberGenerator.new(); r.seed=12
	var fo:=[]; var bi:Image=load("res://assets/monde/biomes.png").get_image(); if bi.is_compressed(): bi.decompress()
	for i in 9000: var x:=r.randf_range(-930,930); var z:=r.randf_range(-930,930); var c:=bi.get_pixel(int((x+1024)/2048*1024),int((z+1024)/2048*1024)); if c.r>.4 and c.b<.2 and sol(x,z)>3: fo.append(Transform3D(Basis(Vector3.UP,r.randf()*6).scaled(Vector3.ONE*r.randf_range(1.2,2.6)),Vector3(x,sol(x,z)-.05,z)))
	_tuiles("res://assets/decor/","fern_02",fo,48,46,false)
func _herbe()->void:
	mat_herbe=ShaderMaterial.new(); mat_herbe.shader=load("res://shaders/herbe.gdshader"); ter.communs(mat_herbe); mat_herbe.set_shader_parameter("tex",load("res://assets/veg/herbe.png")); var n:int=[3400,9000,15000][int(Jeu.reglages.qualite)]; var po:float=[26.0,36.0,44.0][int(Jeu.reglages.qualite)]; mat_herbe.set_shader_parameter("portee",po)
	var v:=PackedVector3Array(); var u:=PackedVector2Array(); var ix:=PackedInt32Array(); for k in 2: var a:=k*PI/2+.3; var d:=Vector3(cos(a),0,sin(a))*.52; var b:=v.size(); v.append_array([-d,d,d+Vector3.UP,-d+Vector3.UP]); u.append_array([Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2(0,0)]); ix.append_array([b,b+1,b+2,b,b+2,b+3])
	var ar:=[]; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX]=v; ar[Mesh.ARRAY_TEX_UV]=u; ar[Mesh.ARRAY_INDEX]=ix; var nn:=PackedVector3Array(); nn.resize(v.size()); nn.fill(Vector3.UP); ar[Mesh.ARRAY_NORMAL]=nn; var me:=ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,ar); me.surface_set_material(0,mat_herbe)
	var r:=RandomNumberGenerator.new(); r.seed=1; var tr:=[]; for i in n: var e:=r.randf_range(.65,1.15); tr.append(Transform3D(Basis(Vector3.UP,r.randf()*TAU).scaled(Vector3(e*1.15,e,e*1.15)),Vector3(r.randf_range(-po,po),0,r.randf_range(-po,po))))
	if herbe: herbe.queue_free()
	herbe=Decor.semis(self,me,tr); herbe.custom_aabb=AABB(Vector3(-3000,-100,-3000),Vector3(6000,900,6000))
func _brins()->void: # le pré : brins modélisés un à un, serrés sous les pieds, plus larges et plus rares au loin
	for m in pre: m.queue_free()
	pre=[]; var q:=int(Jeu.reglages.qualite); var r:=RandomNumberGenerator.new(); r.seed=12
	for k in 2: # carreau, nombre, brins par m², largeur, étages
		var c:Array=[[[4,3,230,.0125,1],[5,5,64,.024,1]],[[4,5,370,.0120,1],[6,7,84,.026,1]],[[4,7,420,.0105,2],[7,9,115,.021,1]]][q][k]; var ca:int=c[0]; var nc:int=c[1]; var po:float=ca*(nc-1)*.5; var et:int=c[4] # côté d'un carreau, carreaux par côté
		var v:=PackedVector3Array(); var n:=PackedVector3Array(); var u:=PackedVector2Array(); var u2:=PackedVector2Array(); var co:=PackedColorArray(); var ix:=PackedInt32Array()
		var tf:=[]; for i in int(c[2]/9.0)+1: tf.append(Vector2(r.randf()-.5,r.randf()-.5))
		for i in int(c[2]):
			var b:=Vector2(r.randf()-.5,r.randf()-.5)
			if i%2: var f:Vector2=tf[r.randi()%tf.size()]; b=f+Vector2.from_angle(r.randf()*TAU)*r.randf()*.09 # un brin sur deux pousse en touffe
			var a:=r.randf()*TAU; var d:=Vector3(cos(a),0,sin(a)); var l:=Vector3(-d.z,0,d.x); var pe:=r.randf_range(.05,.34); var la:float=c[3]*r.randf_range(.65,1.35); var h:=Color(r.randf(),r.randf(),r.randf()); var o:=v.size()
			for e in et+1:
				var t:=float(e)/(et+1); var x:=d*pe*.42*t*t; var no:=(d+Vector3.UP*pe*t).normalized()
				for s in [-1.0,1.0]: v.append(x+Vector3(0,t,0)+l*s*la*(1.0-t*.55)); n.append((no+l*s*.45).normalized()); u.append(Vector2(s*.5+.5,t)); u2.append(b); co.append(h)
				if e<et: var j:=o+e*2; ix.append_array([j,j+1,j+2,j+1,j+3,j+2])
			v.append(d*pe*.42+Vector3.UP*(1.0-pe*.25)); n.append((d+Vector3.UP*pe).normalized()); u.append(Vector2(.5,1)); u2.append(b); co.append(h); var j:=o+et*2; ix.append_array([j,j+1,j+2])
		var ar:=[]; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX]=v; ar[Mesh.ARRAY_NORMAL]=n; ar[Mesh.ARRAY_TEX_UV]=u; ar[Mesh.ARRAY_TEX_UV2]=u2; ar[Mesh.ARRAY_COLOR]=co; ar[Mesh.ARRAY_INDEX]=ix; var me:=ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,ar)
		var ma:=ShaderMaterial.new(); ma.shader=load("res://shaders/brins.gdshader"); ter.communs(ma); ma.set_shader_parameter("portee",po); ma.set_shader_parameter("debut",0.0 if k==0 else [4.0,8.0,12.0][q]-1.6); ma.set_shader_parameter("taille",.40 if k==0 else .46); me.surface_set_material(0,ma)
		for i in nc*nc:
			var tr:=[]; for x in ca: for z in ca: tr.append(Transform3D(Basis(Vector3.UP,(r.randi()%4)*PI*.5),Vector3(x-ca*.5+.5,0,z-ca*.5+.5)))
			var m:=Decor.semis(self,me,tr); m.cast_shadow=0; m.custom_aabb=AABB(Vector3(-ca*.5-.4,-5,-ca*.5-.4),Vector3(ca+.8,10,ca+.8)); m.set_meta("k",[ma,Vector2(i%nc,i/nc)*ca,float(ca*nc),po,(0.0 if k==0 else [4.0,8.0,12.0][q]-3.2),ca*.71]); pre.append(m)
	mat_herbe.set_shader_parameter("proche",[8.0,13.0,18.0][q])
func _pousse(x:float,z:float,l:float)->bool: # vrai si l'herbe peut prendre quelque part dans le carreau (mêmes règles que brins.gdshader)
	if _bi==null:
		_bi=load("res://assets/monde/biomes.png").get_image(); _ri=load("res://assets/monde/relief.png").get_image(); if _bi.is_compressed(): _bi.decompress()
		if _ri.is_compressed(): _ri.decompress()
	for i in 9:
		var px:=x+(i%3-1)*l; var pz:=z+(i/3-1)*l; var u:=clampf((px+1024.0)/2048.0,0,.9999); var v:=clampf((pz+1024.0)/2048.0,0,.9999)
		var b:=_bi.get_pixel(int(u*_bi.get_width()),int(v*_bi.get_height())); if b.a>=.30: continue
		var r:=_ri.get_pixel(int(u*_ri.get_width()),int(v*_ri.get_height())); if r.b+r.a>=.50 or Vector2(r.r*2-1,r.g*2-1).length()>=.56: continue
		if sol(px,pz)>1.5: return true
	return false
func _suivre_pre(c:Vector3)->void: # chaque carreau se range autour de la caméra ; ceux qu'on ne voit pas ne coûtent rien
	var bas:=c.y-sol(c.x,c.z)<22; var pi_:Vector3=Jeu.joueur.global_position if is_instance_valid(Jeu.joueur) else c; var der:ShaderMaterial
	for m in pre:
		var k:Array=m.get_meta("k"); if not bas: m.visible=false; continue
		if k[0]!=der: der=k[0]; der.set_shader_parameter("centre",c); der.set_shader_parameter("pied",pi_)
		var T:float=k[2]; var o:Vector2=k[1]; var x:=c.x+fposmod(o.x-c.x+T*.5,T)-T*.5; var z:=c.z+fposmod(o.y-c.z+T*.5,T)-T*.5; var d:=Vector2(x-c.x,z-c.z).length(); var vu:bool=d-k[5]<k[3] and d+k[5]>k[4]
		if vu and (absf(m.position.x-x)>.1 or absf(m.position.z-z)>.1 or not m.has_meta("h")): m.position=Vector3(x,sol(x,z),z); m.set_meta("h",_pousse(x,z,k[5]*.70))
		m.visible=vu and m.get_meta("h")
func _litiere()->void: # cailloux, brindilles et feuilles mortes sous les pieds
	for m in lit: m.queue_free()
	lit=[]; var q:=int(Jeu.reglages.qualite); var r:=RandomNumberGenerator.new(); r.seed=4
	for g in 3:
		var n:int=[[260,60,500],[700,130,1500],[1100,200,2600]][q][g]; var po:float=[[11.0,12.0,10.0],[17.0,18.0,16.0],[22.0,24.0,21.0]][q][g]; var ma:=ShaderMaterial.new(); ma.shader=load("res://shaders/litiere.gdshader"); ter.communs(ma); ma.set_shader_parameter("genre",g); ma.set_shader_parameter("portee",po); var me:Mesh
		if g==2:
			var st:=SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES) # feuille pliée sur sa nervure
			for s in [-1.0,1.0]:
				for v in [[0,-1],[s,-1],[s,1],[0,-1],[s,1],[0,1]]: st.set_normal(Vector3(-s*.35,1,0).normalized()); st.set_uv(Vector2(v[0]*.5+.5,v[1]*.5+.5)); st.add_vertex(Vector3(v[0]*.034,absf(v[0])*.014+.006+(v[1]*v[1])*.006,v[1]*.045))
			me=st.commit()
		else: var s:Mesh=Decor.maillage(["galet","branche_b"][g]); ma.set_shader_parameter("tex",s.surface_get_material(0).albedo_texture); me=ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,s.surface_get_arrays(0))
		me.surface_set_material(0,ma); var tr:=[]
		for i in n: var e:float=[r.randf_range(.25,1.25)*r.randf_range(.5,1.2),r.randf_range(.25,.75),r.randf_range(.7,1.35)][g]; tr.append(Transform3D((Basis(Vector3.UP,r.randf()*TAU)*Basis(Vector3.RIGHT,r.randf_range(-.4,.4) if g!=1 else 0.0)).scaled(Vector3(e,e*(1.0 if g else r.randf_range(.6,1.1)),e)),Vector3(r.randf_range(-po,po),0,r.randf_range(-po,po))))
		var m:=Decor.semis(self,me,tr); m.custom_aabb=AABB(Vector3(-3000,-100,-3000),Vector3(6000,900,6000)); m.set_meta("mat",ma); lit.append(m)
func _fenetres(q:MeshInstance3D)->void: # chaque carreau devient une pièce : UV refaites face par face
	if mat_vitre.shader==null: mat_vitre.shader=load("res://shaders/vitre.gdshader"); mat_vitre.set_shader_parameter("bruit",Fx.bruit)
	if not _fen.has(q.mesh):
		_fen[q.mesh]=null
		for i in q.mesh.get_surface_count():
			var a=q.mesh.surface_get_material(i); if a==null or not "Vitre" in a.resource_name: continue
			var ar:Array=q.mesh.surface_get_arrays(i); var V:PackedVector3Array=ar[0]; var N:PackedVector3Array=ar[1]; var v:=PackedVector3Array(); var n:=PackedVector3Array(); var u:=PackedVector2Array(); var w:=PackedVector2Array(); var ix:=PackedInt32Array()
			for k in range(0,V.size()-3,4):
				var no:=N[k]; if absf(no.y)>.5: continue
				var lo:=V[k]; var hi:=V[k]; for j in range(1,4): lo=lo.min(V[k+j]); hi=hi.max(V[k+j])
				var T:=Vector3(-no.z,0,no.x); if absf((hi-lo).dot(T.abs()))<.4: continue # tranche du châssis
				var c:=(lo+hi)*.5+no*.006; var dx:=T*(hi-lo).dot(T.abs())*.5; var dy:=Vector3(0,(hi.y-lo.y)*.5,0); var b:=v.size()
				v.append_array([c-dx-dy,c+dx-dy,c+dx+dy,c-dx+dy]); u.append_array([Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2(0,0)]); for j in 4: n.append(no); w.append(Vector2(k*.25+1,0))
				ix.append_array([b,b+1,b+2,b,b+2,b+3] if T.cross(Vector3.UP).dot(no)<0 else [b,b+2,b+1,b,b+3,b+2])
			var o:=[]; o.resize(Mesh.ARRAY_MAX); o[0]=v; o[1]=n; o[Mesh.ARRAY_TEX_UV]=u; o[Mesh.ARRAY_TEX_UV2]=w; o[Mesh.ARRAY_INDEX]=ix; var me:=ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,o); me.surface_set_material(0,mat_vitre); _fen[q.mesh]=me
	if _fen[q.mesh]: var f:=MeshInstance3D.new(); f.mesh=_fen[q.mesh]; f.cast_shadow=0; f.visibility_range_end=520; q.add_child(f)
func _foyer(p:Vector3,r:RandomNumberGenerator)->void: # cercle de pierres enfoncées dans la terre, bûches croisées
	var tr:=[]; for i in 13: var a:=TAU*i/13.0+r.randf_range(-.10,.10); var q:=p+Vector3(cos(a),0,sin(a))*r.randf_range(.84,.96); q.y=sol(q.x,q.z)-.05; var e:=r.randf_range(.26,.40); tr.append(Transform3D(Basis(Vector3.UP,-a+PI/2+r.randf_range(-.5,.5)).scaled(Vector3(e,e*r.randf_range(1.1,1.7),e*1.25)),q))
	Decor.semis(self,Decor.maillage("namaqualand_boulder_05"),tr,true,0,120); var cy:=CylinderMesh.new(); cy.top_radius=.055; cy.bottom_radius=.075; cy.height=1.15; cy.radial_segments=8; cy.rings=1; var m:=StandardMaterial3D.new(); m.albedo_texture=load("res://assets/tex/ecorce_a.jpg"); m.albedo_color=Color(.16,.13,.12); m.normal_enabled=true; m.normal_texture=load("res://assets/tex/ecorce_n_nor.jpg"); m.uv1_scale=Vector3(1,2,1); m.roughness=.95; m.emission_enabled=true; m.emission_texture=m.albedo_texture; m.emission=Color(1,.16,.03); m.emission_energy_multiplier=.35; cy.material=m
	var lo:=[]; for i in 6: var a:=TAU*i/6.0+r.randf_range(-.3,.3); lo.append(Transform3D(Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,r.randf_range(.85,1.15)),p+Vector3(sin(a)*-.30,.30,cos(a)*-.30)))
	Decor.semis(self,cy,lo,true,0,120)
func _matiere(a)->void:
	if not a is StandardMaterial3D: return
	if not "Vitre" in a.resource_name: _cendrer(a)
	else: a.emission_enabled=false
func _cendrer(a:StandardMaterial3D)->void: # tuiles et pierres passées sous la suie ; valeur absolue, la ressource est partagée
	var c:Color=a.get_meta("clair") if a.has_meta("clair") else a.albedo_color; a.set_meta("clair",c); var toit:=a.resource_name.contains("Toit"); a.albedo_color=c*(Color(.40,.34,.36) if toit else Color(.60,.58,.62)); a.albedo_color.a=c.a
func _cendres()->void: # flocons de cendre et quelques braises, tout autour de la caméra
	cendres=GPUParticles3D.new(); cendres.amount=110; cendres.lifetime=7.0; cendres.preprocess=6; cendres.cast_shadow=0; cendres.visibility_aabb=AABB(Vector3(-24,-24,-24),Vector3(48,48,48)); var m:=ParticleProcessMaterial.new(); m.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX; m.emission_box_extents=Vector3(15,6,15); m.direction=Vector3(.7,-1,.2); m.spread=35; m.initial_velocity_min=.3; m.initial_velocity_max=1.1; m.gravity=Vector3(.06,-.10,.02); m.turbulence_enabled=true; m.turbulence_noise_strength=.6; m.turbulence_noise_scale=3.0; m.angle_min=-180; m.angle_max=180; m.angular_velocity_min=-60; m.angular_velocity_max=60; m.scale_min=.35; m.scale_max=1.2
	var g:=Gradient.new(); g.offsets=PackedFloat32Array([0,.80,.88,.89,1]); g.colors=PackedColorArray([Color(.16,.15,.16,.75),Color(.34,.32,.33,.75),Color(.24,.22,.22,.75),Color(3.2,.55,.14,1),Color(2.2,.30,.08,1)]); g.interpolation_mode=Gradient.GRADIENT_INTERPOLATE_CONSTANT; var gt:=GradientTexture1D.new(); gt.gradient=g; gt.use_hdr=true; m.color_initial_ramp=gt; cendres.process_material=m
	var q:=QuadMesh.new(); q.size=Vector2(.045,.06); var s:=StandardMaterial3D.new(); s.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; s.albedo_texture=Fx.point(); s.vertex_color_use_as_albedo=true; s.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES; s.billboard_keep_scale=true; q.material=s; cendres.draw_pass_1=q; add_child(cendres)
func _pluie()->void:
	_cendres()
	pluie=GPUParticles3D.new(); pluie.amount=420; pluie.lifetime=.9; pluie.emitting=false; pluie.cast_shadow=0; pluie.visibility_aabb=AABB(Vector3(-20,-20,-20),Vector3(40,40,40)); var m:=ParticleProcessMaterial.new(); m.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX; m.emission_box_extents=Vector3(14,1,14); m.direction=Vector3(.12,-1,0); m.spread=2; m.initial_velocity_min=19; m.initial_velocity_max=24; m.gravity=Vector3(0,-9,0); m.particle_flag_align_y=true; pluie.process_material=m; var q:=QuadMesh.new(); q.size=Vector2(.018,.75); var s:=StandardMaterial3D.new(); s.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; s.albedo_color=Color(.75,.80,.88,.30); s.billboard_mode=BaseMaterial3D.BILLBOARD_FIXED_Y; s.billboard_keep_scale=true; s.cull_mode=BaseMaterial3D.CULL_DISABLED; q.material=s; pluie.draw_pass_1=q; add_child(pluie)
# --- heure, météo
func heure(h:float,dt:float)->void: # h 0..1, .5 = midi
	if forcer_h>=0: h=forcer_h
	var a:=(h-.25)*TAU; var S:=Vector3(cos(a)*.95,sin(a)*.62,.46).normalized(); var j:=smoothstep(-.06,.24,S.y); var co:=(1.0-smoothstep(.04,.34,absf(S.y)))*smoothstep(-.18,-.02,S.y); nuit=1.0-smoothstep(-.02,.16,S.y); var m:=menace
	var L:=S if S.y>-.05 else -S; if L.y<.12: L.y=.12
	soleil.global_basis=Basis.looking_at(-L.normalized(),Vector3.UP); var cs:=Color(.84,.72,.72).lerp(Color(1,.34,.16),co) if S.y>-.05 else Color(.55,.66,.95); soleil.light_color=cs.lerp(Color(1,.22,.12),m*.75); soleil.light_energy=lerpf(1.05,1.45,j)*(1.0-.35*smoothstep(.55,1,couvert))*(1.0-.25*m)
	var fo:=Color(.125,.140,.190).lerp(Color(.275,.265,.285),j).lerp(Color(.42,.20,.15),co*.75).lerp(Color(.20,.028,.020),m*.8); env.fog_light_color=fo; env.fog_aerial_perspective=.75; env.fog_density=lerpf(.0034,.0054,couvert)*(1+m*.8); env.ambient_light_color=Color(.20,.23,.33).lerp(Color(.40,.42,.50),j).lerp(Color(.38,.24,.25),co*.6).lerp(Color(.42,.14,.12),m*.7); env.ambient_light_energy=lerpf(2.3,.80,j)
	if Jeu.niveau and Jeu.niveau.cinema:
		var ci:Cinema=Jeu.niveau.cinema; ci.rais(S,Color(1,.34,.18),(.75+.6*co)*smoothstep(-.05,.05,S.y)); ci.ton(Vector3(-.014,.0,.020)*(1+nuit)+Vector3(.03,-.004,-.012)*m,Vector3(1.05,.98,.94).lerp(Vector3(.96,1.0,1.06),nuit),1.42,.92,.50)
	if Jeu.niveau and Jeu.niveau.cinema: Jeu.niveau.cinema.brume(fo.lightened(.10),(.75+.5*co+.35*nuit)*(1.0+.5*couvert),1.5)
	ciel.set_shader_parameter("dir_soleil",S); ciel.set_shader_parameter("jour",j); ciel.set_shader_parameter("couche",co*(1-m*.6)); ciel.set_shader_parameter("menace",m); ciel.set_shader_parameter("couvert",couvert)
	for b in mats_bat: b.set_shader_parameter("nuit",maxf(nuit,.6))
	mat_vitre.set_shader_parameter("force",1.15+nuit*.75)
	ter.mat_eau.set_shader_parameter("nuit",nuit)
	if is_instance_valid(Jeu.cam):
		var c:=Jeu.cam.global_position; ter.recentrer(c); mat_herbe.set_shader_parameter("centre",c); for li in lit: li.get_meta("mat").set_shader_parameter("centre",c); li.visible=herbe.visible
		_suivre_pre(c)
		if is_instance_valid(Jeu.joueur): mat_herbe.set_shader_parameter("pied",Jeu.joueur.global_position)
		herbe.visible=c.y-sol(c.x,c.z)<60; pluie.global_position=c+Vector3(0,9,0); pluie.emitting=couvert>.80; cendres.global_position=c+Vector3(0,3,0); cendres.emitting=couvert<=.80
	# lampadaires proches
	_tl-=dt
	if _tl<=0 and info.has("lampes") and is_instance_valid(Jeu.joueur):
		_tl=.6; var p:Vector3=Jeu.joueur.global_position; var l:=[]; for q in info.lampes: if q.distance_squared_to(p)<2600: l.append(q)
		l.sort_custom(func(x,y): return x.distance_squared_to(p)<y.distance_squared_to(p)); for i in lampes.size(): lampes[i].visible=i<l.size(); if i<l.size(): lampes[i].global_position=l[i]+Vector3(0,5.6,0); lampes[i].light_energy=2.4*maxf(nuit,.65)
var _tl:=0.0
# --- destruction
func detruire(o:Dictionary,p:Vector3)->void:
	o.mort=true; if o.corps: o.corps.queue_free(); o.corps=null
	var c:=Vector3(o.x,o.y,o.z)
	if o.has("maison"): # la maison s'effondre sur elle-même
		var n:Node3D=o.n; Fx.explosion(c+Vector3(0,2,0),7,Color(1,.4,.12)); Fx.fumee(c+Vector3(0,3,0),4,Color(.25,.20,.17)); Fx.debris(c+Vector3(0,3,0),1.5,3); var t:=create_tween().set_parallel(); t.tween_property(n,"position:y",o.y-o.h*1.05,1.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.tween_property(n,"rotation:z",randf_range(-.35,.35),1.1); t.chain().tween_callback(func(): n.visible=false); Son.ici("effondrement",c,2); return
	var l:=(p-c).rotated(Vector3.UP,-o.q); o.n.set_instance_shader_parameter("choc",l); o.l.visible=false; o.n.visibility_range_end=600; chutes.append([o,0.0]); Son.ici("effondrement",c+Vector3(0,10,0),7,clampf(30.0/o.h,.75,1.15)); Fx.secousse(clampf(1.4-p.distance_to(Jeu.joueur.global_position)*.006,.15,.9),1.4)
	for i in 3: Fx.fumee(c+Vector3(randf_range(-8,8),o.h*(.1+.3*i),randf_range(-8,8)),7,Color(.42,.38,.35))
	if not Jeu.d.detruits.has(o.i): Jeu.d.detruits.append(o.i)
func _ruine(o:Dictionary)->void:
	o.mort=true; if o.corps: o.corps.queue_free(); o.corps=null
	o.l.visible=false; o.n.set_instance_shader_parameter("choc",Vector3(4,3,2)); o.n.set_instance_shader_parameter("chute",9.0); o.n.visibility_range_end=320
func _process(dt:float)->void:
	for i in range(chutes.size()-1,-1,-1):
		var c=chutes[i]; c[1]+=dt; c[0].n.set_instance_shader_parameter("chute",c[1]); var o=c[0]
		if int(c[1]*3)!=int((c[1]-dt)*3) and c[1]<4: Fx.fumee(Vector3(o.x+randf_range(-12,12),o.y+2,o.z+randf_range(-12,12)),7.5,Color(.40,.36,.33)); if c[1]<2.6: Fx.debris(Vector3(o.x+randf_range(-9,9),o.y+randf()*o.h*.5,o.z+randf_range(-9,9)),1.4,3.5)
		if c[1]>8: c[0].n.set_instance_shader_parameter("chute",9.0); c[0].n.visibility_range_end=320; chutes.remove_at(i)
func frapper(p:Vector3,r:float,d:float)->int:
	var n:=0; var vu:=[]
	for i in range(floori((p.x-r)/32.0),floori((p.x+r)/32.0)+1): for j in range(floori((p.z-r)/32.0),floori((p.z+r)/32.0)+1): for o in grille.get(Vector2i(i,j),[]): if not vu.has(o): vu.append(o)
	for o in vu:
		if not o.has("pv") or o.mort or p.y>o.y+o.h+r: continue
		var dx:float; var dz:float
		if o.has("rond"):
			if Vector2(p.x-o.x,p.z-o.z).length()-o.r>r: continue
		else:
			dx=maxf(0,absf(p.x-o.x)-o.w*.5); dz=maxf(0,absf(p.z-o.z)-o.d*.5); if dx*dx+dz*dz>r*r: continue
		o.pv-=d; n+=1; if o.pv<=0: detruire(o,p)
	return n
func pousser(p:Vector3,r:float)->Vector3:
	for o in grille.get(_case(p.x,p.z),[]):
		if o.has("rond"):
			if o.get("mort",false): continue
			var dx:float=p.x-o.x; var dz:float=p.z-o.z; var l:=sqrt(dx*dx+dz*dz); var m:float=o.r+r; if l<m and l>.01: p.x=o.x+dx/l*m; p.z=o.z+dz/l*m
		elif not o.mort:
			var hx:float=o.w*.5+r; var hz:float=o.d*.5+r; var dx:float=p.x-o.x; var dz:float=p.z-o.z
			if absf(dx)<hx and absf(dz)<hz: 
				if hx-absf(dx)<hz-absf(dz): p.x=o.x+signf(dx)*hx
				else: p.z=o.z+signf(dz)*hz
	return p
func qualite(q:int)->void:
	if soleil: soleil.shadow_enabled=true; soleil.directional_shadow_max_distance=[45,95,130][q]; soleil.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL if q==0 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	var d:float=[62,88,125][q]; for m in proches_a: m.visibility_range_end=d; m.cast_shadow=1 if q>0 else 0
	for m in loins_a: m.visibility_range_begin=d; m.visibility_range_end=[620,850,1100][q]
	if herbe: _herbe(); _brins(); _litiere()
	if det: det.qualite(q)
func _cadran(o:Node3D)->void: # l'horloge du clocher, arrêtée à l'heure où il a été enchaîné
	var q:=QuadMesh.new(); q.size=Vector2(2.0,2.0); var m:=StandardMaterial3D.new(); m.albedo_texture=load("res://assets/tex/cadran.png"); m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; m.roughness=.8; m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; q.material=m
	var c:=MeshInstance3D.new(); c.mesh=q; c.position=Vector3(0,7,8.06); c.cast_shadow=0; o.add_child(c)
