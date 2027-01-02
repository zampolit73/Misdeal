extends SceneTree
## Native F5 critical path from a real Act I control-run victory. No combat
## outcome injection, no QA Hub or player profile; actual viewport mouse/key input.
var SAVE: GDScript
var CODEC: GDScript
const MAIN := "res://scenes/main/main.tscn"
var output: String
var route_seed := 713
var state: Node
var service: RefCounted
var checks := 0
var failures := 0
var records: FileAccess
var host: Control
var complete := false

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> bool:
	checks += 1
	var row := {"check": label, "pass": ok, "frame": Engine.get_process_frames()}
	records.store_line(JSON.stringify(row))
	print("DEMO_NATIVE ", JSON.stringify(row))
	if not ok:
		failures += 1
		push_error(label)
	return ok

func _frames(count: int) -> void:
	for i in count:
		await process_frame

func _wait(predicate: Callable, limit := 1200) -> bool:
	for i in limit:
		await process_frame
		if predicate.call():
			return true
	return false

func _scene(path: String) -> bool:
	return is_instance_valid(current_scene) and current_scene.scene_file_path == path and not root.get_node("SceneTransition")._busy

func _read() -> Dictionary:
	return service.read_slot(state)

func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var pixels := root.get_texture().get_image()
	var result := pixels.save_png(output.path_join(name + ".png"))
	_check(result == OK and pixels.get_width() == 1280 and pixels.get_height() == 720, "native frame: " + name)

func _click(button: Button, mouse_button := MOUSE_BUTTON_LEFT) -> bool:
	if not is_instance_valid(button) or not button.is_visible_in_tree() or button.disabled:
		return false
	var position := button.get_global_transform_with_canvas() * (button.size * 0.5)
	var move := InputEventMouseMotion.new()
	move.position = position
	move.global_position = position
	root.push_input(move, true)
	await _frames(5)
	for press in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = mouse_button
		click.position = position
		click.global_position = position
		click.pressed = press
		click.button_mask = (MOUSE_BUTTON_MASK_LEFT if mouse_button == MOUSE_BUTTON_LEFT else MOUSE_BUTTON_MASK_RIGHT) if press else 0
		root.push_input(click, true)
		await _frames(2)
	return true

func _key(key: Key) -> void:
	for press in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = press
		root.push_input(event)
		await _frames(2)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not args[0].is_absolute_path() or not OS.get_user_data_dir().begins_with("/tmp/misdeal-control-") or DisplayServer.get_name() == "headless":
		push_error("Requires graphical Godot and an isolated /tmp/misdeal-control-* profile with a real Act I victory; -- <absolute output dir> [road seed]")
		quit(2)
		return
	output = args[0]
	if args.size() > 1:
		route_seed = int(args[1])
	DirAccess.make_dir_recursive_absolute(output)
	records = FileAccess.open(output.path_join("checks.jsonl"), FileAccess.WRITE)
	state = root.get_node("RunState")
	SAVE = load("res://scripts/core/run_save_service.gd")
	CODEC = load("res://scripts/core/act2_campaign_save.gd")
	service = SAVE.instance()
	service.path = "user://current_run.json"
	load("res://scripts/memory/memory_profile.gd").instance().open_profile("user://memory_glass.json")
	load("res://scripts/core/wizard_archive.gd").instance().open_profile("user://wizard_archive.json")
	await process_frame
	root.size = Vector2i(1280,720)
	await _exercise()
	records.close()
	print("DEMO_NATIVE_RESULT %d/%d complete=%s" % [checks-failures, checks, complete])
	# Finish recording the real UI before disconnecting its audio voices.
	await root.get_node("SoundDirector").release_for_exit()
	quit(0 if failures == 0 and complete else 1)

