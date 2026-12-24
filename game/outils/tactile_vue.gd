extends SceneTree
# vrais événements tactiles (Input.parse_input_event), pouce gauche posé + balayage lent du droit depuis plein de départs
var J; var N; var H
func _init(): f.call_deferred()
func ev(p,i,b): var e=InputEventScreenTouch.new(); e.index=i; e.position=p; e.pressed=b; Input.parse_input_event(e)
func gl(p,i,r): var e=InputEventScreenDrag.new(); e.index=i; e.position=p; e.relative=r; Input.parse_input_event(e)
func att(s): for k in int(s*60): await process_frame
func f():
	root.size=Vector2i(1600,720); J=root.get_node("Jeu"); J.neuf(); H=load("res://scripts/hud.gd").new(); root.add_child(H); J.d.coeur=true; J.d.symbiote=true; J.d.chapitre=3; J.d.etape=2; J.d.niv=14; J.d.pouvoirs={"regard":2,"singularite":1,"eclats":1,"onde":2,"meteore":1,"temps":1,"vrilles":1,"legion":1}; J.d.emplacements=["regard","eclats","onde","meteore"]
	N=load("res://scripts/monde.gd").new(); root.add_child(N); await N.construire(); N.demarrer(); await att(.5); J.en_cine=false; H.visible_jeu=true; H.choix_actif=false; J.joueur.global_position=Vector3(602,N.sol(Vector3(602,0,-215)),-215); J.joueur.invul=9999; await att(.5)
	var W=root.get_visible_rect().size; print("écran ",W," joue=",H._joue())
	for mode in ["seul","pouce gauche posé","cible verrouillée"]:
		var ok=0; var n=0; var rate=[]
		if mode!="seul": ev(Vector2(200,560),0,true); gl(Vector2(200,510),0,Vector2(0,-50)); await att(.1)
		for x in [.46,.55,.64,.70,.76,.82,.86,.90,.94,.97]:
			for y in [.2,.35,.5,.6,.7,.8,.92]:
				J.joueur.global_position=Vector3(602,N.sol(Vector3(602,0,-215)),-215); J.joueur.invul=9999; N.camr.verrou=null; paused=false
				if mode=="cible verrouillée":
					for e in J.etres: if e.vivant and e.camp==1 and e.global_position.distance_to(J.joueur.global_position)<60: N.camr.verrou=e; N.camr.lacet=atan2(-(e.global_position.x-602),-(e.global_position.z+215)); break
				await att(.1); var p=Vector2(x,y)*W; var L=N.camr.lacet; var tot=0.0; ev(p,1,true); await process_frame; var pr=N.camr.lacet
				for k in 40: p.x-=4; gl(p,1,Vector2(-4,0)); await process_frame
				tot=absf(wrapf(N.camr.lacet-L,-PI,PI)); ev(p,1,false); await process_frame; n+=1
				if rad_to_deg(tot)>30: ok+=1
				else: rate.append("%.2f/%.2f=%d°"%[x,y,rad_to_deg(tot)])
				H.pause_demandee.get_connections()
		if mode!="seul": ev(Vector2(200,510),0,false)
		print(mode," : ",ok,"/",n," ratés ",rate)
	quit()
