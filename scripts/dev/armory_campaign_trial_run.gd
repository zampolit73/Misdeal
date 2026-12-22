extends "res://scripts/dev/act1_control_run.gd"
# Actual campaign actions, differing only in the targeted ordinary battle.
var save: RefCounted
var target_slot := 3
var trial_mode := "control"
var target_card := ""
var resume_requested := false
var resume_clicked := false
var resume_verified := false

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 6 or int(args[4]) not in [3,4] or args[5] not in ["control","forge"]:
		push_error("ARMORY_CAMPAIGN_TRIAL_FAIL: role seed policy boss_plan slot mode required")
		quit(2)
		return
	save = load("res://scripts/core/run_save_service.gd").instance()
	target_slot = int(args[4])
	trial_mode = args[5]
	if trial_mode == "forge" and not root.get_node("SceneTransition").set_qa_armory_trial_resolver(_should_replace):
		push_error("ARMORY_CAMPAIGN_TRIAL_FAIL: unsafe environment")
		quit(2)
		return
	await super._run()

func _eligible(card: Resource) -> bool:
	return card != null and card.tier == 0 and card.resolution_type == "combat" and card.type_label == "БОЙ"

# The historical comparison replaces a generic battle, not a canonical special
# scene (which intentionally wins dispatch before the QA resolver). Keep the
# combat-first prefix policy unchanged; restrict only the compared target.
func _eligible_target(card: Resource) -> bool:
	return _eligible(card) and card.card_id not in ["cursed_armory", "cursed_kennels"]

func _choose_control_offer(options: Array, default_pick: Array) -> Array:
	if state.cards_resolved+1 != target_slot:
		return default_pick
	for option in options:
		if _eligible_target(option[1]):
			target_card = option[1].card_id
			return option
	return default_pick

func _should_replace() -> bool:
	return is_instance_valid(state) and state.cards_resolved+1 == target_slot and not target_card.is_empty() and state.active_card_id == target_card and _eligible_target(state.get_card(target_card)) and state.selected_encounter_path == state.get_card(target_card).target_path

func _control_scene_action(scene: Node, path: String) -> bool:
	# Exercise Continue from the actual pending choice or settled table.
	var pending: bool = path == "reward" and not target_card.is_empty() and state.active_card_id == target_card
	var paid: bool = path == "table" and _settled_target()
	if pending or paid:
		if not resume_requested:
			var checkpoint: Dictionary = save.read_slot(state)
			var expected := "res://scenes/table/table.tscn" if paid else "res://scenes/reward/reward.tscn"
			if checkpoint.is_empty() or checkpoint.scene != expected:
				push_error("ARMORY_CAMPAIGN_TRIAL_FAIL: missing reward checkpoint")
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

func _settled_target() -> bool:
	return not target_card.is_empty() and state.cards_resolved == target_slot and state.active_card_id.is_empty() and state.resolved_card_ids.count(target_card) == 1

func _log(kind: String, fields: Dictionary = {}) -> void:
	super._log(kind,fields)
	if not is_instance_valid(state):
		return
	var relevant: bool = (kind == "deal" and fields.get("slot") == target_slot) or (state.cards_resolved+1 == target_slot and state.active_card_id == target_card and not target_card.is_empty() and kind in ["battle_start","battle_result","reward","last_deal_accept","defeat_end","resume_leave","resume_click","resume_return"]) or (kind == "checkpoint" and state.cards_resolved == target_slot) or kind == "summary"
	if _settled_target() and kind in ["battle_result", "resume_leave", "resume_click", "resume_return"]:
		relevant = true
	if not relevant:
		return
	var data := {"kind":kind,"role":role,"seed":run_seed,"policy":policy,"boss_plan":boss_plan,"slot":target_slot,"mode":trial_mode,"target":target_card,"details":fields}
	if kind == "deal":
		var eligible_targets: Array[String] = []
		for offered_id: String in fields.get("offered", []):
			if _eligible_target(state.get_card(offered_id)):
				eligible_targets.append(offered_id)
		data["eligible_targets"] = eligible_targets
	var saved: Dictionary = save.read_slot(state)
	data["save"] = {} if saved.is_empty() else {"scene":saved.scene,"phase":saved.phase,"active":saved.state.active_card_id,"resolved":saved.state.cards_resolved,"hp":saved.state.hero_current_hp,"gold":saved.state.gold,"formation":saved.state.combat_formation_by_card,"resolved_ids":saved.state.resolved_card_ids,"last_deal":saved.state.last_deal_pending}
	data["save_error"] = save.error_message
	if kind in ["battle_start","battle_result"]:
		var b := current_scene
		data["actual"] = {"path":b.scene_file_path,"encounter":b.encounter.encounter_id,"formation":b.enemy_formation_variant,"isolated":b.isolated_encounter_review,"enemies":b.encounter.enemy_unit_paths}
		if trial_mode == "forge" and b.get("campaign_trial") == true:
			data.actual["living"] = b.living_forge and b.battle_backdrop.living_enabled
			data.actual["art"] = b.original_art_ready and b.directional_ready
			data.actual["sweeps"] = b.armory_hazard.resolves
	print("ARMORY_TRIAL "+JSON.stringify(data))
