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
		push_error("DIVERSITY26: "+description)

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
	_check(is_instance_valid(b) and is_instance_valid(b.ferry_hook),"actual Battle and tactics mounted")
	if not is_instance_valid(b):
		return null
	_check(b.enemy_formation_variant == formation and b.units.size() == party.size()+3 and state.has_jack_companion() == ("jack" in party),"party and formation")
	var h: Node2D = b.ferry_hook
	_check(is_instance_valid(h.carrier) and h.carrier.visual_role == "road_trapper" and h.enabled == (candidate != "a") and b.coordinated_followup == (candidate == "c"),"exact source stand-in and mode")
	_check(is_equal_approx(h.carrier.position.y,342.0 if formation == 0 else 410.0) and b.black_crossing_surge_controller == null,"actual source lane; no storm surge")
	_check(h.carrier.show_enemy_name and h.carrier.name_label.visible,"explicit visible QA role")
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

func _fixture(b: Control) -> void:
	for actor: BattleUnit in b.units:
		actor.combat_started = true
		if actor.team == 1:
			actor.position = Vector2(900,410)
	b.ferry_hook.carrier.position = Vector2(735,342)

func _boundary() -> void:
	var b := await _open("b",0,["knight","ranger","mage","jack"])
	if b == null:
		return
	var h: Node2D = b.ferry_hook
	var source: BattleUnit = h.carrier
	var knight := _role(b,"knight")
	var mage := _role(b,"mage")
	var ranger := _role(b,"ranger")
	var jack := _role(b,"jack")
	_fixture(b)
	knight.position = Vector2(505,342)
	mage.position = Vector2(440,342)
	ranger.position = Vector2(500,419)
	jack.position = Vector2(435,419)
	var khp := knight.hp
	var mhp := mage.hp
	h.start()
	h.advance(0.01)
	_check(h.phase == h.WARN and h.held and not source.combat_started and h.reserve == Vector2(570,342) and h.active.aim_role == "mage","fixed warning and reserved landing")
	h.advance(h.WARNING_SECONDS-0.01)
	_check(knight.position == Vector2(505,342) and h.casts == 0 and h.pulls == 0,"no early capture or movement")
	h.advance(0.02)
	_check(h.phase == h.PULL and h.victim == knight and h.intercepts == 1 and not knight.combat_started and knight.position == Vector2(505,342),"actual first body intercept, no teleport")
	h.advance(0.05)
	_check(knight.position == Vector2(523,342) and h.victim_held,"bounded continuous pull")
	h.advance(0.2)
	_check(h.completed == 1 and h.phase == h.RECOVER and knight.position == Vector2(570,342) and knight.combat_started and not h.victim_held,"exact reserved landing and hero released")
	_check(knight.hp == khp and mage.hp == mhp and mage.position == Vector2(440,342) and ranger.position == Vector2(500,419) and jack.position == Vector2(435,419),"no damage, other hero or pet movement")
	h.advance(h.RECOVERY_SECONDS-0.01)
	_check(h.held and not source.combat_started,"full source recovery")
	h.advance(0.02)
	_check(not h.held and source.combat_started and source.attack_cooldown >= source.attack_interval,"restore native source")
	h.advance(h.REST_SECONDS)
	_check(h.phase == h.WARN,"new warning")
	for actor: BattleUnit in b.units:
		if actor.team == 0:
			actor.position = Vector2(200,419)
	h.advance(h.WARNING_SECONDS)
	_check(h.misses == 1 and h.pulls == 1 and not h.victim_held,"vacated corridor is genuine miss")
	h.advance(h.RECOVERY_SECONDS)
	knight.position = Vector2(505,342)
	h.advance(h.REST_SECONDS)
	_check(h.phase == h.WARN,"eligible next warning")
	source.take_damage(source.hp+1)
	_check(h.cancelled == 1 and not h.running and h.records.back().reason == "carrier_died","carrier death cancels warning")
	h.advance(20.0)
	_check(h.pulls == 1 and knight.position == Vector2(505,342),"no late pull")
	await _back()

