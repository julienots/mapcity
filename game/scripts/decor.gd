class_name Decor
## Pose d'objets, collisions simples, semis en MultiMesh.
const USE:={"Barrel_01":Color(.38,.30,.28),"namaqualand_boulder_02":Color(.42,.38,.37),"namaqualand_boulder_05":Color(.40,.36,.35),"wooden_crate_01":Color(.55,.50,.47),"tree_stump_01":Color(.50,.45,.42),"fern_02":Color(.55,.46,.36),"covered_car":Color(.55,.52,.50),"tonneau":Color(.50,.46,.43),"tonneau_casse":Color(.50,.46,.43),"barrique":Color(.50,.46,.43),"seau":Color(.42,.37,.34),"echelle":Color(.50,.46,.43),"panier":Color(.42,.36,.30),"banc":Color(.40,.38,.36),"hache":Color(.50,.46,.43),"beche":Color(.50,.46,.43),"branche_a":Color(.50,.46,.43),"branche_b":Color(.50,.46,.43),"ecorce":Color(.50,.46,.43),"souche":Color(.50,.46,.43),"tronc":Color(.50,.46,.43),"racines":Color(.50,.46,.43),"pneu":Color(.50,.46,.43),"lanterne":Color(.50,.46,.43),"ortie":Color(.42,.40,.30),"mousse_a":Color(.42,.40,.38),"mousse_b":Color(.42,.40,.38),"mousse_c":Color(.42,.40,.38),"caillou_a":Color(.42,.38,.37),"caillou_b":Color(.42,.38,.37),"galet":Color(.5,.46,.44),"poubelle":Color(.50,.46,.43),"sac":Color(.6,.6,.62),"carton":Color(.42,.36,.30),"borne":Color(.45,.32,.30),"coffret":Color(.50,.46,.43),"clim":Color(.50,.46,.43),"plaque_egout":Color(.50,.46,.43),"jante":Color(.50,.46,.43),"jardiniere":Color(.50,.46,.43),"cageot":Color(.36,.33,.31),"caisse_mil":Color(.50,.46,.43),"caisse_longue":Color(.50,.46,.43),"munitions":Color(.50,.46,.43),"jerrican":Color(.50,.46,.43),"groupe":Color(.50,.46,.43),"projecteur":Color(.50,.46,.43),"table_camp":Color(.50,.46,.43),"diable":Color(.50,.46,.43),"ciment":Color(.50,.46,.43),"barriere":Color(.50,.46,.43),"compresseur":Color(.50,.46,.43),"sacs":Color(.50,.46,.43),"cloture":Color(.50,.46,.43),"bucher":Color(.50,.46,.43),"charrette":Color(.50,.46,.43),"gravats_a":Color(.50,.46,.43),"gravats_b":Color(.50,.46,.43)} # tout a pris la suie
static var _sc:={}; static var _mm:={}
static func scene(n:String)->PackedScene:
	if not _sc.has(n): _sc[n]=load("res://assets/decor/%s.glb"%n)
	return _sc[n]
static func pose(par:Node,n:String,p:Vector3,ry:=0.0,e:=1.0,col:=Vector3.ZERO,lueur:=1.0)->Node3D:
	var o:Node3D=scene(n).instantiate(); par.add_child(o); o.position=p; o.rotation.y=ry; o.scale=Vector3.ONE*e
	if col!=Vector3.ZERO: boite(par,p+Vector3(0,col.y*.5,0),col,ry)
	if lueur!=1.0: eclaire(o,lueur)
	return o
