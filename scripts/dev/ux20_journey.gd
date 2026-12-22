extends "res://scripts/dev/combat_planning_campaign_smoke.gd"
## Isolated UI fixture. The two-act control drivers cover real combat and save continuity.
var folder := OS.get_environment("MISDEAL_UX_CAPTURE")

func _frames(n: int) -> void:
	for i in n:
		await process_frame
		if DisplayServer.get_name() == "headless":
			RenderingServer.frame_post_draw.emit()

func _shot(label: String) -> void:
	if folder.is_empty() or DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if not verify(image.save_png(folder.path_join(label + ".png")) == OK, "save " + label): return
	print("UX_FRAME ",label," ",image.get_size())

func _run() -> void:
	if not OS.get_user_data_dir().begins_with("/tmp/misdeal-control-"):
		quit(2)
		return
	seed(29002)
	var state: Node = root.get_node("RunState")
	var battle := spawn_battle("bone_patrol", ["knight","ranger","mage"])
	current_scene = battle
	state.active_card_id = "bone_patrol"
	state.claimed_upgrade_tiers.append(0) # A repeat fight in tier I, no pending level-up.
	state.remaining_card_ids.erase("bone_patrol")
	await _frames(28)
	var ui: Node = battle.combat_plan_controller.ui
	print("UX_OPEN field=",ui.field.visible," start=",ui.start_button.is_visible_in_tree())
	await _shot("01_entry")
	if ui.field.visible: ui.open_plan_button.pressed.emit()
	await _frames(3)
	await _shot("02_plan")
	ui.field_button.pressed.emit()
	await _frames(3)
	await _shot("03_field")
	if not ui.start_button.is_visible_in_tree(): ui.open_plan_button.pressed.emit()
	ui.start_button.pressed.emit()
	await _frames(12)
	var initial_gold: int = state.gold
	battle._finish_battle(true)
	await _frames(38)
	await _shot("04_result")
	for i in range(12):
		await _frames(3)
		await _shot("motion%02d" % i)
	if not verify(battle.continue_button.is_visible_in_tree() and not battle.continue_button.disabled, "valid victory action"): return
	battle.continue_button.pressed.emit()
	await _frames(58)
	var route := current_scene.scene_file_path
	print("UX_DESTINATION ",route)
	if route.ends_with("reward.tscn"):
		await _shot("05_reward")
		var reward: Variant = current_scene
		reward.reward_buttons[0].pressed.emit()
		await _frames(70)
		await _shot("06_walk")
		await _frames(115)
	await _frames(32)
	if not verify(state.gold == initial_gold + 25 and state.cards_resolved == 1, "one payout and one card"): return
	if not verify(current_scene.scene_file_path.ends_with("/table.tscn"), "return to table"): return
	await _shot("07_table")
	print("UX_JOURNEY_PASS")
	quit(0)
