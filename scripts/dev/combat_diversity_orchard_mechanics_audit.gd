extends SceneTree
## Actual F6 battle and real tactical planner. Controlled boundary tests are
## never included in naturally observed combat telemetry.
const HUB := "res://scenes/dev/qa_hub.tscn"
const PRESETS := preload("res://scripts/battle/planning/battle_plan_presets.gd")
const PARTIES := [["knight"],["ranger"],["mage"],["knight","mage"],["ranger","mage"],["ranger","jack"],["knight","ranger","mage"],["ranger","knight","mage","jack"]]
const CASE_SEED := 713
var state: Node
var session: Node
var save: GDScript
var entries := {}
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
		push_error("DIVERSITY25: "+description)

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
	var ok: bool = session.launch_entry(entry, {"roles":roles,"gold":200,"upgrades":false,"recruitment":true})
	_check(ok,"actual F6 launch "+candidate)
	if not ok:
		return null
	if "jack" in party:
		state.set_event_outcome("jack","recruited")
	var b := await _wait_scene(entry.scene) as Control
	_check(is_instance_valid(b) and is_instance_valid(b.orchard_tactics),"actual Battle and tactics mounted")
	if not is_instance_valid(b):
		return null
	_check(b.enemy_formation_variant == formation and b.units.size() == party.size()+3 and state.has_jack_companion() == ("jack" in party),"party and formation")
	var left: BattleUnit = b.orchard_tactics.ambusher if formation == 0 else b.orchard_tactics.slinger
	var right: BattleUnit = b.orchard_tactics.slinger if formation == 0 else b.orchard_tactics.ambusher
	_check(left.position.x < 200.0 and right.position.x > 600.0 and b._get_placement_regions()[0].position.x >= 240.0,"actual opposing flanks, distinct safe deployment")
	_check(b.orchard_tactics.enabled == (candidate != "a") and b.orchard_tactics.reachable_focus == (candidate == "c") and is_instance_valid(b.orchard_tactics.slinger) and is_instance_valid(b.orchard_tactics.ambusher),"configured exact roles")
	_check(b.isolated_encounter_review and b.combat_plan_controller.editable() and not state.has_active_card() and save.shared.path.is_empty(),"isolated editable planner")
	return b

func _back() -> void:
	session.return_to_hub()
	_check(is_instance_valid(await _wait_scene(HUB)),"back to hub")

func _role(b: Control, role: String) -> BattleUnit:
	for actor: BattleUnit in b.units:
		if actor.visual_role == role:
			return actor
	return null

func _snapshot(b: Control) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for actor: BattleUnit in b.units:
		result.append({"team":actor.team,"role":actor.visual_role,"hp":actor.hp,"max_hp":actor.max_hp,
			"damage":actor.damage,"interval":actor.attack_interval,"range":actor.attack_range,"min_range":actor.minimum_range,
			"speed":actor.move_speed,"position":[actor.position.x,actor.position.y]})
	return result