static var _pat:={}
## remplace les matières lisses d'un objet par la matière patinée ; opt : flaque, pied, cendre, echelle
static func patiner(o:Node,opt:={},cle:="")->void:
	for m in o.find_children("*","MeshInstance3D",true,false):
		if m.material_override!=null or m.mesh==null: continue
		for i in m.mesh.get_surface_count():
			var a=m.get_surface_override_material(i); if a==null: a=m.mesh.surface_get_material(i)
			if not a is StandardMaterial3D or a.emission_enabled or a.albedo_texture==null or a.metallic>.5 or a.transparency!=0: continue
			var c:=cle+str(a.get_instance_id())
			if not _pat.has(c):
				var s:=ShaderMaterial.new(); s.shader=load("res://shaders/patine.gdshader"); s.set_shader_parameter("ta",a.albedo_texture); if a.normal_enabled: s.set_shader_parameter("tn",a.normal_texture)
				s.set_shader_parameter("bruit",Fx.bruit); s.set_shader_parameter("teinte",a.albedo_color); s.set_shader_parameter("rug",a.roughness); for k in opt: s.set_shader_parameter(k,opt[k])
				s.set_meta("src",a); _pat[c]=s
			m.set_surface_override_material(i,_pat[c])
static func eclaire(o:Node,k:float)->void:
	for m in o.find_children("*","MeshInstance3D",true,false):
		for i in m.mesh.get_surface_count(): var a=m.mesh.surface_get_material(i); if a is StandardMaterial3D and a.emission_enabled: var c:StandardMaterial3D=a.duplicate(); c.emission_energy_multiplier=k; m.set_surface_override_material(i,c)
static func boite(par:Node,p:Vector3,t:Vector3,ry:=0.0)->StaticBody3D: var b:=StaticBody3D.new(); b.collision_layer=1; b.collision_mask=0; var c:=CollisionShape3D.new(); var s:=BoxShape3D.new(); s.size=t; c.shape=s; b.add_child(c); par.add_child(b); b.position=p; b.rotation.y=ry; return b
static func cylindre(par:Node,p:Vector3,r:float,h:float)->StaticBody3D: var b:=StaticBody3D.new(); b.collision_layer=1; b.collision_mask=0; var c:=CollisionShape3D.new(); var s:=CylinderShape3D.new(); s.radius=r; s.height=h; c.shape=s; b.add_child(c); par.add_child(b); b.position=p+Vector3(0,h*.5,0); return b
## maillage unique d'une scène (toutes surfaces) pour MultiMesh
static func maillage(n:String,dos:="res://assets/decor/")->ArrayMesh:
	if _mm.has(dos+n): return _mm[dos+n]
	var s:Node3D=(load(dos+n+".glb") as PackedScene).instantiate(); var o:=ArrayMesh.new()
	for m in s.find_children("*","MeshInstance3D",true,false):
		var x:=Transform3D(); var q:Node=m
		while q!=s and q is Node3D: x=q.transform*x; q=q.get_parent()
		for i in m.mesh.get_surface_count(): var st:=SurfaceTool.new(); st.append_from(m.mesh,i,x); st.set_material(m.mesh.surface_get_material(i)); st.commit(o)
	for i in o.get_surface_count(): var a=o.surface_get_material(i); if a is StandardMaterial3D and USE.has(n) and not a.has_meta("use"): a.set_meta("use",1); a.albedo_color=USE[n] if a.albedo_texture else a.albedo_color*.8
	s.free(); var im:=ImporterMesh.new(); for i in o.get_surface_count(): im.add_surface(Mesh.PRIMITIVE_TRIANGLES,o.surface_get_arrays(i),[],{},o.surface_get_material(i))
	im.generate_lods(60,25,[]); o=im.get_mesh(); _mm[dos+n]=o; return o
static func semis(par:Node,me:Mesh,tr:Array,ombre:=false,vmin:=0.0,vmax:=0.0,fondu:=0.0)->MultiMeshInstance3D:
	var mm:=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.mesh=me; mm.instance_count=tr.size(); for i in tr.size(): mm.set_instance_transform(i,tr[i])
	var n:=MultiMeshInstance3D.new(); n.multimesh=mm; n.cast_shadow=1 if ombre else 0; n.visibility_range_begin=vmin; n.visibility_range_end=vmax; if fondu>0: n.visibility_range_end_margin=fondu; n.visibility_range_begin_margin=fondu if vmin>0 else 0.0
	par.add_child(n); return n
