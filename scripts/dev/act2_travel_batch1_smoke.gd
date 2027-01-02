extends SceneTree
const FILM := preload("res://scripts/travel/act2_batch1.gd")
const PREVIEW := "res://scenes/dev/act2_travel_batch1.tscn"
const DECK := "res://scenes/dev/act2_southern_road_deck.tscn"
const VIS := preload("res://scripts/travel/travel_actor_visuals.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("TRAVEL II: "+label)

# Actual opaque HD texture bounds (not the full transparent logical cell).
# Side art was inspected: Knight/Ranger/Mage source idle/walk all face right.
func _silhouette(node: Sprite2D) -> Rect2:
	var image := node.texture.get_image()
	var used := image.get_used_rect()
	var logical := node.texture.get_size()
	var ratio := logical / Vector2(image.get_size())
	var local := Vector2(used.position)*ratio-logical*0.5
	var extent := Vector2(used.size)*ratio
	if node.flip_h:
		local.x = -local.x-extent.x
	return Rect2(node.position+local*node.scale,extent*node.scale)

func _run() -> void:
	var view: Control = (load(PREVIEW) as PackedScene).instantiate()
	root.add_child(view)
	await process_frame
	_check(view.safe and is_instance_valid(view.movie), "isolated F6")
	if not is_instance_valid(view.movie):
		quit(1)
		return
	for s in FILM.EVENT_IDS.size():
		for b in 2:
			for p in view.PARTIES.size():
				view.scene_index=s
				view.branch=b
				view.party_index=p
				_check(view.replay(),"actual resolver and player")
				if not is_instance_valid(view.movie):
					quit(1)
					return
				var film: Node2D = view.movie.stage
				var state: Node = view.state
				var id: String = FILM.EVENT_IDS[s]
				var choice: String = FILM.PROFILES.data[id].actions[b]
				_check(film.available and film.action==choice and state.get_event_outcome(id)==choice, "true resolved action")
				_check(view.model.history.size()==1 and film.roles==state.party_roles,"exact roster / one event")
				var gold: int = state.gold
				var health: Dictionary = state.hero_current_hp.duplicate()
				var facts: Dictionary = view.model.facts.duplicate()
				_check(gold==40-({"guide":5,"save_seed":8,"repair":7}.get(choice,0)), "actual cost")
				if choice in ["guide","wheel","save_seed","iron"]:
					_check(facts.has("seed_saved" if choice=="save_seed" else "repair_iron" if choice=="iron" else choice),"actual path fact")
				else:
					_check(not view.movie.caption.is_empty() and "+%s" % (9 if choice=="rations" else 16) in view.movie.caption if film.roles.size()==1 else "HP" in view.movie.caption, "actual healing text")
				for t in [0.0,0.55,1.4,2.3,FILM.ARRIVE-0.02,FILM.ARRIVE,FILM.EXCHANGE-0.1,FILM.EXCHANGE+0.3,FILM.LEAVE,FILM.LEAVE+0.02,5.9,7.2,FILM.LENGTH]:
					film.seek(t)
					var tr: Transform2D = film.world.transform
					_check(tr.origin.x<=0.01 and tr.origin.y<=0.01 and tr.origin.x+1280*tr.x.length()>=1279.9 and tr.origin.y+720*tr.y.length()>=719.9,"camera covers frame")
					_check(film.actors.size()==film.roles.size(),"no fictitious hero")
					for role in film.roles:
						var actor: Sprite2D=film.actors[role]
						var foot: Vector2=film.party_feet[role]
						var sole:=float(VIS.logical_image(actor.texture).get_used_rect().end.y)
						_check(absf(actor.position.y+(sole-48)*actor.scale.y-foot.y)<0.02 and foot.y>=520 and foot.y<=580,"grounded original actor")
						_check(film.current_frame[role].frame>=0 and film.current_frame[role].frame<(6 if film.current_frame[role].clip=="walk" else 4),"valid authored frame")
						var rank: int = film.roles.find(role)
						var bounds := _silhouette(actor)
						var edge: float = film.profile.clear_edge
						var on_right: bool = film.profile.approach_side>0
						_check(bounds.position.x>=edge if on_right else bounds.end.x<=edge,
							"hero silhouette stays outside action zone: %s %s %s" % [id,role,t])
						var previous: Vector2 = film._path(maxf(0.0,t-0.03),rank)
						var next: Vector2 = film._path(minf(FILM.LENGTH,t+0.03),rank)
						var faces_left: bool = next.x<previous.x if film.current_frame[role].clip=="walk" else film._point("npc_foot").x<foot.x
						_check(actor.flip_h==faces_left,"original right-facing artwork follows motion / faces NPC")
						if t>=FILM.ARRIVE and t<=FILM.LEAVE:
							_check(bounds.position.x>=0.0 and bounds.end.x<=1280.0,"all stopped heroes are in frame")
							_check(not bounds.intersects(_silhouette(film.npc)),"NPC silhouette remains unobstructed during action")
							for other in film.roles:
								if film.roles.find(other)<rank:
									_check(not bounds.intersects(_silhouette(film.actors[other])),"waiting heroes keep separate silhouettes")
				var expected: String=["deserter_helped","wheel_removed","seed_saved","ration_taken","equipment_repaired","road_iron_left"][s*2+b]
				_check(film.prop_state==expected,"distinct physical branch: "+expected)
				if choice=="wheel":
					_check(film.prop.position.x>1200 and film.npc_pose==1,"only wheel departs")
				if choice=="guide":
					_check(film.prop.position.x<410 and film.npc_pose==2,"wheel remains; deserter stands")
				if choice=="rations":
					_check(not film.extra.visible and film.prop.visible,"ration gone, seed remains")
				if choice=="save_seed":
					_check(film.extra.visible and film.prop.visible,"sacks kept")
				if choice=="repair":
					_check(not film.prop.visible,"repaired buckle returned")
				if choice=="iron":
					_check(film.extra.visible and film.extra.position.x<450,"iron placed by smith")
				film.seek(0.0)
				_check(film.prop_state=="waiting" and film.prop.visible,"replay resets visual state")
				_check(state.gold==gold and state.hero_current_hp==health and view.model.facts==facts and view.model.history.size()==1,"seeks never resolve or mutate")
	view.free()
	await process_frame
	var host: Control = (load(DECK) as PackedScene).instantiate()
	root.add_child(host)
	_check(host.start_review(3,713),"full deck fixture")
	for id in FILM.EVENT_IDS:
		for choice in FILM.PROFILES.data[id].actions:
			host._show_start()
			_check(host.start_review(3,713),"fresh actual route")
			for data in host.RUN.CATALOG.data:
				if data.id==id:
					host.route.offered.assign([data])
					break
			_check(host.choose_card(id) and host.choose_event(choice) and host.phase=="travel","full deck uses actual chosen film")
			_check(not host.choose_event(choice),"reject duplicate selection")
			var movie: Control=host.screen.get_child(0)
			_check(movie.text.visible and movie.text.get_meta("road_rows", 0) == 3, "unspoken caption gets the full band")
			movie.elapsed = movie.FILM.EXCHANGE
			movie._update_copy()
			_check(not movie.caption.is_empty() and movie.text.text == movie.caption, "result replaces chapter intact")
			_check(movie.text.get_line_count() <= 3 and movie.text.get_rect().end.y <= 720, "road result fits")
			var count: int=host.route.history.size()
			var gold: int=host.state.gold
			movie._finish()
			movie._finish()
			await process_frame
			_check(host.phase=="offer" and host.route.history.size()==count and host.state.gold==gold,"skip once to next offer, no duplicate reward")
	host.free()
	# Let the dummy audio mixer release the final cue before headless exit.
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(200)
	await process_frame
	print("TRAVEL II: %d/%d checks; %d failures" % [checks-failures,checks,failures])
	quit(0 if failures==0 else 1)
