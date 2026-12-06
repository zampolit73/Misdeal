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
var audit_prefix := "DIVERSITY19"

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
		push_error(audit_prefix+": "+description)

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
	_prepare_extra_profile()
	var b := await _wait_scene(entry.scene) as Control
	_check(is_instance_valid(b) and is_instance_valid(b.caravan_charge),"actual Battle and tactics mounted")
	if not is_instance_valid(b):
		return null
	_check(b.enemy_formation_variant == formation and b.units.size() == party.size()+3 and state.has_jack_companion() == ("jack" in party),"party and formation")
	var h: Node2D = b.caravan_charge
	_check(is_instance_valid(h.rider) and h.rider.visual_role == "royal_deserter_shield" and h.enabled == (candidate != "a") and h.rest_seconds == (h.CADENCE_REST_SECONDS if candidate == "c" else h.REST_SECONDS),"exact source stand-in and mode")
	_check(is_equal_approx(h.rider.position.y,342.0 if formation == 0 else 410.0) and b.last_rite_controller == null,"actual source lane; no Last Rite")
	_check(h.rider.show_enemy_name and h.rider.name_label.visible,"explicit visible QA role")
	_check(b.isolated_encounter_review and b.combat_plan_controller.editable() and not state.has_active_card() and save.shared.path.is_empty(),"isolated editable planner")
	_verify_extra_profile(b)
	return b

# Hooks for a separate cadence matrix, no change to legacy 1.9 fixture.
func _prepare_extra_profile() -> void:
	pass

func _verify_extra_profile(_battle: Control) -> void:
	pass

func _extra_meta() -> Dictionary:
	return {}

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
	var h: Node2D = b.caravan_charge
	var rider: BattleUnit = h.rider
	var knight := _role(b,"knight")
	var ranger := _role(b,"ranger")
	var mage := _role(b,"mage")
	var jack := _role(b,"jack")
	var enemy: BattleUnit = _role(b,"road_spearman")
	for actor: BattleUnit in b.units:
		actor.combat_started = true
	rider.position = Vector2(1020,342)
	knight.position = Vector2(760,342)
	mage.position = Vector2(500,342)
	jack.position = Vector2(300,342)
	ranger.position = Vector2(510,419)
	enemy.position = Vector2(800,342)
	var khp := knight.hp
	var mhp := mage.hp
	var jhp := jack.hp
	var rhp := ranger.hp
	var ehp := enemy.hp
	h.start()
	h.advance(0.01)
	_check(h.phase == h.WARN and h.held and not rider.combat_started and h.origin == Vector2(1020,342) and h.endpoint == Vector2(134,342),"committed opposite edge and source held")
	h.advance(h.WARNING_SECONDS-0.01)
	_check(h.launches == 0 and rider.position == h.origin and knight.hp == khp,"full warning no motion or damage")
	h.advance(0.02)
	_check(h.phase == h.CHARGE and rider.position == h.origin and h.launches == 1,"no teleport on launch")
	h.advance(0.25)
	_check(rider.position == Vector2(900,342) and h.contacts == 0,"actual swept movement no early hit")
	h.advance(0.25)
	_check(h.contacts == 1 and knight.hp < khp and knight.position == Vector2(760,342),"actual contact, no knockback")
	h.advance(0.02)
	_check(h.contacts == 1,"same overlap cannot hit twice")
	h.advance(1.25)
	_check(h.contacts == 3 and mage.hp < mhp and jack.hp < jhp and ranger.hp == rhp and enemy.hp == ehp,"all opposing in-lane bodies, including Jack, not guard or safe hero")
	_check(h.paths[0].contacts[0].role == "knight" and h.paths[0].contacts[1].role == "mage" and h.paths[0].contacts[2].role == "jack","physical contact order")
	h.advance(1.0)
	_check(h.completed == 1 and h.phase == h.RECOVER and rider.position == Vector2(134,342) and h.contacts == 3,"entire corridor completed")
	h.advance(h.RECOVERY_SECONDS-0.01)
	_check(h.held and not rider.combat_started,"full recovery")
	h.advance(0.02)
	_check(not h.held and rider.combat_started and rider.attack_cooldown >= rider.attack_interval,"native control restored with cooldown")
	for actor: BattleUnit in b.units:
		if actor.team == 0:
			actor.position.y = 419
	h.advance(h.REST_SECONDS)
	_check(h.phase == h.WARN and h.endpoint == Vector2(1146,342),"reverse actual opposite edge")
	h.advance(h.WARNING_SECONDS)
	h.advance(3.0)
	_check(h.completed == 2 and h.misses == 1 and h.contacts == 3,"full natural geometry miss fixture")
	h.advance(h.RECOVERY_SECONDS)
	h.advance(h.REST_SECONDS)
	rider.take_damage(rider.hp+1)
	_check(not h.running and h.cancellations == 1 and h.paths[2].reason == "rider_died","death cancels warning")
	h.advance(10.0)
	_check(h.contacts == 3,"no late damage after cancellation")
	await _back()

