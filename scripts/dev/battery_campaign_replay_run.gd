extends "res://scripts/dev/battery_campaign_preparation_run.gd"
## 6.9: real campaign from exact seeded gameplay streams, with optional
## actual Table -> Main -> Continue at the target's offer. No HP/card injection.
var replay_table := OS.get_environment("MISDEAL_BATTERY_TABLE_RESUME") == "1"
var table_left := false
var table_clicked := false
var table_returned := false
var table_receipt: Dictionary = {}

func _configure_random() -> bool:
	if not state.enable_qa_act1_random(run_seed):
		_fail("unsafe replay RNG activation")
		return false
	return true

func _rng_receipt() -> Dictionary:
	var value: Dictionary=state.act1_random.receipt()
	var gameplay: Dictionary={}
	for key in ["campaign","reward","combat"]:
		gameplay[key]=str(value.states[key])
	return {"version":value.version,"seed":value.seed,"states":gameplay}

func _checkpoint_receipt() -> Dictionary:
	# Real save contract, including remaining deck, all event outcomes,
	# formations and reward offers, not merely the visible HP/build subset.
	var value: Dictionary=save.snapshot(state)
	return {"state":value.state,"rng":_rng_receipt()}

func _log(kind: String, fields: Dictionary = {}) -> void:
	super._log(kind,fields)
	if is_instance_valid(state) and state.act1_random.enabled() and kind in ["deal","battle_start","battle_result","reward","event_choice","well_choice","checkpoint","summary"]:
		print("BATTERY_RNG_RECEIPT "+JSON.stringify({"kind":kind,"slot":state.cards_resolved,"rng":_rng_receipt()}))

func _probe(status: String, details: Dictionary) -> void:
	details["checkpoint"]=_checkpoint_receipt()
	super._probe(status,details)

func _control_scene_action(scene: Node, path: String) -> bool:
	if replay_table and path=="table" and state.cards_resolved+1==target_slot and not table_returned and scene.can_open_table_modal() and not scene.has_table_modal() and scene.get_node_or_null("CampStop")==null and not scene.wager_root.visible and not scene.deal_in_progress and not scene.selection_locked:
		if not table_left:
			if not root.get_node("RunMenu").checkpoint():
				_fail("real table checkpoint unavailable")
				return true
			var saved: Dictionary=save.read_slot(state)
			table_receipt=_checkpoint_receipt()
			if saved.is_empty() or saved.scene!=save.TABLE or saved.state!=table_receipt.state or saved.qa_act1_rng!=state.act1_random.receipt():
				_fail("checkpoint differs from mounted data")
				return true
			table_left=true
			print("BATTERY_TABLE_RESUME "+JSON.stringify({"phase":"leave","receipt":table_receipt}))
			root.get_node("SceneTransition").change_to("res://scenes/main/main.tscn")
			return true
		if table_clicked:
			table_returned=true
			if _checkpoint_receipt()!=table_receipt:
				print("BATTERY_TABLE_RESUME "+JSON.stringify({"phase":"mismatch","receipt":_checkpoint_receipt()}))
				_fail("table Continue changed gameplay state/RNG")
				return true
			print("BATTERY_TABLE_RESUME "+JSON.stringify({"phase":"return","receipt":_checkpoint_receipt()}))
	elif replay_table and path=="main" and table_left and not table_clicked:
		if _click(scene.get_node_or_null("ContinueButton"),"table_resume_click"):
			table_clicked=true
		return true
	return super._control_scene_action(scene,path)


func _preparation_modes() -> Array[String]:
	return ["default","spread","quick","screen","probe"]

