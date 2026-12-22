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
	load("res://scripts/core/run_save_service.gd").instance().path = "user://current_run.json"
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
	if not verify(ui.field.visible and ui.start_button.is_visible_in_tree(), "one-click start"): return
	var driver: Node = battle.combat_plan_controller
	driver.resize_plan("mage", 2)
	var custom: Array = driver.plans.mage.orders.duplicate(true)
	for id in ["defense", "hunt", "assault"]:
		ui.quick_buttons[id].pressed.emit()
		for role in driver.plans:
			var orders: Array = driver.plans[role].orders
			if not verify(orders.size()==1 and orders[0].tactic==id and orders[0].priority==("support" if id=="hunt" else "nearest"), "quick plan " + id): return
	ui.restore_button.pressed.emit()
	if not verify(driver.plans.mage.orders == custom and not battle.combat_started, "reversible preset"): return
	ui.quick_buttons.assault.pressed.emit()
	if ui.field.visible: ui.open_plan_button.pressed.emit()
	await _frames(3)
	await _shot("02_plan")
	ui.field_button.pressed.emit()
	await _frames(3)
	await _shot("03_field")
	if not ui.start_button.is_visible_in_tree(): ui.open_plan_button.pressed.emit()
	ui.start_button.pressed.emit()
	var initial_gold: int = state.gold
	for n in 1200:
		await _frames(1)
		if battle.battle_finished: break
	if not verify(battle.battle_finished and state.last_battle_won and battle.combat_elapsed > 0, "natural win"): return
	print("UX_BATTLE ", battle.combat_elapsed)
	await _frames(38)
	await _shot("04_result")
	battle._finish_battle(true)
	if not verify(battle.has_node("ResultOverlay/VictoryJourney"), "walk and results together"): return
	var save: Variant = load("res://scripts/core/run_save_service.gd").instance()
	var slot: Variant = save.read_slot(state)
	if not verify(not slot.is_empty() and slot.scene == save.TABLE and slot.state.gold == initial_gold+25 and slot.state.active_card_id.is_empty(), "resume at table with loot"): return
	for i in range(12):
		await _frames(3)
		await _shot("motion%02d" % i)
	if not verify(battle.continue_button.is_visible_in_tree() and not battle.continue_button.disabled, "valid victory action"): return
	battle.continue_button.pressed.emit()
	battle.continue_button.pressed.emit()
	for n in 1500:
		await _frames(1)
		if is_instance_valid(current_scene) and current_scene != battle: break
		if DisplayServer.get_name() == "headless": OS.delay_msec(1)
	var route := current_scene.scene_file_path
	print("UX_DESTINATION ",route)
	if not verify(route.ends_with("table.tscn"), "no duplicate loot or travel scene"): return
	await _frames(60)
	if not verify(state.gold == initial_gold + 25 and state.cards_resolved == 1, "one payout and one card"): return
	if not verify(current_scene.scene_file_path.ends_with("/table.tscn"), "return to table"): return
	await _shot("07_table")
	var chrome: Variant = load("res://scripts/travel/travel_chrome.gd")
	if not verify(chrome.should_show("ash_rest", "recruit") and not chrome.should_show("ash_rest", "mage"), "recruitment stays visible"): return
	var film: Variant = load("res://scenes/travel/travel_transition.tscn").instantiate()
	film.context = load("res://scripts/travel/travel_catalog.gd").context_for("lost_purse", "safe", state.party_roles)
	film.use_cinematic_v5 = true
	root.add_child(film)
	await _frames(40)
	await _shot("08_card")
	var switch: Button = film.composition.get_node("JourneyPace")
	switch.button_pressed = true
	if not verify(chrome.should_show("ash_rest", "mage"), "all scenes saved"): return
	switch.button_pressed = false
	if not verify(not chrome.should_show("borrowed_boots", "repair"), "condensed setting saved"): return
	film.finish()
	film.queue_free()
	for player in current_scene.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
		player.stream = null
	current_scene.queue_free()
	await _frames(4)
	print("UX_JOURNEY_PASS")
	quit(0)
