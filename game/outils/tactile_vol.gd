extends SceneTree
# décollage au doigt : saut gardé, double appui, triple appui nerveux, puis vol droit, montée, descente (vrais événements tactiles)
var J; var N; var H
func _init(): f.call_deferred()
func ev(p,i,b): var e=InputEventScreenTouch.new(); e.index=i; e.position=p; e.pressed=b; Input.parse_input_event(e)
func gl(p,i,r): var e=InputEventScreenDrag.new(); e.index=i; e.position=p; e.relative=r; Input.parse_input_event(e)
func att(s): for k in int(s*60): await physics_frame
func pose(): J.joueur.etat=0; J.joueur.velocity=Vector3.ZERO; J.joueur.global_position=Vector3(300,N.sol(Vector3(300,0,-600)),-600); await att(.6)
func h(): return snappedf(J.joueur.global_position.y-N.sol(J.joueur.global_position),.1)
func f():
	root.size=Vector2i(1600,720); J=root.get_node("Jeu"); J.neuf(); H=load("res://scripts/hud.gd").new(); root.add_child(H); J.d.coeur=true; J.d.chapitre=3; J.d.etape=2
	N=load("res://scripts/monde.gd").new(); root.add_child(N); await N.construire(); N.demarrer(); await att(.5); J.en_cine=false; H.visible_jeu=true; J.joueur.invul=9999
	var s=H.boutons["saut"].p; var d=H.boutons["descente"].p
	await pose(); ev(s,1,true); await att(1.0); ev(s,1,false); await att(.1); print("saut gardé 1 s : état ",J.joueur.etat," hauteur ",h())
	await pose(); for q in 2: ev(s,1,true); await att(.08); ev(s,1,false); await att(.15)
	await att(.5); print("double appui : état ",J.joueur.etat," hauteur ",h())
	await pose()
	for q in 4: ev(s,1,true); await att(.05); ev(s,1,false); await att(.08)
	await att(.5); print("quatre appuis nerveux : état ",J.joueur.etat," hauteur ",h())
	N.camr.tangage=-.18; N.camr.lacet=0; var y=J.joueur.global_position.y; var p0=J.joueur.global_position; ev(Vector2(200,560),0,true); gl(Vector2(200,500),0,Vector2(0,-60)); await att(3); print("3 s tout droit, caméra normale : état ",J.joueur.etat," avance ",snappedf(p0.distance_to(J.joueur.global_position),1)," m, altitude ",snappedf(J.joueur.global_position.y-y,.1)); ev(Vector2(200,500),0,false); await att(1)
	y=J.joueur.global_position.y; ev(s,1,true); await att(1.5); ev(s,1,false); print("monter 1,5 s : ",snappedf(J.joueur.global_position.y-y,.1)); await att(1); y=J.joueur.global_position.y; await att(1); print("relâché, 1 s : ",snappedf(J.joueur.global_position.y-y,.1))
	y=J.joueur.global_position.y; ev(d,1,true); await att(1); ev(d,1,false); print("descendre 1 s : ",snappedf(J.joueur.global_position.y-y,.1)); await att(1); y=J.joueur.global_position.y; await att(1); print("relâché, 1 s : ",snappedf(J.joueur.global_position.y-y,.1)," tenus ",J.joueur.saut_tenu,J.joueur.descente); quit()
