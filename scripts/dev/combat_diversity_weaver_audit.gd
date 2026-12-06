extends "res://scripts/dev/combat_diversity_linked_audit.gd"
## Actual A/B/C on the prior exact inherited profiles, plus legal deployments.
var motion_ok := true
var ownership_ok := true
var last_phase := -1
var last_position := Vector2.ZERO

func _actor(b: Control,role: String) -> BattleUnit:
	for actor: BattleUnit in b.units:
		if actor.visual_role == role:
			return actor
	return null

func _fixture(b: Control) -> void:
	for actor: BattleUnit in b.units:
		actor.combat_started = true
		actor.attack_cooldown = 0.0
		if actor.team == 1:
			actor.position = Vector2(950,415)
	b.diversity_hazard.source.position = Vector2(850,412)
	b.diversity_hazard.cleaver.position = Vector2(760,376)
	_actor(b,"knight").position = Vector2(650,376)
	_actor(b,"mage").position = Vector2(510,419)

func _c_boundary() -> void:
	var b := await _open("C",0,"bare_duo")
	if b == null:
		return
	var h: Node2D = b.diversity_hazard
	var hit := _actor(b,"knight")
	var miss := _actor(b,"mage")
	_fixture(b)
	h.cleaver.target = miss
	hit.wave_move_speed_multiplier = 0.8
	h.cleaver.wave_move_speed_multiplier = 0.84
	var hp := hit.hp
	var damage: float = h.cleaver.damage
	var interval: float = h.cleaver.attack_interval
	h.start()
	h.advance(h.FIRST_DELAY)
	_check(h.phase == h.WARN and h.source_held and h.cleaver_held and not h.source.combat_started and not h.cleaver.combat_started and h.followup_starts == 0 and h.locked_point == Vector2(680,376),"visible prepared fixed point, both partners held")
	var pos: Vector2 = h.cleaver.position
	var blocker := _actor(b,"road_spearman")
	blocker.position = Vector2(742,376)
	h.advance(0.05)
	_check(h.cleaver.position == pos and h.active.blocked_steps == 1,"occupied staging route stops actual movement")
	blocker.position = Vector2(950,415)
	h.advance(0.25)
	_check(h.phase == h.WARN and h.cleaver.position.distance_to(pos) > 0 and h.cleaver.position.distance_to(pos) <= h.cleaver.move_speed*0.84*0.25+0.01 and hit.hp == hp,"actual normal-speed staging, no early damage")
	hit.position = h.locked_point
	h.advance(h.WARNING_SECONDS-0.30+0.01)
	_check(h.phase == h.RECOVER and h.followup_active and h.followup_target == hit and h.cleaver.target == hit and h.followup_redirects == 1,"caught live target, true redirection")
	_check(h.source.combat_started and h.cleaver.combat_started and not h.source_held and not h.cleaver_held and hit.hp == hp and h.cleaver.damage == damage and h.cleaver.attack_interval == interval and is_equal_approx(h.cleaver.wave_move_speed_multiplier,0.84) and is_equal_approx(hit.wave_move_speed_multiplier,0.8*h.NET_FACTOR),"restore native action, no bonus damage or movement")
	_check(h.cleaver.position.distance_to(hit.position) <= h.cleaver.attack_range+hit.body_radius,"controlled ordinary attack actual range")
	h.cleaver._attack_target()
	_check(h.linked_cleaver_hits == 1 and h.records[0].strikes.size() == 1 and is_equal_approx(h.records[0].strikes[0].loss,hp-hit.hp) and not h.followup_active,"actual native strike, only one linked strike")
	h.source.take_damage(h.source.hp+1)
	_check(not h.running and h.slowed.is_empty() and is_equal_approx(hit.wave_move_speed_multiplier,0.8) and not h.source_held and h.cleaver.combat_started,"partner death synchronously restores victim")
	await _back()
	b = await _open("C",0,"bare_duo")
	if b == null:
		return
	h = b.diversity_hazard
	_fixture(b)
	h.start()
	h.advance(h.FIRST_DELAY)
	_check(h.phase == h.WARN,"miss fixture started")
	for actor: BattleUnit in b.units:
		if actor.team == 0:
			actor.position = Vector2(250,419)
	h.advance(h.WARNING_SECONDS)
	_check(h.phase == h.RECOVER and h.last_hits == 0 and h.followup_starts == 0 and h.cleaver.combat_started,"empty circle cannot trigger linked attack")
	h.advance(h.NET_SECONDS)
	_fixture(b)
	h.advance(h.REST_SECONDS)
	_check(h.phase == h.WARN,"second prepared warning")
	var source: BattleUnit = h.source
	h.cleaver.take_damage(h.cleaver.hp+1)
	h.advance(10.0)
	_check(not h.running and h.cancellations == 1 and h.records.back().status == "cancelled" and source.combat_started and not h.cleaver_held and not h.source_held and h.followup_starts == 0,"cleaver death while preparing releases source and cancels")
	await _back()

