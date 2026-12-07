extends Node2D
## Isolated QA replacement attack. One actual path and one native strike on
## first contact. No global AI/stat changes, no tracking or Shepherd rush.
const WAIT := 0
const WARN := 1
const LUNGE := 2
const RECOVER := 3
const MIN_RANGE := 95.0
const MAX_RANGE := 330.0
const EXPOSED_RADIUS := 110.0
const WARNING_SECONDS := 1.15
const LUNGE_SPEED := 360.0
const RECOVERY_SECONDS := 0.75
const REST_SECONDS := 0.45
const CONTACT_PADDING := 3.0

var participants: Array[BattleUnit] = []
var hounds: Array[BattleUnit] = []
var handler: BattleUnit
var source: BattleUnit
var marked: BattleUnit
var enabled := false
var individual_rest := false
const HOUND_NATIVE_REST := 3.0
var native_rest: Dictionary = {}
var rest_violations := 0
var rest_skips := 0
var running := false
var phase := WAIT
var remaining := 0.0
var next_hound := 0
var origin := Vector2.ZERO
var endpoint := Vector2.ZERO
var prior_combat_started := false
var held := false
var strike_source: BattleUnit
var warnings := 0
var launches := 0
var contacts := 0
var misses := 0
var cancellations := 0
var interrupted := 0
var intercepts := 0
var lunge_damage := 0.0
var ordinary_damage := 0.0
var ordinary_hits := 0
var lunge_hits := 0
var paths: Array[Dictionary] = []
var active_path: Dictionary = {}

func configure(actors: Array[BattleUnit], special_enabled: bool, registered: bool = false) -> void:
	participants.assign(actors)
	enabled = special_enabled
	for actor in participants:
		actor.died.connect(_on_actor_died)
		if actor.team != 1:
			continue
		var hound_path := "res://resources/units/kennels_hound.tres" if registered else "res://resources/units/bone_raider.tres"
		if actor.unit_data.resource_path == hound_path:
			hounds.append(actor)
			actor.diagnostic_damage.connect(_observe_damage)
		elif (registered and actor.unit_data.resource_path == "res://resources/units/kennels_handler.tres") or (not registered and actor.visual_role == "bone_bailiff"):
			handler = actor
	z_index = 20

func start() -> void:
	running = enabled and _alive(handler) and hounds.any(func(h: BattleUnit) -> bool: return _alive(h))
	phase = WAIT
	remaining = 0.0

func _alive(actor: BattleUnit) -> bool:
	return is_instance_valid(actor) and actor.alive

func _hero(actor: BattleUnit) -> bool:
	return _alive(actor) and actor.team == 0 and actor.combat_started

func _exposed(actor: BattleUnit) -> bool:
	if actor.visual_role not in ["ranger","mage"]:
		return false
	var nearest := INF
	for other in participants:
		if other != actor and _hero(other) and other.visual_role != "jack":
			nearest = minf(nearest,actor.position.distance_to(other.position))
	# Solo remains eligible for an ordinary lunge, not preferential targeting.
	return not is_inf(nearest) and nearest > EXPOSED_RADIUS

func _choose_target(hound: BattleUnit) -> BattleUnit:
	var best: BattleUnit
	var priority := -1
	var closest := INF
	for actor in participants:
		if not _hero(actor) or actor.visual_role == "jack":
			continue
		var distance := hound.position.distance_to(actor.position)
		if distance < MIN_RANGE or distance > MAX_RANGE:
			continue
		var rank := 1 if _exposed(actor) else 0
		if rank > priority or (rank == priority and distance < closest):
			best = actor
			priority = rank
			closest = distance
	return best

