extends SceneTree
const FILM := preload("res://scripts/travel/act2_batch5_motion.gd")
const PREVIEW := "res://scenes/dev/act2_travel_batch5.tscn"
const VIS := preload("res://scripts/travel/travel_actor_visuals.gd")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool,label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("TRAVEL II river road: "+label)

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
	var reference_px := [181.0, 100.0, 240.0]
	var reference_m := [0.95, 0.70, 1.50]
	var reference_y := [645.0, 495.0, 605.0]
	var slope := [0.62, 0.42, 0.42]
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
					var expected: float = reference_px[s]*1.8/reference_m[s]+(float(spec.at[1])-reference_y[s])*slope[s]
					_check(absf(float(spec.height)/expected-1.0)<0.08,"NPC adult stature at its own depth")
					for pose_height in spec.pose_heights:
						_check(float(pose_height)/expected>0.58 and float(pose_height)/expected<1.10,"seated/bent pose keeps adult proportions")
				if s==0:
					var desk: Polygon2D = stage.world.get_node_or_null("DeskForeground")
					_check(is_instance_valid(desk) and desk.texture==stage.plate.texture and desk.uv==desk.polygon and desk.z_index>stage.layer_nodes.scribe.z_index and desk.z_index<stage.layer_nodes.parchment.z_index,"true tabletop foreground and independent parchment")
				var gold: int=state.gold
				var health: Dictionary=state.hero_current_hp.duplicate()
				var facts: Dictionary=view.model.facts.duplicate()
				var history: int=view.model.history.size()
				var artifacts: Array=state.artifact_ids.duplicate()
				var debt: int=view.model.debt
				var outcome: String = view.OUTCOMES.get(branch.id,branch.id)
				_check(stage.available and stage.required_missing(p.id).is_empty() and stage.action==outcome,"all authored layers loaded, committed outcome ID")
				_check(state.get_event_outcome(p.id)==outcome and stage.roles==state.party_roles and history==(2 if branch.id=="fix" else 1),"exact resolved roster and event")
				_check(view.model.facts.has("wheel")== (branch.id=="fix"),"prior wheel only from genuine #1 resolve")
				var expected_gold: int = 40 + (int(branch.get("gold",0)) if s==2 else -view.RIVER_RULES.price(state,p.id,branch.id))
				_check(gold==expected_gold,"exact resolved gold")
				for flag in branch.get("flags",[]):
					_check(facts.has(flag),"actual path fact "+str(flag))
				if s==0:
					_check(facts.has("grain_proof")==(branch.id=="check") and facts.has("transport")==(branch.id=="wagons"),"ledger actual facts")
				if s==1:
					_check(facts.has("infirmary_supplied")==(branch.id=="fund"),"actual infirmary fact")
				for role in stage.roles:
					_check(is_equal_approx(float(health[role]),maxf(1.0,state.get_hero_max_hp(role)-30.0)+(22.0 if branch.id=="treat" else 0.0)),"actual healing delta")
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
						var expected_height: float = (reference_px[s]*1.8/reference_m[s]+(foot.y-reference_y[s])*slope[s])*float(FILM.STATURE_M[role])/1.8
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
					# The physical action represents only the actual committed branch.
					if s==0:
						_check(stage.layer_nodes.parchment.visible==(branch.id=="check" and t>=4.75 and t<5.4),"copy only on proof")
						_check((stage.layer_nodes.porter.texture==stage.layer_frames.porter[1])==(branch.id=="wagons" and t>=3.9 and t<5.35),"contract pose only on wagons")
					if s==1:
						_check(stage.layer_nodes.bandages.visible==(branch.id=="treat" and t>=4.4 and t<5.35),"care only on treat")
						_check(stage.layer_nodes.supplies.visible==(branch.id=="fund" and t>=4.2),"supplies only on fund")
					if s==2:
						_check(stage.layer_nodes.wheel.visible==(branch.id=="fix" and t>=3.4),"actual earlier wheel only on repair")
						_check((stage.layer_nodes.driver.texture==stage.layer_frames.driver[1])==(branch.id=="hire" and t>=3.5 and t<5.5),"hire pose only on hire")
					var paid: bool=branch.id in ["check","wagons","treat","fund","hire"] and t>=3.4 and t<4.45
					_check(stage.layer_nodes.purse.visible==paid,"purse only for gold payment")

				stage.seek(0.0)
				_check(state.gold==gold and state.hero_current_hp==health and view.model.facts==facts and view.model.history.size()==history and state.artifact_ids==artifacts and view.model.debt==debt,"seek cannot mutate resolver")
				_check(stage.layer_nodes.values().all(func(node): return node.texture!=null),"no missing texture")
	_check(cases==63,"nine outcomes / seven parties")
	# Discount only after a genuine earlier family payment, not a fabricated flag.
	view.scene_index=0
	view.branch_index=0
	view.witness_discount=true
	for roster in view.PARTIES.size():
		view.party_index=roster
		_check(view.replay() and view.state.gold==20 and view.state.get_event_outcome("act2_bread_with_crown")=="pay_for_family" and view.state.get_event_outcome("act2_grain_ledger")==view.RIVER_RULES.PROOF and view.model.history.size()==2,"actual past witness: 40 - 15 - 5")
	var state: Node=view.state
	state.reset_run()
	state.choose_protagonist("knight")
	state.gold=40
	view.model.setup(713)
	view.model.active=view._card("act2_carters_in_ditch")
	_check(view.model.resolve_event(state,"fix").is_empty() and not view.model.facts.has("transport"),"wheel fix blocked without real #1 choice")
	view.model.active=view._card("act2_grain_ledger")
	state.gold=13
	_check(view.model.resolve_event(state,"check").is_empty() and not view.model.facts.has("grain_proof"),"ledger full price gate")
	view.model.active=view._card("act2_river_healer")
	state.gold=9
	_check(view.model.resolve_event(state,"treat").is_empty() and view.model.resolve_event(state,"fund").is_empty(),"healer unaffordable gate")
	view.free()
	print("TRAVEL II river road: %d/%d checks; %d failures; %d cases + seven witness cases" % [checks-failures,checks,failures,cases])
	quit(0 if failures==0 else 1)
