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

func _point(button: Button, click := true) -> bool:
	var point := button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = point
	root.push_input(motion, true)
	await _frames(1)
	if not verify(root.gui_get_hovered_control() == button, "pointer reaches " + button.text): return false
	if click:
		for down in [true, false]:
			var event := InputEventMouseButton.new()
			event.button_index = MOUSE_BUTTON_LEFT
			event.pressed = down
			event.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
			event.position = point
			event.global_position = point
			root.push_input(event, true)
			await _frames(1)
	return true

func _run() -> void:
	if not OS.get_user_data_dir().begins_with("/tmp/misdeal-control-"):
		quit(2)
		return
	seed(29002)
	load("res://scripts/core/run_save_service.gd").instance().path = "user://current_run.json"
	var state: Node = root.get_node("RunState")
	state.reset_run()
	var observing := OS.is_debug_build() and "--ux22-observe" in OS.get_cmdline_user_args()
	if not verify(state.has_meta(&"ux22_observe") == observing, "opt-in observer is process-local"): return
	var archive: Variant = load("res://scripts/core/wizard_archive.gd").instance()
	archive.open_profile("user://ux22_archive.json")
	if not verify(state.remembered_opening().is_empty(), "fresh profile"): return
	state.choose_protagonist("ranger")
	state.active_card_id = "bone_patrol"
	state.run_failed = true
	state.wizard_wagers_declined = 2
	state.set_event_outcome("jack","recruited")
	var previous: Dictionary = load("res://scripts/core/run_save_service.gd").instance().snapshot(state).state
	archive.observe_checkpoint(previous,"previous","2026-12-21T19:01:00")
	archive.open_profile("user://ux22_archive.json")
	state.reset_run()
	if not verify(state.remembered_opening().contains(state.get_card("bone_patrol").title) and state.remembered_wager().contains("дважды"), "archive after reload"): return
	state.choose_protagonist("knight")
	for role in ["ranger","mage"]: state.recruit_companion(role, "Campaign Planning QA")
	state.wizard_memory_pending_event = ""
	state.wizard_memory_pending_detail = ""
	state.current_offer_ids.assign(["bone_patrol","lost_purse"])
	var table := (load("res://scenes/table/table.tscn") as PackedScene).instantiate()
	root.add_child(table)
	current_scene = table
	await _frames(76)
	if not verify(table.default_wizard_line == state.remembered_opening(), "actual dealer recalls the lost card"): return
	await _shot("00_table")
	if not verify(table.offer_a_button.get_meta("card_id") == "bone_patrol", "first offer"): return
	if not await _point(table.offer_a_button): return
	for n in 2200:
		await _frames(1)
		if n == 4: await _shot("opening")
		if n == 7: await _shot("opening_late")
		if is_instance_valid(current_scene) and current_scene != table: break
		if DisplayServer.get_name() == "headless": OS.delay_msec(1)
	if not verify(current_scene.scene_file_path.ends_with("battle.tscn"), "table to battlefield"): return
	var battle := current_scene as Control
	state.claimed_upgrade_tiers.append(0) # Same simple coin payout as the UX20 comparison.
	await _frames(28)
	var ui: Node = battle.combat_plan_controller.ui
	print("UX_OPEN field=",ui.field.visible," start=",ui.start_button.is_visible_in_tree())
	await _shot("01_entry")
	if not verify(ui.field.visible and ui.start_button.is_visible_in_tree(), "one-click start"): return
	var driver: Node = battle.combat_plan_controller
	driver.resize_plan("mage", 2)
	var custom: Array = driver.plans.mage.orders.duplicate(true)
	for id in ["defense", "hunt", "assault"]:
		if not await _point(ui.quick_buttons[id], false): return
		await _frames(2)
		if not verify(ui.intent.visible and ui.intent.mode == id and ui.intent.routes.size()==3, "three projected orders " + id): return
		if id == "defense" and not verify(driver.plans.mage.orders == custom, "hover preserves orders"): return
		await _shot("aim_" + id)
		if not await _point(ui.quick_buttons[id]): return
		for role in driver.plans:
			var orders: Array = driver.plans[role].orders
			if not verify(orders.size()==1 and orders[0].tactic==id and orders[0].priority==("support" if id=="hunt" else "nearest"), "quick plan " + id): return
	if not await _point(ui.restore_button): return
	if not verify(driver.plans.mage.orders == custom and not battle.combat_started, "reversible preset"): return
	if not await _point(ui.quick_buttons.staged, false): return
	if not verify(ui.intent.routes.size()==3 and ui.intent.routes[0].opening=="defense", "role-specific preview"): return
	await _shot("aim_staged")
	if not await _point(ui.quick_buttons.staged): return
	if not verify(ui._common_plan()=="staged" and driver.plans.mage.orders.size()==2 and driver.plans.knight.orders.size()==3, "staged from field"): return
	if not await _point(ui.restore_button): return
	if not verify(driver.plans.mage.orders == custom, "undo staged"): return
	ui.quick_buttons.assault.pressed.emit()
	if ui.field.visible: ui.open_plan_button.pressed.emit()
	await _frames(3)
	await _shot("02_plan")
	ui.field_button.pressed.emit()
	await _frames(3)
	await _shot("03_field")
	if not ui.start_button.is_visible_in_tree(): ui.open_plan_button.pressed.emit()
	if not await _point(ui.start_button): return
	if not verify(not ui.intent.visible, "preview gone during combat"): return
	var initial_gold: int = state.gold
	for n in 1200:
		await _frames(1)
		if battle.battle_finished: break
	if not verify(battle.battle_finished and state.last_battle_won and battle.combat_elapsed > 0, "natural win"): return
	print("UX_BATTLE ", battle.combat_elapsed)
	await _frames(38)
	if not verify(battle.has_node("ResultOverlay/VictoryJourney/PartyReply"),"party reaction inside existing result"): return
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
	if not await _point(driver.review_button, false): return
	if not await _point(battle.continue_button): return
	if not verify(battle._result_navigation_started, "real click navigated"): return
	battle.continue_button.pressed.emit()
	for n in 1500:
		await _frames(1)
		if is_instance_valid(current_scene) and current_scene != battle: break
		if DisplayServer.get_name() == "headless": OS.delay_msec(1)
	var route := current_scene.scene_file_path
	print("UX_DESTINATION ",route)
	if not verify(route.ends_with("table.tscn"), "no duplicate loot or travel scene"): return
	var thread := current_scene.get_node_or_null("FateSpreadButton/JourneyThread")
	if not verify(thread != null and thread.count == 1 and thread.returning and thread.result.contains("+25"), "return to completed slot"): return
	for i in 12:
		await _frames(2)
		await _shot("return%02d" % i)
	await _frames(50)
	if not verify(state.gold == initial_gold + 25 and state.cards_resolved == 1, "one payout and one card"): return
	if not verify(current_scene.scene_file_path.ends_with("/table.tscn"), "return to table"): return
	await _shot("07_table")
	var chrome: Variant = load("res://scripts/travel/travel_chrome.gd")
	if not verify(chrome.all_scenes() and chrome.should_show("ash_rest", "mage"), "fresh profile shows all scenes"): return
	var film: Variant = load("res://scenes/travel/travel_transition.tscn").instantiate()
	film.context = load("res://scripts/travel/travel_catalog.gd").context_for("lost_purse", "safe", state.party_roles)
	film.use_cinematic_v5 = true
	root.add_child(film)
	await _frames(40)
	await _shot("08_card")
	var key: String = chrome.repeat_key(film.context)
	var switch: Button = film.composition.get_node("JourneyPace")
	if not verify(switch.button_pressed, "all scenes selected on the first card"): return
	if not await _point(switch): return
	if not verify(chrome.should_show("ash_rest", "recruit") and not chrome.should_show("ash_rest", "mage"), "recruitment stays visible in condensed mode"): return
	if not verify(not key.is_empty() and chrome.pace(key)==1.0, "full first viewing"): return
	chrome.remember(key)
	if not verify(chrome.pace(key)>1.0 and chrome.repeat_key({"resolved_card_id":"jack","visual_action":"recruited"})=="", "only routine repeats shortened"): return
	if not verify(not chrome.should_show("candle_seller", "buy"), "ordinary purchase omitted in condensed mode"): return
	if not await _point(switch): return
	if not verify(chrome.should_show("ash_rest", "mage") and chrome.pace(key)==1.0, "all scenes saved"): return
	if not verify(chrome.should_show("candle_seller", "buy"), "all scenes includes the candle seller"): return
	if not await _point(switch): return
	if not verify(not chrome.should_show("borrowed_boots", "repair") and chrome.pace(key)>1.0, "condensed setting saved"): return
	film.finish()
	film.queue_free()
	for player in root.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
		player.stream = null
	current_scene.queue_free()
	# The dummy mixer runs in wall time, even at unlimited headless speed.
	# Drain the final table deal and walking cues before closing the fixture.
	for n in 6:
		OS.delay_msec(50)
		await _frames(2)
	print("UX_JOURNEY_PASS")
	quit(0)
