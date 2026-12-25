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
		push_error("DIVERSITY27: "+description)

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
	_check(is_instance_valid(b) and is_instance_valid(b.kennels_tactics),"actual Battle and tactics mounted")
	if not is_instance_valid(b):
		return null
	_check(b.enemy_formation_variant == formation and b.units.size() == party.size()+3 and state.has_jack_companion() == ("jack" in party),"party and formation")
	var h: Node2D = b.kennels_tactics
	_check(h.hounds.size() == 2 and is_instance_valid(h.handler) and h.enabled == (candidate != "a") and h.individual_rest == (candidate == "c"),"two exact role stand-ins and handler")
	_check((h.hounds[0].position.y < h.hounds[1].position.y) == (formation == 0) and h.handler.position.x > h.hounds[0].position.x,"actual mirrored layout")
	_check(h.hounds.all(func(actor: BattleUnit) -> bool: return actor.show_enemy_name and actor.name_label.visible) and h.handler.name_label.visible,"explicit visible QA roles")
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
		result.append({"team":actor.team,"role":actor.visual_role,"name":actor.display_name,"hp":actor.hp,"max_hp":actor.max_hp,
			"damage":actor.damage,"interval":actor.attack_interval,"range":actor.attack_range,"min_range":actor.minimum_range,
			"speed":actor.move_speed,"position":[actor.position.x,actor.position.y]})
	return result

func _boundary() -> void:
	var b := await _open("b",0,["knight","ranger","mage","jack"])
	if b == null:
		return
	var h: Node2D = b.kennels_tactics
	var knight := _role(b,"knight")
	var mage := _role(b,"mage")
	var ranger := _role(b,"ranger")
	var jack := _role(b,"jack")
	var first: BattleUnit = h.hounds[0]
	var second: BattleUnit = h.hounds[1]
	for actor: BattleUnit in b.units:
		actor.combat_started = true
	first.position = Vector2(730,330)
	second.position = Vector2(770,410)
	h.handler.position = Vector2(960,370)
	knight.position = Vector2(570,330)
	mage.position = Vector2(430,330)
	ranger.position = Vector2(330,410)
	jack.position = Vector2(325,365)
	h.start()
	h.advance(0.01)
	_check(h.phase == h.WARN and h.marked == mage and h.source == first and not first.combat_started and second.combat_started,"isolated ranged preference, one held source")
	var locked: Vector2 = h.endpoint
	var hp := knight.hp
	var mage_hp := mage.hp
	h.advance(h.WARNING_SECONDS-0.01)
	_check(h.phase == h.WARN and first.position == h.origin and knight.hp == hp and h.launches == 0,"full warning before motion or hit")
	h.advance(0.02)
	_check(h.phase == h.LUNGE and h.endpoint == locked and first.position == h.origin,"fixed endpoint, no invisible movement")
	h.advance(0.05)
	_check(first.position.distance_to(h.origin) <= h.LUNGE_SPEED*0.05+0.01 and first.position != h.origin and knight.hp == hp,"actual bounded movement before contact")
	h.advance(1.0)
	_check(h.phase == h.RECOVER and h.contacts == 1 and h.intercepts == 1 and h.lunge_hits == 1 and knight.hp < hp and mage.hp == mage_hp,"swept first contact hits guard not marked mage")
	_check(is_equal_approx(h.lunge_damage,hp-knight.hp) and first.position.distance_to(knight.position) <= first.attack_range+knight.body_radius,"exact native strike loss and native reach")
	h.advance(0.2)
	_check(h.lunge_hits == 1 and h.ordinary_hits == 0 and not first.combat_started,"no second damage or native attack during recovery")
	h.advance(h.RECOVERY_SECONDS)
	_check(h.phase == h.WAIT and not h.held and first.combat_started and first.attack_cooldown >= first.attack_interval,"release with normal cooldown")
	# Second hound gets next opportunity. Its fixed horizontal lane is
	# cleared during the warning, so no damage at the old hero position.
	second.position = Vector2(730,330)
	second.hit_stop_time = 0.0
	first.position = Vector2(845,405)
	knight.position = Vector2(570,410)
	mage.position = Vector2(430,330)
	ranger.position = Vector2(330,410)
	jack.position = Vector2(325,410)
	h.advance(h.REST_SECONDS)
	_check(h.phase == h.WARN and h.source == second and h.marked == mage,"real alternation, second eligible hound")
	locked = h.endpoint
	mage.position = Vector2(430,410)
	h.advance(h.WARNING_SECONDS)
	_check(h.phase == h.LUNGE and h.endpoint == locked,"moving target does not drag trajectory")
	h.advance(2.0)
	_check(h.phase == h.RECOVER and h.misses == 1 and h.lunge_hits == 1 and second.position == locked,"empty lane miss and true endpoint")
	h.advance(h.RECOVERY_SECONDS)
	# Test Jack as the first real occupant. Not selected as marked target.
	first.position = Vector2(730,330)
	first.hit_stop_time = 0.0
	first.attack_animating = false
	mage.position = Vector2(430,330)
	knight.position = Vector2(570,410)
	jack.position = Vector2(590,330)
	h.advance(h.REST_SECONDS)
	_check(h.phase == h.WARN and h.source == first and h.marked == mage,"first hound returns, Jack not marked")
	var pet_hp := jack.hp
	h.advance(h.WARNING_SECONDS)
	h.advance(1.0)
	_check(h.contacts == 2 and h.intercepts == 2 and h.lunge_hits == 2 and jack.hp < pet_hp and mage.hp == mage_hp,"actual pet interception, no extra victim")
	h.advance(h.RECOVERY_SECONDS)
	# Kill the handler during a new warning, synchronously cancel the trace.
	second.position = Vector2(730,330)
	second.hit_stop_time = 0.0
	h.advance(h.REST_SECONDS)
	_check(h.phase == h.WARN and h.source == second,"next warning before handler death")
	h.handler.take_damage(10000.0,"knight",knight.position,knight)
	_check(not h.running and h.phase == h.WAIT and h.cancellations == 1 and h.source == null and second.combat_started and not h.held,"handler death clears and releases synchronously")
	for actor: BattleUnit in b.units:
		actor.combat_started = false
	await _back()

