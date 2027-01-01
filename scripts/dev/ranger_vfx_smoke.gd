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
	for row: Dictionary in hub.get_entries():
		if row.id == "card:iron_wall":
			entry = row
	if entry.is_empty() or not session.launch_entry(entry, {"roles":["ranger"],"seed":713,"gold":200}):
		quit(2)
		return
	for i in 30:
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == entry.scene: break
	var battle := current_scene as Control
	var ranger: BattleUnit = battle.units[0]
	var guard: BattleUnit = battle.units[1]
	_check(ranger.visual_role == "ranger" and guard.visual_role == "crypt_guard","Iron Wall roster")
	var fx := ranger.ranger_fx
	var key := InputEventKey.new()
	key.keycode = KEY_V
	key.pressed = true
	battle._unhandled_key_input(key)
	if not is_instance_valid(fx):
		push_error("Missing Ranger layer")
		quit(3)
		return
	_check(ranger.ranger_fx == fx and fx.visible, "V cannot disable the accepted effect")
	_check(guard.ranger_fx == null, "No enemy override")
	ranger.start_combat()
	ranger.target = guard
	ranger.attack_cooldown = 0.115
	ranger._readability_windup(guard)
	_check(fx.preparation.get("cel", 0) == 3, "Draw")
	ranger.attack_cooldown = 0.04
	ranger._readability_windup(guard)
	_check(fx.preparation.get("flight", 0.0) > 0.0, "Release")
	ranger._readability_windup(null)
	ranger.target = null
	ranger._process(0.0)
	_check(fx.preparation.is_empty() and fx.impacts.is_empty(), "Lost target")
	ranger.target = guard
	ranger.attack_cooldown = 0.04
	ranger._readability_windup(guard)
	ranger._play_hit_feedback()
	_check(fx.preparation.is_empty(), "Interrupted")
	var hp := guard.hp
	var ratio := guard.damage_taken_multiplier
	guard.damage_taken_multiplier = 0.0
	ranger._attack_target()
	_check(guard.hp == hp and fx.impacts.is_empty(), "No flash on zero loss")
	guard.damage_taken_multiplier = ratio
	ranger._attack_target()
	_check(guard.hp < hp and fx.impacts.size() == 1 and fx.impacts.back().armor, "Single armor hit")
	_check(ranger._ranged_fx.marks.is_empty(), "No duplicate shaft")
	var other: BattleUnit = battle.units[2]
	other.visual_role = "bone_archer"
	fx.contact(Vector2(470,340), Vector2(300,340), other, 10)
	_check(not fx.impacts.back().armor and fx.impacts.back().side < 0, "Mirrored bone hit")
	fx._process(0.50)
	_check(fx.impacts.is_empty() and not fx.is_processing(), "No residue")
	ranger._attack_target()
	_check(fx.impacts.size() == 1, "Next shot still uses the approved layer")
	_check(ranger._ranged_fx.marks.is_empty(), "Original effect remains suppressed")
	session.return_to_hub()
	for i in 30:
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == HUB: break
	_check(is_instance_valid(current_scene) and current_scene.scene_file_path == HUB, "Return to F6")
	await root.get_node("SoundDirector").release_for_exit()
	print("RANGER_VFX: ",checks-failures,"/",checks)
	quit(0 if failures == 0 else 4)