func _terminal_boundary() -> void:
	# Controlled lethal native strike, not a natural result. Verify the
	# pending diagnostic record survives synchronous terminal cleanup.
	var b := await _open("C",0,"inherited_solo")
	if b == null:
		return
	var h: Node2D = b.diversity_hazard
	var ranger := _actor(b,"ranger")
	for actor: BattleUnit in b.units:
		actor.combat_started = true
		actor.attack_cooldown = 0.0
		if actor.team == 1:
			actor.position = Vector2(950,415)
	h.source.position = Vector2(850,412)
	h.cleaver.position = Vector2(760,376)
	ranger.position = Vector2(650,376)
	ranger.hp = 1.0
	h.start()
	h.advance(h.FIRST_DELAY)
	_check(h.phase == h.WARN,"terminal fixture warning")
	ranger.position = h.locked_point
	h.advance(h.WARNING_SECONDS)
	_check(h.followup_active and h.followup_target == ranger and ranger.hp == 1.0,"terminal fixture actual catch without damage")
	h.cleaver._attack_target()
	_check(b.battle_finished and not state.last_battle_won and not h.running and not h.followup_active and h.slowed.is_empty() and not h.source_held and not h.cleaver_held,"lethal native contact cleans terminal state")
	_check(h.records[0].strikes.size() == 1 and h.records[0].strikes[0].loss == 1.0 and h.linked_cleaver_hits == 1 and h.linked_cleaver_damage == 1.0,"true lethal diagnostic survives cleanup")
	h.advance(20.0)
	_check(h.linked_cleaver_hits == 1 and not ranger.combat_started and not h.cleaver.combat_started and not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(),"no post-terminal damage or save")
	await _back()

func _extra_plan(b: Control,plan: String) -> void:
	if plan not in ["compact_hold","spread_hold"]:
		return
	var heroes: Array[BattleUnit] = []
	for a: BattleUnit in b.units:
		if a.team == 0 and a.visual_role != "jack":
			heroes.append(a)
	for i in range(heroes.size()):
		var a := heroes[i]
		var region: Rect2 = a.placement_regions[0]
		var y := region.get_center().y
		if plan == "spread_hold":
			y = region.position.y+a.body_radius+1.0 if i%2 == 0 else region.end.y-a.body_radius-1.0
		var desired := Vector2(region.end.x-a.body_radius-1.0-56.0*i,y)
		a.position = a._clamp_to_placement_regions(desired)
		_check(a.placement_enabled and a.position == desired,"actual legal "+plan)
		b.combat_plan_controller.plans[a.visual_role].orders.assign([presets.step("defense","nearest","time",3),presets.step("assault")])

func _begin_observation(b: Control) -> void:
	motion_ok = true
	ownership_ok = true
	last_phase = -1
	last_position = b.diversity_hazard.cleaver.position

func _observe_frame(b: Control) -> void:
	if not b.staged_net:
		return
	var h: Node2D = b.diversity_hazard
	if h.phase == h.WARN:
		ownership_ok = ownership_ok and h.source_held and h.cleaver_held and not h.source.combat_started and not h.cleaver.combat_started
		var point := Vector2(h.active.source[0],h.active.source[1])
		motion_ok = motion_ok and h.source.position.distance_to(point) < 0.01
		if last_phase == h.WARN:
			motion_ok = motion_ok and h.cleaver.position.distance_to(last_position) <= h.active.speed/60.0+0.1
	last_phase = h.phase
	last_position = h.cleaver.position