func _death_boundary() -> void:
	var b := await _open("b",0,["knight","ranger","mage"])
	if b == null:
		return
	var h: Node2D = b.kennels_tactics
	var knight := _role(b,"knight")
	var mage := _role(b,"mage")
	var ranger := _role(b,"ranger")
	var first: BattleUnit = h.hounds[0]
	var second: BattleUnit = h.hounds[1]
	for actor: BattleUnit in b.units:
		actor.combat_started = true
	first.position = Vector2(730,330)
	second.position = Vector2(765,410)
	h.handler.position = Vector2(960,370)
	knight.position = Vector2(570,330)
	mage.position = Vector2(430,330)
	ranger.position = Vector2(330,410)
	h.start()
	h.advance(0.01)
	_check(h.phase == h.WARN and h.source == first,"source death fixture warning")
	first.take_damage(10000.0,"knight",knight.position,knight)
	_check(h.running and not first.combat_started and h.phase == h.WAIT and h.paths[0].reason == "source_died" and not h.held and second.combat_started,"dead source never restored; surviving hound remains eligible")
	second.position = Vector2(730,330)
	h.advance(h.REST_SECONDS)
	_check(h.phase == h.WARN and h.source == second and h.marked == mage,"surviving hound marks real mage")
	mage.take_damage(10000.0,"bone_thrall",second.position,second)
	_check(h.running and h.phase == h.WAIT and h.paths[1].reason == "marked_died" and second.combat_started and not h.held,"marked death cancels before launch without retarget")
	knight.position = Vector2(480,330)
	ranger.position = Vector2(360,410)
	h.advance(h.REST_SECONDS)
	_check(h.phase == h.WARN and h.source == second,"surviving hound still warns after cancellation")
	h.advance(h.WARNING_SECONDS)
	h.advance(0.05)
	var before := knight.hp
	var stopped_at := second.position
	_check(h.phase == h.LUNGE and stopped_at != h.origin,"in-flight cancellation fixture")
	h.handler.take_damage(10000.0,"knight",knight.position,knight)
	h.advance(5.0)
	_check(not h.running and h.phase == h.WAIT and h.paths[2].reason == "handler_died" and h.interrupted == 1 and second.combat_started and not h.held and second.position == stopped_at and knight.hp == before,"handler death interrupts actual travel, no late contact, release")
	_check(h.launches == 1 and h.cancellations == 2 and h.lunge_hits == 0,"cancel counters reconcile")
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
		var desired := Vector2(500.0-35.0*i,350.0+35.0*(i%2))
		if policy == "spread" and heroes.size() > 1:
			desired = Vector2(265.0,398.0) if i == heroes.size()-1 else Vector2(505.0-45.0*i,345.0+45.0*(i%2))
			if i == heroes.size()-1:
				controller.plans[actor.visual_role].orders.assign([PRESETS.step("defense","nearest","time",3),PRESETS.step("assault")])
		if policy == "flank":
			var other: BattleUnit = b.kennels_tactics.hounds[1]
			var upper: bool = other.position.y < b.kennels_tactics.hounds[0].position.y
			var region: Rect2 = actor.placement_regions[0]
			var edge := region.position.y+actor.body_radius if upper else region.end.y-actor.body_radius
			desired = Vector2(500.0-42.0*i,edge+23.0*i if upper else edge-23.0*i)
			var order := PRESETS.step("hunt","farthest")
			order.target = weakref(other)
			if heroes.size() == 1 and actor.visual_role == "knight":
				# Hunt strikes hounds on the way. Assault runs past them to the
				# handler and leaves the committed lunge path.
				order = PRESETS.step("assault")
				order.target = weakref(b.kennels_tactics.handler)
			controller.plans[actor.visual_role].orders.assign([order])
		actor.position = actor._clamp_to_placement_regions(desired)
		_check(actor.placement_enabled and actor.position == desired,"legal actual opening "+actor.visual_role)

