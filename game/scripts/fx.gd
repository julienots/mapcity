extends Node
## Effets : tout est réservé d'avance, rien n'est créé pendant le combat.
var bruit:Texture2D; var _an:Array=[]; var _bo:Array=[]; var _ce:Array=[]; var _lu:Array=[]; var _et:Array=[]; var _fu:Array=[]; var _de:Array=[]; var _or:Array=[]; var idx:={}
var secousse_f:=0.0; var secousse_d:=0.0; var anims:Array=[]; var orbes_act:Array=[]; var rac:Node3D; var _arret:=0.0
const ROUGE:=Color(1,.10,.04); const OR:=Color(1,.66,.25); const BLANC:=Color(1,.92,.86); const NOIR:=Color(.25,.05,.09)
func _sm(ch:String)->ShaderMaterial: var m:=ShaderMaterial.new(); m.shader=load("res://shaders/%s.gdshader"%ch); m.set_shader_parameter("bruit",bruit); return m
func _ready()->void:
	process_mode=PROCESS_MODE_PAUSABLE; bruit=load("res://assets/tex/bruit.png"); rac=Node3D.new(); add_child(rac)
	var pl:=PlaneMesh.new(); pl.size=Vector2(2,2); pl.material=_sm("anneau"); var pc:=PlaneMesh.new(); pc.size=Vector2(2,2); pc.material=_sm("cercle"); var sp:=SphereMesh.new(); sp.radial_segments=28; sp.rings=16; sp.radius=1; sp.height=2; sp.material=_sm("boule")
	for i in 10: _an.append(_mi(pl)); _bo.append(_mi(sp))
	for i in 16: _ce.append(_mi(pc))
	for i in 5: var l:=OmniLight3D.new(); l.visible=false; l.shadow_enabled=false; rac.add_child(l); _lu.append(l)
	for i in 14: _et.append(_etin())
	for i in 9: _fu.append(_fumee())
	for i in 8: _de.append(_debris())
	var q:=QuadMesh.new(); q.size=Vector2(.34,.34); var m:=StandardMaterial3D.new(); m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD; m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED; m.albedo_texture=point(); m.albedo_color=Color(3,.5,.25); q.material=m
	for i in 40: _or.append(_mi(q))
func _mi(me:Mesh)->MeshInstance3D: var i:=MeshInstance3D.new(); i.mesh=me; i.visible=false; i.cast_shadow=0; rac.add_child(i); return i
static var _pt:Texture2D
static func point()->Texture2D:
	if _pt==null: var g:=Gradient.new(); g.set_color(0,Color(1,1,1,1)); g.set_color(1,Color(1,1,1,0)); g.add_point(.35,Color(1,1,1,.42)); var t:=GradientTexture2D.new(); t.gradient=g; t.fill=GradientTexture2D.FILL_RADIAL; t.fill_from=Vector2(.5,.5); t.fill_to=Vector2(1,.5); t.width=64; t.height=64; _pt=t
	return _pt
func _gp(n:int,vie:float)->GPUParticles3D:
	var g:=GPUParticles3D.new(); g.amount=n; g.lifetime=vie; g.one_shot=true; g.explosiveness=.96; g.emitting=false; g.local_coords=false; g.visibility_aabb=AABB(Vector3(-12,-12,-12),Vector3(24,24,24)); g.cast_shadow=0; g.fixed_fps=0; g.interpolate=false; rac.add_child(g); return g
func _courbe(a:float,b:float,c:float)->CurveTexture: var k:=Curve.new(); k.max_value=2; k.add_point(Vector2(0,a)); k.add_point(Vector2(.35,b)); k.add_point(Vector2(1,c)); var t:=CurveTexture.new(); t.curve=k; return t
func _etin()->GPUParticles3D:
	var g:=_gp(26,.7); var p:=ParticleProcessMaterial.new(); p.direction=Vector3.UP; p.spread=180; p.initial_velocity_min=4; p.initial_velocity_max=15; p.gravity=Vector3(0,-14,0); p.damping_min=2; p.damping_max=6; p.scale_min=.5; p.scale_max=1.3; p.scale_curve=_courbe(1,1,0); p.particle_flag_align_y=true; p.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius=.2; g.process_material=p
	var q:=QuadMesh.new(); q.size=Vector2(.045,.46); var m:=StandardMaterial3D.new(); m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD; m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture=point(); m.vertex_color_use_as_albedo=true; m.cull_mode=BaseMaterial3D.CULL_DISABLED; m.billboard_mode=BaseMaterial3D.BILLBOARD_FIXED_Y; m.billboard_keep_scale=true; q.material=m; g.draw_pass_1=q; return g
