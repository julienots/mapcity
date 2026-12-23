class_name Terrain extends Node3D
## Relief 2 km × 2 km déplacé par le GPU, anneaux de détail autour de la caméra. sol() lit la même carte.
const N:=1025; const M:=32
var h:PackedFloat32Array; var tex:ImageTexture; var mat:=ShaderMaterial.new(); var anneaux:Array[MeshInstance3D]=[]; var eau:MeshInstance3D; var mat_eau:=ShaderMaterial.new()
func charger()->void:
	var f:=FileAccess.open("res://assets/monde/hauteur.bin",FileAccess.READ); var b:=f.get_buffer(f.get_length()); f.close(); h=b.to_float32_array(); tex=ImageTexture.create_from_image(Image.create_from_data(N,N,false,Image.FORMAT_RF,b))
	mat.shader=load("res://shaders/terrain.gdshader"); communs(mat); mat.set_shader_parameter("ta",load("res://assets/tex/sol_a.png")); mat.set_shader_parameter("tn",load("res://assets/tex/sol_n.png")); mat.set_shader_parameter("ao",load("res://assets/monde/ao.png"))
	var plein:=_grille(false); var trou:=_grille(true); var p:=2.0
	for i in 6: # 2, 4, 8, 16, 32, 64 m
		var m:=MeshInstance3D.new(); m.mesh=plein if i==0 else trou; m.material_override=mat; m.set_instance_shader_parameter("pas",p); m.set_instance_shader_parameter("demi",p*M); m.custom_aabb=AABB(Vector3(-p*M,-40,-p*M),Vector3(p*M*2,400,p*M*2)); m.cast_shadow=1 if i<2 else 0; add_child(m); anneaux.append(m); p*=2
	mat_eau.shader=load("res://shaders/eau.gdshader"); mat_eau.set_shader_parameter("hauteurs",tex); mat_eau.set_shader_parameter("bruit",Fx.bruit); eau=MeshInstance3D.new(); var pl:=PlaneMesh.new(); pl.size=Vector2(6000,6000); pl.subdivide_width=375; pl.subdivide_depth=375; eau.mesh=_mer(); eau.material_override=mat_eau; eau.cast_shadow=0; add_child(eau)
func communs(m:ShaderMaterial)->void: m.set_shader_parameter("hauteurs",tex); m.set_shader_parameter("biomes",load("res://assets/monde/biomes.png")); m.set_shader_parameter("relief",load("res://assets/monde/relief.png")); m.set_shader_parameter("bruit",Fx.bruit)
func _mer()->ArrayMesh: # maille de 16 m près de l'île, un seul grand cadre au loin
	var v:=PackedVector3Array(); var ix:=PackedInt32Array(); var n:=128
	for z in n+1: for x in n+1: v.append(Vector3((x-n/2)*16.0,0,(z-n/2)*16.0))
	for z in n: for x in n:
		var c:=false; for q in [[0,0],[16,0],[0,16],[16,16],[8,8]]: if hauteur((x-n/2)*16.0+q[0],(z-n/2)*16.0+q[1])<.6: c=true
		if not c: continue
		var i:=z*(n+1)+x; ix.append_array([i,i+1,i+n+2,i,i+n+2,i+n+1])
	var b:=v.size(); var g:=1024.0; var G:=5200.0
	for s in [[-G,-G],[G,-G],[G,G],[-G,G],[-g,-g],[g,-g],[g,g],[-g,g]]: v.append(Vector3(s[0],0,s[1]))
	for k in 4: var a:=k; var c:=(k+1)%4; ix.append_array([b+a,b+c,b+4+c,b+a,b+4+c,b+4+a])
	var a:=[]; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX]=v; a[Mesh.ARRAY_INDEX]=ix; var nn:=PackedVector3Array(); nn.resize(v.size()); nn.fill(Vector3.UP); a[Mesh.ARRAY_NORMAL]=nn; var o:=ArrayMesh.new(); o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a); return o
func _grille(tr:bool)->ArrayMesh:
	var v:=PackedVector3Array(); var ix:=PackedInt32Array(); var n:=M*2
	for z in n+1: for x in n+1: v.append(Vector3(x-M,0,z-M))
	for z in n:
		for x in n:
			if tr and x>=M/2 and x<M+M/2 and z>=M/2 and z<M+M/2: continue
			var i:=z*(n+1)+x
			if (x+z)%2==0: ix.append_array([i,i+1,i+n+2,i,i+n+2,i+n+1])
			else: ix.append_array([i,i+1,i+n+1,i+1,i+n+2,i+n+1])
	var a:=[]; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX]=v; a[Mesh.ARRAY_INDEX]=ix; var nn:=PackedVector3Array(); nn.resize(v.size()); nn.fill(Vector3.UP); a[Mesh.ARRAY_NORMAL]=nn; var o:=ArrayMesh.new(); o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a); return o
func recentrer(c:Vector3)->void:
	var x:=roundf(c.x/64.0)*64.0; var z:=roundf(c.z/64.0)*64.0
	if anneaux[0].position.x!=x or anneaux[0].position.z!=z: for m in anneaux: m.position=Vector3(x,0,z)
func hauteur(x:float,z:float)->float:
	var u:=clampf(x*.5+512.0,0,1023.99); var v:=clampf(z*.5+512.0,0,1023.99); var i:=int(u); var j:=int(v); var a:=u-i; var b:=v-j; var k:=j*N+i
	return lerpf(lerpf(h[k],h[k+1],a),lerpf(h[k+N],h[k+N+1],a),b)
func normale(x:float,z:float)->Vector3: return Vector3(hauteur(x-1.5,z)-hauteur(x+1.5,z),3.0,hauteur(x,z-1.5)-hauteur(x,z+1.5)).normalized()
