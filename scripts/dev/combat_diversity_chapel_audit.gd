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
var audit_prefix := "DIVERSITY18"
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
	_check(is_instance_valid(b) and is_instance_valid(b.chapel_light),"actual Battle and tactics mounted")
	if not is_instance_valid(b):
		return null
	_check(b.enemy_formation_variant == formation and b.units.size() == party.size()+3 and state.has_jack_companion() == ("jack" in party),"party and formation")
	var h: Node2D = b.chapel_light
	_check(is_instance_valid(h.source) and h.source.visual_role == "funeral_priest" and h.enabled == (candidate != "a"),"exact source stand-in and mode")
	_check(h.next_lane == formation and b.last_rite_controller == null,"first band matches formation; no Last Rite")
	_check(h.source.show_enemy_name and h.source.name_label.visible,"explicit visible QA role")
	_check(b.isolated_encounter_review and b.combat_plan_controller.editable() and not state.has_active_card() and save.shared.path.is_empty(),"isolated editable planner")
	_verify_extra_profile(b)
	return b

# Only the new matrix supplies recorded builds and cadence metadata.
func _prepare_extra_profile() -> void:
	pass

func _verify_extra_profile(_battle: Control) -> void:
	pass

func _extra_row(_battle: Control, _candidate: String) -> Dictionary:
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
	var h: Node2D = b.chapel_light
	var knight := _role(b,"knight")
	var ranger := _role(b,"ranger")
	var mage := _role(b,"mage")
	var jack := _role(b,"jack")
	var enemy: BattleUnit
	for actor: BattleUnit in b.units:
		actor.combat_started = true
		if actor.team == 1 and actor != h.source:
			enemy = actor
	var upper: Rect2 = h.lane_rect(0)
	var lower: Rect2 = h.lane_rect(1)
	var up := upper.get_center().y
	var down := lower.get_center().y
	knight.position = Vector2(430,up)
	ranger.position = Vector2(510,down)
	mage.position = Vector2(350,down)
	jack.position = Vector2(650,up)
	enemy.position = Vector2(800,up)
	var knight_hp := knight.hp
	var ranger_hp := ranger.hp
	var mage_hp := mage.hp
	var jack_hp := jack.hp
	var enemy_hp := enemy.hp
	h.start()
	h.advance(h.FIRST_DELAY)
	_check(h.phase == h.WARN and h.active_lane == 0 and h.warnings == 1 and h.held and not h.source.combat_started,"warning, fixed first band, held source")
	_check(upper.end.y == lower.position.y and h.bounds.encloses(upper) and h.bounds.encloses(lower) and not upper.intersects(lower),"exact nonoverlapping floor partition")
	_check(h.contains(upper.position) and not h.contains(Vector2(upper.position.x,upper.end.y)) and not h.contains(upper.position-Vector2(1,0)),"exact half-open lane boundaries")
	h.advance(h.WARNING_SECONDS-0.01)
	_check(h.pulses == 0 and knight.hp == knight_hp and jack.hp == jack_hp,"full warning without early damage")
	h.advance(0.02)
	_check(h.phase == h.ACTIVE and h.pulses == 1 and h.hits == 2 and knight.hp < knight_hp and jack.hp < jack_hp and ranger.hp == ranger_hp and mage.hp == mage_hp and enemy.hp == enemy_hp,"first pulse hits current living hero and pet only")
	# Occupants genuinely change between pulses; no permanent mark or damage from warning.
	knight.position = Vector2(430,down)
	jack.position = Vector2(650,down)
	mage.position = Vector2(350,up)
	var k1 := knight.hp
	var j1 := jack.hp
	h.advance(h.PULSE_INTERVAL-0.01)
	_check(h.pulses == 1 and mage.hp == mage_hp,"separate pulse spacing")
	h.advance(0.02)
	_check(h.pulses == 2 and h.hits == 3 and mage.hp < mage_hp and knight.hp == k1 and jack.hp == j1,"second pulse samples new occupants")
	mage.position = Vector2(350,down)
	h.advance(h.PULSE_INTERVAL)
	_check(h.phase == h.RECOVER and h.pulses == 3 and h.completed == 1 and h.empty_pulses == 1 and h.held and h.flash > 0.0 and h.active_lane == 0,"third empty pulse, visible final flash and recover")
	_check(is_equal_approx(h.damage_dealt,knight_hp-knight.hp+mage_hp-mage.hp+jack_hp-jack.hp) and h.ordinary_hits == 0,"actual pulse loss, no extra normal attacks")
	h.advance(h.RECOVERY_SECONDS)
	_check(h.phase == h.WAIT and h.source.combat_started and not h.held and h.source.attack_cooldown >= h.source.attack_interval,"safe release with cooldown")
	h.advance(h.REST_SECONDS)
	_check(h.phase == h.WARN and h.active_lane == 1 and h.next_lane == 0 and h.warnings == 2,"true deterministic alternation")
	h.source.take_damage(10000.0,"knight",knight.position,knight)
	var hp_after := mage.hp
	h.advance(5.0)
	_check(not h.running and not h.held and h.active_lane == -1 and h.pulses == 3 and h.cancellations == 1 and h.cycles[1].status == "cancelled" and not h.source.combat_started and mage.hp == hp_after,"servant death during warning cancels all future pulses")
	for actor: BattleUnit in b.units:
		actor.combat_started = false
	await _back()

