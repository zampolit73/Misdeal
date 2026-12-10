extends SceneTree
## Controlled preparation comparison; no claim of victory rate or player approval.
const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, detail: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("GRANARY_FORMATIONS: " + detail)
	return ok

func _run() -> void:
	for path in ["core/run_save_service", "core/wizard_archive", "memory/memory_profile"]:
		var service := load("res://scripts/%s.gd" % path) as GDScript
		service.shared = service.new()
	var card: Dictionary
	for entry in RUN.CATALOG.data:
		if entry.id == "act2_sealed_granary":
			card = entry
			break
	var original := card.duplicate(true)
	var scene := load("res://scenes/dev/act2_southern_road_deck.tscn") as PackedScene
	var baseline := {}
	for mode in range(3):
		var deck := scene.instantiate()
		root.add_child(deck)
		_check(deck.start_review(3, 713, mode > 0, "knight"), "isolated launch")
		deck.route.active = card
		deck._show_card()
		await process_frame
		_check(is_instance_valid(deck.formation) == (mode > 0), "selector gated by experiment")
		if mode > 0:
			if not is_instance_valid(deck.formation):
				quit(1)
				return
			_check(deck.formation.item_count == 2 and deck.formation.selected == 0, "two choices, default original")
			deck.formation.select(mode - 1)
		deck.start_battle()
		await process_frame
		var battle: Control = deck.battle
		if not _check(is_instance_valid(battle) and deck.phase == "battle", "actual battle opens"):
			quit(1)
			return
		_check(battle.enemy_formation_variant == (1 if mode == 2 else 0), "actual selected formation")
		_check(battle.encounter.get_formation_count() == (2 if mode > 0 else 1), "formation count")
		var roster := {}
		var positions := {}
		for actor in battle.units:
			if actor.team == 1:
				roster[actor.visual_role] = [actor.max_hp, actor.damage, actor.attack_interval]
				positions[actor.visual_role] = actor.position
				_check(battle._get_combat_bounds().has_point(actor.position), "spawn inside floor")
		_check(roster.size() == 3 and roster.has("road_field_medic") and roster.has("royal_deserter_shield") and roster.has("road_deserter_crossbow"), "exact enemy roles")
		_check(deck.route.active == original and deck.route.active.fight.reward == 9, "authored card and reward unchanged")
		if mode == 0:
			baseline = {"roster": roster, "positions": positions, "art": battle.battle_backdrop.texture}
		else:
			_check(roster == baseline.roster and battle.battle_backdrop.texture == baseline.art, "same actual stats and arena")
			if mode == 1:
				_check(positions == baseline.positions, "opt-in original remains exact")
			else:
				_check(positions != baseline.positions, "alternate changes real positions")
				_check(positions.get("road_field_medic", Vector2.ZERO).x < positions.get("royal_deserter_shield", Vector2.ZERO).x, "medic exposed on near flank")
		_check(deck._safe() and not battle.combat_started, "preparation only, no save or combat")
		deck.free()
		await process_frame
	print("GRANARY_FORMATIONS: %d/%d checks" % [checks - failures, checks])
	if failures == 0:
		print("GRANARY_FORMATIONS_PASS")
	quit(1 if failures else 0)
