class_name Cinema extends CanvasLayer
## Dernière passe d'image : piqué, rais de lumière, étalonnage par lieu, vignette, aberration aux gros chocs.
var m:=ShaderMaterial.new(); var pf:=ShaderMaterial.new(); var pq:MeshInstance3D; var astre:Vector3=Vector3.INF; var force_r:=1.0; var _r:=0.0; var _c:=0.0; var coupe:=false
func _init()->void:
	layer=1; var z:=ColorRect.new(); m.shader=load("res://shaders/cinema.gdshader"); z.material=m; z.mouse_filter=Control.MOUSE_FILTER_IGNORE; add_child(z); z.set_anchors_preset(Control.PRESET_FULL_RECT)
func _ready()->void: # ombres de contact et nappe de brume, dessinées avant tout ce qui est transparent
	pf.shader=load("res://shaders/profondeur.gdshader"); pf.set_shader_parameter("bruit",Fx.bruit); pf.render_priority=-128; var q:=QuadMesh.new(); q.size=Vector2(2,2); pq=MeshInstance3D.new(); pq.mesh=q; pq.material_override=pf; pq.cast_shadow=0; pq.extra_cull_margin=16384; pq.custom_aabb=AABB(Vector3.ONE*-9000,Vector3.ONE*18000); add_child(pq)
func brume(c:Color,f:float,h:=1.5)->Cinema: pf.set_shader_parameter("brume",c); pf.set_shader_parameter("nappe",f); pf.set_shader_parameter("haut_nappe",h); return self
func ton(ombres:Vector3,lum:Vector3,contraste:=1.1,satur:=1.06,vign:=.38)->Cinema:
	for k in [["ombres",ombres],["lumieres",lum],["contraste",contraste],["satur",satur],["vignette",vign]]: m.set_shader_parameter(k[0],k[1])
	return self
func rais(dir:Vector3,coul:Color,f:float)->void: pf.set_shader_parameter("vers_astre",dir); pf.set_shader_parameter("halo",coul); pf.set_shader_parameter("halo_f",f); astre=dir; force_r=f; m.set_shader_parameter("teinte_rais",coul) # dir : vers l'astre
func _process(dt:float)->void:
	var q:=int(Jeu.reglages.qualite); var k:=0.0; pq.visible=q>0 and not coupe; pf.set_shader_parameter("taps",[0,6,11][q]); m.set_shader_parameter("pique",[.35,.55,.35][q]); m.set_shader_parameter("clarte",pow(2.0,(.5-float(Jeu.reglages.clarte))*1.2)); _c=lerpf(_c,Fx.secousse_f,minf(1,dt*12)); m.set_shader_parameter("choc",_c if _c>.25 else 0.0)
	if q>0 and astre!=Vector3.INF and is_instance_valid(Jeu.cam) and Jeu.cam.is_inside_tree():
		var c:Camera3D=Jeu.cam; var f:float=(-c.global_basis.z).dot(astre)
		if f>.12: var p:=c.unproject_position(c.global_position+astre*100.0)/c.get_viewport().get_visible_rect().size; m.set_shader_parameter("soleil",p); k=force_r*smoothstep(.12,.55,f)
	_r=lerpf(_r,k,minf(1,dt*6)); m.set_shader_parameter("rais",_r if _r>.02 else 0.0)
