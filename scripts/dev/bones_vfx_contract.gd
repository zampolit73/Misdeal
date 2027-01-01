extends SceneTree
## Exercise the actual F6 route and a fully mitigated hit, independently of capture.
const HUB := "res://scenes/dev/qa_hub.tscn"
var failures := 0
var checks := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(description)

func _run() -> void:
	if change_scene_to_file(HUB) != OK:
		quit(1)
		return
	for i in 30:
		await process_frame
		if is_instance_valid(current_scene) and is_instance_valid(current_scene.get("session")): break
	var hub := current_scene
	var session: Node = hub.get("session")
	var entry: Dictionary = {}
	var other_arena: Dictionary = {}
	for row: Dictionary in hub.get_entries():
		if row.id == "card:iron_wall":
			entry = row
		elif row.id == "card:grave_bell":
			other_arena = row
	if entry.is_empty() or not session.launch_entry(entry, {"roles":["mage"],"seed":713,"gold":200}):
		quit(2)
		return
	for i in 30:
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == entry.scene: break
	var battle := current_scene as Control
	var mage: BattleUnit = battle.units[0]
	var guard: BattleUnit = battle.units[1]
	_check(mage.visual_role == "mage" and guard.visual_role == "crypt_guard","Iron Wall roster")
	_check(battle.bones_fx == null and is_instance_valid(battle.guard_fx), "Guard layer alone on first wave")
	var key := InputEventKey.new()
	key.keycode = KEY_V
	key.pressed = true
	var plan: Node = battle.combat_plan_controller
	plan.PRESETS.apply(plan.plans, "assault")
	plan.start_planned_battle()
	var rest := -1
	var shots := 0
	var empty_bow := true
	var saw_recoil := false
	var fx: Node2D
	for tick in 2100:
		await process_frame
		if battle.wave_intermission:
			if rest < 0: rest = tick
			if tick == rest + 60: plan.start_planned_battle()
		if battle.battle_wave_index < 2:
			continue
		if not is_instance_valid(fx):
			fx = battle.bones_fx
			if not is_instance_valid(fx):
				push_error("Missing second wave layer")
				quit(3)
				return
			_check(fx.enemies.size() == 2 and battle.guard_fx == null, "Swap the two layers")
			battle._unhandled_key_input(key)
			_check(fx == battle.bones_fx, "Default layer survives V")
			fx._hit(mage, fx.enemies[0], 0.0)
			_check(fx.contacts.is_empty(), "No contact for zero damage")
		if not fx.flights.is_empty():
			shots += 1
			for u: BattleUnit in fx.enemies:
				if u.visual_role == "bone_archer":
					empty_bow = empty_bow and u.art_sprite.texture == u.sprite_frames.get_frame_texture("attack",4)
		for u: BattleUnit in fx.enemies:
			if u.art_sprite.offset != Vector2.ZERO: saw_recoil = true
		if battle.battle_finished: break
	_check(is_instance_valid(fx) and battle.battle_finished, "Complete both waves")
	if not is_instance_valid(fx):
		quit(7)
		return
	_check(shots > 0 and empty_bow, "Single arrow with empty bow")
	_check(saw_recoil, "Hit recoil")
	for i in 35: await process_frame
	_check(fx.contacts.is_empty() and fx.flights.is_empty() and fx.blades.is_empty(), "No stale trails")
	for u: BattleUnit in fx.enemies:
		_check(u.art_sprite.offset == Vector2.ZERO, "Reset hit pose")
	print("BONES_VFX_FLIGHT_FRAMES ",shots)
	session.return_to_hub()
	for i in 30:
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == HUB: break
	_check(is_instance_valid(current_scene) and current_scene.scene_file_path == HUB, "Return to F6")
	_check(not is_instance_valid(fx), "Second wave layer leaves with its battle")
	if other_arena.is_empty() or not session.launch_entry(other_arena, {"roles":["mage"],"seed":713,"gold":200}):
		quit(5)
		return
	for i in 30:
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == other_arena.scene: break
	if not is_instance_valid(current_scene) or current_scene.scene_file_path != other_arena.scene:
		quit(6)
		return
	battle = current_scene as Control
	mage = battle.units[0]
	battle._unhandled_key_input(key)
	_check(battle.get("bones_fx")==null,"No override on Grave Bell")
	mage.start_combat()
	mage.target = battle.units[1]
	mage._attack_target()
	_check(not mage._ranged_fx.marks.is_empty(), "Original ranged effect on other arenas")
	session.return_to_hub()
	for i in 30:
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == HUB: break
	_check(is_instance_valid(current_scene) and current_scene.scene_file_path == HUB, "Return after second battle")
	await root.get_node("SoundDirector").release_for_exit()
	print("BONES_VFX: ",checks-failures,"/",checks)
	if failures == 0: print("BONES_VFX_PASS")
	quit(0 if failures == 0 else 4)
