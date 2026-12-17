extends GutTest
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
var service: RefCounted
func before_each() -> void:
	# Isolated execution on a clean checkout must not depend on other suites.
	assert_eq(DirAccess.make_dir_recursive_absolute("res://.tmp"), OK)
	service=SAVE.new()
	SAVE.shared=service
	MEMORY.shared=MEMORY.new()
	RunState.reset_run()
	RunState.choose_protagonist("knight")
func after_each() -> void:
	SAVE.shared=null
	MEMORY.shared=null
func test_all_authored_fields_are_audited() -> void:
	var names:=[]
	for item in RunState.get_script().get_script_property_list():
		if item.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: names.append(item.name)
	assert_eq(names.size(),SAVE.FIELDS.size())
	for key in names: assert_has(SAVE.FIELDS,key)
func test_roundtrip_all_roles_and_no_partial_corrupt_load() -> void:
	for role in ["knight","ranger","mage"]:
		RunState.reset_run()
		RunState.choose_protagonist(role)
		RunState.get_offer_cards()
		RunState.gold=123
		RunState.event_outcomes["jack"]="recruited"
		RunState.wizard_debt_active=true
		var data: Dictionary=service.snapshot(RunState)
		assert_true(service.validate(data,RunState))
		RunState.gold=999
		RunState.set_meta("battle_plan_drafts", {"knight": [{"tactic": "hunt"}]})
		assert_true(service.apply_slot(RunState,data))
		assert_true(RunState.get_meta("battle_plan_drafts", {}).is_empty(), "Loading a saved run cannot inherit previous unsaved plans")
		assert_eq(RunState.gold,123)
		assert_eq(RunState.current_offer_ids,data.state.current_offer_ids)
		assert_eq(RunState.remaining_card_ids,data.state.remaining_card_ids)
		var broken: Dictionary=data.duplicate(true)
		broken.state.current_offer_ids.assign(["not_a_card"])
		assert_false(service.apply_slot(RunState,broken))
		assert_eq(RunState.gold,123)
func test_disk_backup_corruption_completion_and_memory_rewind() -> void:
	service.path="res://.tmp/run_save_test.json"
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(service.path+suffix): DirAccess.remove_absolute(service.path+suffix)
	RunState.get_offer_cards()
	var before: Dictionary=service.snapshot(RunState)
	assert_true(service.write_slot(RunState))
	RunState.gold=15
	assert_true(service.write_slot(RunState))
	assert_true(FileAccess.file_exists(service.path+".bak"))
	var memory:=MEMORY.instance()
	memory.resolved("knight",1,{},false,"0:bone_patrol")
	var count: int=memory.unlocked.size()
	assert_true(service.apply_slot(RunState,before))
	memory.resolved("knight",1,{},false,"0:bone_patrol")
	assert_eq(memory.unlocked.size(),count)
	RunState.run_failed=true
	assert_true(service.write_slot(RunState))
	assert_true(service.read_slot(RunState).finished)
	assert_false(service.apply_slot(RunState,service.read_slot(RunState)))
	var file:=FileAccess.open(service.path,FileAccess.WRITE)
	file.store_string("broken")
	file.close()
	assert_true(service.read_slot(RunState).is_empty())
	assert_false(service.write_slot(RunState))
	assert_eq(FileAccess.get_file_as_string(service.path),"broken")

func test_rich_state_and_new_run_preserve_collection() -> void:
	RunState.recruit_companion("ranger","save QA")
	RunState.recruit_companion("mage","save QA")
	RunState.add_artifact("dead_mans_shield")
	RunState.add_hero_upgrade("knight_iron_oath")
	RunState.held_card_id="moon_seal"
	RunState.held_card_return_at=4
	RunState.fate_hold_used=true
	RunState.wizard_wagers_accepted=2
	RunState.wizard_meddling_pending=true
	RunState.castle_memory_facts["promise_heard"]="moon_seal"
	var saved: Dictionary=service.snapshot(RunState)
	assert_true(service.validate(saved,RunState))
	RunState.reset_run()
	assert_true(service.apply_slot(RunState,saved))
	for key in SAVE.FIELDS: assert_eq(RunState.get(key),saved.state[key],key)
	MEMORY.instance().unlocked.assign(["SG01","SG02"])
	RunState.reset_run()
	assert_eq(MEMORY.instance().unlocked.size(),2)

