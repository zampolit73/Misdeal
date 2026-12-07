extends "res://scripts/dev/act1_control_run.gd"
## Stop at the real, saved third deal; never edit the campaign or its HP.
func _use_pre_kennels_pool() -> bool:
	return true

func _control_scene_action(scene: Node, path: String) -> bool:
	if path != "table" or state.cards_resolved != 2 or scene.get_node_or_null("CampStop") != null or scene.has_table_modal() or scene.wager_root.visible or not scene.can_open_table_modal():
		return false
	var offered: Array[String] = []
	for button in scene.offer_buttons:
		if button.is_visible_in_tree() and not button.disabled:
			var id := str(button.get_meta("card_id", ""))
			if state.get_card(id) != null:
				offered.append(id)
	if offered.is_empty():
		return false
	var save: RefCounted = load("res://scripts/core/run_save_service.gd").instance()
	var checkpoint: Dictionary = save.read_slot(state)
	if checkpoint.is_empty() or checkpoint.scene != scene.scene_file_path or checkpoint.state.cards_resolved != 2 or checkpoint.state.hero_current_hp != state.hero_current_hp or checkpoint.state.party_roles != state.party_roles or selected.size() != 2 or state.has_active_card():
		print("KENNELS_PREFIX_REJECT "+JSON.stringify({"source":_snapshot(),"selected":selected,"offered":offered,"error":save.error_message,"save":{} if checkpoint.is_empty() else {"scene":checkpoint.scene,"phase":checkpoint.phase,"hp":checkpoint.state.hero_current_hp,"party":checkpoint.state.party_roles,"resolved":checkpoint.state.cards_resolved}}))
		push_error("KENNELS_PREFIX_FAIL: invalid native table checkpoint")
		quit(1)
		return true
	print("KENNELS_PREFIX "+JSON.stringify({"role":role,"seed":run_seed,"policy":policy,"boss_plan":boss_plan,"source":_snapshot(),"selected":selected,"battles":battles,"wins":wins,"offered":offered,"save":{"scene":checkpoint.scene,"phase":checkpoint.phase,"hp":checkpoint.state.hero_current_hp,"party":checkpoint.state.party_roles,"resolved_ids":checkpoint.state.resolved_card_ids}}))
	quit(0)
	return true