func _block_and_death() -> void:
	var b := await _open("b",0,["ranger","jack"])
	if b == null:
		return
	var h: Node2D = b.ferry_hook
	var source: BattleUnit = h.carrier
	var ranger := _role(b,"ranger")
	var jack := _role(b,"jack")
	var guard := _role(b,"road_spearman")
	_fixture(b)
	ranger.position = Vector2(450,342)
	jack.position = Vector2(450,419)
	guard.position = Vector2(570,342)
	h.start()
	h.advance(0.01)
	h.advance(h.WARNING_SECONDS)
	_check(h.blocked == 1 and h.pulls == 0 and ranger.position == Vector2(450,342) and ranger.combat_started,"occupied reserve blocks whole pull")
	h.advance(h.RECOVERY_SECONDS)
	guard.position = Vector2(800,410)
	h.advance(h.REST_SECONDS)
	h.advance(h.WARNING_SECONDS)
	_check(h.phase == h.PULL and h.victim == ranger,"clear route now catches ranger")
	h.advance(0.05)
	var where := ranger.position
	guard.position = Vector2(505,342)
	h.advance(0.05)
	_check(h.interrupted == 1 and ranger.position == where and ranger.combat_started and h.records.back().reason == "path_occupied","moving body entering path stops pull safely")
	h.advance(h.RECOVERY_SECONDS)
	guard.position = Vector2(800,410)
	h.advance(h.REST_SECONDS)
	h.advance(h.WARNING_SECONDS)
	_check(h.phase == h.PULL,"new pull after interruption")
	h.advance(0.02)
	where = ranger.position
	source.take_damage(source.hp+1)
	h.advance(10.0)
	_check(h.interrupted == 2 and not h.running and not h.held and not h.victim_held and ranger.combat_started and ranger.position == where,"death in flight releases living victim")
	await _back()

func _terminal() -> void:
	var b := await _open("b",1,["ranger","jack"])
	if b == null:
		return
	var h: Node2D = b.ferry_hook
	_fixture(b)
	var ranger := _role(b,"ranger")
	var jack := _role(b,"jack")
	ranger.position = Vector2(450,342)
	jack.position = Vector2(450,419)
	h.start()
	h.advance(0.01)
	h.advance(h.WARNING_SECONDS)
	_check(h.phase == h.PULL and h.victim == ranger,"actual terminal fixture starts pull")
	h.advance(0.02)
	var pos := ranger.position
	var pet_pos := jack.position
	ranger.take_damage(ranger.hp+1)
	h.advance(10.0)
	_check(b.battle_finished and not state.last_battle_won and not h.running and not h.held and not h.victim_held and h.interrupted == 1,"terminal defeat cleans both owners")
	_check(not ranger.combat_started and not jack.combat_started and ranger.position == pos and jack.position == pet_pos and not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(),"no late movement, reward or save")
	await _back()

func _opening(b: Control, formation: int, policy: String) -> void:
	var controller: Node = b.combat_plan_controller
	PRESETS.apply(controller.plans,"assault")
	var heroes: Array[BattleUnit] = []
	for actor: BattleUnit in b.units:
		if actor.team == 0 and actor.visual_role != "jack":
			heroes.append(actor)
	for i in range(heroes.size()):
		var actor := heroes[i]
		var region: Rect2 = actor.placement_regions[0]
		var lane := formation if policy == "lane" else 1-formation
		var y := region.position.y+actor.body_radius+1.0 if lane == 0 else region.end.y-actor.body_radius-1.0
		var desired := Vector2(region.end.x-actor.body_radius-1.0-55.0*i,y)
		if policy == "hunt":
			var order := PRESETS.step("hunt","nearest")
			order.target = weakref(b.ferry_hook.carrier)
			controller.plans[actor.visual_role].orders.assign([order])
		else:
			controller.plans[actor.visual_role].orders.assign([PRESETS.step("defense","nearest","time",3),PRESETS.step("assault")])
		actor.position = actor._clamp_to_placement_regions(desired)
		var dy: float = absf(actor.position.y-b.ferry_hook.carrier.position.y)
		_check(actor.placement_enabled and actor.position == desired and (dy <= actor.body_radius+b.ferry_hook.HOOK_HALF_WIDTH) == (policy == "lane"),"legal lane choice "+actor.visual_role)