func _fumee()->GPUParticles3D:
	var g:=_gp(16,2.4); g.explosiveness=.8; var p:=ParticleProcessMaterial.new(); p.direction=Vector3.UP; p.spread=75; p.initial_velocity_min=1; p.initial_velocity_max=5; p.gravity=Vector3(0,.8,0); p.damping_min=2; p.damping_max=4; p.angle_max=360; p.angular_velocity_min=-30; p.angular_velocity_max=30; p.scale_min=1.2; p.scale_max=2.8; p.scale_curve=_courbe(.35,1.1,1.9); p.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius=.6
	var gr:=Gradient.new(); gr.set_color(0,Color(1,1,1,.0)); gr.set_color(1,Color(1,1,1,0)); gr.add_point(.12,Color(1,1,1,.55)); gr.add_point(.5,Color(1,1,1,.28)); var gt:=GradientTexture1D.new(); gt.gradient=gr; p.color_ramp=gt; g.process_material=p
	var q:=QuadMesh.new(); q.size=Vector2(1.6,1.6); var m:=StandardMaterial3D.new(); m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture=nuage(); m.vertex_color_use_as_albedo=true; m.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES; m.proximity_fade_enabled=false; q.material=m; g.draw_pass_1=q; return g
static var _nu:Texture2D
static func nuage()->Texture2D:
	if _nu==null:
		var n:=FastNoiseLite.new(); n.frequency=.035; n.fractal_octaves=4; var im:=Image.create(96,96,false,Image.FORMAT_RGBA8)
		for y in 96:
			for x in 96: var r:=Vector2(x-48,y-48).length()/48.0; var v:=clampf((1.0-r)*1.5+n.get_noise_2d(x,y)*1.1-.15,0,1); var c:=.62+.38*n.get_noise_2d(x+200,y); im.set_pixel(x,y,Color(c,c,c,v*v*(3-2*v)))
		im.generate_mipmaps(); _nu=ImageTexture.create_from_image(im)
	return _nu
func _debris()->GPUParticles3D:
	var g:=_gp(18,1.8); var p:=ParticleProcessMaterial.new(); p.direction=Vector3.UP; p.spread=70; p.initial_velocity_min=5; p.initial_velocity_max=14; p.gravity=Vector3(0,-19,0); p.angular_velocity_min=-400; p.angular_velocity_max=400; p.scale_min=.25; p.scale_max=1.1; p.scale_curve=_courbe(1,1,0); p.particle_flag_rotate_y=true; p.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius=.5; g.process_material=p
	g.draw_pass_1=eclat_mesh(); return g
static var _em:ArrayMesh
static func eclat_mesh()->ArrayMesh:
	if _em==null:
		var s:=SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var h:=Vector3(.03,.42,0); var b:=Vector3(0,-.16,.02); var c:=[Vector3(.12,0,.05),Vector3(-.02,.04,.13),Vector3(-.13,-.02,.0),Vector3(.02,.0,-.10)]
		for i in 4: s.set_smooth_group(-1); s.add_vertex(c[i]); s.add_vertex(h); s.add_vertex(c[(i+1)%4]); s.add_vertex(c[(i+1)%4]); s.add_vertex(b); s.add_vertex(c[i])
		s.generate_normals(); var m:=StandardMaterial3D.new(); m.albedo_color=Color(.03,.025,.035); m.roughness=.18; m.metallic=.2; m.cull_mode=BaseMaterial3D.CULL_DISABLED; m.emission_enabled=true; m.emission=Color(.25,.015,.005); s.set_material(m); _em=s.commit()
	return _em
func _pris(a:Array,k:String): idx[k]=(idx.get(k,-1)+1)%a.size(); return a[idx[k]]
func _joue(n:MeshInstance3D,du:float,ech0:float,ech1:float,col:Color)->void:
	n.visible=true; n.scale=Vector3.ONE*maxf(ech0,.01); n.set_instance_shader_parameter("teinte",col); n.set_instance_shader_parameter("t",0.0)
	for a in anims:
		if a[0]==n: a[1]=0.0; a[2]=du; a[3]=ech0; a[4]=ech1; return
	anims.append([n,0.0,du,ech0,ech1])
func onde(pos:Vector3,r:float,col:=ROUGE,du:=.7,axe:=Vector3.UP)->void:
	var n:MeshInstance3D=_pris(_an,"an"); n.global_position=pos+axe*.12; n.basis=Basis(Quaternion(Vector3.UP,axe)) if axe!=Vector3.UP else Basis(); _joue(n,du,r,r,col)
func boule(pos:Vector3,r:float,col:=ROUGE,du:=.55)->void: var n:MeshInstance3D=_pris(_bo,"bo"); n.global_position=pos; n.basis=Basis(); _joue(n,du,r*.35,r,col)
func cercle(pos:Vector3,r:float,du:float,col:=OR)->MeshInstance3D: var n:MeshInstance3D=_pris(_ce,"ce"); n.global_position=pos+Vector3(0,.10,0); n.basis=Basis(); _joue(n,du,r,r,col); return n
func lumiere(pos:Vector3,col:=ROUGE,e:=6.0,r:=14.0,du:=.35)->void:
	var l:OmniLight3D=_pris(_lu,"lu"); l.global_position=pos; l.light_color=col; l.omni_range=r; l.light_energy=e; l.visible=true; var t:=create_tween(); t.tween_property(l,"light_energy",0.0,du); t.tween_callback(func(): l.visible=false)
