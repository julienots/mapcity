class_name Esprit extends Joueur
## La dernière pensée de l'Umna : une braise qui vole.
var noyau:MeshInstance3D; var halo:MeshInstance3D; var gp:GPUParticles3D; var queues:Array=[]; var elan:=0.0; var recul:=Vector3.ZERO; var tps:=0.0; var pulse_cd:=0.0; var courant:=Vector3.ZERO; var L:=60
var hist:=PackedVector3Array(); var ruban:MeshInstance3D; var im:ImmediateMesh
func _ready()->void:
	add_child(vis); collision_layer=0; collision_mask=0; var s:=SphereMesh.new(); s.radius=.34; s.height=.68; noyau=MeshInstance3D.new(); noyau.mesh=s; var m:=ShaderMaterial.new(); m.shader=load("res://shaders/braise.gdshader"); m.set_shader_parameter("bruit",Fx.bruit); s.material=m; vis.add_child(noyau); noyau.cast_shadow=0
	halo=MeshInstance3D.new(); var q:=QuadMesh.new(); q.size=Vector2(5.4,5.4); var h:=StandardMaterial3D.new(); h.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; h.blend_mode=BaseMaterial3D.BLEND_MODE_ADD; h.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; var gr:=Gradient.new(); gr.offsets=PackedFloat32Array([0,.12,.3,.55,.8,1]); gr.colors=PackedColorArray([Color(1,1,1,1),Color(1,1,1,.52),Color(1,1,1,.20),Color(1,1,1,.06),Color(1,1,1,.012),Color(1,1,1,0)]); var gt:=GradientTexture2D.new(); gt.gradient=gr; gt.fill=GradientTexture2D.FILL_RADIAL; gt.fill_from=Vector2(.5,.5); gt.fill_to=Vector2(1,.5); gt.width=128; gt.height=128; h.albedo_texture=gt; h.albedo_color=Color(1.0,.20,.08,.70); h.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED; q.material=h; halo.mesh=q; halo.cast_shadow=0; vis.add_child(halo)
	gp=GPUParticles3D.new(); gp.amount=90; gp.lifetime=1.3; gp.local_coords=false; gp.cast_shadow=0; gp.visibility_aabb=AABB(Vector3(-40,-40,-40),Vector3(80,80,80)); var pm:=ParticleProcessMaterial.new(); pm.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; pm.emission_sphere_radius=.35; pm.spread=180; pm.initial_velocity_min=.2; pm.initial_velocity_max=1.6; pm.gravity=Vector3.ZERO; pm.damping_min=.4; pm.damping_max=1.2; pm.scale_min=.4; pm.scale_max=1.3; pm.color=Color(3.0,.55,.22,1); var cc:=CurveTexture.new(); var c:=Curve.new(); c.add_point(Vector2(0,1)); c.add_point(Vector2(1,0)); cc.curve=c; pm.scale_curve=cc; gp.process_material=pm; var pq:=QuadMesh.new(); pq.size=Vector2(.085,.085); var pmt:=h.duplicate(); pmt.albedo_color=Color.WHITE; pmt.vertex_color_use_as_albedo=true; pmt.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES; pq.material=pmt; gp.draw_pass_1=pq; vis.add_child(gp)
	im=ImmediateMesh.new(); ruban=MeshInstance3D.new(); ruban.mesh=im; ruban.top_level=true; ruban.cast_shadow=0; ruban.custom_aabb=AABB(Vector3(-500,-500,-500),Vector3(1000,1000,1000)); var rm:=StandardMaterial3D.new(); rm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; rm.blend_mode=BaseMaterial3D.BLEND_MODE_ADD; rm.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; rm.vertex_color_use_as_albedo=true; rm.cull_mode=BaseMaterial3D.CULL_DISABLED; ruban.material_override=rm; add_child(ruban)
	noeud_lumiere=OmniLight3D.new(); noeud_lumiere.light_color=Color(1,.20,.09); noeud_lumiere.omni_range=26; noeud_lumiere.light_energy=5.5; noeud_lumiere.omni_attenuation=1.2; vis.add_child(noeud_lumiere); vie=Jeu.vie_max(); energie=Jeu.energie_max(); Jeu.joueur=self; etat=VOL
