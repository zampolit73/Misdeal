extends SceneTree
## Isolated QA only. Direct deterministic boundary fixture + natural battles.
const HUB := "res://scenes/dev/qa_hub.tscn"
const PRESETS := "res://scripts/battle/planning/battle_plan_presets.gd"
const PILOTS := ["last_battery", "weavers_yard"]
var checks := 0
var failures := 0
var results: Array[Dictionary] = []
var session: Node
var entries := {}
var state: Node
var save: GDScript

func _initialize() -> void:
	_run.call_deferred()

func _frame() -> void:
	await process_frame
	if DisplayServer.get_name() == "headless":
		RenderingServer.frame_post_draw.emit()

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("DIVERSITY10: " + message)

func _wait_scene(path: String) -> Node:
	for frame in range(180):
		await _frame()
		if is_instance_valid(current_scene) and current_scene.scene_file_path == path:
			await _frame()
			return current_scene
	return null

func _open(pilot: String, formation: int, roles: Array) -> Control:
	var entry: Dictionary = entries[pilot].duplicate(true)
	entry.variant = formation
	seed(713)
	var ok: bool = session.launch_entry(entry, {"roles":roles, "gold":200, "upgrades":false, "recruitment":true})
	_check(ok, "launch " + pilot)
	if not ok:
		return null
	var b := await _wait_scene(entry.scene) as Control
	_check(is_instance_valid(b) and is_instance_valid(b.diversity_hazard), "real Battle mounted " + pilot)
	if not is_instance_valid(b):
		return null
	_check(b.enemy_formation_variant == formation and b.units.size() == roles.size() + 3, "roster / formation")
	_check(b.isolated_encounter_review and not state.has_active_card() and save.shared.path.is_empty(), "no campaign card / isolated profile")
	_check(is_instance_valid(b.combat_plan_controller) and b.combat_plan_controller.editable(), "real planner ready")
	return b

func _back() -> void:
	session.return_to_hub()
	var hub := await _wait_scene(HUB)
	_check(is_instance_valid(hub), "back to hub")

func _boundary(pilot: String) -> void:
	var b := await _open(pilot, 0, ["knight","ranger"])
	if b == null:
		return
	var h: Node2D = b.diversity_hazard
	var heroes: Array[BattleUnit] = []
	for u: BattleUnit in b.units:
		if u.team == 0:
			heroes.append(u)
	var hit := heroes[0]
	var miss := heroes[1]
	var center: Vector2 = h.bounds.get_center()
	hit.position = center
	miss.position = center + Vector2(0,65)
	for u in heroes:
		u.combat_started = true
	# Deterministic controlled controller-only fixture, no natural result reported.
	h.start()
	h.advance(h.INITIAL_DELAY)
	_check(h.phase == h.WARN and h.warnings == 1 and h.resolves == 0, "warning before resolve")
	# Lock target geometry; put one hero inside and the other outside.
	hit.position = h.locked_point
	miss.position = h.locked_point + Vector2(0, 65)
	_check(h.contains(hit.position) and not h.contains(miss.position), "inside/outside predicate")
	var hp := hit.hp
	var other_hp := miss.hp
	hit.wave_move_speed_multiplier = 0.8
	h.advance(h.WARNING_SECONDS - 0.01)
	_check(h.resolves == 0 and is_equal_approx(hit.hp, hp) and is_equal_approx(hit.wave_move_speed_multiplier, 0.8), "no early damage/slow")
	h.advance(0.02)
	_check(h.resolves == 1 and h.hits == 1 and is_equal_approx(miss.hp, other_hp), "exactly one hit no friendly fire/other hero hit")
	if pilot == "last_battery":
		_check(hit.hp < hp and is_equal_approx(hit.wave_move_speed_multiplier,0.8), "ballista damage through BattleUnit")
	else:
		_check(is_equal_approx(hit.hp,hp) and is_equal_approx(hit.wave_move_speed_multiplier,0.8*h.NET_FACTOR), "net slows without damage")
		h.advance(h.NET_SECONDS + 0.01)
		_check(h.slowed.is_empty() and is_equal_approx(hit.wave_move_speed_multiplier,0.8), "net expiry restores prior speed")
	h.stop()
	h.start()
	h.advance(h.INITIAL_DELAY)
	h.source.alive = false # deterministic cancellation test; not a natural death.
	var before: int = h.resolves
	h.advance(h.WARNING_SECONDS + 0.1)
	_check(not h.running and h.resolves == before and h.cancellations == 1 and h.slowed.is_empty(), "dead source cancels locked warning")
	h.source.alive = true
	for u in heroes:
		u.combat_started = false
	await _back()

func _natural(pilot: String, formation: int, roles: Array, plan: String) -> void:
	var b := await _open(pilot, formation, roles)
	if b == null:
		return
	var h: Node2D = b.diversity_hazard
	var controller: Node = b.combat_plan_controller
	(load(PRESETS) as Script).apply(controller.plans, plan)
	controller.start_planned_battle()
	for frame in range(60 * 100):
		await _frame()
		if b.battle_finished:
			break
	_check(b.battle_finished, "natural battle completes " + pilot + " " + str(roles))
	_check(not h.running and h.slowed.is_empty(), "terminal hazard cleanup")
	_check(h.resolves <= h.warnings and h.hits >= 0, "counter invariants")
	_check(not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(), "no campaign reward/save")
	var row := {"pilot":pilot,"formation":formation,"party":roles,"plan":plan,"finished":b.battle_finished,
		"win":state.last_battle_won,"warnings":h.warnings,"resolves":h.resolves,"hits":h.hits,
		"cancellations":h.cancellations,"restores":h.restores,"seconds":b.combat_elapsed}
	results.append(row)
	print("DIVERSITY10_CASE " + JSON.stringify(row))
	await _back()

func _run() -> void:
	state = root.get_node("RunState")
	save = load("res://scripts/core/run_save_service.gd")
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session = hub.session
	for row: Dictionary in hub.get_entries():
		if str(row.id).begins_with("diversity10:"):
			entries[str(row.id).get_slice(":",1)] = row
	_check(entries.size() == 2, "two labelled F6 routes")
	if entries.size() != 2:
		quit(1)
		return
	for pilot: String in PILOTS:
		await _boundary(pilot)
		for formation in [0,1]:
			await _natural(pilot, formation, ["ranger"], "assault")
			await _natural(pilot, formation, ["knight","mage"], "hunt")
			await _natural(pilot, formation, ["knight","ranger","mage"], "assault")
		var own := results.filter(func(r: Dictionary) -> bool: return r.pilot == pilot)
		_check(own.any(func(r: Dictionary) -> bool: return r.resolves > 0), "at least one naturally resolved warning " + pilot)
	print("DIVERSITY10_RESULT " + JSON.stringify({"checks":checks,"failures":failures,"cases":results.size()}))
	quit(0 if failures == 0 else 1)
