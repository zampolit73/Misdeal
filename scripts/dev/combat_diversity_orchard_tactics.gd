extends Node2D
## QA-only target selection; never deals damage, spawns reinforcements or changes stats.
const WAIT := 0
const WARN := 1
const FOCUS := 2
const GUARD_RADIUS := 135.0
const SIGHT_RADIUS := 560.0
const WARNING_SECONDS := 0.85
const FOCUS_SECONDS := 4.2
const RETRY_SECONDS := 0.6
const REST_SECONDS := 1.2

var enabled := false
var reachable_focus := false
const REACHABLE_FOCUS_SECONDS := 6.0
var running := false
var phase := WAIT
var remaining := 0.0
var participants: Array[BattleUnit] = []
var slinger: BattleUnit
var ambusher: BattleUnit
var marked: BattleUnit
var warnings := 0
var focuses := 0
var cancellations := 0
var protected_cancels := 0
var releases := 0
var redirects := 0
var focus_hits := {}
var redirected_focus_hits := {}
var redirected_roles := {}
var focus_damage := {}
var ordinary_hits := {}
var ordinary_damage := {}
var focus_masks := {}
var focus_targets := {}
var pending := {}

func configure(actors: Array[BattleUnit], coordinated: bool) -> void:
	participants.assign(actors)
	enabled = coordinated
	for actor in participants:
		actor.died.connect(_on_actor_died)
	for u in participants:
		if u.team != 1:
			continue
		if u.visual_role == "road_scout":
			slinger = u
		elif u.visual_role == "road_cutthroat":
			ambusher = u
	for u in [slinger, ambusher]:
		if is_instance_valid(u):
			u.diagnostic_attack.connect(_observe_attack)
			u.diagnostic_damage.connect(_observe_damage)
	z_index = 450

func start() -> void:
	running = enabled and _pair_alive()
	phase = WAIT
	remaining = 0.0

func _alive(u: BattleUnit) -> bool:
	return is_instance_valid(u) and u.alive and u.combat_started

func _pair_alive() -> bool:
	return _alive(slinger) and _alive(ambusher)

# Jack is not a human companion for the isolation rule. He remains a native
# target and ordinary combat occupant; solo + Jack cannot trigger the mark.
func separation(u: BattleUnit) -> float:
	var nearest := INF
	if not _alive(u) or u.team != 0 or u.visual_role == "jack":
		return -1.0
	for ally in participants:
		if ally != u and _alive(ally) and ally.team == 0 and ally.visual_role != "jack":
			nearest = minf(nearest, u.position.distance_to(ally.position))
	return -1.0 if is_inf(nearest) else nearest

func _pick_exposed() -> BattleUnit:
	if reachable_focus:
		return _pick_reachable_exposed()
	var best: BattleUnit
	var closest := INF
	for u in participants:
		if u.visual_role not in ["ranger","mage"] or separation(u) <= GUARD_RADIUS:
			continue
		var distance := slinger.position.distance_to(u.position)
		if distance > SIGHT_RADIUS or distance >= closest:
			continue
		best = u
		closest = distance
	return best

# Estimate only: actual movement, cooldown and hits remain native.
func _time_to_strike(attacker: BattleUnit, victim: BattleUnit) -> float:
	var distance := attacker.global_position.distance_to(victim.global_position)
	var outer := attacker.attack_range + victim.body_radius
	var inner := attacker.minimum_range + victim.body_radius if attacker.minimum_range > 0.0 else 0.0
	var travel := maxf(maxf(distance - outer, inner - distance), 0.0)
	return travel / maxf(attacker._get_current_move_speed(), 1.0) + maxf(attacker.attack_cooldown, 0.0) + maxf(attacker.hit_stop_time, 0.0)

func _pick_reachable_exposed() -> BattleUnit:
	var best: BattleUnit
	var best_time := INF
	for u in participants:
		if u.visual_role not in ["ranger", "mage"] or separation(u) <= GUARD_RADIUS:
			continue
		if slinger.global_position.distance_to(u.global_position) > SIGHT_RADIUS:
			continue
		var time := maxf(_time_to_strike(slinger, u), _time_to_strike(ambusher, u))
		if time > REACHABLE_FOCUS_SECONDS or time >= best_time:
			continue
		best = u
		best_time = time
	return best

func _guard_intercept() -> bool:
	# Retain the live cutthroat's existing Knight interception rule.
	for hero in participants:
		if _alive(hero) and hero.team == 0 and hero.visual_role == "knight" and hero != marked and hero.position.distance_to(ambusher.position) <= 100.0:
			return true
	return false

func _record_redirect(attacker: BattleUnit) -> void:
	# A fresh assignment from null is not evidence of a changed target.
	if _alive(attacker.target) and attacker.target != marked:
		redirects += 1
		var roles: Dictionary = redirected_roles.get(focuses, {})
		roles[attacker.visual_role] = true
		redirected_roles[focuses] = roles

