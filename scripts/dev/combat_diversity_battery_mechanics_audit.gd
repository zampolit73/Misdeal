extends "res://scripts/dev/combat_diversity_caravan_audit.gd"
## Natural matched comparisons on identical art, authentic recorded late-Act-I
## builds, and separate controlled geometry / cancellation fixtures.
const FIXTURES := "res://docs/qa/act2_pressure_2026-12-02/inherited_profiles.json"
const PLATE := "res://assets/pixel/battle/arenas/qa_combat_diversity_battery/b.webp"
const BUILD_ARRAYS := ["hero_upgrade_ids","artifact_ids","rescue_scar_roles"]
const BUILD_VALUES := ["party_hp_bonus","party_damage_bonus","last_deal_hp_penalty",
	"event_outcomes","wizard_debt_active","wizard_mark_danger_active","starting_style","oath_rank","hero_fates"]
var recorded: Dictionary
var profile := "bare"
var expected_hp: Dictionary = {}

func _prepare_extra_profile() -> void:
	if profile == "bare":
		return
	var source: Dictionary = recorded.solo.act1_victory if profile == "late_act1_solo" else recorded.trio.act1_victory
	for key: String in BUILD_ARRAYS:
		var dest: Array = state.get(key)
		dest.assign(source.build[key])
	for key: String in BUILD_VALUES:
		var value: Variant = source.build[key]
		if key in ["party_hp_bonus","party_damage_bonus","last_deal_hp_penalty"]:
			value = float(value)
		if key == "oath_rank":
			value = int(value)
		state.set(key,value.duplicate(true) if value is Dictionary else value)
	expected_hp = source.hp.duplicate(true)
	state.hero_current_hp = expected_hp.duplicate(true)
	state.clamp_party_health()

func _open(candidate: String, formation: int, party: Array) -> Control:
	var entry: Dictionary = entries[candidate].duplicate(true)
	entry.variant = formation
	seed(CASE_SEED)
	var roles := party.filter(func(role: String) -> bool: return role != "jack")
	var ok: bool = session.launch_entry(entry, {"roles":roles,"gold":200,"upgrades":false,"recruitment":true})
	_check(ok,"actual F6 launch")
	if not ok:
		return null
	if "jack" in party:
		state.set_event_outcome("jack","recruited")
	_prepare_extra_profile()
	var b := await _wait_scene(entry.scene) as Control
	_check(is_instance_valid(b) and is_instance_valid(b.diversity_hazard),"actual Battle and hazard mounted")
	if not is_instance_valid(b):
		return null
	_check(b.enemy_formation_variant == formation and b.units.size() == party.size()+3 and state.has_jack_companion() == ("jack" in party),"actual formation and roster")
	_check(b.mechanic_variant == candidate and b.diversity_hazard.variant == candidate and b.diversity_hazard.source.visual_role == "bone_archer","mechanical isolation and crew")
	_check(b.battle_backdrop.texture.resource_path == PLATE and b.preview_selected and b.battle_backdrop.living_profile_id.is_empty() and b.battle_backdrop.living_material == null and b.battle_backdrop.material == null,"exact chosen artwork / no inherited mask")
	_check(b.isolated_encounter_review and b.combat_plan_controller.editable() and not state.has_active_card() and save.shared.path.is_empty(),"isolated editable plan")
	_check(b.last_rite_controller == null and b.units.all(func(u: BattleUnit) -> bool: return is_instance_valid(u.art_sprite) and u.art_sprite.texture != null),"actual units, no Last Rite")
	if profile != "bare":
		for actor: BattleUnit in b.units:
			if actor.team == 0 and actor.visual_role != "jack":
				_check(is_equal_approx(actor.hp,minf(float(expected_hp[actor.visual_role]),actor.max_hp)) and is_equal_approx(actor.hp,state.get_hero_current_hp(actor.visual_role)),"actual recorded late Act I HP")
	return b

func _boundary() -> void:
	var b := await _open("c",0,["knight","ranger","mage","jack"])
	if b == null:
		return
	var h: Node2D = b.diversity_hazard
	var knight := _role(b,"knight")
	var ranger := _role(b,"ranger")
	var mage := _role(b,"mage")
	var jack := _role(b,"jack")
	for actor: BattleUnit in b.units:
		actor.combat_started = true
	h.source.position = Vector2(1000,340)
	knight.position = Vector2(750,340)
	ranger.position = Vector2(510,405)
	mage.position = Vector2(630,340)
	jack.position = Vector2(390,340)
	var start := _snapshot(b)
	h.start()
	h.advance(h.INITIAL_DELAY)
	_check(h.phase == h.WARN and h.held and not h.source.combat_started and h.locked_point == knight.position,"nearest human locks lane, source held")
	h.advance(h.WARNING_SECONDS-0.01)
	_check(h.resolves == 0 and _snapshot(b) == start,"no early damage or motion")
	h.advance(0.02)
	_check(h.hits == 3 and h.resolves == 1 and h.cycles[0].contacts.size() == 3 and h.cycles[0].safe[0].role == "ranger","one bolt per actual occupant including Jack")
	_check(is_equal_approx(ranger.hp,start[1].hp) and h.held and not h.source.combat_started,"safe opposite lane and ownership through impact")
	_check(h.cycles[0].contacts.any(func(hit: Dictionary) -> bool: return hit.role == "jack" and hit.loss > 0),"Jack contact is real damage")
	h.advance(h.IMPACT_SECONDS)
	_check(h.phase == h.WAIT and not h.held and h.source.combat_started and h.source.attack_cooldown >= h.source.attack_interval,"return to native control and native cooldown")
	h.advance(h.REST_SECONDS)
	_check(h.phase == h.WARN and h.held,"second committed warning")
	h.source.take_damage(h.source.hp+1)
	_check(not h.running and not h.held and not h.source.combat_started and h.cancellations == 1 and h.cycles[1].status == "cancelled","real source death cancels and cannot revive")
	h.advance(10)
	_check(h.hits == 3 and h.resolves == 1,"no late contacts from dead crew")
	await _back()

