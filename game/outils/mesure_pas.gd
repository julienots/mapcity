extends SceneTree
# glisse du pied d'appui et amplitude des os, à chaque allure (après la couche de vie)
func _init(): f.call_deferred()
var G:={}
func f():
	var J=root.get_node("Jeu"); J.neuf(); var N=load("res://outils/_piste.gd").new(); root.add_child(N); await N.construire(); var j=J.joueur; var sk:Skeleton3D=j.perso.sk
	var lire:=func(): for b in ["ball_l","ball_r","foot_l","foot_r","Head","spine_03","hand_l","hand_r","pelvis"]: G[b]=sk.global_transform*sk.get_bone_global_pose(sk.find_bone(b))
	var fin:=Node.new(); var d=SkeletonModifier3D.new(); d.set_script(load("res://outils/_lecteur.gd")); d.cb=lire; sk.add_child(d)
	for e in [0.0,.15,.3,.5,.62,.74,1.0]:
		j.entree=Vector2(0,-e); await create_timer(1.8).timeout; var gl:=[]; var pr:={}; var mi:={}; var ma:={}; var cad:=0.0; var bas:=9.0; var haut:=0.0
		for i in 150:
			await process_frame; await process_frame
			var bl:Vector3=G.ball_l.origin; var br:Vector3=G.ball_r.origin; var a:="ball_l" if bl.y<br.y else "ball_r"; var sens:Vector3=j.velocity.normalized(); if pr.has(a) and pr.get("q")==a and G[a].origin.y<.035: var v:Vector3=G[a].origin-pr[a]; gl.append(v.dot(sens)*30.0)
			pr={"ball_l":bl,"ball_r":br,"q":a}; bas=minf(bas,minf(bl.y,br.y)); haut=maxf(haut,minf(bl.y,br.y))
			for b in ["Head","hand_l","hand_r","pelvis","spine_03"]: var p:Vector3=j.vis.global_transform.affine_inverse()*G[b].origin; mi[b]=(mi.get(b,p) as Vector3).min(p); ma[b]=(ma.get(b,p) as Vector3).max(p)
			cad+=j.cadence/150
		gl.sort(); var s:="joystick %.2f  vitesse %.2f m/s cadence %.2f | glisse signée %.2f (n %d) m/s | appui y %.3f..%.3f | amplitude cm : "%[e,Vector2(j.velocity.x,j.velocity.z).length(),cad,gl[gl.size()/2] if gl.size() else 0.0,gl.size(),bas,haut]
		for b in mi: s+="%s %s  "%[b,((ma[b]-mi[b])*100).round()]
		print("PAS ",s)
	quit()
