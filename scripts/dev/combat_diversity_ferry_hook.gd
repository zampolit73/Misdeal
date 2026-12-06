extends Node2D
## QA-only single-body hook. Fixed catch corridor and reserved landing,
## no direct damage, no team-wide surge and no movement outside the deck.
const WAIT := 0
const WARN := 1
const PULL := 2
const RECOVER := 3
const WARNING_SECONDS := 1.05
const RECOVERY_SECONDS := 1.0
const REST_SECONDS := 0.8
const LAND_DISTANCE := 165.0
const MIN_CATCH := 185.0
const MAX_CATCH := 325.0
const HOOK_HALF_WIDTH := 7.0
const PULL_SPEED := 360.0

var participants: Array[BattleUnit] = []
var carrier: BattleUnit
var victim: BattleUnit
var bounds: Rect2
var enabled := false
var started := false
var running := false
var held := false
var victim_held := false
var carrier_prior := false
var victim_prior := false
var phase := WAIT
var remaining := 0.0
var elapsed := 0.0
var origin := Vector2.ZERO
var direction := Vector2.LEFT
var reserve := Vector2.ZERO
var pull_goal := Vector2.ZERO
var warnings := 0
var casts := 0
var pulls := 0
var misses := 0
var blocked := 0
var completed := 0
var interrupted := 0
var cancelled := 0
var intercepts := 0
var ordinary_hits := 0
var ordinary_damage := 0.0
var guard_hits_during_pull := 0
var guard_damage_during_pull := 0.0
var guard_hits_after_landing := 0
var guard_damage_after_landing := 0.0
var records: Array[Dictionary] = []
var active: Dictionary = {}

func configure(deck: Rect2, actors: Array[BattleUnit], special_enabled: bool) -> void:
	bounds = deck
	participants.assign(actors)
	enabled = special_enabled
	for actor in participants:
		if actor.team == 1 and carrier == null:
			carrier = actor
		actor.died.connect(_on_actor_died)
		if actor.team == 1:
			actor.diagnostic_damage.connect(_observe_ordinary)
	z_index = 20
	queue_redraw()

func _alive(actor: BattleUnit) -> bool:
	return is_instance_valid(actor) and actor.alive

func _opponent(actor: BattleUnit) -> bool:
	return _alive(actor) and actor.team == 0 and actor.combat_started

func _clamp(point: Vector2, radius: float) -> Vector2:
	return point.clamp(bounds.position+Vector2.ONE*radius,bounds.end-Vector2.ONE*radius)

func _xy(point: Vector2) -> Array:
	return [point.x,point.y]

func start() -> void:
	started = true
	running = enabled and _alive(carrier)
	remaining = 0.0

func _candidates() -> Array[Dictionary]:
	var candidates: Array[Dictionary] = []
	for actor in participants:
		if not _opponent(actor):
			continue
		var offset := actor.position-origin
		var projection := offset.dot(direction)
		var lateral := absf(offset.cross(direction))
		if projection >= MIN_CATCH and projection <= MAX_CATCH and lateral <= HOOK_HALF_WIDTH+actor.body_radius:
			candidates.append({"actor":actor,"projection":projection,"lateral":lateral})
	candidates.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a.projection < b.projection)
	return candidates

func _try_warning() -> void:
	if not carrier.combat_started or carrier.attack_animating or carrier.hit_stop_time > 0.0:
		return
	var aim := Vector2.LEFT
	if warnings > 0:
		var farthest := 0.0
		for actor in participants:
			if not _opponent(actor) or actor.visual_role == "jack":
				continue
			var distance := carrier.position.distance_to(actor.position)
			if distance >= MIN_CATCH and distance <= MAX_CATCH and distance > farthest:
				farthest = distance
				aim = carrier.position.direction_to(actor.position)
		if farthest == 0.0:
			return
	origin = carrier.position
	direction = aim
	reserve = origin+direction*LAND_DISTANCE
	# Require a real floor landing even before victim-specific body clamping.
	if not bounds.has_point(reserve):
		return
	carrier_prior = carrier.combat_started
	carrier.combat_started = false
	carrier.visual_moving = false
	carrier._set_facing_left(direction.x < 0.0)
	held = true
	phase = WARN
	remaining = WARNING_SECONDS
	warnings += 1
	var candidates := _candidates()
	var intended := ""
	for i in range(candidates.size()-1,-1,-1):
		if candidates[i].actor.visual_role != "jack":
			intended = candidates[i].actor.visual_role
			break
	active = {"origin":_xy(origin),"direction":_xy(direction),"reserve":_xy(reserve),
		"aim_role":intended,"warning_time":elapsed,"cast_time":-1.0,"finish_time":-1.0,
		"status":"warning","reason":"","candidates":[],"victim":"","contact":[],"goal":[],"final":[],
		"travelled":0.0,"intercept":false,"followup_hits":0,"followup_loss":0.0}
	records.append(active)

