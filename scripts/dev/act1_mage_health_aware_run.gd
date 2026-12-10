extends "res://scripts/dev/act1_control_run.gd"
## Matched control driver; only choose a different offered development when
## the original first option reduces maximum HP and another does not.
## Never grant upgrades directly, alter random offers, change stats or skip combat.

func _control_scene_action(scene: Node, path: String) -> bool:
	if path != "reward" or role != "mage" or not scene.reward_mode in ["major_upgrade", "bonus_upgrade"] or not is_instance_valid(scene._development) or scene.reward_input_locked or scene.reward_completed:
		return false
	var choices: Array[Dictionary] = []
	for i in scene.option_ids.size():
		var id: String = scene.option_ids[i]
		if id.is_empty():
			continue
		var button := scene._development.get_node_or_null("Option%d" % i) as Button
		if button == null or button.disabled or not button.is_visible_in_tree():
			continue
		var upgrade: HeroUpgradeData = state.get_hero_upgrade(id)
		if upgrade == null:
			continue
		var projection: Dictionary = state.preview_max_hp_changes(0.0, id).get(upgrade.target_role, {})
		if projection.is_empty():
			continue
		choices.append({"index": i, "id": id, "role": upgrade.target_role, "before": projection.before, "after": projection.after, "raw_hp": upgrade.hp_bonus})
	if choices.is_empty():
		return false
	var selected_offer: Dictionary = choices[0]
	if float(selected_offer.after) < float(selected_offer.before) or float(selected_offer.raw_hp) < 0.0:
		for choice in choices:
			if float(choice.after) >= float(choice.before) and float(choice.raw_hp) >= 0.0:
				selected_offer = choice
				break
	if selected_offer.id == choices[0].id:
		return false
	var button := scene._development.get_node_or_null("Option%d" % int(selected_offer.index)) as Button
	_click(button, "reward", {"mode": scene.reward_mode, "id": selected_offer.id, "state": _snapshot(), "health_aware": true, "first": choices[0].id, "offers": choices})
	return true
