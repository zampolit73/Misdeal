extends SceneTree
## Exercise the real QA buttons, both passes, the camera hold and hub return.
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

func _run() -> void:
	if change_scene_to_file(HUB) != OK or not await _arrive(HUB):
		quit(1)
		return
	var session: Node = current_scene.session
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_V
	for card in ["bone_swarm","bone_crush"]:
		for candidate in [true,false]:
			var entry := {}
			for row: Dictionary in current_scene.get_entries():
				if row.id == "card:"+card:
					entry = row
					break
			if entry.is_empty() or not session.launch_entry(entry,{"roles":["knight","ranger","mage"],"seed":713,"gold":200}) or not await _arrive(entry.scene):
				quit(2)
				return
			var b := current_scene as Control
			_check(b._swarm_review and b._swarm_candidate and b._ritual_stage == null,"Preparation "+card)
			if not candidate: b._unhandled_key_input(key)
			var plan: Node = b.combat_plan_controller
			plan.PRESETS.apply(plan.plans,"assault")
			plan.start_planned_battle()
			for i in 180:
				await process_frame
				if b.combat_live: break
			_check(b.combat_live,"Fight starts")
			var stage: Node = b._ritual_stage
			_check(is_instance_valid(stage) == (candidate or card=="bone_swarm"),"Campaign control")
			_check((stage != null and stage.has_method("_stage_swarm")) == candidate,"F6 variant")
			b._unhandled_key_input(key)
			_check(b._swarm_candidate == candidate,"No mid-fight toggle")
			for actor: BattleUnit in b.units:
				_check(actor.staged_contact == candidate,"Contact selection "+actor.visual_role)
				if actor.team == 1:
					var original := load(b.encounter.enemy_unit_paths[0]) as UnitData
					var normal := preload("res://resources/units/bone_thrall.tres")
					_check(actor.move_speed == (normal.move_speed if candidate else original.move_speed), "March speed")
					_check(actor.attack_interval == original.attack_interval, "Attack interval")
				_check(is_finite(actor.travel_speed_limit) == (candidate and actor.team == 1), "Local crowd cap")
			if candidate and stage != null:
				_check(stage._blocks.size() == b.units.size(), "Ready at the first live frame")
				for actor: BattleUnit in b.units:
					_check(is_equal_approx(actor.health_bar.modulate.a, 1.0), "Caption fade ended")
				for i in 155: await process_frame
				var shot: Transform2D = stage._shot
				_check(is_equal_approx(shot.x.x,1.17),"Push-in")
				for i in 25: await process_frame
				_check(shot == stage._shot,"Hold through attacks")
				_check(b.units_layer.scale == Vector2.ONE and b.battle_backdrop.scale == Vector2.ONE,"No gameplay transform")
				_check(not stage._blocks.is_empty(),"HP and identity")
				for item in b.units_layer.get_children():
					if item is Line2D: _check(item.z_index not in [1900,2050],"No duplicate claw or spark")
			session.return_to_hub()
			if not await _arrive(HUB):
				quit(3)
				return
			_check(not is_instance_valid(stage),"No staging after return")
			for i in 6: await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	print("Swarm F6 ",checks-failures,"/",checks)
	quit(0 if failures==0 else 4)