func _obstructed(actor: BattleUnit, from: Vector2, to: Vector2) -> bool:
	# The marker is a reserved destination, not permission to overlap another
	# living body. Recheck the whole route at contact and each actual step.
	for other in participants:
		if other == actor or not _alive(other):
			continue
		var nearest := Geometry2D.get_closest_point_to_segment(other.position,from,to)
		if nearest.distance_to(other.position) < actor.body_radius+other.body_radius-0.1:
			return true
	return false

func _cast() -> void:
	casts += 1
	active.cast_time = elapsed
	var candidates := _candidates()
	for entry in candidates:
		var actor: BattleUnit = entry.actor
		active.candidates.append({"role":actor.visual_role,"position":_xy(actor.position),"projection":entry.projection,"lateral":entry.lateral,"radius":actor.body_radius})
	if candidates.is_empty():
		misses += 1
		_end_cast("miss","empty")
		return
	victim = candidates[0].actor
	pull_goal = _clamp(reserve,victim.body_radius)
	active.victim = victim.visual_role
	active.contact = _xy(victim.position)
	active.goal = _xy(pull_goal)
	active.final = _xy(victim.position)
	# Clamping must not move the intended landing behind the contact.
	if (victim.position-pull_goal).dot(direction) <= 0.0 or _obstructed(victim,victim.position,pull_goal):
		blocked += 1
		_end_cast("blocked","occupied_or_invalid_landing")
		return
	var intended := str(active.aim_role)
	if not intended.is_empty() and intended != victim.visual_role and active.candidates.any(func(c: Dictionary) -> bool: return c.role == intended):
		intercepts += 1
		active.intercept = true
	victim_prior = victim.combat_started
	victim.combat_started = false
	victim.visual_moving = false
	victim_held = true
	pulls += 1
	phase = PULL
	active.status = "pulling"

func _advance_pull(dt: float) -> void:
	if not _alive(victim):
		_interrupt("victim_died")
		return
	var from := victim.position
	var to := victim._clamped_combat_position(from.move_toward(pull_goal,PULL_SPEED*dt))
	if _obstructed(victim,from,to):
		_interrupt("path_occupied")
		return
	victim.position = to
	victim.z_index = int(to.y)
	active.final = _xy(to)
	active.travelled += from.distance_to(to)
	if to.distance_to(pull_goal) <= 0.01:
		completed += 1
		_end_cast("completed","landed")

func _release_victim() -> void:
	if victim_held and _alive(victim):
		victim.combat_started = victim_prior
		victim.visual_moving = false
		victim.target = null
		victim.target_refresh_cooldown = 0.0
	victim_held = false
	victim = null

func _release_carrier() -> void:
	if held and _alive(carrier):
		carrier.combat_started = carrier_prior
		carrier.target = null
		carrier.target_refresh_cooldown = 0.0
		carrier.attack_cooldown = maxf(carrier.attack_cooldown,carrier.attack_interval)
	held = false

func _end_cast(status: String, reason: String) -> void:
	active.status = status
	active.reason = reason
	active.finish_time = elapsed
	_release_victim()
	phase = RECOVER
	remaining = RECOVERY_SECONDS

func _interrupt(reason: String) -> void:
	interrupted += 1
	_end_cast("interrupted",reason)

