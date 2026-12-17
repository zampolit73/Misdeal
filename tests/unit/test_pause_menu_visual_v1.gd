extends GutTest

const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const TABLE := preload("res://scenes/table/table.tscn")
const BATTLE := preload("res://scenes/battle/battle.tscn")
const BUTTONS := ["ResumeButton", "SaveButton", "LoadButton", "SaveExitButton", "MainMenuButton"]

var original_scene: Node
var old_save: RefCounted
var old_memory: RefCounted
var service: RefCounted
var run_menu: CanvasLayer

func before_each() -> void:
	original_scene = get_tree().current_scene
	old_save = SAVE.shared
	old_memory = MEMORY.shared
	service = SAVE.new()
	service.path = "user://pause_visual_test_%d.json" % Time.get_ticks_usec()
	SAVE.shared = service
	MEMORY.shared = MEMORY.new()
	MEMORY.shared.path = service.path + ".memory"
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	run_menu = get_tree().root.get_node("RunMenu")

func after_each() -> void:
	if is_instance_valid(run_menu.menu):
		run_menu.close_menu()
	get_tree().paused = false
	var scene := get_tree().current_scene
	get_tree().current_scene = original_scene
	if is_instance_valid(scene) and scene != original_scene:
		scene.free()
	for suffix in ["", ".bak", ".tmp", ".memory", ".memory.bak", ".memory.tmp"]:
		if FileAccess.file_exists(service.path + suffix):
			DirAccess.remove_absolute(service.path + suffix)
	RunState.reset_run()
	SAVE.shared = old_save
	MEMORY.shared = old_memory

func test_live_table_pause_save_resume_and_load() -> void:
	var table := TABLE.instantiate()
	get_tree().root.add_child(table)
	get_tree().current_scene = table
	await get_tree().create_timer(1.5).timeout
	assert_eq(run_menu.safe_scene(), SAVE.TABLE)
	RunState.gold = 23
	assert_true(run_menu.checkpoint())
	RunState.gold = 37
	var ids := RunState.current_offer_ids.duplicate()
	var focus: Control = table.squad_button
	focus.grab_focus()
	_press_escape()
	assert_true(get_tree().paused)
	var panel: Control = run_menu.menu.get_node("PausePanel")
	assert_eq(panel.size, Vector2(370, 568))
	assert_true(panel.get_node("PausePlate") is TextureRect)
	assert_not_null(panel.get_node("PausePlate").texture)
	assert_eq(panel.get_node("PausePlate").texture.get_size(), Vector2(740, 1136))
	assert_eq(panel.get_node("Title").text, "ПАУЗА")
	assert_eq(get_viewport().gui_get_focus_owner(), panel.get_node("ResumeButton"))
	for name in BUTTONS:
		var button: Button = panel.get_node(name)
		assert_false(button.disabled, name)
		assert_true(panel.get_global_rect().encloses(button.get_global_rect()), name)
		var text_width := button.get_theme_font("font").get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size("font_size")).x
		assert_lte(text_width, button.size.x, name)
	var save: Button = panel.get_node("SaveButton")
	save.pressed.emit()
	assert_eq(run_menu.status.text, "Сохранено.")
	assert_eq(service.read_slot(RunState).state.gold, 37)
	assert_eq(RunState.current_offer_ids, ids)
	# Existing main-menu confirmation retains cancellation.
	panel.get_node("MainMenuButton").grab_focus()
	panel.get_node("MainMenuButton").pressed.emit()
	var dialog: Control = run_menu.menu.get_node("SystemDialog")
	assert_not_null(dialog)
	assert_eq(get_viewport().gui_get_focus_owner(), dialog.get_node("Panel/CancelButton"))
	assert_true(get_tree().paused)
	_press_escape()
	assert_true(get_tree().paused, "Escape cancels confirmation, not pause")
	assert_false(dialog.visible)
	assert_eq(get_viewport().gui_get_focus_owner(), panel.get_node("MainMenuButton"))
	_press_escape()
	await get_tree().process_frame
	assert_false(get_tree().paused)
	assert_eq(get_viewport().gui_get_focus_owner(), focus)
	assert_eq(service.read_slot(RunState, service.path + ".bak").state.gold, 23)
	run_menu._process(0.6)
	assert_eq(service.read_slot(RunState, service.path + ".bak").state.gold, 23, "Idle autosave must preserve previous checkpoint")
	run_menu.last_signature = ""
	run_menu._process(0.6)
	assert_eq(service.read_slot(RunState, service.path + ".bak").state.gold, 23, "Cold signature must not rotate an identical slot")
	RunState.gold = 99
	_press_escape()
	panel = run_menu.menu.get_node("PausePanel")
	panel.get_node("LoadButton").pressed.emit()
	# Headless rendering never emits frame_post_draw. Drive only that
	# presentation signal, as the existing native route observers do.
	var transition := get_tree().root.get_node("SceneTransition")
	var deadline := Time.get_ticks_msec() + 4000
	while transition.get("_busy") and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
		if DisplayServer.get_name() == "headless":
			RenderingServer.frame_post_draw.emit()
	await get_tree().process_frame
	assert_false(transition.get("_busy"))
	assert_ne(get_tree().current_scene, table)
	assert_false(get_tree().paused)
	assert_eq(get_tree().current_scene.scene_file_path, SAVE.TABLE)
	assert_eq(RunState.gold, 37)
	assert_eq(RunState.current_offer_ids, ids)

