extends SceneTree
const FILM := preload("res://scripts/travel/act2_batch6_motion.gd")
const PREVIEW := "res://scenes/dev/act2_travel_batch6.tscn"
const VIS := preload("res://scripts/travel/travel_actor_visuals.gd")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> bool:
	checks+=1
	if not ok:
		failures+=1
		push_error("TRAVEL II city road: "+label)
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
	# Independent plate measurements are fixed here after exact composition sizing.
	var ref_px := [130.0,342.0,206.0]
	var ref_m := [1.15,1.85,0.95]
	var ref_y := [538.0,674.0,626.0]
	var ref_slope := [0.42,0.42,0.65]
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
				var calibrated: Dictionary=stage.profile.scale_reference
				_check(absf(float(calibrated.px)-ref_px[s])<1 and absf(float(calibrated.metres)-ref_m[s])<0.01 and absf(float(calibrated.floor_y)-ref_y[s])<1 and absf(float(calibrated.depth_slope)-ref_slope[s])<0.001,"independent plate reference")
				for key in stage.npc_shadows:
					var spec: Dictionary=stage.profile.layers[key]
					var expected: float=ref_px[s]*1.8/ref_m[s]+(float(spec.at[1])-ref_y[s])*ref_slope[s]
					_check(absf(float(spec.height)/expected-1.0)<0.08,"adult base stature at actor depth")
					for height in spec.pose_heights:
						_check(float(height)/expected>0.61 and float(height)/expected<1.13,"pose retains whole adult proportions")
				if stage.profile.has("foreground"):
					var parts: Array = [stage.profile.foreground]
					parts.append_array(stage.profile.get("foreground_parts",[]))
					for part in parts:
						var fg: Polygon2D=stage.world.get_node_or_null(part.name)
						_check(is_instance_valid(fg) and fg.texture==stage.plate.texture and fg.uv==fg.polygon and fg.z_index==int(part.depth),"exact environmental foreground")
				_check(stage.available and stage.required_missing(p.id).is_empty() and stage.action==branch.id and stage.roles==state.party_roles,"exact film branch and party")
				_check(state.get_event_outcome(p.id)==branch.id and view.model.history.size()==(2 if branch.id in ["back_way","book","list"] else 1),"once-only actual outcome")
				var gold: int=state.gold
				var expected_gold: int=40+int(branch.get("gold",0)) + (-5 if branch.id=="back_way" else 9 if branch.id=="book" else 0)
				_check(gold==expected_gold,"real cost and preceding outcome")
				var health: Dictionary=state.hero_current_hp.duplicate(true)
				var facts: Dictionary=view.model.facts.duplicate(true)
				var outcomes: Dictionary=state.event_outcomes.duplicate(true)
				var history: Array=view.model.history.duplicate(true)
				var artifacts: Array=state.artifact_ids.duplicate()
				var debt: int=view.model.debt
				for key in ["carters_safe","transport","family_released","toll_disputed","guide","toll_book","debt_list"]:
					var expected: bool=key in branch.get("flags",[]) or (key=="guide" and branch.id=="back_way") or (key=="toll_book" and branch.id=="book") or (key=="debt_list" and branch.id=="list")
					_check(facts.has(key)==expected,"precise actual fact "+key)
				_check((state.get_event_outcome("act2_southern_ruts")=="guide")==(branch.id=="back_way"),"actual #1 guide")
				_check((state.get_event_outcome("act2_false_receipt")=="book_recovered")==(branch.id=="book"),"authoritative #29 recovered objective fixture")
				_check((state.get_event_outcome("act2_debt_board")=="list")==(branch.id=="list"),"actual #23 list")
				for role in stage.roles:
					_check(is_equal_approx(float(health[role]),maxf(1.0,state.get_hero_max_hp(role)-30.0)),"no invented healing")
				for t in [0.0,0.7,1.6,2.7,3.2,3.6,4.2,4.35,4.5,4.65,4.9,5.2,5.3,5.6,6.5,7.6,8.4,9.6]:
					stage.seek(t)
					for role in stage.roles:
						var actor: Sprite2D=stage.actors[role]
						var rank: int=stage.roles.find(role)
						var foot: Vector2=stage.party_feet[role]
						var bounds:=_silhouette(actor)
						var before: Vector2=stage._route(maxf(0,t-0.01),rank)
						var after: Vector2=stage._route(minf(FILM.FILM_END,t+0.01),rank)
						var expected_height: float=(ref_px[s]*1.8/ref_m[s]+(foot.y-ref_y[s])*ref_slope[s])*float(FILM.STATURE_M[role])/1.8
						_check(absf(float(stage.current_frame[role].height)/expected_height-1.0)<0.015,"hero height matches environment")
						_check(absf(bounds.size.y/expected_height-1.0)<0.18,"visible adult silhouette matches scale")
						var sole:=float(VIS.logical_image(actor.texture).get_used_rect().end.y)
						_check(absf(actor.position.y+(sole-48.0)*actor.scale.y-foot.y)<0.02,"sole contact")
						if stage.current_frame[role].clip=="walk" and absf(after.x-before.x)>0.001:
							_check(actor.flip_h==(after.x<before.x),"correct direction")
						_check(bounds.position.x>=float(stage.profile.clear),"protected action zone %s %s %s %s"%[p.id,branch.id,role,t])
						if t>=FILM.IN_END and t<=FILM.OUT_START:
							_check(bounds.position.x>=0 and bounds.end.x<=1280,"waiting hero whole in frame %s %s %s %s %s" % [p.id,branch.id,role,t,str(bounds)])
							for key in stage.npc_shadows:
								var npc: Sprite2D=stage.layer_nodes[key]
								if npc.visible:
									_check(not bounds.intersects(_silhouette(npc)),"action unobstructed %s %s %s %s %s"%[p.id,branch.id,role,key,t])
							for other in stage.roles:
								if stage.roles.find(other)<rank:
									_check(not bounds.intersects(_silhouette(stage.actors[other])),"distinct waiting silhouettes %s %s %s %s %s" % [p.id,branch.id,role,other,t] + " " + str(bounds) + " vs " + str(_silhouette(stage.actors[other])))
					# Moving civilian groups retain scale and soles on their actual depth plane.
					for key in stage.npc_shadows:
						var spec: Dictionary=stage.profile.layers[key]
						if not spec.get("ground_track",false):
							continue
						var n: Sprite2D=stage.layer_nodes[key]
						var foot: Vector2=stage.npc_shadows[key].position
						var pose: int=stage.layer_frames[key].find(n.texture)
						var expected: float=spec.pose_heights[pose]*(stage._adult_height(foot.y)/stage._adult_height(float(spec.at[1])))
						_check(absf(n.texture.get_size().y*n.scale.y-expected)<0.05 and absf(n.position.y+n.texture.get_size().y*n.scale.y*0.5-foot.y)<0.03,"moving adults retain grounded perspective")
						_check(n.z_index==int(foot.y)+2,"depth ordering follows civilian path")
					var paid: bool=branch.id in ["rent","ransom","pay"] and t>=3.4 and t<4.45
					_check(stage.layer_nodes.purse.visible==paid,"purse only on payment")
					if s==0:
						_check((stage.layer_nodes.patient.texture==stage.layer_frames.patient[1])==(branch.id=="escort" and t>=4.0),"supporting patient only on escort")
						_check(stage.layer_nodes.cart.visible==(branch.id=="rent" and t>=4.2),"hired cart only on real rent")
					if s==1:
						_check((stage.layer_nodes.family.texture==stage.layer_frames.family[1])==(branch.id in ["ransom","back_way"] and t>=4.4),"family walks on release only")
					if s==2:
						_check(stage.layer_nodes.book.visible==(branch.id=="book" and t>=3.8 and t<5.35),"book only from recovered battle objective")
						_check(stage.layer_nodes.list.visible==(branch.id=="list" and t>=3.8 and t<5.35),"list only from copied debt record")
				stage.seek(0.0)
				_check(state.gold==gold and state.hero_current_hp==health and state.event_outcomes==outcomes and view.model.facts==facts and view.model.history==history and state.artifact_ids==artifacts and view.model.debt==debt,"presentation cannot alter result")
				_check(stage.layer_nodes.values().all(func(node): return node.texture!=null),"all layer textures loaded")
	_check(cases==63,"nine outcomes / seven rosters")
	var state: Node=view.state
	state.reset_run()
	state.choose_protagonist("knight")
	state.gold=40
	view.model.setup(713)
	view.model.active=view._card("act2_detainee_yard")
	_check(view.model.resolve_event(state,"back_way").is_empty() and not view.model.facts.has("family_released"),"cannot free by back road without guide")
	view.model.active=view._card("act2_price_of_protection")
	_check(view.model.resolve_event(state,"book").is_empty() and view.model.resolve_event(state,"list").is_empty(),"cannot present unearned records")
	view.model.active=view._card("act2_false_receipt")
	_check(not view.model.resolve_fight(state,true,false).is_empty() and state.get_event_outcome("act2_false_receipt")=="book_lost","battle loss of book is actual outcome")
	view.model.active=view._card("act2_price_of_protection")
	_check(view.model.resolve_event(state,"book").is_empty(),"book lost still blocks dispute")
	state.gold=6
	_check(view.model.resolve_event(state,"pay").is_empty(),"toll guide requires seven")
	view.model.active=view._card("act2_detainee_yard")
	state.gold=9
	_check(view.model.resolve_event(state,"ransom").is_empty(),"ransom requires ten")
	view.model.active=view._card("act2_white_flag")
	state.gold=8
	_check(view.model.resolve_event(state,"rent").is_empty(),"rent requires nine")
	view.free()
	print("TRAVEL II city road: %d/%d checks; %d failures; %d cases"%[checks-failures,checks,failures,cases])
	quit(0 if failures==0 else 1)