func _active_death() -> void:
	var b := await _open("b",1,["knight","mage"])
	if b == null:
		return
	var h: Node2D = b.chapel_light
	var knight := _role(b,"knight")
	var mage := _role(b,"mage")
	for actor: BattleUnit in b.units:
		actor.combat_started = true
	knight.position = h.lane_rect(1).get_center()
	mage.position = h.lane_rect(0).get_center()
	h.start()
	h.advance(h.FIRST_DELAY)
	h.advance(h.WARNING_SECONDS)
	_check(h.pulses == 1 and h.hits == 1 and h.phase == h.ACTIVE,"actual lower lane first pulse")
	h.source.take_damage(10000.0,"knight",knight.position,knight)
	var hp := knight.hp
	h.advance(5.0)
	_check(not h.running and h.interruptions == 1 and h.cycles[0].status == "interrupted" and h.cycles[0].reason == "servant_died" and h.pulses == 1 and knight.hp == hp and not h.source.combat_started,"death between pulses interrupts without late tick")
	for actor: BattleUnit in b.units:
		actor.combat_started = false
	await _back()

func _terminal_death() -> void:
	# Controlled fixture, not a natural result: last human dies mid-pulse.
	# Jack must not be damaged by a later iteration of that terminal pulse.
	var b := await _open("b",0,["ranger","jack"])
	if b == null:
		return
	var h: Node2D = b.chapel_light
	var ranger := _role(b,"ranger")
	var jack := _role(b,"jack")
	var zone: Rect2 = h.lane_rect(0)
	for actor: BattleUnit in b.units:
		actor.combat_started = true
	ranger.position = zone.get_center()
	jack.position = zone.get_center()+Vector2(70,0)
	ranger.hp = 1.0
	var jack_hp := jack.hp
	h.start()
	h.advance(h.FIRST_DELAY)
	h.advance(h.WARNING_SECONDS)
	_check(b.battle_finished and not state.last_battle_won and not h.running and not h.held and h.active_lane == -1,"actual isolated terminal defeat cancels the controller synchronously")
	_check(h.pulses == 1 and h.hits == 1 and h.interruptions == 1 and h.cycles[0].pulses[0].victims[0].role == "ranger" and jack.hp == jack_hp,"one terminal contact, no later victim in same pulse")
	h.advance(10.0)
	_check(h.pulses == 1 and jack.hp == jack_hp and not h.source.combat_started and not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(),"no late damage, reward or save after defeat")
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
		var lane := formation if policy == "lit" else 1-formation
		var y := region.position.y+actor.body_radius+1.0 if lane == 0 else region.end.y-actor.body_radius-1.0
		var desired := Vector2(region.end.x-actor.body_radius-1.0-55.0*i,y)
		if policy == "hunt":
			var order := PRESETS.step("hunt","support")
			order.target = weakref(b.chapel_light.source)
			controller.plans[actor.visual_role].orders.assign([order])
		else:
			controller.plans[actor.visual_role].orders.assign([PRESETS.step("defense","nearest","time",3),PRESETS.step("assault")])
		actor.position = actor._clamp_to_placement_regions(desired)
		_check(actor.placement_enabled and actor.position == desired and b.chapel_light.lane_rect(lane).has_point(actor.position),"actual legal chosen band "+actor.visual_role)