func test_live_battle_pause_blocks_unsafe_saves_and_freezes_combat() -> void:
	RunState.active_card_id = "bone_patrol"
	RunState.select_encounter("res://resources/encounters/bone_patrol.tres")
	var battle := BATTLE.instantiate()
	get_tree().root.add_child(battle)
	get_tree().current_scene = battle
	await get_tree().process_frame
	battle._on_fight_pressed()
	assert_true(battle.combat_started)
	var deadline := Time.get_ticks_msec() + 3000
	while not battle.combat_live and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_true(battle.combat_live)
	_press_escape()
	assert_true(get_tree().paused)
	var panel: Control = run_menu.menu.get_node("PausePanel")
	assert_true(panel.get_node("SaveButton").disabled)
	assert_true(panel.get_node("SaveExitButton").disabled)
	assert_false(panel.get_node("LoadButton").disabled)
	assert_true(run_menu.status.text.contains("Сохранение недоступно"))
	var resume: Button = panel.get_node("ResumeButton")
	assert_eq(resume.get_node(resume.focus_neighbor_bottom), panel.get_node("LoadButton"))
	assert_eq(panel.get_node("LoadButton").get_node(panel.get_node("LoadButton").focus_neighbor_bottom), panel.get_node("MainMenuButton"))
	var elapsed: float = battle.combat_elapsed
	await get_tree().create_timer(0.25).timeout
	assert_eq(battle.combat_elapsed, elapsed)
	resume.pressed.emit()
	await get_tree().process_frame
	assert_false(get_tree().paused)
	assert_false(is_instance_valid(run_menu.menu))

func _press_escape() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_ESCAPE
	event.pressed = true
	run_menu._unhandled_key_input(event)

func test_autosave_retries_real_changes_and_keeps_previous_hand() -> void:
	var table := TABLE.instantiate()
	get_tree().root.add_child(table)
	get_tree().current_scene = table
	await get_tree().create_timer(1.5).timeout
	var old_hand := RunState.current_offer_ids.duplicate()
	assert_eq(old_hand.size(), 2)
	assert_true(run_menu.checkpoint())
	var original := FileAccess.get_file_as_bytes(service.path)
	var original_key: String = run_menu.last_signature
	assert_true(RunState.hold_offer_card(old_hand[0]))
	assert_eq(DirAccess.make_dir_absolute(service.path + ".tmp"), OK)
	run_menu._process(0.6)
	assert_eq(run_menu.last_signature, original_key)
	assert_eq(FileAccess.get_file_as_bytes(service.path), original)
	assert_eq(DirAccess.remove_absolute(service.path + ".tmp"), OK)
	run_menu._process(0.6)
	assert_ne(run_menu.last_signature, original_key)
	var saved: Dictionary = service.read_slot(RunState)
	assert_eq(saved.state.current_offer_ids, old_hand)
	assert_eq(saved.state.held_card_id, old_hand[0])
	assert_eq(FileAccess.get_file_as_bytes(service.path + ".bak"), original)
	run_menu._process(0.6)
	assert_eq(FileAccess.get_file_as_bytes(service.path + ".bak"), original)

func test_elite_pause_retains_preview_without_awarding_or_rotating_backup() -> void:
	RunState.recruit_companion("ranger", "QA")
	RunState.recruit_companion("mage", "QA")
	RunState.current_offer_ids.assign(["crypt_guard", "ash_rest"])
	assert_true(RunState.choose_card("crypt_guard"))
	RunState.last_battle_won = true
	assert_true(service.write_slot(RunState, SAVE.REWARD))
	var before := FileAccess.get_file_as_bytes(service.path)
	assert_true(RunState.claim_major_upgrade(RunState.get_major_upgrade_offer_ids()[0]))
	var packed := load(SAVE.REWARD) as PackedScene
	var reward = packed.instantiate()
	get_tree().root.add_child(reward)
	get_tree().current_scene = reward
	await get_tree().process_frame
	assert_eq(reward.reward_mode, "elite_artifact")
	var options: Array = reward.option_ids.duplicate()
	assert_eq(options.size(), 3)
	assert_true(run_menu.checkpoint(true))
	var original := FileAccess.get_file_as_bytes(service.path)
	reward._elite_trophy._cards[2].pressed.emit()
	assert_true(run_menu.checkpoint(true))
	assert_true(FileAccess.get_file_as_bytes(service.path) == original)
	_press_escape()
	run_menu.menu.get_node("PausePanel/SaveButton").pressed.emit()
	run_menu.close_menu()
	var saved: Dictionary = service.read_slot(RunState)
	assert_eq(saved.elite_preview, options[2])
	assert_true(saved.state.artifact_ids.is_empty())
	assert_true(FileAccess.get_file_as_bytes(service.path + ".bak") == before)
	get_tree().current_scene = original_scene
	reward.free()
	assert_eq(service.continue_scene(RunState, saved), SAVE.REWARD)
	reward = packed.instantiate()
	get_tree().root.add_child(reward)
	get_tree().current_scene = reward
	await get_tree().process_frame
	assert_eq(reward.option_ids, options)
	assert_eq(reward.elite_preview_id(), options[2])
	assert_eq(get_viewport().gui_get_focus_owner(), reward._elite_trophy._cards[2])
	assert_true(RunState.artifact_ids.is_empty())
	assert_eq(RunState.cards_resolved, 0)
	run_menu.last_signature = ""
	assert_true(run_menu.checkpoint(true))
	assert_eq(service.read_slot(RunState), saved)
	assert_true(FileAccess.get_file_as_bytes(service.path + ".bak") == before)
