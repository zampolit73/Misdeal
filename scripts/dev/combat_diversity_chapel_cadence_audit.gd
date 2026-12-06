extends "res://scripts/dev/combat_diversity_chapel_audit.gd"
## Matched real A/B/C; the only mechanic change is post-recovery native time.
const FIXTURES := "res://docs/qa/act2_pressure_2026-12-02/inherited_profiles.json"
const BUILD_ARRAYS := ["hero_upgrade_ids","artifact_ids","rescue_scar_roles"]
const BUILD_VALUES := ["party_hp_bonus","party_damage_bonus","last_deal_hp_penalty",
	"event_outcomes","wizard_debt_active","wizard_mark_danger_active","starting_style","oath_rank","hero_fates"]
const C_REST := 3.0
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

func _verify_extra_profile(b: Control) -> void:
	_check(is_equal_approx(b.chapel_light.rest_seconds,b.native_rest_seconds),"scene native rest is mounted")
	if profile != "bare":
		for actor: BattleUnit in b.units:
			if actor.team == 0 and actor.visual_role != "jack":
				_check(is_equal_approx(actor.hp,minf(float(expected_hp[actor.visual_role]),actor.max_hp)) and is_equal_approx(actor.hp,state.get_hero_current_hp(actor.visual_role)),"actual recorded late Act I HP")

func _extra_row(b: Control, candidate: String) -> Dictionary:
	var h: Node2D = b.chapel_light
	_check(is_equal_approx(h.rest_seconds,C_REST if candidate == "c" else h.REST_SECONDS),"exact cadence variant only")
	_check(h.native_release_times.size() <= h.completed,"no native release before completed recovery")
	var valid: bool = h.warning_points.size() == h.warnings and h.native_release_points.size() == h.native_release_times.size()
	var between := 0.0
	var segments: Array[Dictionary] = []
	for i in range(h.native_release_times.size()):
		var cycle: Dictionary = h.cycles[i]
		var release: float = h.native_release_times[i]
		valid = valid and cycle.status == "completed" and release-cycle.pulses[-1].time >= h.RECOVERY_SECONDS-0.0001
		if i+1 < h.cycles.size():
			valid = valid and h.cycles[i+1].warning_time-release >= h.rest_seconds-0.0001
			var from: Vector2 = h.native_release_points[i]
			var to: Vector2 = h.warning_points[i+1]
			var distance := from.distance_to(to)
			between += distance
			segments.append({"release":[from.x,from.y],"next_warning":[to.x,to.y],"displacement":distance})
	_check(valid and h.native_release_times.size() >= maxi(0,h.warnings-1),"real recovery and full native rest before every later warning")
	var downed: Array[String] = []
	var end_hp := {}
	for actor: BattleUnit in b.units:
		if actor.team == 0:
			end_hp[actor.visual_role] = actor.hp
			if actor.hp <= 0.0 and actor.visual_role != "jack":
				downed.append(actor.visual_role)
	return {"profile":profile,"artifact_ids":state.artifact_ids.duplicate(),"upgrade_ids":state.hero_upgrade_ids.duplicate(),
		"rest_seconds":h.rest_seconds,"native_releases":h.native_release_times.duplicate(),"native_displacement":between,"native_segments":segments,"downed":downed,"end_hp":end_hp}

