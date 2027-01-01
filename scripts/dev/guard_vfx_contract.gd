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
		elif row.id == "card:graveyard_ambush":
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
	_check(battle.get("_guard_review") == null, "Original on entry")
	var key := InputEventKey.new()
	key.keycode = KEY_V
	key.pressed = true
	battle._unhandled_key_input(key)
	var fx: Node2D = battle.get("_guard_review")
	_check(is_instance_valid(fx) and fx.guards.size() == 2, "Both guards")
	mage.start_combat()
	guard.start_combat()
	mage.target = guard
	guard.target = mage
	mage.splash_radius = 0.0
	guard.damage_taken_multiplier = 0
	mage._attack_target()
	_check(fx.contacts.is_empty(),"No false contact when damage is zero")
	guard.damage_taken_multiplier = 1
	mage._attack_target()
	_check(fx.contacts.size()==1 and not fx.contacts[0].swing, "Real shield contact")
	fx._process(0.07)
	_check(guard.art_sprite.offset != Vector2.ZERO,"Recoil")
	battle._unhandled_key_input(key)
	_check(guard.art_sprite.offset == Vector2.ZERO and battle.get("_guard_review")==null, "Restore pose")
	await process_frame
	battle._unhandled_key_input(key)
	fx = battle.get("_guard_review")
	guard._attack_target()
	_check(fx.contacts.size()==1 and fx.contacts[0].swing, "Single outgoing swing")
	fx._process(0.4)
	_check(fx.contacts.is_empty(),"Trail faded")
	session.return_to_hub()
	for i in 30:
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == HUB: break
	_check(is_instance_valid(current_scene) and current_scene.scene_file_path == HUB, "Return to F6")
	_check(not is_instance_valid(fx), "Guard layer leaves with its battle")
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
	_check(battle.get("_guard_review")==null,"Only Iron Wall")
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
	print("GUARD_VFX: ",checks-failures,"/",checks)
	if failures == 0: print("GUARD_VFX_PASS")
	quit(0 if failures == 0 else 4)
