extends "res://scripts/dev/act2_campaign_save_smoke.gd"
## Use the real production campaign wrapper and actual combat start; only the Act I
## completed checkpoint is a controlled fixture. No artificial victory or unlock.

func _run() -> void:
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
	path = "user://q06_act2_%d.json" % Time.get_ticks_usec()
	service.path = path
	ARCHIVE.instance().open_profile(path + ".archive")
	Engine.time_scale = 4.0
	if await _start(1) and await _event() and await _combat_card():
		var battle: Control = host.battle
		var before: Dictionary = ARCHIVE.instance().enemies.duplicate(true)
		var expected: Array[String] = []
		for source_path: String in battle.encounter.enemy_unit_paths:
			var id := source_path.get_file().get_basename()
			if id not in expected:
				expected.append(id)
			_check(id in ARCHIVE.ACT2_ENEMY_IDS, "authored Act II human identity " + id)
		var live_ids: Array[String] = []
		var copied := 0
		for actor in battle.units:
			if actor.team == 1 and actor.alive:
				var id: String = ARCHIVE.enemy_resource_id(actor.unit_data)
				if id not in live_ids:
					live_ids.append(id)
				if actor.unit_data.resource_path.is_empty():
					copied += 1
		live_ids.sort()
		expected.sort()
		_check(live_ids == expected, "spawned identities match independent encounter paths")
		_check(copied > 0, "actual duplicate resource path covered")
		_check(not expected.is_empty(), "nonempty live roster")
		_check(not state.has_active_card() and battle.campaign_result_callback.is_valid(), "Act II production context without Act I card")
		_check(before.is_empty(), "preparation does not discover enemies")
		battle.combat_plan_controller.ui.start_button.pressed.emit()
		var deadline := Time.get_ticks_msec() + 15000
		while is_instance_valid(battle) and not battle.combat_live and Time.get_ticks_msec() < deadline:
			RenderingServer.frame_post_draw.emit()
			await process_frame
		if _check(is_instance_valid(battle) and battle.combat_live, "actual combat begins"):
			var recorded: Dictionary = ARCHIVE.instance().enemies
			_check(recorded.size() == expected.size(), "only actually arrived identities discovered")
			for id in expected:
				_check(recorded.get(id, false), "discovered " + id)
			var reopened: RefCounted = ARCHIVE.new()
			reopened.open_profile(path + ".archive")
			_check(reopened.enemies == recorded, "real encounter discovery survives reload")
			print("Q06_ACT2_DISCOVERIES ", JSON.stringify({"expected": expected, "recorded": recorded}))
	_dispose_view()
	await process_frame
	for suffix in ["", ".bak", ".tmp", ".archive", ".archive.bak", ".archive.tmp"]:
		DirAccess.remove_absolute(path + suffix)
	service.path = ""
	print("Q06_ACT2_LIVE: %d/%d checks; %d failures" % [checks - failures, checks, failures])
	quit(0 if failures == 0 else 1)