func stop(reason: String = "terminal_or_exit") -> void:
	if running and phase == WARN:
		cancelled += 1
		active.status = "cancelled"
		active.reason = reason
		active.finish_time = elapsed
	elif running and phase == PULL:
		interrupted += 1
		active.status = "interrupted"
		active.reason = reason
		active.finish_time = elapsed
	running = false
	_release_victim()
	_release_carrier()
	active = {}
	phase = WAIT
	remaining = 0.0
	queue_redraw()

func _on_actor_died(actor: BattleUnit) -> void:
	if actor == carrier:
		stop("carrier_died")
	elif running and phase == PULL and actor == victim:
		_interrupt("victim_died")

func _observe_ordinary(attacker: BattleUnit, target: BattleUnit, loss: float) -> void:
	if loss <= 0.0:
		return
	if attacker == carrier:
		ordinary_hits += 1
		ordinary_damage += loss
	elif phase == PULL and victim_held and target == victim:
		guard_hits_during_pull += 1
		guard_damage_during_pull += loss
	elif phase == RECOVER and active.get("status") == "completed" and target.visual_role == active.victim:
		# Temporal follow-up only: native guard hit on the landed victim,
		# not proof that the pull caused the hit.
		guard_hits_after_landing += 1
		guard_damage_after_landing += loss
		active.followup_hits += 1
		active.followup_loss += loss

func advance(delta: float) -> void:
	if not running:
		return
	if not _alive(carrier):
		stop("carrier_invalid")
		return
	var dt := maxf(0.0,delta)
	elapsed += dt
	match phase:
		WAIT:
			remaining -= dt
			if remaining <= 0.0:
				_try_warning()
		WARN:
			remaining -= dt
			if remaining <= 0.0:
				_cast()
		PULL:
			_advance_pull(dt)
		RECOVER:
			remaining -= dt
			if remaining <= 0.0:
				_release_carrier()
				active = {}
				phase = WAIT
				remaining = REST_SECONDS
	queue_redraw()

func _visible_ray_length(from: Vector2, aim: Vector2) -> float:
	# Draw only the part of the fixed ray inside the actual deck.
	var length := MAX_CATCH
	if absf(aim.x) > 0.0001:
		var edge_x := bounds.end.x if aim.x > 0.0 else bounds.position.x
		length = minf(length,(edge_x-from.x)/aim.x)
	if absf(aim.y) > 0.0001:
		var edge_y := bounds.end.y if aim.y > 0.0 else bounds.position.y
		length = minf(length,(edge_y-from.y)/aim.y)
	return length

func _draw_warning(from: Vector2, aim: Vector2, color: Color) -> void:
	var land := from+aim*LAND_DISTANCE
	var first := from+aim*MIN_CATCH
	var last := from+aim*_visible_ray_length(from,aim)
	draw_dashed_line(from,land,Color(color.r,color.g,color.b,color.a*0.65),1.5,8.0)
	draw_line(first,last,Color(color.r,color.g,color.b,color.a*0.22),HOOK_HALF_WIDTH*2.0,true)
	draw_dashed_line(first,last,color,2.0,9.0)
	draw_arc(land,24.0,0.0,TAU,32,color,2.0,true)
	draw_line(land-aim*8.0,land+aim*8.0,color,2.0)
	draw_line(land-aim.orthogonal()*8.0,land+aim.orthogonal()*8.0,color,2.0)

func _draw() -> void:
	if not enabled or not _alive(carrier):
		return
	if not started:
		_draw_warning(carrier.position,Vector2.LEFT,Color(0.96,0.73,0.39,0.57))
	elif running and phase == WARN:
		_draw_warning(origin,direction,Color(0.98,0.72,0.34,0.96))
	elif running and phase == PULL and _alive(victim):
		draw_line(origin,victim.position,Color(0.98,0.59,0.30,0.95),3.0,true)
		draw_arc(pull_goal,victim.body_radius,0.0,TAU,32,Color(0.96,0.73,0.39,0.92),2.0,true)
	elif running and phase == RECOVER:
		draw_arc(carrier.position,carrier.body_radius+6.0,0.0,TAU,32,Color(0.70,0.83,0.90,0.8),2.0,true)