func _force_targets() -> void:
	_record_redirect(slinger)
	slinger.target = marked
	slinger.target_refresh_cooldown = 0.35
	if _guard_intercept():
		# If a Knight enters interception range, let native cutthroat logic
		# choose the guard immediately rather than forcing a stale flank.
		if ambusher.target == marked:
			ambusher.target = null
		ambusher.target_refresh_cooldown = 0.0
	else:
		_record_redirect(ambusher)
		ambusher.target = marked
		ambusher.target_refresh_cooldown = 0.35

func _clear_focus() -> void:
	if phase == FOCUS:
		for attacker in [slinger, ambusher]:
			if is_instance_valid(attacker):
				if attacker.target == marked:
					attacker.target = null
				attacker.target_refresh_cooldown = 0.0
		releases += 1
	marked = null
	phase = WAIT
	remaining = REST_SECONDS

func _on_actor_died(actor: BattleUnit) -> void:
	if not running:
		return
	if actor == slinger or actor == ambusher:
		stop()
	elif phase != WAIT and (actor == marked or separation(marked) <= GUARD_RADIUS):
		if phase == WARN:
			cancellations += 1
		_clear_focus()
		queue_redraw()

func stop() -> void:
	if running and phase == WARN:
		cancellations += 1
	_clear_focus()
	running = false
	queue_redraw()

func advance(delta: float) -> void:
	if not running:
		return
	if not _pair_alive():
		stop()
		return
	if phase != WAIT and (not _alive(marked) or separation(marked) <= GUARD_RADIUS):
		if phase == WARN:
			cancellations += 1
			if _alive(marked):
				protected_cancels += 1
		elif _alive(marked):
			protected_cancels += 1
		_clear_focus()
		queue_redraw()
		return
	remaining -= maxf(delta, 0.0)
	while running and remaining <= 0.0:
		match phase:
			WAIT:
				marked = _pick_exposed()
				if not is_instance_valid(marked):
					remaining += RETRY_SECONDS
				else:
					warnings += 1
					phase = WARN
					remaining += WARNING_SECONDS
			WARN:
				focuses += 1
				focus_targets[focuses] = marked.visual_role
				phase = FOCUS
				remaining += REACHABLE_FOCUS_SECONDS if reachable_focus else FOCUS_SECONDS
			FOCUS:
				var overshoot := remaining
				_clear_focus()
				remaining += overshoot
	if phase == FOCUS:
		_force_targets()
	queue_redraw()

func _observe_attack(attacker: BattleUnit, victim: BattleUnit) -> void:
	# Capture pre-impact ownership: a lethal normal blow can synchronously
	# end the entire battle before diagnostic_damage is emitted.
	var id := attacker.get_instance_id()
	pending[id] = {"victim":victim.get_instance_id(), "focus":focuses if phase == FOCUS and victim == marked and _pair_alive() and separation(victim) > GUARD_RADIUS else 0}

func _observe_damage(attacker: BattleUnit, victim: BattleUnit, loss: float) -> void:
	var id := attacker.get_instance_id()
	var row: Dictionary = pending.get(id, {})
	pending.erase(id)
	if row.get("victim", 0) != victim.get_instance_id() or loss <= 0.0:
		return
	var role := attacker.visual_role
	ordinary_hits[role] = int(ordinary_hits.get(role, 0)) + 1
	ordinary_damage[role] = float(ordinary_damage.get(role, 0.0)) + loss
	var focus_id := int(row.get("focus", 0))
	if focus_id > 0:
		focus_hits[role] = int(focus_hits.get(role, 0)) + 1
		focus_damage[role] = float(focus_damage.get(role, 0.0)) + loss
		if redirected_roles.get(focus_id, {}).has(role):
			redirected_focus_hits[role] = int(redirected_focus_hits.get(role, 0)) + 1
		focus_masks[focus_id] = int(focus_masks.get(focus_id, 0)) | (1 if attacker == slinger else 2)

func paired_focuses() -> int:
	var count := 0
	for mask in focus_masks.values():
		if int(mask) == 3:
			count += 1
	return count

func _draw() -> void:
	if not running or phase == WAIT or not _alive(marked):
		return
	var color := Color(0.96, 0.69, 0.34, 0.90) if phase == WARN else Color(0.94, 0.32, 0.23, 0.90)
	var point := marked.position
	draw_arc(point, marked.body_radius + 10.0, 0.0, TAU, 40, color, 2.5, true)
	for attacker in [slinger, ambusher]:
		if _alive(attacker) and (phase == WARN or attacker.target == marked):
			var start_point: Vector2 = attacker.position
			var end_point: Vector2 = point + point.direction_to(start_point) * (marked.body_radius + 10.0)
			if phase == WARN:
				draw_dashed_line(start_point, end_point, color, 2.0, 10.0, true, true)
			else:
				draw_line(start_point, end_point, color, 2.0, true)