func _prepare(b: Node) -> bool:
	print("BATTERY_REPLAY_PRE "+JSON.stringify({"attempt":prepared_attempts+1,"receipt":_checkpoint_receipt()}))
	if preparation!="screen":
		return super._prepare(b)
	var c: Node=b.combat_plan_controller
	if not c.editable() or not b.original_art_ready or b.trial_factor!=135:
		_fail("screen candidate not ready")
		return false
	var original := _actors(b)
	var humans: Array[BattleUnit]=[]
	var fixed: Array[Dictionary]=[]
	for actor: BattleUnit in b.units:
		if actor.team==0:
			if actor.visual_role=="jack":
				fixed.append({"point":actor.position,"radius":actor.body_radius})
			else:
				humans.append(actor)
	var source: Vector2=b.diversity_hazard.source.position
	var front_role := ""
	if humans.size()>1:
		# A healthy Knight is the screen; a wounded Knight is not an automatic
		# sacrifice. Without him, prefer the highest CURRENT health, not max HP.
		humans.sort_custom(func(a: BattleUnit, z: BattleUnit) -> bool:
			var a_guard := a.visual_role=="knight" and a.hp/a.max_hp>=0.5
			var z_guard := z.visual_role=="knight" and z.hp/z.max_hp>=0.5
			if a_guard!=z_guard:
				return a_guard
			if a.hp!=z.hp:
				return a.hp>z.hp
			return a.visual_role<z.visual_role)
		front_role=humans[0].visual_role
		var points: Dictionary={}
		for index in humans.size():
			var actor := humans[index]
			var area: Rect2=actor.placement_regions[0]
			var low_side := source.y<=area.get_center().y
			var near_y: float=area.position.y+actor.body_radius+1.0 if low_side else area.end.y-actor.body_radius-1.0
			var far_y: float=area.end.y-actor.body_radius-1.0 if low_side else area.position.y+actor.body_radius+1.0
			var desired := Vector2(area.end.x-actor.body_radius-1.0-110.0*index,near_y if index==0 else far_y)
			var candidates: Array[Vector2]=[]
			candidates.append(actor._clamp_to_placement_regions(desired))
			for x in range(int(area.position.x),int(area.end.x)+1,12):
				for y in range(int(area.position.y),int(area.end.y)+1,12):
					candidates.append(actor._clamp_to_placement_regions(Vector2(x,y)))
			candidates.sort_custom(func(a:Vector2,z:Vector2)->bool:return a.distance_squared_to(desired)<z.distance_squared_to(desired))
			var chosen := Vector2.INF
			for point in candidates:
				if index>0 and (absf(point.y-points[front_role].y)<=2.0*b.diversity_hazard.HALF_LANE or point.x>=points[front_role].x):
					continue
				var legal := true
				for other in fixed:
					if point.distance_to(other.point)<actor.body_radius+float(other.radius)+10.0:
						legal=false
						break
				if legal:
					chosen=point
					break
			if not chosen.is_finite():
				_fail("no legal role-aware deployment")
				return false
			points[actor.visual_role]=chosen
			fixed.append({"point":chosen,"radius":actor.body_radius})
		for actor in humans:
			actor.position=points[actor.visual_role]
			if actor.visual_role!=front_role:
				c.plans[actor.visual_role].orders.assign([PRESETS.step("defense","nearest","time",4),PRESETS.step("assault")])
		for actor in humans:
			if not actor.placement_enabled or actor._overlaps_friendly_unit() or not actor.position.is_equal_approx(actor._clamp_to_placement_regions(actor.position)):
				_fail("native validator rejected screening")
				return false
	prepared_attempts+=1
	var plans: Dictionary={}
	for role_id in c.plans:
		plans[role_id]=c.plans[role_id].copy_orders()
	print("BATTERY_PREP "+JSON.stringify({"mode":preparation,"risk":risk_prefix,"attempt":prepared_attempts,
		"state":_snapshot(),"formation":b.enemy_formation_variant,"initial":original,"final":_actors(b),"plans":plans,
		"screen":{"front":front_role,"source":[source.x,source.y],"lane_half":b.diversity_hazard.HALF_LANE}}))
	return true
