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
	if entry.is_empty() or not session.launch_entry(entry, {"roles":["knight"],"seed":713,"gold":200}):
		quit(2)
		return
	for i in 30:
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == entry.scene: break
	var battle := current_scene as Control
	var knight: BattleUnit = battle.units[0]
	var guard: BattleUnit = battle.units[1]
	_check(knight.visual_role == "knight" and guard.visual_role == "crypt_guard","Iron Wall roster")
	var fx := knight.knight_contact
	if not is_instance_valid(fx):
		push_error("Missing Knight contacts")
		quit(3)
		return
	_check(guard.knight_contact == null and fx.marks.is_empty(), "Only the Knight owns the layer")
	_check(fx.covers("knight","skeleton") and fx.covers("knight","bone_archer"), "Bone targets")
	_check(not fx.covers("bone_archer","knight") and not fx.covers("mage","crypt_guard"), "Ranged shots excluded")
	knight.target = guard
	var hp := guard.hp
	var ratio := guard.damage_taken_multiplier
	guard.damage_taken_multiplier = 0.0
	knight._attack_target()
	_check(guard.hp == hp and fx.marks.is_empty(), "No flash on zero loss")
	guard.damage_taken_multiplier = ratio
	knight._attack_target()
	_check(guard.hp < hp and guard.alive and fx.marks.size() == 1 and fx._light.enabled, "One nonlethal flash")
	_check(fx.marks.back().power == BattleUnit.KNIGHT_CONTACT.Power.NORMAL, "Normal strike uses B")
	guard.target = knight
	guard._attack_target()
	_check(fx.marks.size() == 2 and fx.marks.back().incoming and fx.marks.back().power == BattleUnit.KNIGHT_CONTACT.Power.NORMAL, "Shield B")
	guard.hp = 1.0
	knight._attack_target()
	_check(not guard.alive and fx.marks.size() == 3 and fx.marks.back().power == BattleUnit.KNIGHT_CONTACT.Power.FINISH, "Overkill uses C")
	fx.impact(Vector2(450,300),Vector2(380,310),"skeleton",false)
	_check(fx.marks.back().bone and fx.marks.back().side < 0.0, "Mirrored bone contact")
	_check(fx.marks[2].power == BattleUnit.KNIGHT_CONTACT.Power.FINISH and fx.marks.back().power == BattleUnit.KNIGHT_CONTACT.Power.NORMAL, "Power stays local")
	fx._process(0.50)
	_check(fx.marks.is_empty() and not fx.is_processing() and not fx._light.enabled, "No residue")
	session.return_to_hub()
	for i in 30:
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == HUB: break
	_check(is_instance_valid(current_scene) and current_scene.scene_file_path == HUB, "Return to F6")
	await root.get_node("SoundDirector").release_for_exit()
	print("KNIGHT_VFX: ",checks-failures,"/",checks)
	quit(0 if failures == 0 else 4)
