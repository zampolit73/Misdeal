extends SceneTree
const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ROAD_INTERCEPT: " + detail)

func _run() -> void:
	for path in ["core/run_save_service", "core/wizard_archive", "memory/memory_profile"]:
		var service := load("res://scripts/%s.gd" % path) as GDScript
		service.shared = service.new()
	var state := root.get_node("RunState")
	var watch: Dictionary
	var horn: Dictionary
	for card in RUN.CATALOG.data:
		if card.id == "act2_watchtower_whistle":
			watch = card
		elif card.id == "act2_signal_horn":
			horn = card
	var original := horn.duplicate(true)
	var scene := load("res://scenes/dev/act2_southern_road_deck.tscn") as PackedScene
	for mode in range(3):
		var deck := scene.instantiate()
		root.add_child(deck)
		_check(deck.start_review(3, 713, mode != 0), "isolated setup")
		deck.route.active = watch
		deck._show_card()
		deck.start_battle()
		await process_frame
		var tower: Control = deck.battle
		_check(tower._intercept_ring.visible and tower._intercept_ring.get_parent() == tower.objective_actor, "deployment marks only the scout")
		_check(tower.encounter.planning_hint.contains("8 сек."), "watchtower deadline in planning")
		tower.combat_live = true
		tower.combat_elapsed = 7.99
		tower._update_objective()
		_check(tower.objective_panel.text.contains("0.1") and tower._intercept_ring.visible, "positive time never displays zero")
		tower.combat_elapsed = 8.0
		tower._update_objective()
		_check(not tower._intercept_ring.visible and tower.objective_panel.text.contains("ИСТЕКЛО"), "ring clears at deadline")
		deck.route.resolve_fight(state, true, mode != 1)
		_check(deck.route.facts.has("quiet_road") == (mode != 1), "earlier objective actually recorded")
		deck.route.active = horn
		var expected := 10 if mode == 2 else 8
		var effective: Dictionary = deck.route.combat_card()
		_check(int(effective.fight.time) == expected and horn == original, "conditional window and catalog isolation")
		deck._show_card()
		await process_frame
		var description: Label = deck.screen.get_node("ActiveCard/BattleDescription")
		_check(description.text.contains("%d сек." % expected) and description.size.x <= 466 and description.size.y <= 139, "effective horn deadline fits card")
		deck.start_battle()
		await process_frame
		var battle: Control = deck.battle
		_check(int(battle.road_card.fight.time) == expected, "real battle receives effective window")
		_check(battle._intercept_ring.visible and battle._intercept_ring.get_parent() == battle.objective_actor, "horn target marked before combat")
		_check(battle.encounter.planning_hint.contains("%d сек." % expected), "effective window shown in planning")
		_check(battle.objective_panel.text.contains("%.1f" % float(expected)), "actual objective text")
		_check(battle.encounter.second_wave_unit_paths.size() == 2, "reserve unchanged until intercept")
		# Controlled boundary probe; no natural victory or balance claim.
		battle.combat_elapsed = 9.0
		battle._on_unit_died(battle.objective_actor)
		_check(battle.objective_recovered == (mode == 2), "9-second boundary uses effective time")
		_check(battle.encounter.second_wave_unit_paths.size() == (1 if mode == 2 else 2), "existing reserve consequence only on success")
		_check(horn == original and deck.route.active == original, "authored data untouched")
		deck.free()
		await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	await process_frame
	print("ROAD_INTERCEPT: %d/%d checks" % [checks - failures, checks])
	if failures == 0:
		print("ROAD_INTERCEPT_PASS")
	quit(1 if failures else 0)
