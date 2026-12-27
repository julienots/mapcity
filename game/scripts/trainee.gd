class_name Trainee extends MeshInstance3D
## Ruban lumineux derrière la lame : arc réel autour de la garde, d'autant plus vif que la lame va vite.
var im:=ImmediateMesh.new(); var pts:Array=[]; const DUREE:=.15; const N:=7
static var _m:ShaderMaterial; var source:Callable # rend [pointe, garde, active], lu une fois l'animation posée
func _ready()->void:
	mesh=im; cast_shadow=0; custom_aabb=AABB(Vector3(-5000,-5000,-5000),Vector3(10000,10000,10000))
	if _m==null: _m=ShaderMaterial.new(); _m.shader=load("res://shaders/trainee.gdshader"); _m.set_shader_parameter("bruit",Fx.bruit)
	material_override=_m; process_priority=100
func _process(dt:float)->void:
	if source.is_valid(): var r:Array=source.call(); avancer(r[0],r[1],r[2],dt)
## a : pointe, b : garde
func avancer(a:Vector3,b:Vector3,on:bool,dt:float)->void:
	for p in pts: p[2]+=dt
	while pts.size()>0 and pts[0][2]>DUREE: pts.pop_front()
	if on:
		var f:=0.0; if pts.size()>0: f=smoothstep(5.0,17.0,a.distance_to(pts[-1][0])/maxf(dt,.001)); f=maxf(f,pts[-1][3]-dt*9.0)
		pts.append([a,b,0.0,f])
	im.clear_surfaces(); var n:=pts.size(); if n<3: return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in n-1:
		var p0=pts[maxi(0,i-1)]; var p1=pts[i]; var p2=pts[i+1]; var p3=pts[mini(n-1,i+2)]
		var d1:Vector3=p1[0]-p1[1]; var d2:Vector3=p2[0]-p2[1]; var l1:=d1.length(); var l2:=d2.length(); if l1<.01 or l2<.01: continue
		var u1:=d1/l1; var u2:=d2/l2; var arc:=u1.dot(u2)>-.98
		for k in N+(1 if i==n-2 else 0):
			var f:=float(k)/N; var v:float=1.0-lerpf(p1[2],p2[2],f)/DUREE; var g:Vector3=p1[1].cubic_interpolate(p2[1],p0[1],p3[1],f); var u:=u1.slerp(u2,f) if arc else u1.lerp(u2,f)
			im.surface_set_color(Color(1,1,1,lerpf(p1[3],p2[3],f))); im.surface_set_uv(Vector2(v,0)); im.surface_add_vertex(g+u*lerpf(l1,l2,f)); im.surface_set_uv(Vector2(v,1)); im.surface_add_vertex(g)
	im.surface_end()
