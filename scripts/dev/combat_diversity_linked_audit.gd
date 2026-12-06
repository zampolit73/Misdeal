extends SceneTree
## Actual A/B battles, same builds/formation/seed/plan, isolated QA only.
const HUB := "res://scenes/dev/qa_hub.tscn"
const PRESETS := "res://scripts/battle/planning/battle_plan_presets.gd"
const FIXTURES := "res://docs/qa/act2_pressure_2026-12-02/inherited_profiles.json"
const BUILD_ARRAYS := ["hero_upgrade_ids", "artifact_ids", "rescue_scar_roles"]
const BUILD_VALUES := ["party_hp_bonus", "party_damage_bonus", "last_deal_hp_penalty",
	"event_outcomes", "wizard_debt_active", "wizard_mark_danger_active", "starting_style",
	"oath_rank", "hero_fates"]
const PROFILES := ["bare_duo", "inherited_solo", "inherited_wounded_trio", "inherited_mid_trio"]
const CASE_SEED := 713
var checks := 0
var failures := 0
var cases: Array[Dictionary] = []
var state: Node
var session: Node
var save: GDScript
var presets: GDScript
var entries := {}
var recorded: Dictionary
var audit_prefix := "DIVERSITY11"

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
		push_error(audit_prefix+": " + message)

func _wait_scene(path: String) -> Node:
	for frame in range(180):
		await _frame()
		if is_instance_valid(current_scene) and current_scene.scene_file_path == path:
			await _frame()
			return current_scene
	return null

func _roles(profile: String) -> Array:
	if profile == "bare_duo":
		return ["knight", "mage"]
	return recorded.solo.act1_victory.party if profile == "inherited_solo" else recorded.trio.act1_victory.party

func _restore_profile(profile: String) -> void:
	if profile == "bare_duo":
		return
	var record: Dictionary = recorded.solo if profile == "inherited_solo" else recorded.trio
	var source: Dictionary = record.act1_victory
	for key: String in BUILD_ARRAYS:
		var dest: Array = state.get(key)
		dest.assign(source.build[key])
	for key: String in BUILD_VALUES:
		var value: Variant = source.build[key]
		if key in ["party_hp_bonus", "party_damage_bonus", "last_deal_hp_penalty"]:
			value = float(value)
		if key == "oath_rank":
			value = int(value)
		state.set(key, value.duplicate(true) if value is Dictionary else value)
	# Actual recorded entry wounds or current position-VI HP, same build fields.
	state.hero_current_hp = (record.mid_hp if profile == "inherited_mid_trio" else source.hp).duplicate(true)
	state.clamp_party_health()

func _open(candidate: String, formation: int, profile: String) -> Control:
	var entry: Dictionary = entries[candidate].duplicate(true)
	entry.variant = formation
	seed(CASE_SEED)
	var roles := _roles(profile)
	var ok: bool = session.launch_entry(entry, {"roles":roles,"gold":200,"upgrades":false,"recruitment":true})
	_check(ok, "launch " + candidate)
	if not ok:
		return null
	# SceneTree mounts the incoming scene at end of frame. Restore before
	# Battle._ready spawns real units; assert the exact resulting starting HP.
	_restore_profile(profile)
	var b := await _wait_scene(entry.scene) as Control
	_check(is_instance_valid(b) and is_instance_valid(b.diversity_hazard), "mounted actual battle")
	if not is_instance_valid(b):
		return null
	_check(b.enemy_formation_variant == formation % 2 and b.protected_deployment == (formation >= 2)
		and b.units.size() == roles.size()+3+(1 if state.has_jack_companion() else 0), "formation / roster including inherited Jack")
	_check(b.linked_net == (candidate != "A") and b.staged_net == (candidate == "C"), "variant isolation")
	_check(b.isolated_encounter_review and not state.has_active_card() and save.shared.path.is_empty(), "QA profile only")
	for actor: BattleUnit in b.units:
		if actor.team == 0 and actor.visual_role != "jack":
			_check(is_equal_approx(actor.hp, state.get_hero_current_hp(actor.visual_role)), "inherited start HP")
	return b

func _back() -> void:
	session.return_to_hub()
	_check(is_instance_valid(await _wait_scene(HUB)), "back to hub")

