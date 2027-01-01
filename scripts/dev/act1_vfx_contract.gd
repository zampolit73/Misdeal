extends SceneTree
## Exercise the five real QA Hub entries and their return route at 60 fixed steps/s.
const HUB := "res://scenes/dev/qa_hub.tscn"
const CARDS := ["bone_patrol","graveyard_ambush","grave_crossfire","gallows_volley","firing_square"]
var failures := 0
var checks := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func _wait_for_scene(path: String) -> bool:
	for tick in 90:
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == path:
			return true
	return false

func _run() -> void:
	if change_scene_to_file(HUB) != OK or not await _wait_for_scene(HUB):
		quit(1)
		return
	var session: Node = current_scene.get("session")
	for card in CARDS:
		var entry: Dictionary = {}
		for row: Dictionary in current_scene.get_entries():
			if row.id == "card:" + card:
				entry = row
				break
		var options := {"roles":["mage","knight","ranger"], "seed":713, "gold":200}
		if entry.is_empty() or not session.launch_entry(entry, options) or not await _wait_for_scene(entry.scene):
			push_error("Could not enter " + card)
			quit(2)
			return
		var battle := current_scene as Control
		var square: bool = card == "firing_square"
		var layer: Node2D = battle.bones_fx
		var guard: Node2D = battle.guard_fx
		_check(battle.encounter.encounter_id == card and battle.units.size() == 6, card + " roster")
		_check(is_instance_valid(guard) == square, card + " guard")
		_check(is_instance_valid(layer) and layer.enemies.size() == (2 if square else 3), card + " enemies")
		_check(is_instance_valid(battle.units[0].mage_fx) and is_instance_valid(battle.units[1].knight_contact)
			and is_instance_valid(battle.units[2].ranger_fx), card + " heroes")
		var plan: Node = battle.combat_plan_controller
		plan.PRESETS.apply(plan.plans, "assault")
		plan.start_planned_battle()
		var rest := -1
		var observed := false
		var switched := false
		for i in 3600:
			await process_frame
			if battle.wave_intermission:
				if rest < 0: rest = i
				if i == rest + 60: plan.start_planned_battle()
			if not switched and battle.battle_wave_index == 2:
				switched = true
				await process_frame
				_check(not is_instance_valid(layer) and not is_instance_valid(guard), "Dispose wave one")
				layer = battle.bones_fx
				_check(battle.guard_fx == null and layer.enemies.size() == 2, "Only the two new archers")
				observed = false
			if is_instance_valid(layer) and not layer.contacts.is_empty():
				observed = true
			if battle.battle_finished: break
		_check(battle.battle_finished and observed, card + " live contacts")
		_check(switched == square, card + " wave count")
		session.return_to_hub()
		if not await _wait_for_scene(HUB):
			quit(3)
			return
		_check(not is_instance_valid(layer) and not is_instance_valid(battle), card + " clean exit")
		print("HUB ",card," failures=",failures)
	await root.get_node("SoundDirector").release_for_exit()
	print("ACT1_VFX ", checks-failures,"/",checks)
	quit(0 if failures == 0 else 4)
