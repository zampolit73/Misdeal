extends Node2D
## QA-only mounted charge contract. A/B/C have identical human stand-ins.
## Unlike Kennels, rider traverses the entire committed lane, contacting each
## living opposing body at most once per pass. No knockback or teleport.
const WAIT := 0
const WARN := 1
const CHARGE := 2
const RECOVER := 3
const WARNING_SECONDS := 1.2
const CHARGE_SPEED := 480.0
const RECOVERY_SECONDS := 1.35
const REST_SECONDS := 0.55
const CADENCE_REST_SECONDS := 5.0
const CONTACT_PADDING := 3.0

var participants: Array[BattleUnit] = []
var rider: BattleUnit
var bounds: Rect2
var enabled := false
var started := false
var running := false
var held := false
var prior_combat_started := false
var phase := WAIT
var remaining := 0.0
var rest_seconds := REST_SECONDS
var elapsed := 0.0
var origin := Vector2.ZERO
var endpoint := Vector2.ZERO
var warnings := 0
var launches := 0
var completed := 0
var misses := 0
var cancellations := 0
var interruptions := 0
var contacts := 0
var charge_damage := 0.0
var ordinary_hits := 0
var ordinary_damage := 0.0
var already_hit: Dictionary = {}
var paths: Array[Dictionary] = []
var active_path: Dictionary = {}

func configure(arena: Rect2, actors: Array[BattleUnit], special_enabled: bool, longer_rest: bool = false) -> void:
	bounds = arena
	participants.assign(actors)
	enabled = special_enabled
	rest_seconds = CADENCE_REST_SECONDS if longer_rest else REST_SECONDS
	for actor in participants:
		if actor.team == 1:
			rider = actor
			break
	if is_instance_valid(rider):
		rider.died.connect(_on_rider_died)
		rider.diagnostic_damage.connect(_observe_ordinary)
	z_index = 20
	queue_redraw()

func _alive(actor: BattleUnit) -> bool:
	return is_instance_valid(actor) and actor.alive

func _opponent(actor: BattleUnit) -> bool:
	return _alive(actor) and actor.team == 0 and actor.combat_started

func _destination(from: Vector2) -> Vector2:
	# Cross to the opposite legal edge; no target or retarget.
	var edge := bounds.position.x+rider.body_radius if from.x >= bounds.get_center().x else bounds.end.x-rider.body_radius
	return rider._clamped_combat_position(Vector2(edge,from.y))

func start() -> void:
	started = true
	running = enabled and _alive(rider)
	remaining = 0.0

func _try_warning() -> void:
	if not rider.combat_started or rider.attack_animating or rider.hit_stop_time > 0.0:
		return
	origin = rider.position
	endpoint = _destination(origin)
	if origin.distance_to(endpoint) < 1.0:
		return
	prior_combat_started = rider.combat_started
	rider.combat_started = false
	rider.visual_moving = false
	rider._set_facing_left(endpoint.x < origin.x)
	held = true
	already_hit.clear()
	phase = WARN
	remaining = WARNING_SECONDS
	warnings += 1
	active_path = {"origin":[origin.x,origin.y],"endpoint":[endpoint.x,endpoint.y],
		"warning_time":elapsed,"launch_time":-1.0,"finish_time":-1.0,
		"status":"warning","reason":"","contacts":[],"travelled":0.0,"final":[origin.x,origin.y]}
	if rest_seconds != REST_SECONDS:
		active_path.release_time = -1.0
	paths.append(active_path)

func _on_rider_died(_actor: BattleUnit) -> void:
	stop("rider_died")

func _observe_ordinary(_attacker: BattleUnit, _victim: BattleUnit, loss: float) -> void:
	if loss > 0.0:
		ordinary_hits += 1
		ordinary_damage += loss

func _release() -> void:
	if not held:
		return
	if _alive(rider):
		rider.combat_started = prior_combat_started
		rider.target = null
		rider.target_refresh_cooldown = 0.0
		rider.visual_moving = false
		rider.attack_cooldown = maxf(rider.attack_cooldown,rider.attack_interval)
	held = false

func stop(reason: String = "terminal_or_exit") -> void:
	if running and phase == WARN:
		cancellations += 1
		active_path.status = "cancelled"
		active_path.reason = reason
		active_path.finish_time = elapsed
	elif running and phase == CHARGE:
		interruptions += 1
		active_path.status = "interrupted"
		active_path.reason = reason
		active_path.finish_time = elapsed
	running = false
	_release()
	active_path = {}
	already_hit.clear()
	phase = WAIT
	remaining = 0.0
	queue_redraw()

func _entry_distance(from: Vector2, direction: Vector2, length: float, actor: BattleUnit) -> float:
	# Actual swept circles: victim centre can enter or leave the warned
	# corridor until the step hits it. No nearest-centre approximation.
	var offset := actor.position-from
	var radius := rider.body_radius+actor.body_radius+CONTACT_PADDING
	if offset.length_squared() <= radius*radius:
		return 0.0
	var projected := offset.dot(direction)
	var lateral_squared := maxf(0.0,offset.length_squared()-projected*projected)
	if projected < 0.0 or lateral_squared > radius*radius:
		return INF
	var entry := projected-sqrt(maxf(0.0,radius*radius-lateral_squared))
	return entry if entry >= 0.0 and entry <= length else INF