func _natural(candidate: String, formation: int, party: Array, policy: String) -> Dictionary:
	var b := await _open(candidate,formation,party)
	if b == null:
		return {}
	_opening(b,formation,policy)
	var h: Node2D = b.ferry_hook
	var start := _snapshot(b)
	b.combat_plan_controller.start_planned_battle()
	var held_ok := true
	var motion_ok := true
	var normal_at_warning := 0
	var last_phase: int = h.WAIT
	var last_victim: BattleUnit
	var last_pos := Vector2.ZERO
	for frame in range(6000):
		await _frame()
		if b.battle_finished:
			break
		if h.phase != h.WAIT:
			if last_phase == h.WAIT:
				normal_at_warning = h.ordinary_hits
			held_ok = held_ok and h.held and not h.carrier.combat_started and h.ordinary_hits == normal_at_warning
			if h.phase == h.WARN:
				motion_ok = motion_ok and h.carrier.position.distance_to(h.origin) < 0.01
			if h.phase == h.PULL:
				var actor: BattleUnit = h.victim
				held_ok = held_ok and h.victim_held and is_instance_valid(actor) and not actor.combat_started
				if last_phase == h.PULL and last_victim == actor:
					motion_ok = motion_ok and actor.position.distance_to(last_pos) <= h.PULL_SPEED/60.0+0.1
				last_victim = actor
				last_pos = actor.position
		last_phase = h.phase
	_check(b.battle_finished,"natural finish")
	_check(not h.running and h.phase == h.WAIT and not h.held and not h.victim_held,"terminal cleanup")
	_check(held_ok and motion_ok,"native ownership and bounded victim travel")
	_check(h.warnings == h.casts+h.cancelled and h.casts == h.misses+h.blocked+h.pulls and h.pulls == h.completed+h.interrupted and h.records.size() == h.warnings,"each warning/cast/pull resolved once")
	var geometry_ok := true
	var counts := {"miss":0,"blocked":0,"completed":0,"interrupted":0,"cancelled":0}
	var travel := 0.0
	var first_travel := 0.0
	var intercepts := 0
	var followup_hits := 0
	var followup_loss := 0.0
	for i in range(h.records.size()):
		var cast: Dictionary = h.records[i]
		var from := Vector2(cast.origin[0],cast.origin[1])
		var direction := Vector2(cast.direction[0],cast.direction[1])
		var reserve := Vector2(cast.reserve[0],cast.reserve[1])
		geometry_ok = geometry_ok and is_equal_approx(direction.length(),1.0) and reserve.distance_to(from+direction*h.LAND_DISTANCE) < 0.01 and h.bounds.has_point(reserve) and cast.status in counts
		counts[cast.status] += 1
		if cast.status == "cancelled":
			geometry_ok = geometry_ok and cast.cast_time < 0 and cast.candidates.is_empty()
			continue
		geometry_ok = geometry_ok and cast.cast_time-cast.warning_time >= h.WARNING_SECONDS-0.001
		var last_projection := 0.0
		for target: Dictionary in cast.candidates:
			var offset := Vector2(target.position[0],target.position[1])-from
			geometry_ok = geometry_ok and target.role in party and target.projection >= last_projection and target.projection >= h.MIN_CATCH-0.001 and target.projection <= h.MAX_CATCH+0.001 and target.lateral <= target.radius+h.HOOK_HALF_WIDTH+0.001 and absf(target.projection-offset.dot(direction)) < 0.01 and absf(target.lateral-absf(offset.cross(direction))) < 0.01
			last_projection = target.projection
		if cast.status == "miss":
			geometry_ok = geometry_ok and cast.candidates.is_empty() and cast.victim.is_empty()
			continue
		geometry_ok = geometry_ok and not cast.candidates.is_empty() and cast.victim == cast.candidates[0].role
		var contact := Vector2(cast.contact[0],cast.contact[1])
		var goal := Vector2(cast.goal[0],cast.goal[1])
		var final := Vector2(cast.final[0],cast.final[1])
		var radius: float = cast.candidates[0].radius
		var expected: Vector2 = reserve.clamp(h.bounds.position+Vector2.ONE*radius,h.bounds.end-Vector2.ONE*radius)
		geometry_ok = geometry_ok and expected.distance_to(goal) < 0.01 and final.distance_to(final.clamp(h.bounds.position+Vector2.ONE*radius,h.bounds.end-Vector2.ONE*radius)) < 0.01 and absf(cast.travelled-contact.distance_to(final)) < 0.1 and cast.travelled <= contact.distance_to(goal)+0.1
		if cast.status == "completed":
			geometry_ok = geometry_ok and final.distance_to(goal) < 0.01 and cast.finish_time-cast.cast_time >= cast.travelled/h.PULL_SPEED-0.001
			followup_hits += cast.followup_hits
			followup_loss += cast.followup_loss
		else:
			geometry_ok = geometry_ok and cast.followup_hits == 0 and cast.followup_loss == 0.0
		if cast.status == "blocked":
			geometry_ok = geometry_ok and cast.travelled == 0.0 and final == contact
		if cast.intercept:
			var intended: String = cast.aim_role
			geometry_ok = geometry_ok and intended != cast.victim and cast.candidates.any(func(c: Dictionary) -> bool: return c.role == intended)
			intercepts += 1
		travel += cast.travelled
		if i == 0:
			first_travel = cast.travelled
	_check(geometry_ok,"fixed corridor, first opposing body, actual clamped landing, timing and single pull")
	_check(counts.miss == h.misses and counts.blocked == h.blocked and counts.completed == h.completed and counts.interrupted == h.interrupted and counts.cancelled == h.cancelled and intercepts == h.intercepts and followup_hits == h.guard_hits_after_landing and is_equal_approx(followup_loss,h.guard_damage_after_landing),"real cast, intercept and follow-up accounting")
	_check(not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(),"no reward/save/progress")
	if candidate == "a":
		_check(h.warnings == 0 and h.casts == 0 and h.records.is_empty(),"A ordinary combat only")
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
		"warnings":h.warnings,"casts":h.casts,"pulls":h.pulls,"misses":h.misses,"blocked":h.blocked,"completed":h.completed,
		"interrupted":h.interrupted,"cancelled":h.cancelled,"intercepts":h.intercepts,"travel":travel,"first_travel":first_travel,
		"ordinary_hits":h.ordinary_hits,"ordinary_damage":h.ordinary_damage,"guard_hits_during_pull":h.guard_hits_during_pull,
		"guard_damage_during_pull":h.guard_damage_during_pull,"guard_hits_after_landing":h.guard_hits_after_landing,"guard_damage_after_landing":h.guard_damage_after_landing,"records":h.records.duplicate(true)}
	row["coordinated_records"] = []
	if candidate == "c":
		_check(h.follow_record.is_empty() and h.follow_guard == null and h.follow_target == null,"no live coordinated target after result")
		var valid := true
		for follow: Dictionary in h.follow_records:
			valid = valid and follow.cast_index >= 0 and follow.cast_index < h.records.size() and h.records[follow.cast_index].status == "completed" and h.records[follow.cast_index].victim == follow.victim and follow.hits in [0,1] and follow.loss >= 0.0 and follow.status != "active"
		_check(valid,"actual completed landing ownership and bounded native follow-up")
		row["coordinated_records"] = h.follow_records.duplicate(true)
	rows.append(row)
	print("DIVERSITY26_CASE "+JSON.stringify(row))
	await _back()
	return row