func _try_warning() -> void:
	for offset in range(hounds.size()):
		var index := (next_hound + offset) % hounds.size()
		var hound := hounds[index]
		if not _alive(hound) or not hound.combat_started or hound.attack_animating or hound.hit_stop_time > 0.0:
			continue
		if individual_rest and float(native_rest.get(index,0.0)) > 0.0:
			rest_skips += 1
			continue
		var target := _choose_target(hound)
		if target == null:
			continue
		source = hound
		marked = target
		next_hound = (index + 1) % hounds.size()
		origin = source.position
		endpoint = source._clamped_combat_position(marked.position)
		if origin.distance_to(endpoint) < MIN_RANGE * 0.75:
			source = null
			marked = null
			continue
		prior_combat_started = source.combat_started
		source._face_contact_target(marked)
		source.combat_started = false
		source.visual_moving = false
		held = true
		warnings += 1
		active_path = {"hound":index,"marked":marked.visual_role,"origin":[origin.x,origin.y],"endpoint":[endpoint.x,endpoint.y],"status":"warning"}
		if individual_rest:
			active_path["native_rest_at_warning"] = float(native_rest.get(index,0.0))
			if active_path.native_rest_at_warning > 0.0:
				rest_violations += 1
		paths.append(active_path)
		phase = WARN
		remaining = WARNING_SECONDS
		return

func _release() -> void:
	if held and _alive(source):
		source.combat_started = prior_combat_started
		source.target = null
		source.target_refresh_cooldown = 0.0
		source.visual_moving = false
		if individual_rest:
			var index := hounds.find(source)
			if index >= 0:
				native_rest[index] = HOUND_NATIVE_REST
		# The lunge replaces an attack; no immediately duplicated normal hit.
		source.attack_cooldown = maxf(source.attack_cooldown,source.attack_interval)
	held = false

func _clear_path() -> void:
	_release()
	source = null
	marked = null
	active_path = {}
	phase = WAIT
	remaining = REST_SECONDS

func _cancel_current(reason: String) -> void:
	if phase == WARN:
		cancellations += 1
		active_path.status = "cancelled"
		active_path.reason = reason
	elif phase == LUNGE:
		interrupted += 1
		active_path.status = "interrupted"
		active_path.reason = reason
	_clear_path()

func stop(reason: String = "terminal_or_exit") -> void:
	if phase != WAIT:
		_cancel_current(reason)
	running = false
	native_rest.clear()
	queue_redraw()

func _on_actor_died(actor: BattleUnit) -> void:
	if not running:
		return
	if actor == handler:
		stop("handler_died")
	elif actor == source or (phase == WARN and actor == marked):
		_cancel_current("source_died" if actor == source else "marked_died")
		queue_redraw()
	if not hounds.any(func(h: BattleUnit) -> bool: return _alive(h)):
		stop()

# First intersection of the swept source-body circle with one live actor,
# returned as distance along the current segment, never a nearest-centre guess.
func _entry_distance(from: Vector2, direction: Vector2, length: float, actor: BattleUnit) -> float:
	var offset := actor.position - from
	var radius := source.body_radius + actor.body_radius + CONTACT_PADDING
	if offset.length_squared() <= radius * radius:
		return 0.0
	var projected := offset.dot(direction)
	var lateral_squared := maxf(0.0,offset.length_squared()-projected*projected)
	if projected < 0.0 or lateral_squared > radius*radius:
		return INF
	var entry := projected-sqrt(maxf(0.0,radius*radius-lateral_squared))
	return entry if entry >= 0.0 and entry <= length else INF