func etincelles(pos:Vector3,col:=ROUGE,f:=1.0,dir:=Vector3.ZERO)->void:
	var g:GPUParticles3D=_pris(_et,"et"); var p:ParticleProcessMaterial=g.process_material; g.global_position=pos; var k:=clampf(1.2+2.2*f,1.4,3.5); p.color=Color(col.r*k,col.g*k,col.b*k,1); var t:=clampf(.35+.65*f,.45,1.0); p.scale_min=.5*t; p.scale_max=1.3*t; p.initial_velocity_min=4*f; p.initial_velocity_max=15*f; p.direction=dir if dir!=Vector3.ZERO else Vector3.UP; p.spread=48 if dir!=Vector3.ZERO else 180; g.restart()
func fumee(pos:Vector3,t:=1.0,col:=Color(.30,.27,.26))->void:
	var g:GPUParticles3D=_pris(_fu,"fu"); var p:ParticleProcessMaterial=g.process_material; g.global_position=pos; p.color=col; p.scale_min=1.2*t; p.scale_max=2.8*t; p.initial_velocity_max=5*sqrt(t); p.emission_sphere_radius=.6*t; g.restart()
func debris(pos:Vector3,f:=1.0,e:=1.0)->void:
	var g:GPUParticles3D=_pris(_de,"de"); var p:ParticleProcessMaterial=g.process_material; g.global_position=pos; p.initial_velocity_min=5*f; p.initial_velocity_max=14*f; p.scale_min=.25*e; p.scale_max=1.1*e; g.restart()
func impact(pos:Vector3,col:=ROUGE,f:=1.0)->void: etincelles(pos,col,f); boule(pos,.55*f,col,.22); lumiere(pos,col,3.5*f,7,.18)
func explosion(pos:Vector3,r:float,col:=ROUGE)->void:
	boule(pos,r,col,.6); onde(pos,r*1.5,col,.7); etincelles(pos,col,1.0+r*.12); debris(pos,.8+r*.06,1.0+r*.06); fumee(pos,.8+r*.16,Color(.22,.18,.18)); lumiere(pos+Vector3.UP,col,9,r*3.5,.5); secousse(clampf(r*.07,.12,.9),.35); Son.ici("explosion",pos,clampf(r-6,-4,6))
func orbes(pos:Vector3,n:int)->void:
	for i in mini(n,10):
		var o:MeshInstance3D=_pris(_or,"or"); o.visible=true; o.global_position=pos; o.scale=Vector3.ONE*randf_range(.7,1.4); orbes_act.append([o,Vector3(randf_range(-4,4),randf_range(3,8),randf_range(-4,4)),0.0])
func secousse(f:float,du:=.3)->void: secousse_f=maxf(secousse_f,f); secousse_d=maxf(secousse_d,du)
func arret(ms:float)->void: # arrêt sur image à l'impact
	if Jeu.en_cine: return
	_arret=maxf(_arret,ms/1000.0); Engine.time_scale=.05
func _process(dt:float)->void:
	if _arret>0:
		_arret-=dt/maxf(Engine.time_scale,.001)
		if _arret<=0: Engine.time_scale=1.0
	for i in range(anims.size()-1,-1,-1):
		var a=anims[i]; a[1]+=dt; var t:float=clampf(a[1]/a[2],0,1); a[0].set_instance_shader_parameter("t",t); var e:float=1-pow(1-t,3); a[0].scale=Vector3.ONE*maxf(.01,lerpf(a[3],a[4],e))
		if t>=1: a[0].visible=false; anims.remove_at(i)
	if orbes_act.size()>0 and Jeu.joueur and is_instance_valid(Jeu.joueur):
		var c:Vector3=Jeu.joueur.global_position+Vector3(0,1.4,0)
		for i in range(orbes_act.size()-1,-1,-1):
			var o=orbes_act[i]; o[2]+=dt; var v:Vector3=c-o[0].global_position; var k:=clampf((o[2]-.35)*2.4,0,1); o[1]=o[1].lerp(v.normalized()*(14+30*o[2]),k*minf(1,dt*7)); o[1].y-=9*dt*(1-k); o[0].global_position+=o[1]*dt
			if (v.length()<1.1 and o[2]>.35) or o[2]>3.5: o[0].visible=false; orbes_act.remove_at(i); Son.joue("essence",-9,1.0,.2)
	if secousse_d>0: secousse_d-=dt
	else: secousse_f=lerpf(secousse_f,0,minf(1,dt*7))
func decalage()->Vector3: # lu par la caméra
	if secousse_f<.004: return Vector3.ZERO
	var t:=Time.get_ticks_msec()*.001; return Vector3(sin(t*61.0)+sin(t*37.3),sin(t*53.7+2)+sin(t*41.1),0)*.5*secousse_f
func nettoyer()->void:
	for a in anims: a[0].visible=false
	for o in orbes_act: o[0].visible=false
	anims.clear(); orbes_act.clear(); secousse_f=0; Engine.time_scale=1.0; _arret=0
