class_name Decor
## Pose d'objets, collisions simples, semis en MultiMesh.
const USE:={"Barrel_01":Color(.38,.30,.28),"namaqualand_boulder_02":Color(.42,.38,.37),"namaqualand_boulder_05":Color(.40,.36,.35),"wooden_crate_01":Color(.55,.50,.47),"tree_stump_01":Color(.50,.45,.42),"fern_02":Color(.55,.46,.36),"covered_car":Color(.55,.52,.50)} # tout a pris la suie
static var _sc:={}; static var _mm:={}
static func scene(n:String)->PackedScene:
	if not _sc.has(n): _sc[n]=load("res://assets/decor/%s.glb"%n)
	return _sc[n]
static func pose(par:Node,n:String,p:Vector3,ry:=0.0,e:=1.0,col:=Vector3.ZERO,lueur:=1.0)->Node3D:
	var o:Node3D=scene(n).instantiate(); par.add_child(o); o.position=p; o.rotation.y=ry; o.scale=Vector3.ONE*e
	if col!=Vector3.ZERO: boite(par,p+Vector3(0,col.y*.5,0),col,ry)
	if lueur!=1.0: eclaire(o,lueur)
	return o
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
	for i in o.get_surface_count(): var a=o.surface_get_material(i); if a is StandardMaterial3D and USE.has(n) and not a.has_meta("use"): a.set_meta("use",1); a.albedo_color=USE[n]
	s.free(); var im:=ImporterMesh.new(); for i in o.get_surface_count(): im.add_surface(Mesh.PRIMITIVE_TRIANGLES,o.surface_get_arrays(i),[],{},o.surface_get_material(i))
	im.generate_lods(60,25,[]); o=im.get_mesh(); _mm[dos+n]=o; return o
static func semis(par:Node,me:Mesh,tr:Array,ombre:=false,vmin:=0.0,vmax:=0.0,fondu:=0.0)->MultiMeshInstance3D:
	var mm:=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.mesh=me; mm.instance_count=tr.size(); for i in tr.size(): mm.set_instance_transform(i,tr[i])
	var n:=MultiMeshInstance3D.new(); n.multimesh=mm; n.cast_shadow=1 if ombre else 0; n.visibility_range_begin=vmin; n.visibility_range_end=vmax; if fondu>0: n.visibility_range_end_margin=fondu; n.visibility_range_begin_margin=fondu if vmin>0 else 0.0
	par.add_child(n); return n
