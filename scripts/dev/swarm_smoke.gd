extends SceneTree
## Exercise the real QA buttons, early victory and defeat guards, the camera hold and hub return.
const HUB := "res://scenes/dev/qa_hub.tscn"
var checks := 0
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(label)

func _arrive(path: String) -> bool:
	for i in 240:
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == path:
			return true
	push_error("Scene timeout "+path)
	return false

# The reserve schedule is in simulation seconds. Bound the wall-clock wait
# independently and still assert the exact scheduled tick at each arrival.
func _to_tick(battle: Control, target: int) -> void:
	for i in 600:
		if battle.battle_finished or roundi(battle.combat_elapsed * 60.0) >= target:
			break
		await process_frame
	_check(roundi(battle.combat_elapsed * 60.0) == target, "Combat tick " + str(target))

func _run() -> void:
	if change_scene_to_file(HUB) != OK or not await _arrive(HUB):
		quit(1)
		return
	var session: Node = current_scene.session
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_V
	for card in ["bone_swarm","bone_crush"]:
		for early_clear in [true, false]:
			var entry := {}
			for row: Dictionary in current_scene.get_entries():
				if row.id == "card:"+card:
					entry = row
					break
			if entry.is_empty() or not session.launch_entry(entry,{"roles":["knight","ranger","mage"],"seed":713,"gold":200}) or not await _arrive(entry.scene):
				quit(2)
				return
			var b := current_scene as Control
			_check(b._timed_groups and b._ritual_stage == null,"Preparation "+card)
			var plan: Node = b.combat_plan_controller
			var size := 3 if card == "bone_swarm" else 2
			_check(plan.first_wave_enemies.size() == size, "Opening roster")
			for enemy in plan.first_wave_enemies:
				_check(enemy in b.units and enemy.is_inside_tree(), "Plan references active enemies")
			plan.PRESETS.apply(plan.plans,"assault")
			plan.start_planned_battle()
			for i in 180:
				await process_frame
				if b.combat_live: break
			_check(b.combat_live,"Fight starts")
			var stage: Node = b._ritual_stage
			_check(is_instance_valid(stage) and b._swarm == stage, "Campaign waves")
			b._unhandled_key_input(key)
			_check(b._swarm == stage and stage.group == 1, "No mid-fight toggle")
			for actor: BattleUnit in b.units:
				_check(actor.staged_contact,"Contact selection "+actor.visual_role)
				if actor.team == 1:
					var original := load(b.encounter.enemy_unit_paths[0]) as UnitData
					var normal := preload("res://resources/units/bone_thrall.tres")
					_check(actor.move_speed == normal.move_speed, "March speed")
					_check(actor.attack_interval == original.attack_interval, "Attack interval")
				_check(is_finite(actor.travel_speed_limit) == (actor.team == 1), "Local crowd cap")
			if early_clear:
				# The opening troop keeps its arena bars. Hero names and HP
				# travel with the B+C portraits during the camera push-in.
				_check(stage._blocks.size() == size and plan.hybrid.cards.size() == 3
					and stage._blocks.size() + plan.hybrid.cards.size() == b.units.size(), "Ready at the first live frame")
				for actor: BattleUnit in b.units:
					_check(stage._blocks.has(actor) == (actor.team == 1), "Caption lane " + actor.visual_role)
					_check(actor.health_bar.is_visible_in_tree() == (actor.team == 1), "Health readout " + actor.visual_role)
					if actor.team == 0:
						var portrait: Control = plan.hybrid.cards[actor.visual_role]
						_check(portrait.is_visible_in_tree() and portrait._data.hero == plan.role_name(actor.visual_role)
							and portrait._data.hp == actor.hp, "Party readout " + actor.visual_role)
					_check(is_equal_approx(actor.health_bar.modulate.a, 1.0), "Caption fade ended")
				await _to_tick(b, 155)
				for portrait: Control in plan.hybrid.cards.values():
					_check(portrait.get_node("Pendant").is_visible_in_tree() and portrait.get_node("LiveOrder").is_visible_in_tree(), "Medallion at push-in")
				var shot: Transform2D = stage._shot
				_check(is_equal_approx(shot.x.x,1.17),"Push-in")
				_check(stage._scouts.size() == size, "Approach silhouettes")
				_check(b.units.size() == 3 + size, "Only the opening group is targetable")
				var paused_at: float = b.combat_elapsed
				paused = true
				for i in 30: await process_frame
				paused = false
				_check(b.combat_elapsed == paused_at and stage.group == 1, "Pause stops arrivals")
				# Force an early clear. No victory, extra order screen or wave heal.
				for actor: BattleUnit in b.units:
					if actor.team == 1 and actor.alive: actor.take_damage(10000, "", Vector2.ZERO, null, actor.staged_contact)
				_check(b.combat_live and not b.battle_finished and not b.wave_intermission, "Pending reserves")
				await _to_tick(b, 179)
				_check(stage.group == 1, "Second group cannot arrive before 3 s")
				await _to_tick(b, 180)
				_check(stage.group == 2 and b.units.size() == 3 + 2 * size, "Second arrival")
				_check(b.combat_live and stage._scouts.is_empty(), "No duplicate silhouettes")
				if card == "bone_crush":
					await _to_tick(b, 359)
					_check(stage.group == 2, "Third group cannot arrive before 6 s")
					await _to_tick(b, 360)
				_check(not stage.has_reserves() and b.units.size() == 9, "Exactly six enemies")
				for actor: BattleUnit in b.units:
					if actor.team == 1:
						_check(actor.staged_contact and actor.travel_speed_limit == 92.0, "Reinforcement pace")
						if actor.alive: actor.take_damage(10000, "", Vector2.ZERO, null, actor.staged_contact)
				_check(b.battle_finished and not b.wave_intermission, "Victory only after the last group")
				_check(shot == stage._shot,"Hold through attacks")
				_check(b.units_layer.scale == Vector2.ONE and b.battle_backdrop.scale == Vector2.ONE,"No gameplay transform")
				_check(not stage._blocks.is_empty(),"HP and identity")
				for item in b.units_layer.get_children():
					if item is Line2D: _check(item.z_index not in [1900,2050],"No duplicate claw or spark")
			else:
				for actor: BattleUnit in b.units:
					if actor.team == 0 and actor.alive:
						actor.take_damage(10000, "", Vector2.ZERO, null, true)
				_check(b.battle_finished and not root.get_node("RunState").last_battle_won, "No rescue by reserves")
				for i in 190: await process_frame
				_check(stage.group == 1 and b.units.size() == 3 + size, "No arrivals after defeat")
			session.return_to_hub()
			if not await _arrive(HUB):
				quit(3)
				return
			_check(not is_instance_valid(stage),"No staging after return")
			for i in 6: await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	print("Swarm F6 ",checks-failures,"/",checks)
	quit(0 if failures==0 else 4)
