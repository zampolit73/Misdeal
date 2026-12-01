extends SceneTree
const FILM := preload("res://scripts/travel/act2_batch8_motion.gd")
const PREVIEW := "res://scenes/dev/act2_travel_batch8.tscn"
const BREAD := preload("res://scripts/event/act2_gart_bread.gd")
const RIVER := preload("res://scripts/event/act2_red_sails_rules.gd")
const VIS := preload("res://scripts/travel/travel_actor_visuals.gd")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> bool:
	checks+=1
	if not ok:
		failures+=1
		push_error("TRAVEL II early: "+label)
	return ok

func _silhouette(node: Sprite2D) -> Rect2:
	var image := node.texture.get_image()
	var used := image.get_used_rect()
	var logical := node.texture.get_size()
	var ratio := logical / Vector2(image.get_size())
	var pos := Vector2(used.position)*ratio-logical*0.5
	var extent := Vector2(used.size)*ratio
	if node.flip_h:
		pos.x=-pos.x-extent.x
	return Rect2(node.position+pos*node.scale,extent*node.scale)

func _run() -> void:
	var view: Control=(load(PREVIEW) as PackedScene).instantiate()
	root.add_child(view)
	await process_frame
	if not _check(view.safe and is_instance_valid(view.stage),"standalone safe review"):
		quit(1)
		return
	var cases:=0
	var story: Array=view._story()
	for s in story.size():
		var p: Dictionary=story[s]
		for b in p.branches.size():
			var branch: Dictionary=p.branches[b]
			for roster in view.PARTIES.size():
				cases+=1
				view.scene_index=s
				view.branch_index=b
				view.party_index=roster
				if not _check(view.replay(),"real resolver "+p.id+"/"+branch.id):
					quit(1)
					return
				var stage: Node2D=view.stage
				var state: Node=view.state
				var ref: Dictionary=stage.profile.scale_reference
				_check(stage.available and stage.required_missing(p.id).is_empty() and stage.action==branch.id and stage.roles==state.party_roles,"exact outcome and roster")
				_check(state.get_event_outcome(p.id)==branch.id and view.model.history.size()==1,"one committed outcome")
				var gold_delta := 6 if branch.id=="wager" else (-15 if branch.id=="pay_for_family" else 0)
				_check(state.gold==40+gold_delta,"exact gold")
				_check(view.model.debt==(9 if branch.id=="wager" else 0),"exact debt")
				_check(view.model.facts.has("wheel")==(branch.id=="wager"),"exact wheel fact")
				for role in stage.roles:
					var injury := 10.0 if role==stage.roles[0] else 30.0
					var expected_hp:=maxf(1.0,state.get_hero_max_hp(role)-injury)+(18.0 if branch.id=="take_ration" else 0.0)
					_check(is_equal_approx(float(state.hero_current_hp[role]),minf(state.get_hero_max_hp(role),expected_hp)),"exact capped HP")
				_check(BREAD.story_context(state).family_helped==(branch.id=="pay_for_family"),"actual witness")
				_check(RIVER.price(state,RIVER.LEDGER,"check")==(5 if branch.id=="pay_for_family" else 14),"later price from actual witness")
				var gold: int=state.gold
				var health: Dictionary=state.hero_current_hp.duplicate(true)
				var facts: Dictionary=view.model.facts.duplicate(true)
				var outcomes: Dictionary=state.event_outcomes.duplicate(true)
				var history: Array=view.model.history.duplicate(true)
				var artifacts: Array=state.artifact_ids.duplicate()
				var debt: int=view.model.debt
				for spec in stage.profile.get("foreground_parts",[]):
					var fg: Polygon2D=stage.world.get_node_or_null(spec.name)
					_check(is_instance_valid(fg) and fg.texture==stage.plate.texture and fg.uv==fg.polygon and fg.z_index==int(spec.depth),"exact foreground UV")
				for key in stage.npc_shadows:
					var spec: Dictionary=stage.profile.layers[key]
					var adult: float=float(ref.px)*1.8/float(ref.metres)+(float(spec.at[1])-float(ref.floor_y))*float(ref.depth_slope)
					_check(absf(float(spec.height)/adult-1.0)<0.12,"adult stature at world depth")
				for t in [0.0,0.7,1.6,2.7,3.2,3.6,4.0,4.4,4.8,5.0,5.2,5.4,5.6,6.5,7.6,8.4,9.6]:
					stage.seek(t)
					for role in stage.roles:
						var actor: Sprite2D=stage.actors[role]
						var rank: int=stage.roles.find(role)
						var foot: Vector2=stage.party_feet[role]
						var bounds:=_silhouette(actor)
						var before: Vector2=stage._route(maxf(0,t-0.01),rank)
						var after: Vector2=stage._route(minf(FILM.FILM_END,t+0.01),rank)
						var expected_height: float=(float(ref.px)*1.8/float(ref.metres)+(foot.y-float(ref.floor_y))*float(ref.depth_slope))*float(FILM.STATURE_M[role])/1.8
						_check(absf(float(stage.current_frame[role].height)/expected_height-1.0)<0.015,"hero matches environment scale")
						var pose: String=stage.current_frame[role].clip
						_check(pose in ["idle","walk"] and absf(bounds.size.y/expected_height-1.0)<0.18,"living adult silhouette height")
						var sole:=float(VIS.logical_image(actor.texture).get_used_rect().end.y)
						_check(absf(actor.position.y+(sole-48.0)*actor.scale.y-foot.y)<0.02,"sole contact")
						if pose=="walk" and absf(after.x-before.x)>0.001:
							_check(actor.flip_h==(after.x<before.x),"direction")
						_check(bounds.position.x>=float(stage.profile.clear),"protected action zone %s %s %s %s"%[p.id,branch.id,role,t])
						if t>=FILM.IN_END and t<=FILM.OUT_START:
							_check(bounds.position.x>=0 and bounds.end.x<=1280,"waiting party whole in frame %s %s %s %s"%[p.id,branch.id,role,t])
							for key in stage.npc_shadows:
								var npc: Sprite2D=stage.layer_nodes[key]
								if npc.visible:
									_check(not bounds.intersects(_silhouette(npc)),"unobstructed action %s %s %s %s %s"%[p.id,branch.id,role,key,t])
							for other in stage.roles:
								if stage.roles.find(other)<rank:
									_check(not bounds.intersects(_silhouette(stage.actors[other])),"distinct waiting silhouettes %s %s %s %s %s"%[p.id,branch.id,role,other,t])
					if s==0:
						_check(stage.layer_nodes.coins.visible==(branch.id=="wager" and t>=3.3 and t<4.5),"coins only on actual wager")
						_check((stage.layer_nodes.wright.texture==stage.layer_frames.wright[2])==(branch.id=="wager" and t>=4.5 and t<5.6),"wheelwright works only after wager")
					else:
						_check(stage.layer_nodes.purse.visible==(branch.id=="pay_for_family" and t>=3.3 and t<4.1),"purse only on family payment")
						_check(stage.layer_nodes.loaf.visible==(branch.id=="take_ration" and t>=4.0 and t<5.2),"ration only after taking bread")
						if stage.layer_nodes.loaf.visible:
							_check(stage.layer_nodes.loaf.position==Vector2(684,398),"loaf stays on real crate top, not on hero shield")
						if stage.layer_nodes.purse.visible:
							_check(stage.layer_nodes.purse.position==Vector2(704,393),"purse stays on real crate top")
						_check((stage.layer_nodes.family.texture==stage.layer_frames.family[1])==(branch.id=="pay_for_family" and t>=4.8),"bread reaches family only when paid")
				stage.seek(0.0)
				_check(state.gold==gold and state.hero_current_hp==health and state.event_outcomes==outcomes and view.model.facts==facts and view.model.history==history and state.artifact_ids==artifacts and view.model.debt==debt,"presentation cannot alter result")
	_check(cases==35,"five outcomes / seven rosters")
	var state: Node=view.state
	state.reset_run()
	state.choose_protagonist("knight")
	state.gold=14
	view.model.setup(713)
	view.model.active=view._card("act2_bread_with_crown")
	_check(view.model.resolve_event(state,"pay_for_family").is_empty() and state.gold==14 and view.model.history.is_empty(),"family gate rejects insufficient gold")
	state.gold=15
	_check(not view.model.resolve_event(state,"pay_for_family").is_empty() and state.gold==0,"exact fifteen-gold boundary")
	_check(RIVER.price(state,RIVER.LEDGER,"check")==5 and not view.model.facts.has("grain_proof"),"witness is not documentary proof")
	state.reset_run()
	state.choose_protagonist("knight")
	state.gold=40
	view.model.setup(713)
	view.model.active=view._card("act2_wheel_wager")
	_check(not view.model.resolve_event(state,"wager").is_empty() and view.model.debt==9 and state.gold==46,"real wager")
	view.model.active=view._card("act2_sack_under_canvas")
	_check(not view.model.resolve_fight(state,true,false).is_empty() and view.model.debt==0 and state.gold==46,"actual next nine-gold fight result repays debt; controlled fixture")
	view.free()
	print("TRAVEL II early: %d/%d checks; %d failures; %d cases"%[checks-failures,checks,failures,cases])
	quit(0 if failures==0 else 1)