func test_reward_checkpoint_and_failed_battle_return() -> void:
	RunState.get_offer_cards()
	var table: Dictionary=service.snapshot(RunState)
	RunState.active_card_id="bone_patrol"
	RunState.last_battle_won=false
	assert_true(service.apply_slot(RunState,table))
	assert_eq(RunState.active_card_id,"")
	assert_eq(RunState.current_offer_ids,table.state.current_offer_ids)
	RunState.active_card_id="death_wager"
	RunState.last_battle_won=true
	RunState.pending_wager_artifact_id="dead_mans_shield"
	var reward: Dictionary=service.snapshot(RunState,SAVE.REWARD,"death_wager")
	assert_true(service.validate(reward,RunState))
	RunState.reset_run()
	assert_true(service.apply_slot(RunState,reward))
	assert_eq(RunState.pending_wager_artifact_id,"dead_mans_shield")
	assert_eq(service.resume_phase,"death_wager")

func test_schema_one_initializes_health_without_revisiting_old_stops() -> void:
	RunState.cards_resolved = 8
	RunState.gold = 82
	var legacy: Dictionary = service.snapshot(RunState)
	legacy.version = 1
	legacy.state.erase("hero_current_hp")
	legacy.state.erase("camp_stop")
	legacy.state.erase("starting_style")
	legacy.state.erase("oath_rank")
	RunState.change_hero_hp("knight", -39.0)
	assert_true(service.apply_slot(RunState, legacy))
	assert_almost_eq(RunState.get_hero_current_hp("knight"), RunState.get_hero_max_hp("knight"), 0.01)
	assert_eq(RunState.gold, 82)
	assert_eq(RunState.cards_resolved, 8)
	assert_true(RunState.camp_stop.is_empty())

func test_last_deal_checkpoint_retains_entry_health_and_paid_cost() -> void:
	service.path = "res://.tmp/run_save_deal.json"
	RunState.change_hero_hp("knight", -42.0)
	var entry := RunState.get_hero_current_hp("knight")
	RunState.active_card_id = "bone_patrol"
	RunState.select_encounter(RunState.get_card("bone_patrol").target_path)
	assert_true(RunState.begin_last_deal())
	assert_true(RunState.accept_last_deal())
	var saved: Dictionary = service.read_slot(RunState)
	assert_eq(saved.scene, SAVE.BATTLE)
	RunState.reset_run()
	assert_true(service.apply_slot(RunState, saved))
	assert_true(RunState.last_deal_used)
	assert_almost_eq(RunState.last_deal_hp_penalty, 15.0, 0.01)
	assert_almost_eq(RunState.get_hero_current_hp("knight"), entry, 0.01)
	assert_false(RunState.begin_last_deal())

func test_cancel_new_game_confirmation_changes_nothing() -> void:
	service.path="res://.tmp/run_save_cancel.json"
	if FileAccess.file_exists(service.path): DirAccess.remove_absolute(service.path)
	RunState.get_offer_cards()
	assert_true(service.write_slot(RunState))
	var original := FileAccess.get_file_as_bytes(service.path)
	var gold := RunState.gold
	var screen := load("res://scenes/main/main.tscn").instantiate() as Control
	add_child_autofree(screen)
	var start := screen.get_node("StartButton") as Button
	assert_eq(get_viewport().gui_get_focus_owner(), screen.get_node("ContinueButton"), "Valid checkpoint defaults to Continue")
	# Model the player selecting New Game, rather than calling the handler
	# while a different menu control owns focus.
	start.grab_focus()
	assert_eq(get_viewport().gui_get_focus_owner(), start)
	start.pressed.emit()
	var dialog := screen.get_node_or_null("SystemDialog")
	assert_not_null(dialog)
	if dialog == null:
		return
	assert_eq(get_viewport().gui_get_focus_owner(), dialog.get_node("Panel/CancelButton"))
	screen.call("_on_start_button_pressed")
	assert_eq(screen.get_node("SystemDialog"), dialog, "Duplicate open is ignored")
	dialog.get_node("Panel/CancelButton").pressed.emit()
	assert_false(dialog.visible)
	assert_eq(get_viewport().gui_get_focus_owner(), screen.get_node("StartButton"))
	assert_eq(FileAccess.get_file_as_bytes(service.path),original)
	assert_eq(RunState.gold,gold)