func _advance_lunge(delta: float) -> void:
	var start_position := source.position
	var direction := start_position.direction_to(endpoint)
	var length := minf(LUNGE_SPEED * delta,start_position.distance_to(endpoint))
	var victim: BattleUnit
	var nearest := INF
	for actor in participants:
		if not _hero(actor):
			continue
		var entry := _entry_distance(start_position,direction,length,actor)
		if entry < nearest:
			nearest = entry
			victim = actor
	var step := nearest if is_instance_valid(victim) else length
	source.position = source._clamped_combat_position(start_position + direction * step)
	source.z_index = int(source.position.y)
	if absf(direction.x) > 0.01:
		source._set_facing_left(direction.x < 0.0)
	# Distance-driven walk frames for travel; hold native AI throughout.
	source.visual_moving = step > 0.05
	if source.visual_moving and source.sprite_frames != null and source.sprite_frames.has_animation("walk"):
		if source.frame_state != "walk":
			source.frame_state = "walk"
			source.frame_time = 0.0
			# A real hit may interrupt the painted stride for one frame. The
			# original role candidate resumes at distance already travelled
			# along this fixed path rather than jumping back to walk cel 0.
			# Legacy A/B/C controls and all authoritative timings stay intact.
			if source.qa_contact_frames != null and source.sprite_frames == source.qa_contact_frames:
				source.frame_time = origin.distance_to(start_position) / (BattleUnit.C3_WALK_PIXELS_PER_FRAME * source.sprite_frames.get_animation_speed("walk"))
		source.frame_one_shot_time = maxf(source.frame_one_shot_time,delta+0.01)
	if is_instance_valid(victim):
		contacts += 1
		if victim != marked:
			intercepts += 1
		active_path.status = "contact"
		active_path.victim = victim.visual_role
		active_path.contact = [source.position.x,source.position.y]
		active_path.distance = source.position.distance_to(victim.position)
		active_path.reach = source.attack_range + victim.body_radius
		phase = RECOVER
		remaining = RECOVERY_SECONDS
		source.visual_moving = false
		# Same existing strike, mitigation, hit stop, audio and contact feedback
		# as A. Lethal results can synchronously stop the controller.
		source.target = victim
		strike_source = source
		source._attack_target()
		strike_source = null
	elif source.position.distance_to(endpoint) <= 0.05:
		misses += 1
		active_path.status = "miss"
		phase = RECOVER
		remaining = RECOVERY_SECONDS
		source.visual_moving = false

func advance(delta: float) -> void:
	if not running:
		return
	if not _alive(handler):
		stop("handler_invalid")
		return
	if phase != WAIT and not _alive(source):
		_cancel_current("source_invalid")
		return
	var time := maxf(delta,0.0)
	if individual_rest:
		for index in native_rest.keys():
			var hound: BattleUnit = hounds[index]
			if _alive(hound) and hound.combat_started and hound.hit_stop_time <= 0.0:
				native_rest[index] = maxf(0.0,float(native_rest[index])-time)
	match phase:
		WAIT:
			remaining -= time
			if remaining <= 0.0:
				_try_warning()
		WARN:
			if not _hero(marked):
				_cancel_current("marked_invalid")
			else:
				remaining -= time
				if remaining <= 0.0:
					phase = LUNGE
					launches += 1
					active_path.status = "launched"
					# Never consume warning time as movement or skip the warning frame.
		LUNGE:
			_advance_lunge(time)
		RECOVER:
			remaining -= time
			if remaining <= 0.0:
				_clear_path()
	queue_redraw()

func _observe_damage(attacker: BattleUnit, _victim: BattleUnit, loss: float) -> void:
	if loss <= 0.0:
		return
	if attacker == strike_source:
		lunge_hits += 1
		lunge_damage += loss
	else:
		ordinary_hits += 1
		ordinary_damage += loss

func _draw() -> void:
	if not running or phase == WAIT or not _alive(source):
		return
	if phase == WARN or phase == LUNGE:
		var color := Color(0.96,0.68,0.30,0.96) if phase == WARN else Color(0.94,0.34,0.19,0.95)
		var start_position := origin if phase == WARN else source.position
		# Mark fixed ground, not an arrow tracking the target. Centreline
		# plus source-radius band; victim body radius governs actual contact.
		draw_line(start_position,endpoint,Color(color.r,color.g,color.b,0.22),source.body_radius*2.0,true)
		draw_dashed_line(start_position,endpoint,color,2.5,10.0,true,true)
		draw_arc(endpoint,source.body_radius,0.0,TAU,36,color,2.0,true)
		if phase == WARN and _alive(marked):
			draw_arc(marked.position,marked.body_radius+8.0,0.0,TAU,32,color,2.0,true)
	elif phase == RECOVER:
		draw_arc(source.position,source.body_radius+7.0,0.0,TAU,36,Color(0.70,0.83,0.90,0.85),2.0,true)
