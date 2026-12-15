extends Node2D
## Isolated F6 experiment: a replacement attack (not a bonus AoE). A and B
## have identical UnitData and only differ by the following behaviour.
signal sweep_resolving
signal sweep_damage(victim: BattleUnit, amount: float)
const WAIT := 0
const WARN := 1
const RECOVER := 2
const TRIGGER_RANGE := 110.0
const SWEEP_RADIUS := 138.0
const HALF_ANGLE := PI * 55.0 / 180.0
const NARROW_HALF_ANGLE := PI * 35.0 / 180.0
var narrow_sweep := false
const WARNING_SECONDS := 1.1
const RECOVERY_SECONDS := 1.6
const IMPACT_SECONDS := 0.18
const SWEEP_DAMAGE_FACTOR := 2.1
const RECOVERY_VULNERABILITY := 1.25

# Presentation only. The sector and contains() always use simulation coordinates.
var floor_view := Transform2D.IDENTITY
var source: BattleUnit
var participants: Array[BattleUnit] = []
var bounds: Rect2
var enabled := true
var running := false
var phase := WAIT
var remaining := 0.0
var impact_remaining := 0.0
var locked_origin := Vector2.ZERO
var locked_direction := Vector2.LEFT
var footprint: Array[PackedVector2Array] = []
var held := false
var prior_combat_started := false
var prior_damage_taken := 1.0
var warnings := 0
var resolves := 0
var hits := 0
var last_hits := 0
var damage_dealt := 0.0
var sweep_hits_by_role: Dictionary = {}
var sweep_damage_by_role: Dictionary = {}
var cancellations := 0
var recovery_damage := 0.0
var normal_hits := 0
var normal_damage := 0.0

func configure(arena: Rect2, actors: Array[BattleUnit], sweep_enabled: bool) -> void:
	bounds = arena
	participants.assign(actors)
	enabled = sweep_enabled
	for actor in participants:
		if actor.team == 1:
			source = actor
			break
	if is_instance_valid(source):
		source.died.connect(_on_source_died)
		source.damage_received.connect(_on_source_damage)
		source.diagnostic_damage.connect(_on_normal_damage)
	z_index = 20

func start() -> void:
	running = enabled and is_instance_valid(source) and source.alive

func stop() -> void:
	if running and phase == WARN:
		cancellations += 1
	running = false
	_release()
	phase = WAIT
	remaining = 0.0
	impact_remaining = 0.0
	footprint.clear()
	queue_redraw()

func _on_source_died(_actor: BattleUnit) -> void:
	stop()

func _on_source_damage(_actor: BattleUnit, loss: float) -> void:
	if running and phase == RECOVER:
		recovery_damage += loss

func _on_normal_damage(_attacker: BattleUnit, _victim: BattleUnit, loss: float) -> void:
	if loss > 0.0:
		normal_hits += 1
		normal_damage += loss

func advance(delta: float) -> void:
	if not running:
		return
	if not is_instance_valid(source) or not source.alive:
		stop()
		return
	# At most one resolve per warning, retaining time overshoot. The next
	# warning begins on the next decision point, never via an invisible hit.
	var time_left := maxf(delta, 0.0)
	impact_remaining = maxf(0.0, impact_remaining - time_left)
	if phase == WAIT:
		_try_warning()
	elif phase == WARN:
		remaining -= time_left
		if remaining <= 0.0:
			var overshoot := -remaining
			phase = RECOVER
			remaining = RECOVERY_SECONDS - overshoot
			impact_remaining = maxf(0.0, IMPACT_SECONDS - overshoot)
			source.damage_taken_multiplier = prior_damage_taken * RECOVERY_VULNERABILITY
			resolves += 1
			sweep_resolving.emit()
			_resolve()
			if running and remaining <= 0.0:
				_end_recovery()
	elif phase == RECOVER:
		remaining -= time_left
		if remaining <= 0.0:
			_end_recovery()
	queue_redraw()

