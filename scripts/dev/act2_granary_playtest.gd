extends SceneTree
## Four natural controlled battles: two formations x two classic orders.
## Outcomes are observations, not balance acceptance.
const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for path in ["core/run_save_service", "core/wizard_archive", "memory/memory_profile"]:
		var service := load("res://scripts/%s.gd" % path) as GDScript
		service.shared = service.new()
	var state := root.get_node("RunState")
	var card: Dictionary
	for entry in RUN.CATALOG.data:
		if entry.id == "act2_sealed_granary":
			card = entry
			break
	var scene := load("res://scenes/dev/act2_southern_road_deck.tscn") as PackedScene
	for formation in range(2):
		for order in ["assault", "hunt"]:
			seed(713)
			var deck := scene.instantiate()
			root.add_child(deck)
			if not deck.start_review(3, 713, true, "knight"):
				quit(1)
				return
			state.remove_meta("battle_plan_drafts")
			deck.route.active = card
			deck._show_card()
			await process_frame
			deck.formation.select(formation)
			deck.start_battle()
			await process_frame
			var battle: Control = deck.battle
			var observation := {"first_targets": {}, "healed": 0.0, "heal_events": 0}
			for actor: BattleUnit in battle.units:
				if actor.team == 0:
					actor.diagnostic_attack.connect(func(source: BattleUnit, target: BattleUnit):
						if not observation.first_targets.has(source.visual_role):
							observation.first_targets[source.visual_role] = target.visual_role)
				elif actor.visual_role == "road_field_medic":
					actor.diagnostic_heal.connect(func(_source: BattleUnit, _recipient: BattleUnit, amount: float):
						observation.healed += amount
						observation.heal_events += 1)
			battle.combat_plan_controller.return_to_hub()
			battle._select_tactical_order(order)
			battle.fight_button.pressed.emit()
			var frames := 0
			var deadline := Time.get_ticks_msec() + 30000
			while not battle.battle_finished and Time.get_ticks_msec() < deadline and frames < 5400:
				await physics_frame
				frames += 1
			var hp := {}
			for actor: BattleUnit in battle.units:
				if actor.team == 0:
					hp[actor.visual_role] = snappedf(maxf(0.0, actor.hp), 0.01)
			var row := {"formation": formation, "order": order, "seed": 713, "finished": battle.battle_finished, "won": state.last_battle_won, "physics_samples": frames, "hero_hp": hp, "healing": observation.healed, "heal_events": observation.heal_events, "first_targets": observation.first_targets}
			print("GRANARY_RESULT ", JSON.stringify(row))
			if not battle.battle_finished or observation.first_targets.is_empty() or battle.enemy_formation_variant != formation or battle.tactical_order != order:
				failures += 1
			deck.free()
			await process_frame
	print("GRANARY_PLAYTEST: 4 controlled cases; failures=", failures)
	if failures == 0:
		print("GRANARY_PLAYTEST_PASS")
	quit(1 if failures else 0)
