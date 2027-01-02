extends "res://scripts/dev/act2_campaign_save_smoke.gd"
## Continue a real Act I control run from its saved victory, with live Act II combat.

const ROAD := preload("res://scripts/core/act2_southern_road_run.gd")
const ARCHIVE_PATH := "user://wizard_archive.json"
var test_route_seed := 713

func _run() -> void:
	if not OS.get_user_data_dir().begins_with("/tmp/misdeal-control-"):
		push_error("Natural campaign QA requires an isolated control profile.")
		quit(2)
		return
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		test_route_seed = int(args[0])
	state = root.get_node("RunState")
	SAVE = load("res://scripts/core/run_save_service.gd")
	MEMORY = load("res://scripts/memory/memory_profile.gd")
	ARCHIVE = load("res://scripts/core/wizard_archive.gd")
	ENTRY = load(ENTRY_PATH)
	CODEC = load("res://scripts/core/act2_campaign_save.gd")
	SAVE.shared = SAVE.new()
	MEMORY.shared = MEMORY.new()
	ARCHIVE.shared = ARCHIVE.new()
	service = SAVE.instance()
	path = "user://current_run.json"
	service.path = path
	MEMORY.instance().open_profile("user://memory_glass.json")
	ARCHIVE.instance().open_profile(ARCHIVE_PATH)
	if await _resume_act1_victory():
		await _drive_road()
	_dispose_view()
	await process_frame
	service.path = ""
	# A failed encounter can end this run on the last impact. The mixer
	# retains detached WAV voices even after the battle view is freed.
	await root.get_node("SoundDirector").release_for_exit()
	var until := Time.get_ticks_msec() + 250
	while Time.get_ticks_msec() < until:
		await process_frame
		OS.delay_msec(1)
	print("ACT II natural campaign: %d/%d checks; %d failures" % [checks - failures, checks, failures])
	quit(0 if failures == 0 else 1)

func _resume_act1_victory() -> bool:
	var source := _read()
	if not _check(not source.is_empty() and source.version == 3 and source.state.boss_defeated
			and service.continue_scene(state, source) == SAVE.CAMPAIGN, "actual Act I victory saved as v3"):
		return false
	await _mount("res://scenes/main/main.tscn")
	var start := view.get_node("ContinueButton") as Button
	if not _check(not start.disabled, "Main Continue from Act I victory"):
		return false
	start.pressed.emit()
	if not await _wait_scene(SAVE.CAMPAIGN):
		return false
	if not _check(is_instance_valid(view.comic), "campaign gateway displays comic"):
		return false
	view.route_seed = test_route_seed
	view.comic.step(4)
	await process_frame
	_check(_read() == source, "reading comic has not upgraded the slot")
	if not _check(view.continue_to_road(), "commit real v4 landing"):
		return false
	host = view.deck
	var landed := _read()
	if not _check(landed.get("version") == 4 and landed.get("source") == source, "complete Act I checkpoint inherited"):
		return false
	_check(landed.memory_run == source.memory_run, "same UID continues")
	for field in ["gold", "hero_current_hp", "party_roles", "artifact_ids", "hero_upgrade_ids"]:
		_check(landed.state.get(field) == source.state[field], "inherited " + field)
	_check(service.read_slot(state, path + ".bak") == source, "v3 backup kept for landing")
	return true