func _cadence_boundary() -> void:
	var b := await _open("c",0,["knight","mage"])
	if b == null:
		return
	var h: Node2D = b.chapel_light
	var knight := _role(b,"knight")
	var mage := _role(b,"mage")
	for actor: BattleUnit in b.units:
		actor.combat_started = true
	knight.position = h.lane_rect(1).get_center()
	mage.position = knight.position+Vector2(-90,0)
	h.start()
	h.advance(h.FIRST_DELAY)
	_check(h.phase == h.WARN and h.held and h.active_lane == 0,"same first warning")
	h.advance(h.WARNING_SECONDS)
	h.advance(h.PULSE_INTERVAL)
	h.advance(h.PULSE_INTERVAL)
	_check(h.pulses == 3 and h.empty_pulses == 3 and h.completed == 1 and h.held and h.phase == h.RECOVER,"same three real empty pulses and recovery")
	h.advance(h.RECOVERY_SECONDS-0.01)
	_check(h.held and h.native_release_times.is_empty(),"hold through full recovery")
	h.advance(0.02)
	_check(h.phase == h.WAIT and not h.held and h.source.combat_started and h.source.attack_cooldown >= h.source.attack_interval
		and is_equal_approx(h.remaining,C_REST) and h.native_release_times.size() == 1,"three-second rest starts only after real release with native cooldown")
	h.advance(h.rest_seconds-0.01)
	_check(h.phase == h.WAIT and h.warnings == 1 and h.source.combat_started,"no premature next warning")
	h.advance(0.02)
	_check(h.phase == h.WARN and h.active_lane == 1 and h.held and h.warnings == 2 and h.cycles[1].warning_time-h.native_release_times[0] >= C_REST,"opposite band only after full native interval")
	var hp := knight.hp
	h.source.take_damage(h.source.hp+1)
	h.advance(20.0)
	_check(not h.running and not h.held and not h.source.combat_started and h.cancellations == 1 and h.pulses == 3 and knight.hp == hp,"real death cancels delayed next series with no late pulse")
	await _back()

func _triple(formation: int, party: Array, policy: String) -> bool:
	var a := await _natural("a",formation,party,policy)
	var b := await _natural("b",formation,party,policy)
	var c := await _natural("c",formation,party,policy)
	if a.is_empty() or b.is_empty() or c.is_empty():
		return false
	_check(a.start == b.start and a.start == c.start and a.artifact_ids == b.artifact_ids and a.artifact_ids == c.artifact_ids
		and a.upgrade_ids == b.upgrade_ids and a.upgrade_ids == c.upgrade_ids,"matched start, actual build and plan")
	_check(b.first_cycle_damage == c.first_cycle_damage and (b.cycles.is_empty() == c.cycles.is_empty())
		and (b.cycles.is_empty() or b.cycles[0] == c.cycles[0]),"first series exact to B")
	return true

func _run() -> void:
	audit_prefix = "DIVERSITY24"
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
		if str(row.id).begins_with("diversity18:chapel_") or row.id == "diversity24:chapel_c":
			entries[str(row.id).right(1)] = row
	_check(entries.size() == 3,"three isolated routes")
	if entries.size() != 3:
		quit(1)
		return
	await _cadence_boundary()
	var triples := 0
	for party: Array in PARTIES:
		for formation in [0,1]:
			for policy in ["lit","shadow"]:
				triples += int(await _triple(formation,party,policy))
	for party: Array in [["knight"],["ranger"],["mage"],["knight","ranger","mage"]]:
		for formation in [0,1]:
			triples += int(await _triple(formation,party,"hunt"))
	for p in ["late_act1_solo","late_act1_wounded_trio"]:
		profile = p
		var source: Dictionary = recorded.solo.act1_victory if p == "late_act1_solo" else recorded.trio.act1_victory
		var party: Array = source.party.duplicate()
		if source.build.event_outcomes.get("jack","") == "recruited":
			party.append("jack")
		for formation in [0,1]:
			for policy in ["lit","shadow","hunt"]:
				triples += int(await _triple(formation,party,policy))
	_check(triples == 52 and rows.size() == 156,"52 actual A/B/C triples")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "c" and r.hits > 0 and r.empty_pulses > 0),"actual C contacts and empty pulses")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "c" and r.warnings > 1 and r.native_displacement > 1.0),"C genuinely resumes native movement between series")
	# Native strikes remained zero in the measured 3s/5s trials. This is a
	# balance hypothesis, not a functional prerequisite for the alternating hazard.
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "c" and r.cycles.size() > 1 and not r.cycles[1].pulses.is_empty()),"actual later opposite band still pulses")
	print(audit_prefix+"_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"cases":rows.size(),"triples":triples}))
	quit(0 if failures == 0 else 1)