func _natural(candidate: String, formation: int, party: Array, policy: String) -> Dictionary:
	var b := await _open(candidate,formation,party)
	if b == null:
		return {}
	_opening(b,formation,policy)
	var h: Node2D = b.chapel_light
	var start := _snapshot(b)
	b.combat_plan_controller.start_planned_battle()
	var held_ok := true
	var normal_at_warning := 0
	var last_phase: int = h.WAIT
	for frame in range(6000):
		await _frame()
		if b.battle_finished:
			break
		if h.phase != h.WAIT:
			if last_phase == h.WAIT:
				normal_at_warning = h.ordinary_hits
			held_ok = held_ok and h.held and is_instance_valid(h.source) and not h.source.combat_started and h.ordinary_hits == normal_at_warning
		last_phase = h.phase
	_check(b.battle_finished,"natural finish")
	_check(not h.running and h.phase == h.WAIT and h.active_lane == -1 and not h.held,"terminal cleanup")
	_check(held_ok,"no native attack while special owns the source")
	_check(h.warnings == h.completed+h.cancellations+h.interruptions and h.cycles.size() == h.warnings,"each warning resolves once")
	var count_pulses := 0
	var count_hits := 0
	var count_empty := 0
	var total_damage := 0.0
	var geometry_ok := true
	var sequence_ok := true
	var first_damage := 0.0
	for i in range(h.cycles.size()):
		var cycle: Dictionary = h.cycles[i]
		var lane: int = cycle.lane
		sequence_ok = sequence_ok and lane == ((formation+i)%2) and cycle.status in ["completed","cancelled","interrupted"]
		sequence_ok = sequence_ok and cycle.pulses.size() <= h.PULSE_COUNT and (cycle.status != "completed" or cycle.pulses.size() == h.PULSE_COUNT) and (cycle.status != "cancelled" or cycle.pulses.is_empty())
		var band: Rect2 = h.lane_rect(lane)
		for j in range(cycle.pulses.size()):
			var pulse: Dictionary = cycle.pulses[j]
			sequence_ok = sequence_ok and pulse.index == j
			var previous: float = cycle.warning_time if j == 0 else cycle.pulses[j-1].time
			var delay: float = h.WARNING_SECONDS if j == 0 else h.PULSE_INTERVAL
			sequence_ok = sequence_ok and pulse.time-previous >= delay-0.0001
			count_pulses += 1
			count_hits += pulse.victims.size()
			count_empty += int(pulse.victims.is_empty())
			var roles: Array = []
			for victim: Dictionary in pulse.victims:
				geometry_ok = geometry_ok and band.has_point(Vector2(victim.position[0],victim.position[1])) and victim.loss >= 0.0 and victim.role not in roles
				total_damage += victim.loss
				if i == 0:
					first_damage += victim.loss
				roles.append(victim.role)
			for safe: Dictionary in pulse.safe:
				geometry_ok = geometry_ok and not band.has_point(Vector2(safe.position[0],safe.position[1])) and safe.loss == 0.0 and safe.role not in roles
				roles.append(safe.role)
	_check(sequence_ok and geometry_ok,"alternating exact floor, minimum timing and unique occupants for each pulse")
	_check(count_pulses == h.pulses and count_hits == h.hits and count_empty == h.empty_pulses and is_equal_approx(total_damage,h.damage_dealt),"per-pulse true loss accounting")
	_check(not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(),"no reward/save/progress")
	if candidate == "a":
		_check(h.warnings == 0 and h.pulses == 0 and h.cycles.is_empty(),"A ordinary attacks only")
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
		"warnings":h.warnings,"completed":h.completed,"cancellations":h.cancellations,"interruptions":h.interruptions,
		"pulses":h.pulses,"hits":h.hits,"empty_pulses":h.empty_pulses,"light_damage":h.damage_dealt,"first_cycle_damage":first_damage,
		"ordinary_hits":h.ordinary_hits,"ordinary_damage":h.ordinary_damage,"cycles":h.cycles.duplicate(true)}
	row.merge(_extra_row(b,candidate))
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
		if str(row.id).begins_with("diversity18:chapel_"):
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
			for policy in ["lit","shadow"]:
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
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.hits > 0 and r.light_damage > 0.0),"actual natural pulse damage")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.empty_pulses > 0),"natural empty pulse")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.completed > 0 and r.warnings > 1 and r.cycles[1].pulses.size() > 0),"natural both bands actually pulse")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "b" and r.cycles.any(func(c: Dictionary) -> bool: return c.pulses.any(func(p: Dictionary) -> bool: return p.victims.size() > 1))),"natural simultaneous multi-occupant hit")
	# Same party/formation and identical hold→assault plan on opposite legal
	# sides. This is natural counterplay evidence, not a guaranteed dodge.
	var shadow_pairs := 0
	var shadow_helped := 0
	for lit: Dictionary in rows:
		if lit.candidate != "b" or lit.policy != "lit":
			continue
		for shade: Dictionary in rows:
			if shade.candidate == "b" and shade.policy == "shadow" and shade.party == lit.party and shade.formation == lit.formation:
				shadow_pairs += 1
				shadow_helped += int(shade.first_cycle_damage < lit.first_cycle_damage)
				break
	_check(shadow_pairs == 16 and shadow_helped == 16,"natural shade reduces first-cycle light damage in all 16 matched openings")
	_check(pairs == 40 and rows.size() == 80,"40 complete A/B pairs")
	print("DIVERSITY18_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"cases":rows.size(),"pairs":pairs}))
	quit(0 if failures == 0 else 1)
