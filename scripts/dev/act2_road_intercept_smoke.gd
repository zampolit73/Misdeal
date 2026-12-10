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
		deck.route.resolve_fight(state, true, mode != 1)
		_check(deck.route.facts.has("quiet_road") == (mode != 1), "earlier objective actually recorded")
		deck.route.active = horn
		var expected := 10 if mode == 2 else 8
		var effective: Dictionary = deck.route.combat_card()
		_check(int(effective.fight.time) == expected and horn == original, "conditional window and catalog isolation")
		deck._show_card()
		await process_frame
		deck.start_battle()
		await process_frame
		var battle: Control = deck.battle
		_check(int(battle.road_card.fight.time) == expected, "real battle receives effective window")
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
	print("ROAD_INTERCEPT: %d/%d checks" % [checks - failures, checks])
	if failures == 0:
		print("ROAD_INTERCEPT_PASS")
	quit(1 if failures else 0)