func _natural(candidate: String,formation: int,party: Array,policy: String) -> Dictionary:
	var b := await _open(candidate,formation,party)
	if b == null:
		return {}
	_opening(b,policy)
	var h: Node2D = b.kennels_tactics
	var start := _snapshot(b)
	b.combat_plan_controller.start_planned_battle()
	var geometry_ok := true
	var held_ok := true
	for frame in range(6000):
		await _frame()
		if b.battle_finished:
			break
		if h.phase != h.WAIT:
			var src: BattleUnit = h.source
			held_ok = held_ok and is_instance_valid(src) and not src.combat_started and h.held
			if is_instance_valid(src):
				var closest := Geometry2D.get_closest_point_to_segment(src.position,h.origin,h.endpoint)
				geometry_ok = geometry_ok and src.position.distance_to(closest) < 0.1
	_check(b.battle_finished,"natural finish")
	_check(not h.running and h.phase == h.WAIT and h.source == null and h.marked == null and not h.held,"terminal cleanup")
	_check(geometry_ok and held_ok,"locked geometry and native attack suppression throughout natural fight")
	_check(h.launches+h.cancellations == h.warnings and h.contacts+h.misses+h.interrupted == h.launches,"each warning and launch resolves exactly once")
	_check(h.intercepts <= h.contacts and h.lunge_hits <= h.contacts and h.paths.size() == h.warnings,"contact and actual damage accounting")
	_check(h.paths.all(func(path: Dictionary) -> bool: return path.status in ["contact","miss","cancelled","interrupted"] and (path.status != "contact" or path.distance <= path.reach+0.01)),"actual legal contact reach and resolved traces")
	_check(not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(),"no reward/save/progress")
	if candidate == "a":
		_check(h.warnings == 0 and h.lunge_hits == 0 and h.paths.is_empty(),"A has only ordinary attacks")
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
		"warnings":h.warnings,"launches":h.launches,"contacts":h.contacts,"misses":h.misses,"cancellations":h.cancellations,"interrupted":h.interrupted,"intercepts":h.intercepts,
		"lunge_hits":h.lunge_hits,"lunge_damage":h.lunge_damage,"ordinary_hits":h.ordinary_hits,"ordinary_damage":h.ordinary_damage,"paths":h.paths.duplicate(true)}
	_check(h.rest_violations == 0 and h.native_rest.is_empty(),"individual rest respected and terminal cleanup")
	row["rest_skips"] = h.rest_skips
	rows.append(row)
	print("DIVERSITY27_CASE "+JSON.stringify(row))
	await _back()
	return row