func _active_death() -> void:
	var b := await _open("b",0,["knight"])
	if b == null:
		return
	var h: Node2D = b.caravan_charge
	var rider: BattleUnit = h.rider
	var knight := _role(b,"knight")
	for actor: BattleUnit in b.units:
		actor.combat_started = true
	knight.position = Vector2(500,342)
	h.start()
	h.advance(0.01)
	h.advance(h.WARNING_SECONDS)
	h.advance(0.05)
	var pos := rider.position
	var hp := knight.hp
	rider.take_damage(rider.hp+1)
	h.advance(10.0)
	_check(not h.running and h.interruptions == 1 and h.paths[0].reason == "rider_died" and not rider.alive and rider.position == pos and knight.hp == hp and h.contacts == 0,"death in flight interrupts actual sweep without later hit")
	await _back()

func _terminal_death() -> void:
	var b := await _open("b",0,["ranger","jack"])
	if b == null:
		return
	var h: Node2D = b.caravan_charge
	for actor: BattleUnit in b.units:
		actor.combat_started = true
	var ranger := _role(b,"ranger")
	var jack := _role(b,"jack")
	ranger.position = Vector2(790,342)
	jack.position = Vector2(680,342)
	ranger.hp = 1.0
	var jhp := jack.hp
	h.start()
	h.advance(0.01)
	h.advance(h.WARNING_SECONDS)
	h.advance(1.0)
	_check(b.battle_finished and not state.last_battle_won and not h.running and not h.held and h.interruptions == 1,"actual terminal defeat interrupts charge synchronously")
	_check(h.contacts == 1 and h.paths[0].contacts[0].role == "ranger" and jack.hp == jhp,"no later body contact in same terminal step")
	h.advance(10.0)
	_check(h.contacts == 1 and jack.hp == jhp and not h.rider.combat_started and not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(),"no late damage, reward or save")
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
			order.target = weakref(b.caravan_charge.rider)
			controller.plans[actor.visual_role].orders.assign([order])
		else:
			controller.plans[actor.visual_role].orders.assign([PRESETS.step("defense","nearest","time",3),PRESETS.step("assault")])
		actor.position = actor._clamp_to_placement_regions(desired)
		var dy: float = absf(actor.position.y-b.caravan_charge.rider.position.y)
		var reach: float = actor.body_radius+b.caravan_charge.rider.body_radius+b.caravan_charge.CONTACT_PADDING
		_check(actor.placement_enabled and actor.position == desired and (dy <= reach) == (policy == "lane"),"actual legal initial lane choice "+actor.visual_role)