func _try_warning() -> void:
	if not source.combat_started:
		return
	var target: BattleUnit
	var distance := TRIGGER_RANGE * TRIGGER_RANGE
	for actor in participants:
		if not is_instance_valid(actor) or actor.team != 0 or not actor.alive or not actor.combat_started:
			continue
		var d := source.position.distance_squared_to(actor.position)
		if d <= distance:
			target = actor
			distance = d
	if not is_instance_valid(target):
		return
	locked_origin = source.position
	locked_direction = locked_origin.direction_to(target.position)
	if locked_direction == Vector2.ZERO:
		locked_direction = Vector2.LEFT
	# Fixed polygon clipped to the walkable floor. The same polygon is
	# rendered and tested at impact (feet positions, not sprite bounds).
	var wedge := PackedVector2Array([locked_origin])
	var half_angle := NARROW_HALF_ANGLE if narrow_sweep else HALF_ANGLE
	for i in range(33):
		var angle := lerpf(-half_angle, half_angle, float(i) / 32.0)
		wedge.append(locked_origin + locked_direction.rotated(angle) * SWEEP_RADIUS)
	var floor := PackedVector2Array([bounds.position, Vector2(bounds.end.x, bounds.position.y), bounds.end, Vector2(bounds.position.x, bounds.end.y)])
	footprint = Geometry2D.intersect_polygons(wedge, floor)
	if footprint.is_empty():
		return
	prior_combat_started = source.combat_started
	prior_damage_taken = source.damage_taken_multiplier
	held = true
	# Enemy is still alive/targetable. No movement or ordinary attack during
	# windup/recovery, no change to BattleUnit or to other encounters.
	source._face_contact_target(target)
	source.combat_started = false
	source.visual_moving = false
	phase = WARN
	remaining = WARNING_SECONDS
	warnings += 1

func contains(point: Vector2) -> bool:
	for polygon in footprint:
		if Geometry2D.is_point_in_polygon(point, polygon):
			return true
	return false

func _resolve() -> void:
	last_hits = 0
	for actor in participants:
		if not running:
			# A lethal hit can stop this controller synchronously.
			break
		if not is_instance_valid(actor) or actor.team != 0 or not actor.alive or not actor.combat_started or not contains(actor.position):
			continue
		var before := actor.hp
		actor.take_damage(source.damage * SWEEP_DAMAGE_FACTOR, source.visual_role, locked_origin, source)
		hits += 1
		last_hits += 1
		var loss := before - actor.hp
		damage_dealt += loss
		sweep_hits_by_role[actor.visual_role] = int(sweep_hits_by_role.get(actor.visual_role,0)) + 1
		sweep_damage_by_role[actor.visual_role] = float(sweep_damage_by_role.get(actor.visual_role,0.0)) + loss
		sweep_damage.emit(actor, loss)

func _end_recovery() -> void:
	_release()
	phase = WAIT
	remaining = 0.0
	impact_remaining = 0.0
	footprint.clear()
	# Never give the actor a normal attack frame when a hero remains in
	# melee reach. If nobody is close, let normal movement approach again.
	_try_warning()

func _release() -> void:
	if not held:
		return
	if is_instance_valid(source):
		source.damage_taken_multiplier = prior_damage_taken
		if source.alive:
			source.combat_started = prior_combat_started
	held = false

func _draw() -> void:
	if not running:
		return
	if phase == WARN or impact_remaining > 0.0:
		if floor_view != Transform2D.IDENTITY:
			draw_set_transform_matrix(floor_view.translated(Vector2(0, BattleUnit.FLOOR_CONTACT_Y)))
		var fill := Color(0.89,0.37,0.15,0.24) if phase == WARN else Color(0.84,0.20,0.10,0.4)
		for polygon in footprint:
			draw_colored_polygon(polygon, fill)
			var closed := polygon.duplicate()
			closed.append(polygon[0])
			draw_polyline(closed, Color(1.0,0.69,0.35,0.95), 2.0, true)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	if phase == RECOVER and floor_view != Transform2D.IDENTITY:
		var foot := floor_view * locked_origin + Vector2(0, BattleUnit.FLOOR_CONTACT_Y)
		# Two open arcs count down the existing vulnerability on the floor.
		var duration := RECOVERY_SECONDS
		var extent := clampf(remaining / duration, 0.0, 1.0) * 1.45
		# Match the flat foot rings. Actor positions are 36 px above the ground.
		draw_set_transform(foot, 0.0, Vector2(1.0, 0.46))
		for side in [0.0, PI]:
			draw_arc(Vector2.ZERO, source.body_radius+13.0, side-extent, side+extent, 28, Color("162128"), 6.0, true)
			draw_arc(Vector2.ZERO, source.body_radius+13.0, side-extent, side+extent, 28, Color("a8f6ee"), 3.0, true)
		draw_set_transform(Vector2.ZERO)
	elif phase == RECOVER:
		draw_arc(locked_origin, source.body_radius+9.0, 0, TAU, 40, Color(0.67,0.88,1.0,0.9), 3.0, true)
