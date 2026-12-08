extends "res://scripts/dev/battery_campaign_trial_run.gd"
## Actual campaign with only target-battle preparation changed. No HP injection.
## Risk prefix is a bounded probe policy choosing real offered combat before VI/VII.
const PRESETS := preload("res://scripts/battle/planning/battle_plan_presets.gd")
var preparation := "default"
var risk_prefix := false
var prepared_instance := -1
var prepared_attempts := 0

func _preparation_modes() -> Array[String]:
	return ["default","spread","quick","probe"]

func _run() -> void:
	preparation = OS.get_environment("MISDEAL_BATTERY_PREP")
	risk_prefix = OS.get_environment("MISDEAL_BATTERY_RISK") == "1"
	if preparation not in _preparation_modes() or OS.get_cmdline_user_args().size()!=6 or OS.get_cmdline_user_args()[5]!="battery135":
		_fail("invalid preparation trial")
		return
	await super._run()

func _fail(reason: String) -> void:
	push_error("BATTERY_PREPARATION_FAIL: "+reason)
	quit(1)

func _probe(status: String, details: Dictionary) -> void:
	print("BATTERY_PROBE "+JSON.stringify({"role":role,"seed":run_seed,"policy":policy,"boss_plan":boss_plan,"slot":target_slot,"status":status,"risk":risk_prefix,"details":details}))
	_request_control_exit(0)

func _control_exit_drain_enabled() -> bool:
	return DisplayServer.get_name() == "headless" and OS.get_environment("MISDEAL_QA_EXIT_DRAIN") != "0"

func _choose_control_offer(options: Array, default_pick: Array) -> Array:
	if risk_prefix and state.cards_resolved+1 < target_slot:
		for option in options:
			var card: Resource = option[1]
			if card.resolution_type == "combat" and card.type_label == "БОЙ" and card.card_id not in ["cursed_armory","cursed_kennels"]:
				return option
	var pick := super._choose_control_offer(options,default_pick)
	if preparation=="probe" and state.cards_resolved+1==target_slot and target_card.is_empty():
		_probe("no_offer",{"offered":options.map(func(x):return x[1].card_id),"state":_snapshot()})
	return pick

func _actors(b: Node) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	for a: BattleUnit in b.units:
		if a.team != 0:
			continue
		var regions: Array=[]
		for rect in a.placement_regions:
			regions.append([rect.position.x,rect.position.y,rect.size.x,rect.size.y])
		result.append({"role":a.visual_role,"hp":a.hp,"max_hp":a.max_hp,"radius":a.body_radius,
			"point":[a.position.x,a.position.y],"regions":regions,"editable":a.placement_enabled,
			"clamped":a.position.is_equal_approx(a._clamp_to_placement_regions(a.position)),
			"overlap":a._overlaps_friendly_unit()})
	return result

func _prepare(b: Node) -> bool:
	var c: Node=b.combat_plan_controller
	if not c.editable() or not b.original_art_ready or b.trial_factor!=135:
		_fail("candidate or planner not ready")
		return false
	var original := _actors(b)
	if preparation=="probe":
		_probe("eligible",{"target":target_card,"state":_snapshot(),"actors":original,"formation":b.enemy_formation_variant})
		return true
	if preparation!="default":
		# Same 6.5/6.6 relative placement and legal 2s/4s Defense -> nearest Assault.
		var i := 0
		for actor: BattleUnit in b.units:
			if actor.team!=0 or actor.visual_role=="jack":
				continue
			var area: Rect2=actor.placement_regions[0]
			var y: float=area.position.y+actor.body_radius+1.0 if (i+b.enemy_formation_variant)%2==0 else area.end.y-actor.body_radius-1.0
			actor.position=actor._clamp_to_placement_regions(Vector2(area.end.x-actor.body_radius-1.0-65.0*i,y))
			c.plans[actor.visual_role].orders.assign([PRESETS.step("defense","nearest","time",2 if preparation=="quick" else 4),PRESETS.step("assault")])
			i+=1
		# Native drag validator includes the autonomous hound. Correct only hero positions.
		for actor: BattleUnit in b.units:
			if actor.team!=0 or actor.visual_role=="jack":
				continue
			var before:=actor.position
			if actor._overlaps_friendly_unit():
				for distance in range(16,193,16):
					actor.position=actor._clamp_to_placement_regions(before-Vector2(float(distance),0.0))
					if not actor._overlaps_friendly_unit():
						break
			if not actor.placement_enabled or actor._overlaps_friendly_unit() or not actor.position.is_equal_approx(actor._clamp_to_placement_regions(actor.position)):
				_fail("illegal prepared placement")
				return false
	prepared_attempts+=1
	var plans: Dictionary={}
	for r in c.plans:
		plans[r]=c.plans[r].copy_orders()
	print("BATTERY_PREP "+JSON.stringify({"mode":preparation,"risk":risk_prefix,"attempt":prepared_attempts,
		"state":_snapshot(),"formation":b.enemy_formation_variant,"initial":original,"final":_actors(b),"plans":plans}))
	return true

func _control_scene_action(scene: Node, path: String) -> bool:
	if path=="battle" and _should_replace() and not scene.battle_finished and not scene.combat_started and scene.get_instance_id()!=prepared_instance:
		var c: Node=scene.combat_plan_controller
		if c!=null and c.ui.start_button.is_visible_in_tree() and not c.ui.start_button.disabled:
			prepared_instance=scene.get_instance_id()
			if not _prepare(scene) or preparation=="probe":
				return true
	return super._control_scene_action(scene,path)

func _log(kind: String, fields: Dictionary = {}) -> void:
	super._log(kind,fields)
	if kind=="battle_result" and _should_replace() and current_scene.get("battery_campaign_trial")==true:
		var journals: Dictionary={}
		for r in current_scene.combat_plan_controller.executors:
			journals[r]=current_scene.combat_plan_controller.executors[r].journal.duplicate(true)
		print("BATTERY_PREP_JOURNAL "+JSON.stringify({"mode":preparation,"attempt":prepared_attempts,"history":journals}))

func _finish(status: String) -> void:
	if preparation=="probe":
		_probe("ended_before_target",{"status":status,"state":_snapshot()})
		return
	await super._finish(status)