func _boundary(candidate: String = "b") -> void:
	var b := await _open(candidate,0,["knight","mage","ranger"])
	if b == null:
		return
	var h: Node2D = b.orchard_tactics
	var knight := _role(b,"knight")
	var mage := _role(b,"mage")
	var ranger := _role(b,"ranger")
	var slinger: BattleUnit = h.slinger
	var ambusher: BattleUnit = h.ambusher
	for actor: BattleUnit in b.units:
		actor.combat_started = true
	knight.position = Vector2(340,355)
	ranger.position = Vector2(370,390)
	mage.position = Vector2(540,355)
	slinger.position = Vector2(720,355)
	ambusher.position = Vector2(600,355)
	slinger.target = knight
	ambusher.target = ranger
	h.start()
	h.advance(0.01)
	_check(h.phase == h.WARN and h.marked == mage and h.warnings == 1 and h.focuses == 0,"marks genuinely isolated hero only")
	_check(slinger.target == knight and ambusher.target == ranger,"warning changes no target or attacks yet")
	# Real position, not a made-up marker or invulnerability: close to ally.
	ranger.position = Vector2(450,355)
	h.advance(h.WARNING_SECONDS)
	_check(h.phase == h.WAIT and h.marked == null and h.focuses == 0 and h.cancellations == 1 and h.protected_cancels == 1,"rejoin cancels prior to focus")
	ranger.position = Vector2(370,390)
	h.advance(h.REST_SECONDS)
	_check(h.phase == h.WARN and h.marked == mage,"marked again after cooldown")
	h.advance(h.WARNING_SECONDS - 0.01)
	_check(h.focuses == 0 and slinger.target == knight,"no early redirect")
	var mage_hp := mage.hp
	var stats := _snapshot(b)
	h.advance(0.02)
	_check(h.phase == h.FOCUS and h.focuses == 1 and slinger.target == mage and ambusher.target == mage and h.redirects == 2,"actual pair target assignment")
	_check(_snapshot(b) == stats and is_equal_approx(mage.hp,mage_hp),"controller changes no HP/stats/position")
	# Both in real native attack range; invoke their actual ordinary attack
	# method for a controlled strike, not an artificially counted natural hit.
	_check(slinger.position.distance_to(mage.position) <= slinger.attack_range + mage.body_radius and ambusher.position.distance_to(mage.position) <= ambusher.attack_range + mage.body_radius,"controlled strike legal range")
	slinger._attack_target()
	ambusher._attack_target()
	_check(h.paired_focuses() == 1 and h.redirected_focus_hits.get("road_scout",0) == 1 and h.redirected_focus_hits.get("road_cutthroat",0) == 1 and h.focus_hits.get("road_scout",0) == 1 and h.focus_hits.get("road_cutthroat",0) == 1 and mage.hp < mage_hp,"real paired HP loss through ordinary attacks")
	_check(is_equal_approx(mage_hp-mage.hp,float(h.focus_damage.get("road_scout",0.0))+float(h.focus_damage.get("road_cutthroat",0.0))),"telemetry exact HP delta")
	# Knight intercepts ambusher but remains distant from marked Mage.
	knight.position = Vector2(655,435)
	h.advance(0.01)
	_check(h.phase == h.FOCUS and slinger.target == mage and ambusher.target == null and ambusher.target_refresh_cooldown == 0.0,"real Knight intercept returns to native AI")
	_check(ambusher._find_preferred_enemy() == knight,"native interception actually selects Knight")
	knight.position = Vector2(340,355)
	ranger.position = Vector2(450,355)
	h.advance(0.01)
	_check(h.phase == h.WAIT and h.releases == 1 and h.protected_cancels == 2 and h.marked == null and slinger.target == null,"active focus ends on rejoin and releases target")
	ranger.position = Vector2(370,390)
	h.advance(h.REST_SECONDS)
	_check(h.phase == h.WARN and h.warnings == 3,"new real warning")
	slinger.take_damage(10000.0,"knight",knight.position,knight)
	_check(not h.running and not slinger.alive and h.marked == null and h.cancellations == 2 and h.focuses == 1,"source death cancels synchronously")
	for actor: BattleUnit in b.units:
		actor.combat_started = false
	await _back()

func _opening(b: Control, policy: String) -> void:
	var controller: Node = b.combat_plan_controller
	PRESETS.apply(controller.plans,"assault")
	var heroes: Array[BattleUnit] = []
	for actor: BattleUnit in b.units:
		if actor.team == 0 and actor.visual_role != "jack":
			heroes.append(actor)
	for i in range(heroes.size()):
		var actor := heroes[i]
		var desired := Vector2(500.0-35.0*i,365.0+35.0*(i%2))
		if policy == "spread" and heroes.size() > 1:
			desired = Vector2(265.0,398.0) if i == heroes.size()-1 else Vector2(505.0-45.0*i,345.0+45.0*(i%2))
			if i == heroes.size()-1:
				controller.plans[actor.visual_role].orders.assign([PRESETS.step("defense","nearest","time",3),PRESETS.step("assault")])
		actor.position = actor._clamp_to_placement_regions(desired)
		_check(actor.placement_enabled and actor.position == desired,"legal actual opening "+actor.visual_role)