func apparence()->void: pass
func centre()->Vector3: return global_position
func _physics_process(dt:float)->void:
	if not is_instance_valid(camr) or not vivant: return
	tps+=dt; invul=maxf(0,invul-dt); dash_cd=maxf(0,dash_cd-dt); pulse_cd=maxf(0,pulse_cd-dt); hors_combat+=dt; elan=maxf(0,elan-dt); energie=minf(Jeu.energie_max(),energie+dt*16)
	if hors_combat>4: vie=minf(Jeu.vie_max(),vie+dt*9)
	var d:=camr.avant()*-entree.y+camr.droite()*entree.x if entree.length()>.08 and actif else Vector3.ZERO
	if saut_tenu and actif: d.y+=.8
	if descente and actif: d.y-=.8
	d=d.limit_length(1); boost=move_toward(boost,1.0 if entree.length()>.85 else 0.0,dt*.5); var v:=d*(15+9*boost)+courant; if elan>0: v=(d if d.length()>.1 else camr.avant()).normalized()*52
	velocity=velocity.lerp(v,1-exp(-dt*(4.5 if elan<=0 else 14)))+recul; recul=recul.lerp(Vector3.ZERO,minf(1,dt*8)); global_position+=velocity*dt; courant=Vector3.ZERO; camr.dist=6.5
	var b:=1+.10*sin(tps*7)+.05*sin(tps*17); noyau.scale=Vector3.ONE*b*(1+.3*float(elan>0)); halo.scale=Vector3.ONE*(1+.12*sin(tps*3)+boost*.25); noeud_lumiere.light_energy=5.0+sin(tps*7)*.6+elan*8; gp.amount_ratio=.5+.5*boost; Son.boucle("vent",-26+boost*9,1.0+boost*.3)
	hist.insert(0,global_position); if hist.size()>L: hist.resize(L)
	_ruban()
func _ruban()->void:
	im.clear_surfaces(); if hist.size()<8 or hist[0].distance_to(hist[hist.size()-1])<.5: return
	var c:=camr.cam.global_position; im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in hist.size()-1:
		var k:=1.0-float(i)/(hist.size()-1); var t:=hist[i]-hist[i+1]; var s:=t.cross(c-hist[i]); if s.length()<.0001: s=Vector3.UP*.001
		s=s.normalized()*.13*pow(k,1.4); var col:=Color(1.6,.9,.6).lerp(Color(1.1,.05,.02),smoothstep(0,.25,1-k)); col.a=k*k*.7*smoothstep(2.0,6.5,hist[i].distance_to(c)); im.surface_set_color(col); im.surface_add_vertex(hist[i]+s); im.surface_set_color(col); im.surface_add_vertex(hist[i]-s)
	im.surface_end()
func sauter(p:bool)->void: saut_tenu=p
func esquiver()->void:
	if dash_cd>0 or energie<14 or not actif: Son.joue("refus",-8) if dash_cd<=0 else null; return
	energie-=14; dash_cd=.8; elan=.24; invul=.5; Son.joue("esquive",-1,.8); Fx.onde(global_position,2.6,Fx.ROUGE,.4,camr.avant()); Fx.etincelles(global_position,Fx.ROUGE,1.2)
func attaquer()->void:
	if pulse_cd>0 or energie<26 or not actif: Son.joue("refus",-8) if pulse_cd<=0 else null; return
	energie-=26; pulse_cd=1.0; Fx.boule(global_position,11,Fx.ROUGE,.6); Fx.onde(global_position,13,Color(1,.7,.6),.6); Fx.secousse(.35); Son.joue("onde",-4,1.25); if Jeu.niveau.has_method("eclat"): Jeu.niveau.eclat(global_position,13)
func pouvoir(_k:String,_a:=true)->void: pass
func fusionner()->void: pass
func fusion_prete()->bool: return false
func subir(deg:float,rec:=Vector3.ZERO,_de=null,_leger:=false)->void:
	if invul>0 or not vivant: return
	vie-=deg; invul=.7; hors_combat=0; recul=rec; Jeu.hud.flash=.8; Fx.secousse(.6); Son.joue("touche",0,.7); if Jeu.reglages.vibration: Input.vibrate_handheld(60)
	if vie<=0: vivant=false; vis.visible=false; ruban.visible=false; Fx.explosion(global_position,4); Son.joue("mort"); mort.emit()
func ressusciter(p:Vector3)->void: global_position=p; vie=Jeu.vie_max(); energie=Jeu.energie_max(); vivant=true; vis.visible=true; ruban.visible=true; hist.clear(); velocity=Vector3.ZERO; recul=Vector3.ZERO; invul=2; camr.poser()