func _exercise() -> void:
	var source := _read()
	if not _check(source.get("version") == 3 and service.continue_scene(state, source) == SAVE.CAMPAIGN, "authentic completed Act I v3 source"):
		return
	change_scene_to_file(MAIN)
	if not _check(await _wait(func(): return _scene(MAIN)), "normal Main loads"):
		return
	await _frames(45)
	await _capture("01_main_continue")
	if not _check(await _click(current_scene.get_node("ContinueButton")), "mouse Continue"):
		return
	if not _check(await _wait(func(): return _scene(SAVE.CAMPAIGN)), "production I-II gateway"):
		return
	var gateway := current_scene
	gateway.route_seed = route_seed
	_check(gateway.comic.player_presentation and not gateway.comic.legend.text.contains("только чтение"), "production comic hides QA copy")
	for i in 5:
		if not _check(await _wait(func(): return is_instance_valid(gateway.comic) and gateway.comic.frame_index == i and gateway.comic.clock >= (2.0 if i == 2 else 1.0), 360), "comic panel %d plays" % (i+1)):
			return
		await _capture("02_comic_%d" % (i+1))
	if not _check(await _wait(func(): return gateway.continue_button.visible, 300), "landing button appears after comic"):
		return
	_check(_read() == source, "comic does not write or alter v3")
	_check(not gateway.comic.summary_label.text.contains("Снимок"), "landing displays only player-facing carried state")
	await _capture("03_landing")
	if not _check(await _click(gateway.continue_button), "mouse confirm landing"):
		return
	if not _check(await _wait(func(): return is_instance_valid(gateway.deck) and gateway.deck.phase == "offer"), "live road table opens"):
		return
	host = gateway.deck
	var landed := _read()
	_check(landed.get("version") == 4 and landed.source == source and landed.memory_run == source.memory_run, "v4 keeps exact v3 source and UID")
	for field in ["gold","hero_current_hp","party_roles","artifact_ids","hero_upgrade_ids"]:
		_check(landed.state.get(field) == source.state.get(field), "inherited " + field)
	await _frames(18)
	await _capture("04_act2_first_offers")
	var event_card: Dictionary = {}
	for card in host.route.offered:
		if not card.has("fight"):
			event_card = card
			break
	if not _check(not event_card.is_empty(), "first road deal contains event"):
		return
	var offer := host.screen.get_node("Offer_" + event_card.id) as Button
	await _click(offer, MOUSE_BUTTON_RIGHT)
	if not _check(host.has_table_modal() and _read() == landed, "right-click opens read-only card inspection"):
		return
	await _frames(18)
	await _capture("05_offer_inspect")
	await _key(KEY_ESCAPE)
	if not _check(await _wait(func(): return not host.has_table_modal(), 90) and _read() == landed, "Escape closes reader without committing"):
		return
	# A real mouse pick animates through "choosing" before the next scene.
	if not _check(await _click(offer) and await _wait(func(): return host.phase == "card", 90) and _read().road.active == event_card.id, "mouse event selects exact offered card"):
		return
	await _frames(20)
	await _capture("06_event_choices")
	var options: Array = host.route.options(state).filter(func(option): return option.enabled)
	var option: Dictionary = options[0]
	for candidate in options:
		if float(candidate.get("heal",0)) > float(option.get("heal",0)):
			option = candidate
	var choice := host.screen.get_node_or_null("EventChoices/" + option.id) as Button
	if not _check(is_instance_valid(choice), "enabled actual illustrated choice"):
		return
	await _click(choice, MOUSE_BUTTON_RIGHT)
	var event_before := _read()
	await _frames(10)
	await _capture("07_choice_inspect")
	await _key(KEY_ESCAPE)
	await _frames(15)
	_check(_read() == event_before and host.phase == "card", "choice inspection does not commit")
	if not _check(await _click(choice), "mouse commits actual choice"):
		return
	var after_event := _read()
	if not _check(host.phase == "travel" and after_event.phase == "offer" and after_event.road.history.size() == 1, "event committed exactly once before Travel"):
		return
	await _frames(45)
	await _capture("08_travel_start")
	if not _check(await _wait(func(): return host.phase == "offer", 1500), "natural Travel finishes"):
		return
	await _frames(20)
	_check(_read() == after_event, "Travel completion does not duplicate or reroll result")
	await _capture("09_after_event")
	var fight: Dictionary = {}
	for card in host.route.offered:
		if card.has("fight"):
			fight = card
			break
	if not _check(not fight.is_empty(), "second road deal contains fight"):
		return
	var picked := await _click(host.screen.get_node("Offer_" + fight.id))
	if not _check(picked and _read().road.active == fight.id and host.route.active.id == fight.id, "actual fight selected"):
		return
	# Capture the selected card while it is still on the table. Normal
	# encounters go straight into preparation, special ones have a briefing.
	await _capture("10_fight_card")
	var ready_to_deploy := await _wait(func(): return host.phase in ["card", "battle"], 90)
	if ready_to_deploy and host.phase == "card":
		var deploy: Button
		for button: Button in host.screen.find_children("*", "Button", true, false):
			if button.text == "РАССТАВИТЬ ОТРЯД":
				deploy = button
				break
		if not _check(await _click(deploy), "mouse deploys party"):
			return
	elif not _check(ready_to_deploy and is_instance_valid(host.battle) and host.campaign_battle_id == fight.id, "direct deployment opens the selected encounter"):
		return
	if not _check(await _wait(func(): return is_instance_valid(host.battle)), "live battle opens"):
		return
	var battle: Control = host.battle
	await _frames(12)
	await _capture("11_preparation")
	var before_fight := _read()
	if not _check(await _click(battle.combat_plan_controller.ui.start_button), "mouse starts normal battle"):
		return
	await _frames(75)
	await _capture("12_live_combat")
	if not _check(await _wait(func(): return battle.battle_finished, 2400), "autonomous battle reaches a result"):
		return
	await _frames(40)
	await _capture("13_battle_result")
	var after_fight := _read()
	if not _check(state.last_battle_won and after_fight.phase == "offer" and after_fight.state.deals_survived == before_fight.state.deals_survived+1, "natural victory and one committed reward"):
		return
	if not _check(await _click(battle.continue_button), "mouse acknowledges result"):
		return
	if not _check(await _wait(func(): return host.phase == "offer", 1500), "return from battle"):
		return
	await _frames(20)
	await _capture("14_post_battle_offers")
	await _key(KEY_ESCAPE)
	var pause := root.get_node("RunMenu")
	if not _check(is_instance_valid(pause.menu) and paused, "Escape opens real pause"):
		return
	await _frames(15)
	await _capture("15_pause")
	await _click(pause.menu.get_node("PausePanel/MainMenuButton"))
	if not _check(is_instance_valid(pause.menu.get_node_or_null("SystemDialog")), "return confirmation"):
		return
	await _capture("16_return_confirmation")
	await _click(pause.menu.get_node("SystemDialog/Panel/ReturnButton"))
	if not _check(await _wait(func(): return _scene(MAIN)), "normal return to Main"):
		return
	await _frames(12)
	await _capture("17_main_after_battle")
	await _click(current_scene.get_node("ContinueButton"))
	if not _check(await _wait(func(): return _scene(SAVE.CAMPAIGN) and is_instance_valid(current_scene.deck)), "Main Continue restores live Act II, no comic replay"):
		return
	host = current_scene.deck
	_check(_read() == after_fight and CODEC.route_snapshot(host.route) == after_fight.road, "same exact persisted offers, history, RNG and state after Continue")
	await _frames(20)
	await _capture("18_restored_offers")
	complete = true
