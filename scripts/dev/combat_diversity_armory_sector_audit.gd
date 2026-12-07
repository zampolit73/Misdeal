extends SceneTree
## Actual F6/planner battles, same actors and opening policies in A and B.
const HUB := "res://scenes/dev/qa_hub.tscn"
const PRESETS := preload("res://scripts/battle/planning/battle_plan_presets.gd")
const PARTIES := [["knight"], ["ranger"], ["mage"], ["knight","mage"], ["knight","ranger","mage"], ["ranger","knight","mage","jack"]]
const CASE_SEED := 713
var state: Node
var session: Node
var save: GDScript
var entries: Dictionary = {}
var checks := 0
var failures := 0
var rows: Array[Dictionary] = []

func _initialize() -> void:
	_run.call_deferred()

func _frame() -> void:
	await process_frame
	if DisplayServer.get_name() == "headless":
		RenderingServer.frame_post_draw.emit()

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("DIVERSITY28: "+description)

func _wait_scene(path: String) -> Node:
	for frame in range(180):
		await _frame()
		if is_instance_valid(current_scene) and current_scene.scene_file_path == path:
			await _frame()
			return current_scene
	return null

func _open(candidate: String, formation: int, party: Array) -> Control:
	var entry: Dictionary = entries[candidate].duplicate(true)
	entry.variant = formation
	seed(CASE_SEED)
	var roles := party.filter(func(role: String) -> bool: return role != "jack")
	var launched: bool = session.launch_entry(entry, {"roles":roles,"gold":200,"upgrades":false,"recruitment":true})
	_check(launched, "launch actual F6 "+candidate)
	if not launched:
		return null
	# Real Ranger pet event state, isolated before actual Battle._ready.
	if "jack" in party:
		state.set_event_outcome("jack","recruited")
	var battle := await _wait_scene(entry.scene) as Control
	_check(is_instance_valid(battle) and is_instance_valid(battle.armory_hazard), "mounted actual battle")
	if not is_instance_valid(battle):
		return null
	_check(battle.enemy_formation_variant == formation and battle.units.size() == party.size()+3 and state.has_jack_companion() == ("jack" in party), "roster / enemy formation including Jack")
	_check(battle.sweeping == (candidate != "a") and battle.narrow_sweep == (candidate == "c") and battle.armory_hazard.narrow_sweep == battle.narrow_sweep and battle.armory_hazard.enabled == battle.sweeping, "A/B behaviour isolated")
	_check(battle.isolated_encounter_review and not state.has_active_card() and save.shared.path.is_empty() and battle.combat_plan_controller.editable(), "isolated planner")
	return battle

func _back() -> void:
	session.return_to_hub()
	_check(is_instance_valid(await _wait_scene(HUB)), "back to hub")