func _extra_row(b: Control,candidate: String) -> Dictionary:
	if candidate != "C":
		return {}
	var h: Node2D = b.diversity_hazard
	_check(ownership_ok and motion_ok and not h.source_held and not h.cleaver_held and h.warning_native_hits == 0,"bounded staging, source anchored, no early native strike or held flag leak")
	_check(h.records.size() == h.warnings and h.warnings == h.resolves+h.cancellations,"all warnings resolve/cancel once")
	var valid := true
	var caught := 0
	var strikes := 0
	var loss := 0.0
	var total_stage := 0.0
	for record: Dictionary in h.records:
		var from := Vector2(record.stage_start[0],record.stage_start[1])
		var goal := Vector2(record.stage_goal[0],record.stage_goal[1])
		var final := Vector2(record.stage_final[0],record.stage_final[1])
		var center := Vector2(record.center[0],record.center[1])
		var aim_at := Vector2(record.aim_at[0],record.aim_at[1])
		var source := Vector2(record.source[0],record.source[1])
		var radius: float = h.cleaver.body_radius
		valid = valid and record.aim != "jack" and source.distance_to(center) <= h.MAX_THROW+0.01 and aim_at.distance_to(center) <= h.AIM_LEAD+0.01 and record.cooldown <= h.READY_COOLDOWN+0.001
		valid = valid and final.distance_to(final.clamp(h.bounds.position+Vector2.ONE*radius,h.bounds.end-Vector2.ONE*radius)) < 0.01 and record.staged <= from.distance_to(goal)+0.01 and absf(record.staged-from.distance_to(final)) < 0.05 and record.staged <= record.speed*h.WARNING_SECONDS+0.01
		total_stage += record.staged
		if record.status == "cancelled":
			valid = valid and record.resolve_time < 0 and record.caught.is_empty() and record.strikes.is_empty() and record.linked.is_empty()
			continue
		valid = valid and record.status == "resolved" and record.resolve_time-record.warning_time >= h.WARNING_SECONDS-0.001 and record.strikes.size() <= 1
		var roles: Array = []
		for target: Dictionary in record.caught:
			valid = valid and center.distance_to(Vector2(target.point[0],target.point[1])) <= h.NET_RADIUS+0.01 and target.role not in roles
			roles.append(target.role)
			caught += 1
		if not record.linked.is_empty():
			valid = valid and record.linked in roles and record.linked != "jack"
		for strike: Dictionary in record.strikes:
			var attacker := Vector2(strike.attacker[0],strike.attacker[1])
			var victim := Vector2(strike.victim[0],strike.victim[1])
			valid = valid and strike.role == record.linked and strike.role in roles and strike.loss > 0 and attacker.distance_to(victim) <= strike.range+0.01 and strike.time >= record.resolve_time and strike.time-record.resolve_time <= h.NET_SECONDS+0.001
			strikes += 1
			loss += strike.loss
	_check(valid,"fixed net geometry, clamped actual movement, real in-range one linked strike")
	_check(caught == h.hits and strikes == h.linked_cleaver_hits and is_equal_approx(loss,h.linked_cleaver_damage) and is_equal_approx(total_stage,h.staged_distance),"exact caught/staged/strike telemetry")
	return {"records":h.records.duplicate(true),"staged_distance":h.staged_distance,"stage_interrupts":h.stage_interrupts,"warning_native_hits":h.warning_native_hits}

func _triple(profile: String,formation: int,plan: String) -> bool:
	var a := await _natural("A",formation,profile,plan)
	var b := await _natural("B",formation,profile,plan)
	var c := await _natural("C",formation,profile,plan)
	if a.is_empty() or b.is_empty() or c.is_empty():
		return false
	_check(a.heroes == b.heroes and a.heroes == c.heroes and a.enemies == b.enemies and a.enemies == c.enemies,"matched actual builds and formations")
	_check(a.starts == 0 and a.linked_cleaver_hits == 0,"baseline cannot link")
	return true

func _run() -> void:
	audit_prefix = "DIVERSITY22"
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
		elif row.id == "diversity22:weavers_staged":
			entries.C = row
	_check(entries.size() == 3,"three isolated routes")
	if entries.size() != 3:
		quit(1)
		return
	await _c_boundary()
	await _terminal_boundary()
	var triples := 0
	for profile: String in PROFILES:
		for formation in [0,1,2,3]:
			for plan in ["assault","focus_net"]:
				triples += int(await _triple(profile,formation,plan))
	for profile in ["bare_duo","inherited_wounded_trio","inherited_mid_trio"]:
		for formation in [0,2]:
			for plan in ["compact_hold","spread_hold"]:
				triples += int(await _triple(profile,formation,plan))
	_check(triples == 44 and cases.size() == 132,"44 complete A/B/C triples")
	_check(cases.any(func(r: Dictionary) -> bool: return r.candidate == "C" and r.linked_cleaver_hits > 0),"actual natural linked strike")
	_check(cases.any(func(r: Dictionary) -> bool: return r.candidate == "C" and r.resolves > 0 and r.caught == 0),"natural miss")
	print(audit_prefix+"_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"cases":cases.size(),"triples":triples}))
	quit(0 if failures == 0 else 1)