func _rest_boundary() -> void:
	var b := await _open("c",0,["knight","mage"])
	if b == null:
		return
	var h: Node2D = b.kennels_tactics
	var first: BattleUnit = h.hounds[0]
	var second: BattleUnit = h.hounds[1]
	var knight := _role(b,"knight")
	var mage := _role(b,"mage")
	for actor: BattleUnit in b.units:
		actor.combat_started = true
	first.position = Vector2(730,330)
	second.position = Vector2(770,410)
	h.handler.position = Vector2(960,370)
	knight.position = Vector2(570,330)
	mage.position = Vector2(430,330)
	h.start()
	h.advance(0.01)
	_check(h.phase == h.WARN and h.source == first,"same first warning")
	h.advance(h.WARNING_SECONDS)
	h.advance(1.0)
	_check(h.phase == h.RECOVER and h.lunge_hits == 1,"actual contact before native rest")
	h.advance(h.RECOVERY_SECONDS)
	_check(h.phase == h.WAIT and first.combat_started and is_equal_approx(float(h.native_rest.get(0,0.0)),h.HOUND_NATIVE_REST),"rest starts after release")
	first.hit_stop_time = 0.0
	first.attack_animating = false
	first.position = Vector2(730,330)
	second.position = Vector2(730,410)
	second.hit_stop_time = 0.0
	h.advance(h.REST_SECONDS)
	_check(h.phase == h.WARN and h.source == second and first.combat_started and float(h.native_rest[0]) > 0.0,"partner may warn during first native rest")
	h.handler.take_damage(h.handler.hp+1)
	_check(not h.running and not h.held and second.combat_started and h.native_rest.is_empty(),"handler death clears native rest and releases source")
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
		if str(row.id).begins_with("diversity16:kennels_") or row.id == "diversity27:kennels_c":
			entries[str(row.id).right(1)] = row
	_check(entries.size() == 3,"three isolated routes")
	if entries.size() != 3:
		quit(1)
		return
	await _boundary()
	await _death_boundary()
	await _rest_boundary()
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
				pairs += 1
	# Eight additional matched planner comparisons: nominate the other
	# hound via a real Hunt order and start from the opposing legal edge.
	for party: Array in [["knight"],["ranger"],["mage"],["knight","ranger","mage"]]:
		for formation in [0,1]:
			var a := await _natural("a",formation,party,"flank")
			var b := await _natural("b",formation,party,"flank")
			var c := await _natural("c",formation,party,"flank")
			if a.is_empty() or b.is_empty() or c.is_empty():
				continue
			_check(a.start == b.start and a.start == c.start,"matched opposite-flank opening")
			pairs += 1
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.lunge_hits > 0),"natural actual contact damage")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.misses > 0),"natural escape from committed path")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.intercepts > 0),"natural first occupant interception")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.paths.any(func(p: Dictionary) -> bool: return p.hound == 0) and r.paths.any(func(p: Dictionary) -> bool: return p.hound == 1)),"natural both hounds participate")
	_check(pairs == 40 and rows.size() == 120,"40 matched triples")
	var totals := {}
	for row: Dictionary in rows:
		var summary: Dictionary = totals.get(row.candidate, {"wins":0,"hp_loss":0.0,"warnings":0,"lunge_hits":0,"ordinary_hits":0,"misses":0,"intercepts":0,"rest_skips":0})
		summary.wins += int(row.win)
		for key in ["hp_loss","warnings","lunge_hits","ordinary_hits","misses","intercepts","rest_skips"]:
			summary[key] += row[key]
		totals[row.candidate] = summary
	print("DIVERSITY27_SUMMARY "+JSON.stringify(totals))
	print("DIVERSITY27_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"cases":rows.size(),"triples":pairs}))
	quit(0 if failures == 0 else 1)