func test_pause_cannot_interrupt_scene_swap() -> void:
	var menu := get_tree().root.get_node("RunMenu")
	var transition := get_tree().root.get_node("SceneTransition")
	transition.set("_busy",true)
	var event := InputEventKey.new()
	event.keycode=KEY_ESCAPE
	event.pressed=true
	menu.call("_unhandled_key_input",event)
	assert_false(is_instance_valid(menu.get("menu")))
	assert_false(get_tree().paused)
	transition.set("_busy",false)

func test_explicit_new_game_clears_memory_and_archives_it() -> void:
	var memory:=MEMORY.instance()
	memory.path="res://.tmp/new_game_memory.json"
	memory.unlocked.assign(["SG01","SG13"])
	memory.run_ledger["old"]={"earned":2,"seen":{"0:bone_patrol":true}}
	assert_true(memory.save_profile())
	service.path="res://.tmp/new_game_run.json"
	if FileAccess.file_exists(service.path): DirAccess.remove_absolute(service.path)
	assert_true(service.write_slot(RunState))
	assert_true(service.prepare_new_game())
	assert_true(memory.unlocked.is_empty())
	assert_true(memory.run_ledger.is_empty())
	assert_eq(memory.pending,0)
	assert_false(FileAccess.file_exists(service.path))
	assert_true(FileAccess.file_exists(service.path+".previous"))
	var reopened:=MEMORY.new()
	reopened.open_profile(memory.path)
	assert_true(reopened.unlocked.is_empty())
	var previous:=MEMORY.new()
	previous.open_profile(memory.path+".bak")
	assert_eq(previous.unlocked,["SG01","SG13"])

func test_memory_only_new_game_still_asks_and_cancel_keeps_memory() -> void:
	MEMORY.instance().unlocked.assign(["SG13"])
	var screen:=load("res://scenes/main/main.tscn").instantiate() as Control
	add_child_autofree(screen)
	screen.call("_on_start_button_pressed")
	var dialog := screen.get_node_or_null("SystemDialog")
	assert_not_null(dialog)
	assert_true(dialog.get_node("Panel/ResetButton/Subtitle").text.contains("0/24"))
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	dialog._input(escape)
	assert_false(dialog.visible)
	assert_eq(get_viewport().gui_get_focus_owner(), screen.get_node("StartButton"))
	assert_eq(MEMORY.instance().unlocked,["SG13"])

func test_next_run_keeps_collection_and_failed_reset_keeps_run() -> void:
	MEMORY.instance().unlocked.assign(["SG13"])
	assert_true(service.prepare_new_game(false))
	RunState.reset_run()
	assert_eq(MEMORY.instance().unlocked,["SG13"])
	RunState.choose_protagonist("knight")
	service.path="res://.tmp/blocked_new_game.json"
	if FileAccess.file_exists(service.path): DirAccess.remove_absolute(service.path)
	assert_true(service.write_slot(RunState))
	var previous:=FileAccess.get_file_as_bytes(service.path)
	MEMORY.instance().error_message="Проверочный отказ записи профиля"
	assert_false(service.prepare_new_game())
	assert_eq(FileAccess.get_file_as_bytes(service.path),previous)
	assert_eq(MEMORY.instance().unlocked,["SG13"])

