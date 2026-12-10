extends SceneTree
## Native framebuffer evidence of the exact current player-facing screens.
var destination: String
var state: Node
var deck: Control
var failures := 0
var frames := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, detail: String) -> bool:
	if not ok:
		failures += 1
		push_error("GAMEPLAY_VISUAL: " + detail)
	return ok

func _capture(name: String) -> void:
	await create_timer(0.45).timeout
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if _check(img != null and img.get_size() == Vector2i(1280, 720), name + " native framebuffer"):
		if _check(img.save_png(destination.path_join(name + ".png")) == OK, name + " write"):
			frames += 1
			print("GAMEPLAY_VISUAL_FRAME " + name)

func _case(index: int, enabled: bool) -> void:
	deck._show_start()
	await process_frame
	var picker := deck.find_child("ReviewCase", true, false) as OptionButton
	var open := deck.find_child("ReviewCaseOpen", true, false) as Button
	var toggle := deck.find_child("RoadFavorsPreview", true, false) as CheckButton
	picker.select(index)
	toggle.button_pressed = enabled
	open.pressed.emit()
	await process_frame
	_check(deck.phase == "card", "review case opened")
	if index >= 2:
		var label := deck.find_child("ActivePartyStatus", true, false) as Label
		if _check(is_instance_valid(label), "party status label"):
			var panel := label.get_parent() as Control
			_check(panel.get_global_rect().encloses(label.get_global_rect()), "party status within active card")
			_check(label.get_line_count() == 3, "all three heroes in compact rows")
			_check(label.get_line_count() * label.get_theme_font("font").get_height(label.get_theme_font_size("font_size")) <= label.size.y + 1.0, "party status vertical fit")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path() or DisplayServer.get_name() == "headless":
		quit(2)
		return
	destination = args[0]
	DirAccess.make_dir_recursive_absolute(destination)
	root.size = Vector2i(1280, 720)
	for path in ["core/run_save_service", "core/wizard_archive", "memory/memory_profile"]:
		var service := load("res://scripts/%s.gd" % path) as GDScript
		service.shared = service.new()
	state = root.get_node("RunState")
	deck = (load("res://scenes/dev/act2_southern_road_deck.tscn") as PackedScene).instantiate()
	root.add_child(deck)
	await _capture("01_review_setup")
	await _case(1, false)
	await _capture("02_market_default")
	await _case(1, true)
	await _capture("03_market_discount_and_relics")
	await _case(2, true)
	await _capture("04_granary_formation")
	await _case(3, true)
	await _capture("05_horn_8_seconds")
	await _case(4, true)
	await _capture("06_horn_10_seconds")
	deck.start_battle()
	await process_frame
	await _capture("07_horn_battle_preparation")
	deck.free()
	await process_frame
	state.reset_run()
	state.choose_protagonist("mage")
	state.party_hp_bonus = -30.0
	state.active_card_id = "bone_patrol"
	state.last_battle_won = true
	state.current_major_upgrade_offer_ids.assign(["mage_glass_heart", "mage_wildfire", "mage_overload"])
	var reward := (load("res://scenes/reward/reward.tscn") as PackedScene).instantiate()
	root.add_child(reward)
	await process_frame
	_check(reward.reward_mode == "major_upgrade" and is_instance_valid(reward._development), "development mounted")
	await _capture("08_mage_development")
	var index: int = reward.option_ids.find("mage_glass_heart")
	if _check(index >= 0, "glass heart offered"):
		var card := reward._development.get_node("Option%d" % index) as Button
		var input := InputEventKey.new()
		input.keycode = KEY_F
		input.pressed = true
		card.gui_input.emit(input)
		await process_frame
		_check(is_instance_valid(reward._details), "real details reader")
		if is_instance_valid(reward._details):
			_check(reward._details.lore_body.text.begins_with(reward._development_hp_projection("mage_glass_heart")), "projection visible first in reader")
		await _capture("09_glass_heart_reader")
	_check(not state.has_hero_upgrade("mage_glass_heart"), "inspection did not acquire upgrade")
	reward.free()
	await process_frame
	print("GAMEPLAY_VISUAL_RESULT %d/9 frames; %d failures" % [frames, failures])
	quit(0 if failures == 0 and frames == 9 else 1)