func _terminal_death() -> void:
	var b := await _open("c",0,["ranger","jack"])
	if b == null:
		return
	var h: Node2D = b.diversity_hazard
	for actor: BattleUnit in b.units:
		actor.combat_started = true
	var ranger := _role(b,"ranger")
	var jack := _role(b,"jack")
	h.source.position = Vector2(1000,340)
	ranger.position = Vector2(750,340)
	jack.position = Vector2(630,340)
	ranger.hp = 1.0
	var jhp := jack.hp
	h.start()
	h.advance(h.INITIAL_DELAY)
	h.advance(h.WARNING_SECONDS+0.01)
	_check(b.battle_finished and not state.last_battle_won and not h.running and not h.held and not h.source.combat_started,"synchronous terminal cleanup")
	_check(h.hits == 1 and h.cycles[0].contacts[0].role == "ranger" and is_equal_approx(h.bolt_damage,1.0) and jack.hp == jhp,"terminal first hit recorded, no late Jack damage")
	h.advance(10)
	_check(h.hits == 1 and jack.hp == jhp and not state.has_active_card() and save.shared.path.is_empty(),"no late hit or save")
	await _back()

func _opening(b: Control, formation: int, policy: String) -> void:
	var controller: Node = b.combat_plan_controller
	PRESETS.apply(controller.plans,"hunt" if policy == "hunt" else "assault")
	if policy not in ["packed","spread"]:
		return
	var heroes: Array[BattleUnit] = []
	for actor: BattleUnit in b.units:
		if actor.team == 0 and actor.visual_role != "jack":
			heroes.append(actor)
	for i in range(heroes.size()):
		var actor := heroes[i]
		var area: Rect2 = actor.placement_regions[0]
		var y: float = area.get_center().y
		if policy == "spread":
			var top := (i+formation)%2 == 0
			y = area.position.y+actor.body_radius+1.0 if top else area.end.y-actor.body_radius-1.0
		var desired := Vector2(area.end.x-actor.body_radius-1.0-65.0*i,y)
		actor.position = actor._clamp_to_placement_regions(desired)
		_check(actor.placement_enabled and actor.position == desired,"actual legal prepared position")
		controller.plans[actor.visual_role].orders.assign([PRESETS.step("defense","nearest","time",4),PRESETS.step("assault")])

