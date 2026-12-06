extends Node2D
## QA-only Combat Diversity 1.0. Geometry used for drawing is the same
## geometry queried at resolve. No production controller or RNG changes.
const BATTERY := "last_battery"
const NET := "weavers_yard"
const WAIT := 0
const WARN := 1
const RECOVER := 2
const INITIAL_DELAY := 1.8
const WARNING_SECONDS := 1.3
const REST_SECONDS := 3.0
const IMPACT_SECONDS := 0.20
const NET_SECONDS := 1.6
const NET_FACTOR := 0.55
const NET_RADIUS := 48.0
const HALF_LANE := 23.0

var kind: String
var bounds: Rect2
var source: BattleUnit
var participants: Array[BattleUnit] = []
var phase := WAIT
var remaining := INITIAL_DELAY
var locked_point := Vector2.ZERO
var running := false
var slowed: Dictionary = {}
var warnings := 0
var resolves := 0
var hits := 0
var last_hits := 0
var cancellations := 0
var restores := 0

func configure(mode: String, arena: Rect2, actors: Array[BattleUnit]) -> void:
	kind = mode
	bounds = arena
	participants.assign(actors)
	for actor in participants:
		if actor.team == 1:
			source = actor
			break
	z_index = 20

func start() -> void:
	running = is_instance_valid(source) and source.alive
	phase = WAIT
	remaining = INITIAL_DELAY

func stop() -> void:
	if running and phase == WARN:
		cancellations += 1
	running = false
	_restore_speed()
	phase = WAIT
	queue_redraw()

func advance(delta: float) -> void:
	if not running:
		return
	if not is_instance_valid(source) or not source.alive:
		stop()
		return
	remaining -= maxf(0.0, delta)
	# Carry overshoot instead of changing the timing with frame rate.
	while running and remaining <= 0.0:
		match phase:
			WAIT:
				var target := _nearest_hero()
				if not is_instance_valid(target):
					stop()
					return
				locked_point = target.position
				phase = WARN
				remaining += WARNING_SECONDS
				warnings += 1
			WARN:
				phase = RECOVER
				remaining += NET_SECONDS if kind == NET else IMPACT_SECONDS
				resolves += 1
				_resolve()
			RECOVER:
				_restore_speed()
				phase = WAIT
				remaining += REST_SECONDS
	queue_redraw()

func _nearest_hero() -> BattleUnit:
	var target: BattleUnit
	var best := INF
	for actor in participants:
		if not is_instance_valid(actor) or actor.team != 0 or not actor.alive or actor.visual_role == "jack":
			continue
		var distance := source.position.distance_squared_to(actor.position)
		if distance < best:
			best = distance
			target = actor
	return target

func contains(point: Vector2) -> bool:
	if kind == BATTERY:
		return _lane_rect().has_point(point)
	return point.distance_squared_to(locked_point) <= NET_RADIUS * NET_RADIUS

func _lane_rect() -> Rect2:
	return Rect2(bounds.position.x, locked_point.y - HALF_LANE, bounds.size.x, HALF_LANE * 2.0).intersection(bounds)

func _resolve() -> void:
	last_hits = 0
	for actor in participants:
		# Battle can finish synchronously from a lethal hit; stop() then
		# disables further damage and restores any outstanding speed.
		if not running:
			break
		if not is_instance_valid(actor) or actor.team != 0 or not actor.alive or not actor.combat_started or not contains(actor.position):
			continue
		hits += 1
		last_hits += 1
		if kind == BATTERY:
			actor.take_damage(source.damage * 1.7, source.visual_role, source.position, source)
		else:
			slowed[actor] = actor.wave_move_speed_multiplier
			actor.wave_move_speed_multiplier *= NET_FACTOR

func _restore_speed() -> void:
	for actor in slowed:
		if is_instance_valid(actor):
			actor.wave_move_speed_multiplier = slowed[actor]
			restores += 1
	slowed.clear()

func _draw() -> void:
	if not running or phase == WAIT:
		return
	# Intentionally geometric QA telegraph, not approved production VFX.
	var fill := Color(0.84, 0.38, 0.14, 0.19) if phase == WARN else Color(0.70, 0.16, 0.10, 0.28)
	var line := Color(0.96, 0.69, 0.34, 0.85)
	if kind == BATTERY:
		draw_rect(_lane_rect(), fill)
		draw_rect(_lane_rect(), line, false, 2.0)
	else:
		draw_circle(locked_point, NET_RADIUS, fill)
		draw_arc(locked_point, NET_RADIUS, 0.0, TAU, 48, line, 2.0, true)