func _boundary() -> void:
	var battle := await _open("b",0,["knight","mage"])
	if battle == null:
		return
	var h: Node2D = battle.armory_hazard
	var heroes: Array[BattleUnit] = []
	var other_enemy: BattleUnit
	for actor: BattleUnit in battle.units:
		if actor.team == 0:
			heroes.append(actor)
		elif actor != h.source:
			other_enemy = actor
	var hit := heroes[0]
	var miss := heroes[1]
	var center: Vector2 = h.bounds.get_center()
	h.source.position = center
	hit.position = center + Vector2(-80,0)
	miss.position = center + Vector2(95,0)
	other_enemy.position = center + Vector2(-70,40)
	h.source.combat_started = true
	hit.combat_started = true
	miss.combat_started = true
	other_enemy.combat_started = true
	h.source.damage_taken_multiplier = 0.8
	var hp := hit.hp
	var miss_hp := miss.hp
	var ally_hp := other_enemy.hp
	h.start()
	h.advance(1.0/60)
	_check(h.phase == h.WARN and h.warnings == 1 and h.resolves == 0 and h.held and not h.source.combat_started, "warning anchors and stops normal attacks")
	_check(h.locked_origin == center and h.contains(hit.position) and not h.contains(miss.position)
		and not h.contains(center+Vector2(-200,0)) and not h.contains(center+Vector2(-100,-200)), "actual clipped sector forward, rear/range/floor excluded")
	h.advance(h.WARNING_SECONDS-0.01)
	_check(h.resolves == 0 and is_equal_approx(hit.hp,hp) and is_equal_approx(h.source.damage_taken_multiplier,0.8), "no early hit or vulnerability")
	# Swap actual occupants before impact: direction does not follow the
	# originally warned hero and resolves only against current occupants.
	hit.position = center + Vector2(80,0)
	miss.position = center + Vector2(-80,0)
	h.advance(0.02)
	_check(h.phase == h.RECOVER and h.resolves == 1 and h.hits == 1 and h.last_hits == 1, "one resolve / current occupants")
	_check(is_equal_approx(hit.hp,hp) and miss.hp < miss_hp and is_equal_approx(other_enemy.hp,ally_hp)
		and is_equal_approx(h.damage_dealt,miss_hp-miss.hp), "actual HP loss; no rear hit or friendly fire")
	_check(is_equal_approx(h.source.damage_taken_multiplier,0.8*h.RECOVERY_VULNERABILITY) and not h.source.combat_started, "vulnerability only in recovery")
	var source_hp: float = h.source.hp
	h.source.take_damage(10.0,"knight",hit.position,hit)
	_check(is_equal_approx(source_hp-h.source.hp,10.0) and is_equal_approx(h.recovery_damage,10.0), "real damage pipeline applies recovery factor")
	# Leave trigger range before recovery ends; no extra resolve.
	hit.position = center+Vector2(220,0)
	miss.position = center+Vector2(-220,0)
	h.advance(h.RECOVERY_SECONDS)
	_check(h.phase == h.WAIT and h.source.combat_started and not h.held
		and is_equal_approx(h.source.damage_taken_multiplier,0.8) and h.resolves == 1, "exact restoration, no extra resolve")
	# Second controlled sweep: both heroes genuinely occupy the sector.
	hit.position = center+Vector2(-80,-20)
	miss.position = center+Vector2(-80,20)
	h.advance(1.0/60)
	_check(h.phase == h.WARN and h.warnings == 2, "second windup")
	var second_hit_hp := hit.hp
	var second_miss_hp := miss.hp
	h.advance(h.WARNING_SECONDS+0.01)
	_check(h.last_hits == 2 and h.hits == 3 and h.resolves == 2 and hit.hp < second_hit_hp and miss.hp < second_miss_hp, "both current occupants hit exactly once")
	hit.position = center+Vector2(220,0)
	miss.position = center+Vector2(-220,0)
	h.advance(h.RECOVERY_SECONDS)
	# Cancellation on actual death during third wind-up.
	hit.position = center+Vector2(-80,0)
	h.advance(1.0/60)
	_check(h.phase == h.WARN and h.warnings == 3, "third windup")
	h.source.take_damage(10000.0,"knight",hit.position,hit)
	h.advance(h.WARNING_SECONDS+0.1)
	_check(not h.running and not h.held and h.resolves == 2 and h.cancellations == 1 and h.footprint.is_empty()
		and not h.source.alive and not h.source.combat_started and is_equal_approx(h.source.damage_taken_multiplier,0.8), "real source death cancels, cleans, never resurrects")
	for actor in heroes:
		actor.combat_started = false
	other_enemy.combat_started = false
	await _back()

func _opening(battle: Control, policy: String) -> void:
	var controller: Node = battle.combat_plan_controller
	PRESETS.apply(controller.plans,"assault")
	for actor: BattleUnit in battle.units:
		if actor.team != 0 or actor.visual_role == "jack":
			continue
		var desired := Vector2.ZERO
		if policy == "packed":
			match actor.visual_role:
				"knight": desired = Vector2(505,365)
				"ranger": desired = Vector2(455,330)
				_: desired = Vector2(455,405)
		else:
			match actor.visual_role:
				"knight": desired = Vector2(505,365)
				"ranger": desired = Vector2(245,330)
				_: desired = Vector2(180,405)
			# Early screen then rejoin. Uses actual editable staged orders,
			# not a simulated dodge or controller moving units after Start.
			if actor.visual_role != "knight" and policy == "screened":
				controller.plans[actor.visual_role].orders.assign([PRESETS.step("defense","nearest","time",4),PRESETS.step("assault")])
		actor.position = actor._clamp_to_placement_regions(desired)
		_check(actor.placement_enabled and actor.position == desired, "legal deliberate deployment "+actor.visual_role)

func _snapshot(battle: Control) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for actor: BattleUnit in battle.units:
		result.append({"team":actor.team,"role":actor.visual_role,"hp":actor.hp,"max_hp":actor.max_hp,
			"damage":actor.damage,"interval":actor.attack_interval,"attack_range":actor.attack_range,
			"speed":actor.move_speed,"position":[actor.position.x,actor.position.y]})
	return result