func _place(point: Vector2, path: Dictionary) -> void:
	rider.position = rider._clamped_combat_position(point)
	rider.z_index = int(rider.position.y)
	path.final = [rider.position.x,rider.position.y]
	path.travelled = origin.distance_to(rider.position)

func _advance_charge(delta: float) -> void:
	var path := active_path
	var from := rider.position
	var direction := from.direction_to(endpoint)
	var length := minf(CHARGE_SPEED*delta,from.distance_to(endpoint))
	var ordered: Array[Dictionary] = []
	for actor in participants:
		if not _opponent(actor) or already_hit.has(actor.get_instance_id()):
			continue
		var entry := _entry_distance(from,direction,length,actor)
		if not is_inf(entry):
			ordered.append({"actor":actor,"entry":entry})
	# Respect physical order even if several bodies are crossed in one frame.
	ordered.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a.entry < b.entry)
	for hit: Dictionary in ordered:
		if not running:
			return
		var actor: BattleUnit = hit.actor
		if not _opponent(actor) or already_hit.has(actor.get_instance_id()):
			continue
		# Re-evaluate after earlier contacts: synchronous effects can kill/move
		# another actor. Do not rewind the actual swept source.
		var current := rider.position
		var left := maxf(0.0,length-from.distance_to(current))
		var step := _entry_distance(current,direction,left,actor)
		if is_inf(step):
			continue
		_place(current+direction*step,path)
		var entry_point := rider.position
		var victim_position := actor.position
		var reach := rider.body_radius+actor.body_radius+CONTACT_PADDING
		already_hit[actor.get_instance_id()] = true
		var record := {"role":actor.visual_role,"point":[entry_point.x,entry_point.y],
			"victim":[victim_position.x,victim_position.y],"distance":entry_point.distance_to(victim_position),
			"reach":reach,"loss":0.0,"travelled":path.travelled,"time":elapsed}
		path.contacts.append(record)
		contacts += 1
		var before := actor.hp
		# Existing mitigation, health, death and impact pipeline; not an
		# ordinary melee animation per victim, no added damage multiplier.
		actor.take_damage(rider.damage,rider.visual_role,rider.global_position,rider)
		record.loss = before-actor.hp
		charge_damage += float(record.loss)
		if not running:
			return
	_place(from+direction*length,path)
	if length > 0.05:
		rider._set_facing_left(direction.x < 0.0)
		rider.visual_moving = true
		# Exact stand-in WALK frames only. No claim of a finished horse gait.
		if rider.sprite_frames != null and rider.sprite_frames.has_animation("walk"):
			if rider.frame_state != "walk":
				rider.frame_state = "walk"
				rider.frame_time = 0.0
			rider.frame_one_shot_time = maxf(rider.frame_one_shot_time,delta+0.01)
	if rider.position.distance_to(endpoint) <= 0.05:
		completed += 1
		if path.contacts.is_empty():
			misses += 1
		path.status = "completed"
		path.finish_time = elapsed
		phase = RECOVER
		remaining = RECOVERY_SECONDS
		rider.visual_moving = false

func advance(delta: float) -> void:
	if not running:
		return
	if not _alive(rider):
		stop("rider_invalid")
		return
	var dt := maxf(delta,0.0)
	elapsed += dt
	match phase:
		WAIT:
			remaining -= dt
			if remaining <= 0.0:
				_try_warning()
		WARN:
			remaining -= dt
			if remaining <= 0.0:
				phase = CHARGE
				launches += 1
				active_path.status = "launched"
				active_path.launch_time = elapsed
		CHARGE:
			_advance_charge(dt)
		RECOVER:
			remaining -= dt
			if remaining <= 0.0:
				_release()
				if rest_seconds != REST_SECONDS:
					active_path.release_time = elapsed
				active_path = {}
				already_hit.clear()
				phase = WAIT
				remaining = rest_seconds
	queue_redraw()

func _draw_lane(a: Vector2,b: Vector2,ink: Color,fill_alpha: float) -> void:
	var width := (rider.body_radius+CONTACT_PADDING)*2.0
	draw_line(a,b,Color(ink.r,ink.g,ink.b,fill_alpha),width,true)
	draw_dashed_line(a,b,ink,2.0,12.0,true,true)
	draw_arc(b,rider.body_radius,0.0,TAU,36,ink,2.0,true)
	var direction := a.direction_to(b)
	var side := direction.orthogonal()
	var arrow := b-direction*22.0
	draw_line(arrow-side*10.0,b,ink,2.0,true)
	draw_line(arrow+side*10.0,b,ink,2.0,true)

func _draw() -> void:
	if not enabled or not _alive(rider):
		return
	if not started:
		_draw_lane(rider.position,_destination(rider.position),Color(0.95,0.72,0.40,0.48),0.07)
	elif running and phase == WARN:
		_draw_lane(origin,endpoint,Color(0.98,0.72,0.33,0.95),0.19)
	elif running and phase == CHARGE:
		_draw_lane(rider.position,endpoint,Color(0.91,0.37,0.21,0.95),0.22)
	elif running and phase == RECOVER:
		draw_arc(rider.position,rider.body_radius+7.0,0.0,TAU,36,Color(0.70,0.83,0.90,0.85),2.0,true)