func _heroes(b: Control) -> Dictionary:
	var result := {}
	for actor: BattleUnit in b.units:
		if actor.team == 0:
			result[actor.visual_role] = {"hp":actor.hp, "max_hp":actor.max_hp,
				"damage":actor.damage, "interval":actor.attack_interval,
				"speed":actor.move_speed,"start":[actor.position.x,actor.position.y]}
	return result

func _enemies(b: Control) -> Array:
	var result: Array = []
	for actor: BattleUnit in b.units:
		if actor.team == 1:
			result.append({"role":actor.visual_role,"hp":actor.hp,"damage":actor.damage,
				"interval":actor.attack_interval,"speed":actor.move_speed,"start":[actor.position.x,actor.position.y]})
	return result

func _boundary() -> void:
	var b := await _open("B", 0, "bare_duo")
	if b == null:
		return
	var h: Node2D = b.diversity_hazard
	var heroes: Array[BattleUnit] = []
	for actor: BattleUnit in b.units:
		if actor.team == 0:
			heroes.append(actor)
	var hit := heroes[0]
	var miss := heroes[1]
	var center: Vector2 = h.bounds.get_center()
	hit.position = center
	miss.position = center + Vector2(0,65)
	h.cleaver.position = center + Vector2(60,0)
	h.cleaver.target = miss
	h.cleaver.combat_started = true
	h.cleaver.wave_move_speed_multiplier = 0.84
	hit.combat_started = true
	miss.combat_started = true
	hit.wave_move_speed_multiplier = 0.8
	h.start()
	h.advance(h.INITIAL_DELAY)
	_check(h.phase == h.WARN and not h.followup_active and h.followup_starts == 0, "warning causes no early link")
	hit.position = h.locked_point
	miss.position = h.locked_point + Vector2(0,65)
	h.cleaver.position = hit.position + Vector2(60,0)
	var hp := hit.hp
	var before_damage: float = h.cleaver.damage
	h.advance(h.WARNING_SECONDS+0.01)
	_check(h.followup_active and h.followup_target == hit and h.cleaver.target == hit and h.followup_redirects == 1, "caught hero redirects only cleaver")
	_check(is_equal_approx(hit.hp,hp) and is_equal_approx(h.cleaver.damage,before_damage), "no auto hit / no bonus damage")
	_check(is_equal_approx(hit.wave_move_speed_multiplier,.8*h.NET_FACTOR) and is_equal_approx(h.cleaver.wave_move_speed_multiplier,.84*h.FOLLOWUP_MOVE_FACTOR), "modifiers apply only during catch")
	# Controlled existing in-range attack (not natural battle); real damage path
	# and passive signal capture, including HP delta, must agree.
	_check(h.cleaver.position.distance_to(hit.position) <= h.cleaver.attack_range+hit.body_radius, "controlled real attack is in range")
	h.cleaver._attack_target()
	_check(h.linked_cleaver_hits == 1 and h.caught_cleaver_hits == 1 and is_equal_approx(h.linked_cleaver_damage,hp-hit.hp) and hit.hp < hp, "actual normal hit counted once")
	h.source.alive = false
	h.advance(0.01)
	_check(not h.running and not h.followup_active and h.slowed.is_empty(), "source death clears active link")
	_check(is_equal_approx(hit.wave_move_speed_multiplier,.8) and is_equal_approx(h.cleaver.wave_move_speed_multiplier,.84) and h.cleaver.target == null, "restore exact speed and clear forced target")
	# Second controlled throw: nobody remains in the warned geometry.
	h.source.alive = true
	h.start()
	h.advance(h.INITIAL_DELAY)
	for actor: BattleUnit in heroes:
		actor.position = h.locked_point + Vector2(-100,-60 if actor == hit else 60)
	h.advance(h.WARNING_SECONDS+0.01)
	_check(h.last_hits == 0 and not h.followup_active and h.followup_starts == 1, "miss never links")
	h.stop()
	h.cleaver.combat_started = false
	for actor: BattleUnit in heroes:
		actor.combat_started = false
	await _back()

