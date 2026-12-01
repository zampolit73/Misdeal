extends SceneTree
const FILM := preload("res://scripts/travel/act2_batch7_motion.gd")
const PREVIEW := "res://scenes/dev/act2_travel_batch7.tscn"
const VIS := preload("res://scripts/travel/travel_actor_visuals.gd")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> bool:
	checks+=1
	if not ok:
		failures+=1
		push_error("TRAVEL II gate: "+label)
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
				var measurements := [[137.0,1.3,480.0],[408.0,2.9,537.0],[190.0,2.15,470.0],[135.0,1.3,430.0]]
				_check([float(ref.px),float(ref.metres),float(ref.floor_y)]==measurements[s],"independent plate reference")
				_check(stage.available and stage.required_missing(p.id).is_empty() and stage.action==branch.id and stage.roles==state.party_roles,"exact branch and roster")
				_check(state.get_event_outcome(p.id)==branch.id and view.model.history.size()==(2 if branch.id=="crew" else 1),"exact committed outcome")
				_check(state.gold==40+int(branch.get("gold",0))-(8 if branch.id=="crew" else 0),"exact gold")
				for key in ["carters_safe","witnesses_safe","shelter_open","bridge_repaired","road_crew","guide","transport","stand_with_carters"]:
					var expected: bool=key in branch.get("flags",[]) or (key=="road_crew" and branch.id=="crew")
					_check(view.model.facts.has(key)==expected,"exact fact "+key)
				for role in stage.roles:
					var expected_hp:=maxf(1.0,state.get_hero_max_hp(role)-30.0)+float(branch.get("heal",0))
					_check(is_equal_approx(float(state.hero_current_hp[role]),minf(state.get_hero_max_hp(role),expected_hp)),"actual capped health")
				_check((state.get_event_outcome("act2_marked_contractor")=="tools")==(branch.id=="crew"),"real earlier #25 outcome")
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
						if pose!="kneel":
							_check(absf(bounds.size.y/expected_height-1.0)<0.18,"visible adult silhouette height")
						else:
							_check(branch.id=="rest","living kneel only at paid rest")
						var sole:=float(VIS.logical_image(actor.texture).get_used_rect().end.y)
						_check(absf(actor.position.y+(sole-48.0)*actor.scale.y-foot.y)<0.02,"sole contact")
						if pose=="walk" and absf(after.x-before.x)>0.001:
							_check(actor.flip_h==(after.x<before.x),"direction")
						_check(bounds.position.x>=float(stage.profile.clear),"protected action zone %s %s %s %s"%[p.id,branch.id,role,t])
						if t>=FILM.IN_END and (t<=FILM.OUT_START or branch.id=="stay"):
							_check(bounds.position.x>=0 and bounds.end.x<=1280,"waiting party whole in frame %s %s %s %s"%[p.id,branch.id,role,t])
							for key in stage.npc_shadows:
								var npc: Sprite2D=stage.layer_nodes[key]
								if npc.visible:
									_check(not bounds.intersects(_silhouette(npc)),"unobstructed action %s %s %s %s %s"%[p.id,branch.id,role,key,t])
							for other in stage.roles:
								if stage.roles.find(other)<rank:
									_check(not bounds.intersects(_silhouette(stage.actors[other])),"distinct waiting silhouettes %s %s %s %s %s"%[p.id,branch.id,role,other,t])
					if s==0:
						for choice in ["carters","witnesses"]:
							var node: Sprite2D=stage.layer_nodes[choice]
							_check((node.texture==stage.layer_frames[choice][2])==(branch.id==choice and t>=5.2),"only selected passengers board")
					elif s==1:
						_check(stage.rest_poses.size()==(stage.roles.size() if branch.id=="rest" else 0),"living rest frames only for rest")
						_check(stage.layer_nodes.family.visible==(branch.id!="help" or t<6.1),"family enters lodging only on help")
						_check(stage.layer_nodes.purse.visible==(branch.id!="pass" and t>=3.4 and t<4.25),"pay only on rest/help")
					elif s==2:
						_check(stage.layer_nodes.crew.visible==(branch.id=="crew" and t>=3.5 and t<6.0),"crew only after actual #25")
						_check(stage.layer_nodes.plank.visible==(branch.id in ["repair","crew"] and t>=4.8),"repair plank only on repair")
						_check(stage.layer_nodes.purse.visible==(branch.id=="repair" and t>=3.25 and t<3.55),"payment only on hired repair")
					else:
						_check(stage.layer_nodes.cart.visible==(branch.id=="evacuate" and t>=4.2),"cart only on evacuation")
						_check(stage.layer_nodes.purse.visible==(branch.id=="evacuate" and t>=3.35 and t<4.15),"payment only on evacuation")
						if branch.id=="evacuate" and t>=5.0:
							_check(not stage.npc_shadows.carters.visible and stage.layer_nodes.carters.z_index<stage.layer_nodes.cart.z_index,"passengers behind cart side")
						if branch.id=="stay" and t>=FILM.IN_END:
							for role in stage.roles:
								_check(stage.current_frame[role].clip=="idle","stay with carters, do not walk away")
				stage.seek(0.0)
				_check(state.gold==gold and state.hero_current_hp==health and state.event_outcomes==outcomes and view.model.facts==facts and view.model.history==history and state.artifact_ids==artifacts and view.model.debt==debt,"presentation cannot alter result")
	_check(cases==70,"ten branches / seven rosters")
	var state: Node=view.state
	state.reset_run()
	state.choose_protagonist("knight")
	state.gold=40
	view.model.setup(713)
	view.model.active=view._card("act2_rope_under_bridge")
	_check(view.model.resolve_event(state,"crew").is_empty(),"crew unavailable without #25")
	state.gold=8
	_check(view.model.resolve_event(state,"repair").is_empty(),"repair costs nine")
	view.model.active=view._card("act2_last_lodging")
	state.gold=6
	_check(view.model.resolve_event(state,"rest").is_empty(),"rest costs seven")
	state.gold=4
	_check(view.model.resolve_event(state,"help").is_empty(),"help costs five")
	view.model.active=view._card("act2_gart_last_offer")
	state.gold=7
	_check(view.model.resolve_event(state,"evacuate").is_empty(),"evacuation costs eight")
	view.free()
	print("TRAVEL II gate: %d/%d checks; %d failures; %d cases"%[checks-failures,checks,failures,cases])
	quit(0 if failures==0 else 1)