func _natural(candidate: String, formation: int, party: Array, policy: String) -> Dictionary:
	var b := await _open(candidate,formation,party)
	if b == null:
		return {}
	_opening(b,formation,policy)
	var h: Node2D = b.caravan_charge
	var start := _snapshot(b)
	var meta := _extra_meta()
	b.combat_plan_controller.start_planned_battle()
	var held_ok := true
	var motion_ok := true
	var normal_at_warning := 0
	var last_phase: int = h.WAIT
	var last_pos: Vector2 = h.rider.position
	for frame in range(6000):
		await _frame()
		if b.battle_finished:
			break
		if h.phase != h.WAIT:
			if last_phase == h.WAIT:
				normal_at_warning = h.ordinary_hits
			held_ok = held_ok and h.held and is_instance_valid(h.rider) and not h.rider.combat_started and h.ordinary_hits == normal_at_warning
			if last_phase == h.WARN or last_phase == h.CHARGE:
				motion_ok = motion_ok and absf(h.rider.position.y-h.origin.y) < 0.01 and h.rider.position.distance_to(last_pos) <= h.CHARGE_SPEED/60.0+0.1
		last_phase = h.phase
		last_pos = h.rider.position
	_check(b.battle_finished,"natural finish")
	_check(not h.running and h.phase == h.WAIT and not h.held,"terminal cleanup")
	_check(held_ok and motion_ok,"native ownership and bounded movement")
	_check(h.warnings == h.launches+h.cancellations and h.launches == h.completed+h.interruptions and h.paths.size() == h.warnings,"each warning and launch accounted once")
	var count_hits := 0
	var count_misses := 0
	var total_damage := 0.0
	var geometry_ok := true
	var sequence_ok := true
	var first_damage := 0.0
	for i in range(h.paths.size()):
		var path: Dictionary = h.paths[i]
		var from := Vector2(path.origin[0],path.origin[1])
		var to := Vector2(path.endpoint[0],path.endpoint[1])
		var end := Vector2(path.final[0],path.final[1])
		var expected_x: float = h.bounds.position.x+h.rider.body_radius if from.x >= h.bounds.get_center().x else h.bounds.end.x-h.rider.body_radius
		geometry_ok = geometry_ok and is_equal_approx(from.y,to.y) and is_equal_approx(to.x,expected_x) and is_equal_approx(from.y,end.y) and is_equal_approx(path.travelled,from.distance_to(end)) and path.travelled <= from.distance_to(to)+0.01
		sequence_ok = sequence_ok and path.status in ["completed","cancelled","interrupted"]
		if path.status == "cancelled":
			sequence_ok = sequence_ok and path.contacts.is_empty() and path.launch_time < 0.0 and path.travelled == 0.0
		else:
			sequence_ok = sequence_ok and path.launch_time-path.warning_time >= h.WARNING_SECONDS-0.001
			if path.status == "completed":
				sequence_ok = sequence_ok and end.distance_to(to) < 0.05 and path.finish_time-path.launch_time >= path.travelled/h.CHARGE_SPEED-0.001
				count_misses += int(path.contacts.is_empty())
		if candidate == "c":
			if path.release_time >= 0.0:
				sequence_ok = sequence_ok and path.status == "completed" and path.release_time-path.finish_time >= h.RECOVERY_SECONDS-0.001
			if i > 0:
				var previous: Dictionary = h.paths[i-1]
				sequence_ok = sequence_ok and previous.release_time >= 0.0 and path.warning_time-previous.release_time >= h.rest_seconds-0.001
		var roles: Array = []
		var travelled := 0.0
		for hit: Dictionary in path.contacts:
			geometry_ok = geometry_ok and hit.role not in roles and hit.role in party and hit.distance <= hit.reach+0.01 and hit.loss >= 0 and hit.travelled >= travelled-0.01 and hit.travelled <= path.travelled+0.01 and is_equal_approx(hit.point[1],from.y)
			roles.append(hit.role)
			travelled = hit.travelled
			count_hits += 1
			total_damage += hit.loss
			if i == 0:
				first_damage += hit.loss
	_check(sequence_ok and geometry_ok,"fixed legal path, timing, ordered unique actual body contacts")
	_check(count_hits == h.contacts and count_misses == h.misses and is_equal_approx(total_damage,h.charge_damage),"true contact and loss accounting")
	_check(not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(),"no reward/save/progress")
	if candidate == "a":
		_check(h.warnings == 0 and h.launches == 0 and h.paths.is_empty(),"A ordinary attacks only")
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
		"warnings":h.warnings,"launches":h.launches,"completed":h.completed,"cancellations":h.cancellations,"interruptions":h.interruptions,
		"contacts":h.contacts,"misses":h.misses,"charge_damage":h.charge_damage,"first_charge_damage":first_damage,
		"ordinary_hits":h.ordinary_hits,"ordinary_damage":h.ordinary_damage,"paths":h.paths.duplicate(true)}
	row.merge(meta)
	rows.append(row)
	print(audit_prefix+"_CASE "+JSON.stringify(row))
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
		if str(row.id).begins_with("diversity19:caravan_"):
			entries[str(row.id).right(1)] = row
	_check(entries.size() == 2,"two isolated routes")
	if entries.size() != 2:
		quit(1)
		return
	await _boundary()
	await _active_death()
	await _terminal_death()
	var pairs := 0
	for party: Array in PARTIES:
		for formation in [0,1]:
			for policy in ["lane","safe"]:
				var a := await _natural("a",formation,party,policy)
				var b := await _natural("b",formation,party,policy)
				if a.is_empty() or b.is_empty():
					continue
				_check(a.start == b.start,"matched initial stats and positions")
				pairs += 1
	for party: Array in [["knight"],["ranger"],["mage"],["knight","ranger","mage"]]:
		for formation in [0,1]:
			var a := await _natural("a",formation,party,"hunt")
			var b := await _natural("b",formation,party,"hunt")
			if a.is_empty() or b.is_empty():
				continue
			_check(a.start == b.start,"matched actual Hunt plans")
			pairs += 1
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.contacts > 0 and r.charge_damage > 0.0),"natural charge damage")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.misses > 0),"natural complete miss")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.paths.any(func(p: Dictionary) -> bool: return p.contacts.size() > 1)),"natural multi-body pass")
	_check(pairs == 40 and rows.size() == 80,"40 complete A/B pairs")
	print("DIVERSITY19_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"cases":rows.size(),"pairs":pairs}))
	quit(0 if failures == 0 else 1)