func _natural(candidate: String, formation: int, profile: String, plan: String) -> Dictionary:
	var b := await _open(candidate, formation, profile)
	if b == null:
		return {}
	var h: Node2D = b.diversity_hazard
	var controller: Node = b.combat_plan_controller
	presets.apply(controller.plans, "assault")
	_extra_plan(b,plan)
	var initial := _heroes(b)
	var enemy_initial := _enemies(b)
	if plan == "focus_net":
		var source: BattleUnit = h.source
		var slot: int = controller.first_wave_enemies.find(source)
		_check(slot >= 0, "explicit focus source in real planner")
		for role in controller.plans:
			var order: Dictionary = controller.plans[role].orders[0]
			order.target = weakref(source)
			order.spawn_slot = slot
	var starting_gold: int = state.gold
	var initial_cleaver_speed: float = h.cleaver.wave_move_speed_multiplier
	var caught_seconds := 0.0
	var linked_seconds := 0.0
	var final_hp := {}
	_begin_observation(b)
	controller.start_planned_battle()
	for frame in range(60 * 90):
		await _frame()
		if b.battle_finished:
			break
		if not h.slowed.is_empty():
			caught_seconds += float(h.slowed.size())/60.0
		if h.followup_active:
			linked_seconds += 1.0/60.0
		_observe_frame(b)
	_check(b.battle_finished, "natural battle completed")
	_check(not h.running and not h.followup_active and h.slowed.is_empty() and h.followup_starts == h.followup_releases, "terminal cleanup")
	_check(is_equal_approx(h.cleaver.wave_move_speed_multiplier,initial_cleaver_speed), "cleaver speed restored")
	_check(h.linked_cleaver_hits <= h.caught_cleaver_hits and h.followup_redirects <= h.followup_starts, "telemetry invariants")
	_check(not state.has_active_card() and state.cards_resolved == 0 and state.gold == starting_gold and save.shared.path.is_empty(), "no campaign reward/save")
	var hp_loss := 0.0
	for actor: BattleUnit in b.units:
		if actor.team == 0:
			final_hp[actor.visual_role] = actor.hp
			if actor.visual_role != "jack":
				hp_loss += initial[actor.visual_role].hp-actor.hp
	var row := {"candidate":candidate,"profile":profile,"formation":formation,"plan":plan,"seed":CASE_SEED,
		"heroes":initial,"enemies":enemy_initial,"end_hp":final_hp,"hp_loss":hp_loss,
		"win":state.last_battle_won,"seconds":b.combat_elapsed,"warnings":h.warnings,"resolves":h.resolves,
		"caught":h.hits,"caught_seconds":caught_seconds,"followup_seconds":linked_seconds,
		"starts":h.followup_starts,"redirects":h.followup_redirects,"releases":h.followup_releases,
		"caught_cleaver_hits":h.caught_cleaver_hits,"caught_cleaver_damage":h.caught_cleaver_damage,
		"linked_cleaver_hits":h.linked_cleaver_hits,"linked_cleaver_damage":h.linked_cleaver_damage}
	row.merge(_extra_row(b,candidate))
	cases.append(row)
	print(audit_prefix+"_CASE " + JSON.stringify(row))
	await _back()
	return row

# Additional C observation hooks; default 1.1 matrix remains unchanged.
func _extra_plan(_battle: Control,_plan: String) -> void:
	pass

func _begin_observation(_battle: Control) -> void:
	pass

func _observe_frame(_battle: Control) -> void:
	pass

func _extra_row(_battle: Control,_candidate: String) -> Dictionary:
	return {}

func _run() -> void:
	state = root.get_node("RunState")
	save = load("res://scripts/core/run_save_service.gd")
	presets = load(PRESETS)
	recorded = JSON.parse_string(FileAccess.get_file_as_string(FIXTURES))
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session = hub.session
	for row: Dictionary in hub.get_entries():
		if row.id == "diversity10:weavers_yard":
			entries.A = row
		elif row.id == "diversity11:weavers_linked":
			entries.B = row
	_check(entries.size() == 2, "baseline and linked F6 routes")
	if entries.size() != 2:
		quit(1)
		return
	await _boundary()
	var pairs := 0
	for profile: String in PROFILES:
		for formation in [0,1,2,3]:
			for plan in ["assault","focus_net"]:
				var a := await _natural("A",formation,profile,plan)
				var b := await _natural("B",formation,profile,plan)
				if a.is_empty() or b.is_empty():
					continue
				_check(a.heroes == b.heroes and a.enemies == b.enemies, "matched starting actors, stats, HP and positions")
				_check(a.starts == 0 and a.redirects == 0 and a.linked_cleaver_hits == 0, "baseline cannot link")
				pairs += 1
	_check(pairs == 32, "all matched cases")
	print("DIVERSITY11_RESULT " + JSON.stringify({"checks":checks,"failures":failures,"cases":cases.size(),"pairs":pairs}))
	quit(0 if failures == 0 else 1)