func _natural(candidate: String, formation: int, party: Array, policy: String) -> Dictionary:
	var b := await _open(candidate,formation,party)
	if b == null:
		return {}
	_opening(b,formation,policy)
	var h: Node2D = b.diversity_hazard
	var start := _snapshot(b)
	var artifacts: Array = state.artifact_ids.duplicate()
	var upgrades: Array = state.hero_upgrade_ids.duplicate()
	b.combat_plan_controller.start_planned_battle()
	var ownership_ok := true
	for frame in range(6000):
		await _frame()
		if b.battle_finished:
			break
		if candidate == "c" and h.running and h.phase != h.WAIT:
			ownership_ok = ownership_ok and h.held and not h.source.combat_started
	_check(b.battle_finished,"natural finish")
	_check(not h.running and h.phase == h.WAIT and not h.held and not h.source.combat_started,"terminal cleanup")
	_check(ownership_ok and h.ordinary_during_hold == 0,"no native attack overlapping C")
	_check(h.warnings == h.resolves+h.cancellations and h.cycles.size() == h.warnings,"every warning accounted once")
	var valid := true
	var hits := 0
	var misses := 0
	var multi := 0
	var damage := 0.0
	var first_damage := 0.0
	for cycle: Dictionary in h.cycles:
		var lock := Vector2(cycle.lock[0],cycle.lock[1])
		var lane := Rect2(cycle.lane[0],cycle.lane[1],cycle.lane[2],cycle.lane[3])
		valid = valid and lane == Rect2(h.bounds.position.x,lock.y-h.HALF_LANE,h.bounds.size.x,2*h.HALF_LANE).intersection(h.bounds)
		if cycle.status == "cancelled":
			valid = valid and cycle.resolve_time < 0 and cycle.contacts.is_empty()
			continue
		valid = valid and cycle.status == "resolved" and cycle.resolve_time-cycle.warning_time >= h.WARNING_SECONDS-0.018
		if cycle.release_time >= 0:
			valid = valid and cycle.release_time-cycle.resolve_time >= h.IMPACT_SECONDS-0.018
		var roles: Array = []
		for hit: Dictionary in cycle.contacts:
			valid = valid and hit.role not in roles and hit.role in party and lane.has_point(Vector2(hit.point[0],hit.point[1])) and hit.loss >= 0
			roles.append(hit.role)
			hits += 1
			damage += hit.loss
			if cycle == h.cycles[0]:
				first_damage += hit.loss
		for safe: Dictionary in cycle.safe:
			valid = valid and safe.role not in roles and not lane.has_point(Vector2(safe.point[0],safe.point[1]))
		misses += int(roles.is_empty())
		multi += int(roles.size()>1)
	_check(valid and hits == h.hits and is_equal_approx(damage,h.bolt_damage),"actual fixed geometry and contact/loss accounting")
	_check(not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(),"no campaign reward/save")
	if candidate == "a":
		_check(h.warnings == 0 and h.hits == 0 and h.cycles.is_empty(),"ordinary-only baseline")
	var loss := {}
	var final_hp := {}
	var total := 0.0
	for i in range(b.units.size()):
		var actor: BattleUnit = b.units[i]
		if actor.team == 0:
			final_hp[actor.visual_role] = actor.hp
			var value: float = start[i].hp-actor.hp
			loss[actor.visual_role] = value
			if actor.visual_role != "jack":
				total += value
	var row := {"candidate":candidate,"formation":formation,"party":party,"profile":profile,"policy":policy,"seed":CASE_SEED,
		"start":start,"win":state.last_battle_won,"seconds":b.combat_elapsed,"hp_loss":total,"hero_loss":loss,"end_hp":final_hp,
		"warnings":h.warnings,"resolves":h.resolves,"cancellations":h.cancellations,"contacts":h.hits,"misses":misses,"multi":multi,
		"bolt_damage":h.bolt_damage,"first_bolt_damage":first_damage,"ordinary_hits":h.ordinary_hits,"ordinary_damage":h.ordinary_damage,
		"cycles":h.cycles.duplicate(true),"artifact_ids":artifacts,"upgrade_ids":upgrades}
	rows.append(row)
	print(audit_prefix+"_CASE "+JSON.stringify(row))
	await _back()
	return row

func _triple(formation: int, party: Array, policy: String) -> bool:
	var a := await _natural("a",formation,party,policy)
	var b := await _natural("b",formation,party,policy)
	var c := await _natural("c",formation,party,policy)
	if a.is_empty() or b.is_empty() or c.is_empty():
		return false
	_check(a.start == b.start and a.start == c.start and a.artifact_ids == b.artifact_ids and a.artifact_ids == c.artifact_ids and a.upgrade_ids == b.upgrade_ids and a.upgrade_ids == c.upgrade_ids,"matched start and build")
	return true

func _run() -> void:
	audit_prefix = "DIVERSITY23"
	state = root.get_node("RunState")
	save = load("res://scripts/core/run_save_service.gd")
	recorded = JSON.parse_string(FileAccess.get_file_as_string(FIXTURES))
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session = hub.session
	for row: Dictionary in hub.get_entries():
		if str(row.id).begins_with("diversity23:battery_"):
			entries[str(row.id).right(1)] = row
	_check(entries.size() == 3,"three isolated mechanical routes")
	if entries.size() != 3:
		quit(1)
		return
	await _boundary()
	await _terminal_death()
	var triples := 0
	for party: Array in PARTIES:
		for formation in [0,1]:
			for policy in ["packed","spread"]:
				triples += int(await _triple(formation,party,policy))
	for party: Array in [["knight"],["ranger"],["knight","mage"],["knight","ranger","mage"]]:
		for formation in [0,1]:
			triples += int(await _triple(formation,party,"hunt"))
	for party: Array in [["ranger"],["knight","ranger","mage"]]:
		for formation in [0,1]:
			triples += int(await _triple(formation,party,"assault"))
	for p in ["late_act1_solo","late_act1_wounded_trio"]:
		profile = p
		var source: Dictionary = recorded.solo.act1_victory if p == "late_act1_solo" else recorded.trio.act1_victory
		var party: Array = source.party.duplicate()
		if source.build.event_outcomes.get("jack","") == "recruited":
			party.append("jack")
		for formation in [0,1]:
			for policy in ["packed","spread","hunt"]:
				triples += int(await _triple(formation,party,policy))
	_check(triples == 56 and rows.size() == 168,"56 complete mechanical A/B/C triples")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "c" and r.contacts > 0 and r.ordinary_hits > 0),"natural C bolt and resumed native combat")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "c" and r.misses > 0),"natural C miss")
	print(audit_prefix+"_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"cases":rows.size(),"triples":triples}))
	quit(0 if failures == 0 else 1)
