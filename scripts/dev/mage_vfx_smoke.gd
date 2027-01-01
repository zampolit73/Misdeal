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
	var fx := mage.mage_fx
	_check(is_instance_valid(fx), "New spell enabled by default")
	var key := InputEventKey.new()
	key.keycode = KEY_V
	key.pressed = true
	battle._unhandled_key_input(key)
	if not is_instance_valid(fx):
		push_error("Missing Mage layer")
		quit(3)
		return
	_check(mage.mage_fx == fx and fx.visible, "V cannot disable the accepted spell")
	_check(guard.mage_fx == null, "No enemy override")
	mage.start_combat()
	mage.target = guard
	mage.attack_cooldown = 0.115
	mage._readability_windup(guard)
	_check(fx.cast.get("charge", 0.0) > 0.0 and fx.cast.flight == 0.0, "Charge")
	mage.attack_cooldown = 0.04
	mage._readability_windup(guard)
	_check(fx.cast.get("flight", 0.0) > 0.0, "Release")
	mage._readability_windup(null)
	mage.target = null
	mage._process(0.0)
	_check(fx.cast.is_empty() and fx.marks.is_empty(), "Lost target")
	mage.target = guard
	mage.attack_cooldown = 0.04
	mage._readability_windup(guard)
	mage._play_hit_feedback()
	_check(fx.cast.is_empty(), "Interrupted")
	var other: BattleUnit = battle.units[2]
	var hp := guard.hp
	var second_hp := other.hp
	other.position = guard.position + Vector2(40, 0)
	var ratio := guard.damage_taken_multiplier
	guard.damage_taken_multiplier = 0.0
	mage._attack_target()
	_check(guard.hp == hp and other.hp < second_hp, "Only the neighbour loses HP")
	_check(fx.marks.size() == 1 and not fx.marks[0].primary and fx._recipient(fx.marks[0]) == other, "No false primary impact")
	guard.damage_taken_multiplier = ratio
	fx._process(0.5)
	mage._attack_target()
	_check(guard.hp < hp and fx.marks.size() == 2 and fx.marks.front().primary, "Primary at contact")
	_check(not fx.marks.back().primary and fx._recipient(fx.marks.back()) == other, "One smaller echo")
	_check(mage._ranged_fx.marks.is_empty(), "Original effect suppressed")
	fx._process(0.31)
	_check(fx.marks.size() == 1 and fx._recipient(fx.marks[0]) == guard, "Secondary fades first")
	fx._process(0.20)
	_check(fx.marks.is_empty() and not fx.is_processing(), "No residue")
	other.position = guard.position + Vector2(200, 0)
	mage._attack_target()
	_check(fx.marks.size() == 1, "Out of reach")
	fx._process(0.50)
	mage._attack_target()
	_check(fx.marks.size() == 1 and fx.marks.front().primary, "Next cast uses the same spell layer")
	_check(mage._ranged_fx.marks.is_empty(), "Original effect remains suppressed")
	session.return_to_hub()
	for i in 30:
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == HUB: break
	_check(is_instance_valid(current_scene) and current_scene.scene_file_path == HUB, "Return to F6")
	_check(not is_instance_valid(fx), "Spell layer leaves with its battle")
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
	_check(mage.visual_role == "mage" and mage.mage_fx == null, "No spell override on Graveyard Ambush")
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
	print("MAGE_VFX: ",checks-failures,"/",checks)
	if failures == 0: print("MAGE_VFX_PASS")
	quit(0 if failures == 0 else 4)
