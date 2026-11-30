extends SceneTree
## Real native scene fixture; no claim of native window visual approval.

const SCENE := "res://scenes/dev/act2_arena_pilot.tscn"
const PILOT := "res://scripts/dev/act2_arena_pilot_battle.gd"
const DECK := "res://scripts/dev/act2_deck_battle.gd"
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(test: bool, why: String) -> bool:
	checks += 1
	if not test:
		failures += 1
		push_error("ACT2_ARENA_PILOT: " + why)
	return test

func _run() -> void:
	var state := root.get_node("RunState")
	var prior_ids: Array = state.ACT1_CARD_IDS.duplicate()
	var pilot := load(PILOT) as Script
	var deck := load(DECK) as Script
	var host := (load(SCENE) as PackedScene).instantiate()
	root.add_child(host)
	await process_frame
	Engine.time_scale = 4.0
	for id in host.CARD_IDS:
		for count in range(1, 4):
			if not _check(host.launch_review(id, count), "launch " + id):
				continue
			await process_frame
			var b: Control = host.battle
			var card: Dictionary = b.road_card
			var legacy: Control = deck.new()
			legacy.road_card = card
			legacy.road_facts = {}
			var original: EncounterData = legacy._load_selected_encounter()
			legacy.free()
			var exact := load(pilot.PILOT_PLATES[id]) as Texture2D
			_check(exact != null and exact.get_size() == Vector2(1280, 720), "asset size")
			_check(b.battle_backdrop.texture == exact, "exact backdrop loaded")
			_check(b.encounter.encounter_id == id, "encounter identity")
			_check(b.encounter.enemy_unit_paths == original.enemy_unit_paths and b.encounter.enemy_positions == original.enemy_positions and b.encounter.enemy_names == original.enemy_names, "same source formation and roster")
			_check(b.encounter.second_wave_unit_paths == original.second_wave_unit_paths and b.encounter.second_wave_positions == original.second_wave_positions, "same wave")
			_check(b.units.size() == count + original.enemy_unit_paths.size(), "complete roster")
			_check(b._get_combat_bounds() == pilot.PILOT_FLOOR, "continuous floor")
			for region in b._get_placement_regions():
				_check(pilot.PILOT_FLOOR.encloses(region), "placement on floor")
			var enemies: Array[BattleUnit] = []
			for actor in b.units:
				_check(pilot.PILOT_FLOOR.has_point(actor.position), "spawn feet in floor: " + actor.visual_role)
				if actor.team == 1:
					enemies.append(actor)
					_check(actor.uses_polished_enemy_art, "existing human atlas")
			if card.fight.has("target"):
				_check(b.objective_actor == enemies[int(card.fight.target)], "unchanged objective actor")
				_check(b.objective_panel.text.contains("11.0"), "11s unchanged")
			else:
				_check(b.objective_actor == null, "no new objective")
			_check(state.cards_resolved == 0 and not state.has_active_card() and host._safe(), "no campaign progression")
			if count == 3:
				b.combat_plan_controller.start_planned_battle()
				var deadline := Time.get_ticks_msec() + 30000
				while not b.battle_finished and Time.get_ticks_msec() < deadline:
					if b.wave_intermission:
						b.fight_button.pressed.emit()
					await process_frame
				_check(b.battle_finished, "real battle resolves: " + id)
				if b.battle_finished:
					print("PILOT_REAL_RESULT ", id, " won=", state.last_battle_won, " objective=", b.objective_recovered)
					b.continue_button.pressed.emit()
					for frame in 4:
						await process_frame
					_check(host.battle == null and host.menu.visible, "result returns to selector")
			if is_instance_valid(host.battle):
				host._return_to_menu()
			await process_frame
	_check(prior_ids == state.ACT1_CARD_IDS and state.cards_resolved == 0 and not state.has_active_card() and host._safe(), "Act I and persistence unchanged")
	Engine.time_scale = 1.0
	host.queue_free()
	await process_frame
	await create_timer(0.4).timeout
	print("ACT2_ARENA_PILOT: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
