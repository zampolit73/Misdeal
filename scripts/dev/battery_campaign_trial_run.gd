extends "res://scripts/dev/act1_control_run.gd"
# Actual campaign actions, differing only in the targeted ordinary battle.
var save: RefCounted
var target_slot := 6
var trial_mode := "control"
var target_card := ""
var resume_requested := false
var resume_clicked := false
var resume_verified := false

func _use_pre_kennels_pool() -> bool:
	return true

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 6 or int(args[4]) not in [6,7] or args[5] not in ["control","battery170","battery135"]:
		push_error("BATTERY_CAMPAIGN_TRIAL_FAIL: role seed policy boss_plan slot mode required")
		quit(2)
		return
	save = load("res://scripts/core/run_save_service.gd").instance()
	target_slot = int(args[4])
	trial_mode = args[5]
	if trial_mode != "control" and not root.get_node("SceneTransition").set_qa_battery_trial_resolver(_should_replace,135 if trial_mode == "battery135" else 170):
		push_error("BATTERY_CAMPAIGN_TRIAL_FAIL: unsafe environment")
		quit(2)
		return
	await super._run()

func _eligible(card: Resource) -> bool:
	return card != null and card.tier == 1 and card.resolution_type == "combat" and card.type_label == "БОЙ" and card.card_id not in ["cursed_armory", "cursed_kennels"]

func _choose_control_offer(options: Array, default_pick: Array) -> Array:
	if state.cards_resolved+1 != target_slot:
		return default_pick
	# Same predeclared offer rule for all three arms. Do not search seeds by outcome.
	if _eligible(default_pick[1]):
		target_card = default_pick[1].card_id
		return default_pick
	for option in options:
		if _eligible(option[1]):
			target_card = option[1].card_id
			return option
	return default_pick

func _should_replace() -> bool:
	return is_instance_valid(state) and state.cards_resolved+1 == target_slot and not target_card.is_empty() and state.active_card_id == target_card and _eligible(state.get_card(target_card)) and state.selected_encounter_path == state.get_card(target_card).target_path

func _control_scene_action(scene: Node, path: String) -> bool:
	# Exercise Main -> Continue through the actual validated Reward checkpoint,
	# before claiming anything. No writes or patched rewards from this driver.
	if path == "reward" and not target_card.is_empty() and state.active_card_id == target_card:
		if not resume_requested:
			var checkpoint: Dictionary = save.read_slot(state)
			if checkpoint.is_empty() or checkpoint.scene != "res://scenes/reward/reward.tscn":
				push_error("BATTERY_CAMPAIGN_TRIAL_FAIL: missing reward checkpoint")
				quit(1)
				return true
			resume_requested = true
			_log("resume_leave", _snapshot())
			root.get_node("SceneTransition").change_to("res://scenes/main/main.tscn")
			return true
		if resume_clicked and not resume_verified:
			resume_verified = true
			_log("resume_return", _snapshot())
	if path == "main" and resume_requested:
		if not resume_clicked and _click(scene.get_node_or_null("ContinueButton"),"resume_click",_snapshot()):
			resume_clicked = true
		return true
	return false

func _log(kind: String, fields: Dictionary = {}) -> void:
	super._log(kind,fields)
	if not is_instance_valid(state):
		return
	var relevant: bool = (kind == "deal" and fields.get("slot") == target_slot) or (state.cards_resolved+1 == target_slot and state.active_card_id == target_card and not target_card.is_empty() and kind in ["battle_start","battle_result","reward","last_deal_accept","defeat_end","resume_leave","resume_click","resume_return"]) or (kind == "checkpoint" and state.cards_resolved == target_slot) or kind == "summary"
	if not relevant:
		return
	var data := {"kind":kind,"role":role,"seed":run_seed,"policy":policy,"boss_plan":boss_plan,"slot":target_slot,"mode":trial_mode,"target":target_card,"details":fields}
	var saved: Dictionary = save.read_slot(state)
	data["save"] = {} if saved.is_empty() else {"scene":saved.scene,"phase":saved.phase,"active":saved.state.active_card_id,"resolved":saved.state.cards_resolved,"hp":saved.state.hero_current_hp,"gold":saved.state.gold,"formation":saved.state.combat_formation_by_card,"resolved_ids":saved.state.resolved_card_ids,"last_deal":saved.state.last_deal_pending}
	data["save_error"] = save.error_message
	if kind in ["battle_start","battle_result"]:
		var b := current_scene
		data["actual"] = {"path":b.scene_file_path,"encounter":b.encounter.encounter_id,"formation":b.enemy_formation_variant,"isolated":b.isolated_encounter_review,"enemies":b.encounter.enemy_unit_paths}
		if kind == "battle_start":
			data.actual["humans_and_pet"] = []
			data.actual["enemy_units"] = []
			for actor in b.units:
				if actor.team == 0:
					data.actual.humans_and_pet.append({"role":actor.visual_role,"hp":actor.hp,"max_hp":actor.max_hp,"damage":actor.damage,"interval":actor.attack_interval,"attack_range":actor.attack_range,"speed":actor.move_speed})
				elif actor.team == 1:
					data.actual.enemy_units.append({"resource":actor.unit_data.resource_path,"role":actor.visual_role,"hp":actor.hp,"max_hp":actor.max_hp,"damage":actor.damage,"interval":actor.attack_interval,"attack_range":actor.attack_range,"speed":actor.move_speed,"position":[actor.position.x,actor.position.y],"bar_max":actor.health_bar.max_value,"bar_hp":actor.health_bar.value})
		if kind == "battle_start":
			data.actual["positions"] = []
			for actor in b.units:
				if actor.team == 0:
					data.actual.positions.append({"role":actor.visual_role,"position":[actor.position.x,actor.position.y]})
			data.actual["plans"] = {}
			for hero in b.combat_plan_controller.plans:
				data.actual.plans[hero] = b.combat_plan_controller.plans[hero].copy_orders()
		if trial_mode != "control" and b.get("battery_campaign_trial") == true:
			var h: Node2D = b.diversity_hazard
			data.actual["factor"] = b.trial_factor
			data.actual["actual_multiplier"] = h._battery_damage_multiplier()
			data.actual["art"] = b.original_art_ready
			data.actual["warnings"] = h.warnings
			data.actual["resolves"] = h.resolves
			data.actual["cancellations"] = h.cancellations
			data.actual["contacts"] = h.hits
			data.actual["bolt_damage"] = h.bolt_damage
			data.actual["visual_discharges"] = h.visual_discharges
			data.actual["cycles"] = h.cycles
			data.actual["pressure_contacts"] = h.pressure_contacts if b.trial_factor == 135 else []
	print("BATTERY_TRIAL "+JSON.stringify(data))