func _natural(candidate: String, formation: int, party: Array, policy: String) -> Dictionary:
	var battle := await _open(candidate,formation,party)
	if battle == null:
		return {}
	_opening(battle,policy)
	var h: Node2D = battle.armory_hazard
	var starting := _snapshot(battle)
	var prior: float = h.source.damage_taken_multiplier
	var held_observed := true
	var multi_swings := 0
	var previous_resolves := 0
	battle.combat_plan_controller.start_planned_battle()
	for frame in range(60*100):
		await _frame()
		if h.resolves > previous_resolves:
			multi_swings += 1 if h.last_hits > 1 else 0
			previous_resolves = h.resolves
		if h.held and h.source.alive:
			held_observed = held_observed and h.source.position.is_equal_approx(h.locked_origin) and not h.source.combat_started
		if battle.battle_finished:
			break
	_check(battle.battle_finished, "natural battle finished")
	_check(held_observed and not h.running and not h.held and h.footprint.is_empty()
		and is_equal_approx(h.source.damage_taken_multiplier,prior), "natural anchor and cleanup")
	_check(h.resolves <= h.warnings and h.hits >= 0 and (candidate == "a" or h.normal_hits == 0), "no normal damage added to sweep")
	_check(not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(), "no campaign reward/save/progress")
	var hp_losses := {}
	var hp_loss := 0.0
	for i in range(battle.units.size()):
		var actor: BattleUnit = battle.units[i]
		if actor.team == 0:
			var loss: float = starting[i].hp - actor.hp
			if actor.visual_role != "jack":
				hp_loss += loss
			hp_losses[actor.visual_role] = loss
	var row := {"candidate":candidate,"formation":formation,"party":party,"policy":policy,"seed":CASE_SEED,
		"start":starting,"win":state.last_battle_won,"seconds":battle.combat_elapsed,"hp_loss":hp_loss,
		"hero_loss":hp_losses,"warnings":h.warnings,"resolves":h.resolves,"hits":h.hits,"multi_swings":multi_swings,
		"source_normal_hits":h.normal_hits,"source_normal_damage":h.normal_damage,"sweep_damage":h.damage_dealt,
		"sweep_hits_by_role":h.sweep_hits_by_role.duplicate(),"sweep_damage_by_role":h.sweep_damage_by_role.duplicate(),
		"recovery_damage":h.recovery_damage,"cancellations":h.cancellations}
	rows.append(row)
	print("DIVERSITY28_CASE "+JSON.stringify(row))
	await _back()
	return row

func _narrow_boundary() -> void:
	# Same positions, damage and timings; only the polygon angle changes.
	for candidate in ["b","c"]:
		var battle := await _open(candidate,0,["knight","mage"])
		if battle == null:
			return
		var h: Node2D = battle.armory_hazard
		var heroes: Array[BattleUnit] = []
		for actor: BattleUnit in battle.units:
			actor.combat_started = true
			if actor.team == 0:
				heroes.append(actor)
		var center: Vector2 = h.bounds.get_center()
		h.source.position = center
		heroes[0].position = center + Vector2(-65,0)
		heroes[1].position = center + Vector2(-100,0).rotated(deg_to_rad(45.0))
		var hp0 := heroes[0].hp
		var hp1 := heroes[1].hp
		h.start()
		h.advance(0.01)
		_check(h.phase == h.WARN and h.contains(heroes[0].position) and h.contains(heroes[1].position) == (candidate == "b"),"same locked direction, 45 degree point only in original sector")
		h.advance(h.WARNING_SECONDS-0.01)
		_check(heroes[0].hp == hp0 and heroes[1].hp == hp1,"no early damage")
		h.advance(0.02)
		_check(h.phase == h.RECOVER and heroes[0].hp < hp0 and (heroes[1].hp < hp1) == (candidate == "b"),"real current occupant loss matches rendered polygon")
		_check(h.last_hits == (2 if candidate == "b" else 1) and is_equal_approx(h.damage_dealt,hp0-heroes[0].hp+hp1-heroes[1].hp),"exact one damage per occupant")
		h.stop()
		_check(not h.held and h.footprint.is_empty() and h.source.combat_started,"cleanup restores native source")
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
		if str(row.id).begins_with("diversity12:armory_") or row.id == "diversity28:armory_c":
			entries[str(row.id).right(1)] = row
	_check(entries.size() == 3, "three F6 variants")
	if entries.size() != 3:
		quit(1)
		return
	await _boundary()
	await _narrow_boundary()
	var pairs := 0
	for party: Array in PARTIES:
		for formation in [0,1]:
			for policy in ["packed","screened","spread_assault"]:
				var a := await _natural("a",formation,party,policy)
				var b := await _natural("b",formation,party,policy)
				var c := await _natural("c",formation,party,policy)
				if a.is_empty() or b.is_empty() or c.is_empty():
					continue
				_check(a.start == b.start and a.start == c.start, "matched roster, HP, stats and position")
				_check(a.warnings == 0 and a.resolves == 0 and a.hits == 0 and a.sweep_damage == 0.0, "baseline cannot sweep")
				pairs += 1
	_check(pairs == 36 and rows.size() == 108, "36 matched triples")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.hits > 0 and r.sweep_damage > 0.0), "natural sweep deals actual damage")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.recovery_damage > 0.0), "natural recovery takes actual damage")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.multi_swings > 0 and r.sweep_hits_by_role.has("jack") and r.sweep_hits_by_role.has("knight")), "natural multi-occupant sweep hits actual pet and hero")
	var totals := {}
	for row: Dictionary in rows:
		var key: String = row.candidate + ":" + row.policy
		var summary: Dictionary = totals.get(key, {"wins":0,"hp_loss":0.0,"warnings":0,"resolves":0,"hits":0,"multi_swings":0,"sweep_damage":0.0,"recovery_damage":0.0})
		summary.wins += int(row.win)
		for field in ["hp_loss","warnings","resolves","hits","multi_swings","sweep_damage","recovery_damage"]:
			summary[field] += row[field]
		totals[key] = summary
	print("DIVERSITY28_SUMMARY "+JSON.stringify(totals))
	print("DIVERSITY28_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"cases":rows.size(),"triples":pairs}))
	quit(0 if failures == 0 else 1)