func test_repeat_bonus_save_keeps_wager_until_claim() -> void:
	service.path = "user://bonus_%d.json" % Time.get_ticks_usec()
	var backup: String = service.path + ".bak"
	RunState.current_offer_ids.assign(["death_wager", "ash_rest"])
	assert_true(RunState.choose_card("death_wager"))
	RunState.last_battle_won = true
	if RunState.is_major_upgrade_due_for_active_card():
		assert_true(RunState.claim_major_upgrade(RunState.get_major_upgrade_offer_ids()[0]))
	assert_true(service.write_slot(RunState, SAVE.REWARD, "death_wager"))
	var wager := FileAccess.get_file_as_bytes(service.path)
	var options := RunState.get_bonus_upgrade_offer_ids()
	assert_false(options.is_empty())
	assert_true(service.write_slot(RunState, SAVE.REWARD, "bonus_upgrade"))
	assert_true(service.write_slot(RunState, SAVE.REWARD, "bonus_upgrade"))
	assert_true(FileAccess.get_file_as_bytes(backup) == wager, "Repeated save lost the wager")
	var resumed: Dictionary = service.read_slot(RunState)
	assert_eq(service.continue_scene(RunState, resumed), SAVE.REWARD)
	assert_eq(service.resume_phase, "bonus_upgrade")
	assert_eq(RunState.get_bonus_upgrade_offer_ids(), options)
	assert_true(RunState.claim_bonus_upgrade(options[0]))
	RunState.complete_active_card()
	assert_true(service.write_slot(RunState))
	assert_eq(service.read_slot(RunState, backup), resumed)
	assert_eq(service.continue_scene(RunState, service.read_slot(RunState)), SAVE.TABLE)
	assert_eq(RunState.extra_hero_upgrade_ids, [options[0]])
	assert_eq(RunState.hero_upgrade_ids.count(options[0]), 1)
	assert_eq(RunState.resolved_card_ids.count("death_wager"), 1)
	for file in [service.path, backup]:
		DirAccess.remove_absolute(file)

func test_repeat_save_rebuilds_missing_or_invalid_backup() -> void:
	service.path = "user://repair_%d.json" % Time.get_ticks_usec()
	var backup: String = service.path + ".bak"
	RunState.get_offer_cards()
	assert_true(service.write_slot(RunState))
	for damaged in [false, true]:
		if damaged:
			var file := FileAccess.open(backup, FileAccess.WRITE)
			file.store_string("{}")
			file.close()
		var original := FileAccess.get_file_as_bytes(service.path)
		assert_true(service.write_slot(RunState))
		assert_true(FileAccess.get_file_as_bytes(backup) == original)
		assert_eq(service.error_message, "")
	for file in [service.path, backup]:
		DirAccess.remove_absolute(file)

func test_retry_new_game_after_temporary_glass_write_failure() -> void:
	var memory := MEMORY.instance()
	var folder := "user://reset_retry_%d" % Time.get_ticks_usec()
	assert_eq(DirAccess.make_dir_absolute(folder), OK)
	memory.open_profile(folder + "/glass.json")
	memory.unlocked.assign(["SG13"])
	memory.run_ledger["prior"] = {"earned":1}
	assert_true(memory.save_profile())
	service.path = folder + "/run.json"
	assert_true(service.write_slot(RunState))
	var slot := FileAccess.get_file_as_bytes(service.path)
	var glass := FileAccess.get_file_as_bytes(memory.path)
	assert_eq(DirAccess.make_dir_absolute(memory.path + ".tmp"), OK)
	assert_false(service.prepare_new_game(true))
	assert_false(service.error_message.is_empty())
	assert_eq(FileAccess.get_file_as_bytes(service.path), slot)
	assert_eq(FileAccess.get_file_as_bytes(memory.path), glass)
	assert_eq(memory.unlocked, ["SG13"])
	assert_true(memory.run_ledger.has("prior"))
	assert_eq(DirAccess.remove_absolute(memory.path + ".tmp"), OK)
	assert_true(service.prepare_new_game(true))
	assert_true(service.error_message.is_empty() and memory.error_message.is_empty())
	assert_false(FileAccess.file_exists(service.path))
	assert_eq(FileAccess.get_file_as_bytes(service.path + ".previous"), slot)
	assert_eq(FileAccess.get_file_as_bytes(memory.path + ".bak"), glass)
	assert_true(memory.unlocked.is_empty() and memory.run_ledger.is_empty())
	for filename in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(filename))
	DirAccess.remove_absolute(folder)

func test_repeated_reset_cannot_overwrite_rejected_glass() -> void:
	var memory := MEMORY.instance()
	var filename := "user://future_glass_%d.json" % Time.get_ticks_usec()
	var file := FileAccess.open(filename, FileAccess.WRITE)
	var future := '{"schema_version":2,"unlocked":["SG13"]}'
	file.store_string(future)
	file.close()
	memory.open_profile(filename)
	for attempt in 2:
		assert_false(service.prepare_new_game(true))
		assert_false(service.error_message.is_empty())
		assert_eq(FileAccess.get_file_as_string(filename), future)
	DirAccess.remove_absolute(filename)
