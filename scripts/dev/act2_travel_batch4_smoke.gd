extends SceneTree
const FILM := preload("res://scripts/travel/act2_batch4_motion.gd")
const PREVIEW := "res://scenes/dev/act2_travel_batch4.tscn"
const VIS := preload("res://scripts/travel/travel_actor_visuals.gd")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool,label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("TRAVEL II market: "+label)

# Exact HD alpha bounds, not the transparent logical frame.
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
	_check(view.safe and is_instance_valid(view.stage),"isolated F6 with real layers")
	if not is_instance_valid(view.stage):
		quit(1)
		return
	# Independently measured geometry in the accepted 1280×720 plates. These
	# reference ranges must not silently follow an arbitrary manifest scale.
	var reference_px := [150.0, 132.0, 145.0]
	var reference_m := [0.95, 1.10, 0.90]
	var reference_y := [612.0, 401.0, 532.0]
	var cases := 0
	var story: Array = view._story()
	for s in story.size():
		var p: Dictionary=story[s]
		for b in p.branches.size():
			var branch: Dictionary=p.branches[b]
			for roster in view.PARTIES.size():
				cases+=1
				view.scene_index=s
				view.branch_index=b
				view.party_index=roster
				_check(view.replay(),"real resolver: "+p.id+"/"+branch.id)
				if not is_instance_valid(view.stage):
					quit(1)
					return
				var stage: Node2D=view.stage
				var state: Node=view.state
				var calibrated: Dictionary = stage.profile.scale_reference
				_check(absf(float(calibrated.px)-reference_px[s])<1.0 and absf(float(calibrated.metres)-reference_m[s])<0.01 and absf(float(calibrated.floor_y)-reference_y[s])<1.0,"measured environment reference, not NPC height")
				for key in stage.npc_shadows:
					var spec: Dictionary = stage.profile.layers[key]
					var expected: float = reference_px[s]*1.8/reference_m[s]+(float(spec.at[1])-reference_y[s])*0.42
					_check(absf(float(spec.height)/expected-1.0)<0.08,"NPC adult stature at its own depth")
					for pose_height in spec.pose_heights:
						_check(float(pose_height)/expected>0.70 and float(pose_height)/expected<1.10,"seated/bent pose keeps adult proportions")
				if s==1:
					var cart: Polygon2D = stage.world.get_node_or_null("CartForeground")
					_check(is_instance_valid(cart) and cart.texture==stage.plate.texture and cart.uv==cart.polygon and cart.z_index>stage.layer_nodes.tools.z_index and cart.z_index<stage.layer_nodes.foreman.z_index,"tools sit behind cart front; workers in front")
				if s==2:
					var front: Polygon2D = stage.world.get_node_or_null("CounterForeground")
					_check(is_instance_valid(front) and front.texture==stage.plate.texture and front.uv==front.polygon,"counter reuses exactly the original plate pixels")
					_check(is_instance_valid(front) and front.z_index>stage.layer_nodes.merchant.z_index and front.z_index<stage.layer_nodes.stock.z_index and front.z_index<stage.layer_nodes.food.z_index,"merchant behind countertop, goods above it")
				var gold: int=state.gold
				var health: Dictionary=state.hero_current_hp.duplicate()
				var facts: Dictionary=view.model.facts.duplicate()
				var history: int=view.model.history.size()
				var artifacts: Array=state.artifact_ids.duplicate()
				var debt: int=view.model.debt
				_check(stage.available and stage.required_missing(p.id).is_empty() and stage.action==branch.id,"all authored layers loaded")
				_check(state.get_event_outcome(p.id)==branch.id and stage.roles==state.party_roles and history==(2 if branch.id=="supplies" else 1),"exact resolved roster and event")
				_check(view.model.facts.has("repair_iron")== (branch.id=="supplies"),"prior iron fact only after actual smith resolve")
				_check(state.has_artifact("shieldbond")==(branch.id=="gear"),"shieldbond granted only by actual gear choice")
				_check(gold==40+int(branch.get("gold",0)),"resolved gold")
				for flag in branch.get("flags",[]):
					_check(facts.has(flag),"actual path fact "+str(flag))
				for role in stage.roles:
					_check(is_equal_approx(float(health[role]),maxf(1.0,state.get_hero_max_hp(role)-30.0)+float(branch.get("heal",0))),"actual healing delta")
				for t in [0.0,0.7,1.6,2.7,3.2,3.6,4.2,4.35,4.5,4.65,4.9,5.2,5.3,5.8,6.5,7.6,8.4,9.6]:
					stage.seek(t)
					for role in stage.roles:
						var actor: Sprite2D=stage.actors[role]
						var rank: int=stage.roles.find(role)
						var foot: Vector2=stage.party_feet[role]
						var bounds := _silhouette(actor)
						var before: Vector2=stage._route(maxf(0.0,t-0.01),rank)
						var after: Vector2=stage._route(minf(FILM.FILM_END,t+0.01),rank)
						var moving: bool=stage.current_frame[role].clip=="walk"
						var expected_height: float = (reference_px[s]*1.8/reference_m[s]+(foot.y-reference_y[s])*0.42)*float(FILM.STATURE_M[role])/1.8
						_check(absf(float(stage.current_frame[role].height)/expected_height-1.0)<0.015,"hero/environment adult scale")
						_check(absf(bounds.size.y/expected_height-1.0)<0.18,"actual visible adult silhouette scale")
						_check(stage.current_frame[role].clip in ["walk","idle"],"approved living locomotion only")
						var sole:=float(VIS.logical_image(actor.texture).get_used_rect().end.y)
						_check(absf(actor.position.y+(sole-48)*actor.scale.y-foot.y)<0.02,"grounded approved hero")
						if moving and absf(after.x-before.x)>0.001:
							_check(actor.flip_h==(after.x<before.x),"correct signed facing")
						if not stage.motion.get("boat_route",false) or t<=FILM.BOARD_START:
							var right: bool=stage.profile.side>0
							_check(bounds.position.x>=float(stage.profile.clear) if right else bounds.end.x<=float(stage.profile.clear),"protected action zone %s %s %s %s" % [p.id,branch.id,role,t])
						if t>=FILM.IN_END and t<=minf(FILM.OUT_START,FILM.BOARD_START if branch.id=="boat" else FILM.OUT_START):
							_check(bounds.position.x>=0 and bounds.end.x<=1280,"whole waiting hero in frame")
							for key in stage.npc_shadows:
								var npc: Sprite2D=stage.layer_nodes[key]
								if npc.visible:
									_check(not bounds.intersects(_silhouette(npc)),"hero does not hide NPC %s %s %s %s %s" % [p.id,branch.id,role,key,t])
							for other in stage.roles:
								if stage.roles.find(other)<rank:
									_check(not bounds.intersects(_silhouette(stage.actors[other])),"waiting silhouettes separate %s %s %s %s" % [branch.id,role,other,t])
					# Only the selected physical consequence is shown.
					if s==0:
						_check((stage.layer_nodes.family.texture==stage.layer_frames.family[1])==(branch.id=="redeem" and t>=4.5),"family relief only on redeem")
						_check(stage.layer_nodes.copy.visible==(branch.id=="list" and t>=4.35 and t<5.4),"one copied record only on list")
					if s==1:
						_check(stage.layer_nodes.iron.visible==(branch.id=="supplies" and t>=3.45),"only genuine smith iron on supplies")
						_check(stage.layer_nodes.tools.visible!= (branch.id=="tools" and t>=4.2 and t<5.2),"tools exist exactly once")
					if s==2:
						_check(not stage.npc_shadows.merchant.visible,"counter conceals merchant ground shadow")
						_check(stage.layer_nodes.food.visible!= (branch.id=="food" and t>=4.2),"food handoff only on food")
						_check(stage.layer_nodes.talisman.visible==(branch.id=="gear" and t>=4.65 and t<5.5),"talisman handoff only on gear")
					var paid: bool=branch.id in ["redeem","tools","food","gear"] and t>=3.4 and t<4.5
					_check(stage.layer_nodes.purse.visible==paid,"purse only for gold payment")

				stage.seek(0.0)
				_check(state.gold==gold and state.hero_current_hp==health and view.model.facts==facts and view.model.history.size()==history and state.artifact_ids==artifacts and view.model.debt==debt,"seek cannot mutate resolver")
				_check(stage.layer_nodes.values().all(func(node): return node.texture!=null),"no missing texture")
	_check(cases==56,"eight outcomes / seven parties")
	# Real resolver gates, not a movie-side duplicate of rules.
	var state: Node=view.state
	state.reset_run()
	state.choose_protagonist("knight")
	state.gold=40
	view.model.setup(713)
	view.model.active=view._card("act2_marked_contractor")
	_check(view.model.resolve_event(state,"supplies").is_empty() and not view.model.facts.has("road_crew"),"supplies blocked without actual prior smith choice")
	view.model.active=view._card("act2_salt_for_flour")
	state.gold=17
	_check(view.model.resolve_event(state,"gear").is_empty() and not state.has_artifact("shieldbond"),"gear blocked without gold")
	state.gold=40
	state.add_artifact("shieldbond")
	_check(view.model.resolve_event(state,"gear").is_empty() and state.gold==40,"gear blocked when already owned")
	view.model.active=view._card("act2_debt_board")
	state.gold=8
	_check(view.model.resolve_event(state,"redeem").is_empty() and not view.model.facts.has("family_released"),"redeem blocked without gold")
	view.free()
	print("TRAVEL II market: %d/%d checks; %d failures; %d cases" % [checks-failures,checks,failures,cases])
	quit(0 if failures==0 else 1)