func _drive_road() -> void:
	var source: Dictionary = _read().source
	var reopened_after_battle := false
	var reopened_after_event := false
	print("LANDING party=%s HP=%s gold=%s" % [state.party_roles, state.hero_current_hp, state.gold])
	for slot in range(13):
		var offers: Array = host.route.deal()
		if not _check(not offers.is_empty(), "offer at slot %d" % (slot + 1)):
			return
		var card: Dictionary = offers[0]
		for offered in offers:
			if not offered.has("fight"):
				card = offered
				break
		var id: String = card.id
		if not _check(host.choose_card(id), "choose card " + id):
			return
		var before := _read()
		if not _check(before.get("phase") == "card" and before.road.active == id, "active checkpoint " + id):
			return
		if card.has("fight"):
			host.start_battle()
			if not _check(is_instance_valid(host.battle), "real battle loads " + id):
				return
			var battle: Control = host.battle
			print("BEFORE %02d %s HP=%s" % [slot + 1, id, state.hero_current_hp])
			if not await _natural_fight(battle):
				return
			var terminal := {}
			for actor: BattleUnit in battle.units:
				if actor.team == 0 and actor.visual_role != "jack":
					terminal[actor.visual_role] = maxf(0.0, actor.hp)
			print("TERMINAL %02d %s HP=%s" % [slot + 1, id, terminal])
			var after := _read()
			if not _check(after.get("phase") in ["offer", "epilogue"]
					and after.state.deals_survived == before.state.deals_survived + 1, "natural win persisted once " + id):
				return
			print("BATTLE %02d %s phase=%s HP=%s gold=%s" % [slot + 1, id, after.phase, state.hero_current_hp, state.gold])
			battle.continue_button.pressed.emit()
			if not reopened_after_battle:
				await _mount("res://scenes/main/main.tscn")
				var button := view.get_node("ContinueButton") as Button
				if not _check(not button.disabled, "main Continue after natural fight"):
					return
				button.pressed.emit()
				if not await _wait_scene(SAVE.CAMPAIGN):
					return
				host = view.deck
				_check(_read() == after and CODEC.route_snapshot(host.route) == after.road, "Main Continue restores next offers after natural fight")
				reopened_after_battle = true
		else:
			var options: Array = host.route.options(state).filter(func(option): return option.enabled)
			if not _check(not options.is_empty(), "available choices " + id):
				return
			var option: Dictionary = options[0]
			for candidate in options:
				if float(candidate.get("heal", 0)) > float(option.get("heal", 0)):
					option = candidate
			if not _check(host.choose_event(option.id), "event committed " + id):
				return
			var after := _read()
			if not _check(after.get("phase") == "offer"
					and after.road.history.size() == before.road.history.size() + 1, "event checkpoint advances once " + id):
				return
			_check(not host.choose_event(option.id) and _read() == after, "event does not repeat " + id)
			print("EVENT %02d %s %s HP=%s gold=%s" % [slot + 1, id, option.id, state.hero_current_hp, state.gold])
			if not reopened_after_event:
				_check(host.phase == "travel", "event opens Travel after saving")
				if not await _reopen():
					return
				reopened_after_event = true
		if host.phase == "travel":
			for player in host.screen.get_children():
				if player.has_method("_finish"):
					player._finish()
		for frame in range(4):
			await process_frame
		_check(_read().get("source") == source, "Act I source is immutable " + id)
	if not _check(host.phase == "epilogue" and host.route.boss_won and host.route.history.size() == 12, "twelve cards and real win over Gart"):
		return
	if not _check(host.choose_ending("city"), "real epilogue choice"):
		return
	var final := _read()
	if not _check(final.get("finished", false) and final.phase == "done" and final.road.ending == "city", "terminal saved ending"):
		return
	_check(not service.can_continue(state, final), "Continue unavailable after final ending")
	var archive: RefCounted = ARCHIVE.new()
	archive.open_profile(ARCHIVE_PATH)
	var record: Dictionary = archive.history.get(final.memory_run, {})
	var road_result: Dictionary = record.get("act2", {})
	_check(record.get("won", false) and road_result.get("won", false)
		and road_result.get("finished", false) and road_result.get("ending") == "city",
		"same archive run records both victories and the Act II ending")

func _natural_fight(battle: Control) -> bool:
	var gart: bool = battle.encounter.encounter_id == ROAD.BOSS_ID
	if gart:
		Engine.time_scale = 1.0
	battle.combat_plan_controller.ui.start_button.pressed.emit()
	var deadline := Time.get_ticks_msec() + (60000 if gart else 30000)
	while not battle.battle_finished and Time.get_ticks_msec() < deadline:
		RenderingServer.frame_post_draw.emit()
		if battle.wave_intermission:
			if gart:
				battle.formation_order_button.pressed.emit()
				var positions := {"knight": Vector2(510, 365), "ranger": Vector2(410, 406), "mage": Vector2(360, 334)}
				for hero: BattleUnit in battle.units:
					if hero.team == 0 and hero.alive and positions.has(hero.visual_role):
						hero.position = hero._clamp_to_placement_regions(positions[hero.visual_role])
						hero.z_index = int(hero.position.y)
			battle.fight_button.pressed.emit()
		await process_frame
	if not battle.battle_finished or not state.last_battle_won:
		print("STOP %s phase=%s party=%s HP=%s gold=%s" % [battle.encounter.encounter_id, _read().get("phase"), state.party_roles, state.hero_current_hp, state.gold])
	return _check(battle.battle_finished and state.last_battle_won, "natural victory " + battle.encounter.encounter_id)