func _natural(candidate: String, formation: int, party: Array, policy: String) -> Dictionary:
	var b := await _open(candidate,formation,party)
	if b == null:
		return {}
	_opening(b,policy)
	var h: Node2D = b.orchard_tactics
	var start := _snapshot(b)
	b.combat_plan_controller.start_planned_battle()
	for frame in range(6000):
		await _frame()
		if b.battle_finished:
			break
	_check(b.battle_finished,"natural finish")
	_check(not h.running and h.marked == null and h.phase == h.WAIT and h.releases == h.focuses,"focus cleanup")
	_check(h.focuses <= h.warnings and h.paired_focuses() <= h.focuses,"telemetry invariants")
	_check(not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(),"no reward/save/progress")
	if party.filter(func(role: String) -> bool: return role != "jack").size() == 1 or candidate == "a":
		_check(h.warnings == 0 and h.focuses == 0 and h.focus_hits.is_empty(),"no solo or baseline mark")
	var loss := {}
	var total := 0.0
	for i in range(b.units.size()):
		var actor: BattleUnit = b.units[i]
		if actor.team == 0:
			var value: float = start[i].hp-actor.hp
			loss[actor.visual_role] = value
			if actor.visual_role != "jack":
				total += value
	var row := {"candidate":candidate,"formation":formation,"party":party,"policy":policy,"seed":CASE_SEED,
		"start":start,"win":state.last_battle_won,"seconds":b.combat_elapsed,"hp_loss":total,"hero_loss":loss,
		"warnings":h.warnings,"focuses":h.focuses,"cancellations":h.cancellations,"protected_cancels":h.protected_cancels,
		"releases":h.releases,"redirects":h.redirects,"paired_focuses":h.paired_focuses(),
		"focus_targets":h.focus_targets.duplicate(),"focus_hits":h.focus_hits.duplicate(),"redirected_focus_hits":h.redirected_focus_hits.duplicate(),"focus_damage":h.focus_damage.duplicate(),
		"ordinary_hits":h.ordinary_hits.duplicate(),"ordinary_damage":h.ordinary_damage.duplicate()}
	rows.append(row)
	print("DIVERSITY25_CASE "+JSON.stringify(row))
	await _back()
	return row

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
		if str(row.id).begins_with("diversity25:orchard_"):
			entries[str(row.id).right(1)] = row
	_check(entries.size() == 3,"three isolated routes")
	if entries.size() != 3:
		quit(1)
		return
	await _boundary()
	await _boundary("c")
	var pairs := 0
	for party: Array in PARTIES:
		for formation in [0,1]:
			for policy in ["packed","spread"]:
				var a := await _natural("a",formation,party,policy)
				var b := await _natural("b",formation,party,policy)
				var c := await _natural("c",formation,party,policy)
				if a.is_empty() or b.is_empty() or c.is_empty():
					continue
				_check(a.start == b.start and a.start == c.start,"matched initial stats and positions")
				if party.filter(func(role: String) -> bool: return role != "jack").size() == 1:
					_check(a.win == b.win and a.seconds == b.seconds and a.hero_loss == b.hero_loss and a.ordinary_damage == b.ordinary_damage and a.win == c.win and a.seconds == c.seconds and a.hero_loss == c.hero_loss and a.ordinary_damage == c.ordinary_damage,"solo and solo+Jack exact ordinary result")
				pairs += 1
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.redirects > 0),"natural actual target change")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and int(r.focus_hits.get("road_scout",0)) > 0),"natural marked slinger damage")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and int(r.focus_hits.get("road_cutthroat",0)) > 0),"natural marked ambusher damage")
	_check(pairs == 32 and rows.size() == 96,"32 matched triples")
	var totals := {}
	for r: Dictionary in rows:
		var summary: Dictionary = totals.get(r.candidate, {"wins":0,"hp_loss":0.0,"redirects":0,"redirected_hits":0,"paired":0,"warnings":0})
		summary.wins += int(r.win)
		summary.hp_loss += r.hp_loss
		summary.redirects += r.redirects
		for count in r.redirected_focus_hits.values():
			summary.redirected_hits += int(count)
		summary.paired += r.paired_focuses
		summary.warnings += r.warnings
		totals[r.candidate] = summary
	print("DIVERSITY25_SUMMARY "+JSON.stringify(totals))
	print("DIVERSITY25_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"cases":rows.size(),"triples":pairs}))
	quit(0 if failures == 0 else 1)