func _followup_boundary() -> void:
	var b := await _open("c",0,["ranger","mage"])
	if b == null:
		return
	var h: Node2D = b.ferry_hook
	_fixture(b)
	var ranger := _role(b,"ranger")
	var mage := _role(b,"mage")
	var guard := _role(b,"road_spearman")
	ranger.position = Vector2(450,342)
	mage.position = Vector2(350,419)
	guard.position = Vector2(650,405)
	guard.target = mage
	guard.attack_cooldown = 0.0
	var hp := ranger.hp
	h.start()
	h.advance(0.01)
	h.advance(h.WARNING_SECONDS)
	_check(h.phase == h.PULL and h.follow_records.is_empty(),"no follow-up before actual landing")
	h.advance(0.4)
	_check(h.completed == 1 and h.follow_guard == guard and h.follow_target == ranger and guard.target == ranger and h.follow_record.redirected,"real landing redirects available guard")
	_check(ranger.hp == hp and guard.position == Vector2(650,405),"no bonus damage or guard displacement")
	_check(guard.position.distance_to(ranger.position) <= guard.attack_range+ranger.body_radius and guard.position.distance_to(ranger.position) >= guard.minimum_range+ranger.body_radius,"controlled native range")
	guard._attack_target()
	_check(h.follow_records.size() == 1 and h.follow_records[0].hits == 1 and is_equal_approx(h.follow_records[0].loss,hp-ranger.hp) and h.follow_record.is_empty(),"one actual native hit and release")
	h.stop()
	_check(h.follow_guard == null and h.follow_target == null,"terminal follow-up cleanup")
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
		if str(row.id).begins_with("diversity20:ferry_") or row.id == "diversity26:ferry_c":
			entries[str(row.id).right(1)] = row
	_check(entries.size() == 3,"three isolated routes")
	if entries.size() != 3:
		quit(1)
		return
	await _boundary()
	await _block_and_death()
	await _terminal()
	await _followup_boundary()
	var pairs := 0
	for party: Array in PARTIES:
		for formation in [0,1]:
			for policy in ["lane","safe"]:
				var a := await _natural("a",formation,party,policy)
				var b := await _natural("b",formation,party,policy)
				var c := await _natural("c",formation,party,policy)
				if a.is_empty() or b.is_empty() or c.is_empty():
					continue
				_check(a.start == b.start and a.start == c.start,"matched initial stats and positions")
				pairs += 1
	for party: Array in [["knight"],["ranger"],["mage"],["knight","ranger","mage"]]:
		for formation in [0,1]:
			var a := await _natural("a",formation,party,"hunt")
			var b := await _natural("b",formation,party,"hunt")
			var c := await _natural("c",formation,party,"hunt")
			if a.is_empty() or b.is_empty() or c.is_empty():
				continue
			_check(a.start == b.start and a.start == c.start,"matched actual Hunt plans")
			pairs += 1
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.completed > 0 and r.travel > 0.0),"natural completed pull")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.misses > 0),"natural dodge/miss")
	_check(pairs == 40 and rows.size() == 120,"40 matched A/B/C triples")
	var totals := {}
	for row: Dictionary in rows:
		var summary: Dictionary = totals.get(row.candidate, {"wins":0,"hp_loss":0.0,"pulls":0,"completed":0,"followups":0,"hits":0,"redirected_hits":0,"loss":0.0})
		summary.wins += int(row.win)
		summary.hp_loss += row.hp_loss
		summary.pulls += row.pulls
		summary.completed += row.completed
		for follow: Dictionary in row.coordinated_records:
			summary.followups += 1
			summary.hits += follow.hits
			summary.redirected_hits += follow.hits if follow.redirected else 0
			summary.loss += follow.loss
		totals[row.candidate] = summary
	print("DIVERSITY26_SUMMARY "+JSON.stringify(totals))
	print("DIVERSITY26_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"cases":rows.size(),"triples":pairs}))
	quit(0 if failures == 0 else 1)
