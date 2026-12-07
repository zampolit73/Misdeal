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
const FOLLOWUP_MOVE_FACTOR := 1.35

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

# Isolated 1.1 candidate. No changes to enemy AI or damage formulas outside it.
var linked_net := false
var cleaver: BattleUnit
var followup_target: BattleUnit
var followup_active := false
var previous_cleaver_speed := 1.0
var followup_starts := 0
var followup_redirects := 0
var followup_releases := 0
var caught_cleaver_hits := 0
var caught_cleaver_damage := 0.0
var linked_cleaver_hits := 0
var linked_cleaver_damage := 0.0
var _pending_victim_id := 0
var _pending_caught := false
var _pending_linked := false

func configure(mode: String, arena: Rect2, actors: Array[BattleUnit], enable_link := false) -> void:
	kind = mode
	bounds = arena
	participants.assign(actors)
	linked_net = mode == NET and enable_link
	for actor in participants:
		if actor.team == 1 and not is_instance_valid(source):
			source = actor
		if mode == NET and actor.team == 1 and actor.visual_role == "road_cleaver":
			cleaver = actor
	if is_instance_valid(cleaver):
		# Observe actual authored attack + resulting HP loss in A and B.
		cleaver.diagnostic_attack.connect(_observe_cleaver_attack)
		cleaver.diagnostic_damage.connect(_observe_cleaver_damage)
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
	if followup_active and (not is_instance_valid(followup_target) or not followup_target.alive
			or not is_instance_valid(cleaver) or not cleaver.alive):
		_release_followup()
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
				_warning_started()
			WARN:
				phase = RECOVER
				remaining += NET_SECONDS if kind == NET else IMPACT_SECONDS
				resolves += 1
				_resolve()
			RECOVER:
				_restore_speed()
				phase = WAIT
				remaining += REST_SECONDS
				_recovery_finished()
	queue_redraw()

# Extension points are no-ops in the legacy pilots.
func _warning_started() -> void:
	pass

func _recovery_finished() -> void:
	pass

func _battery_damage_multiplier() -> float:
	# Frozen original Battery and all other existing QA pilots.
	return 1.7

func _battery_hit(actor: BattleUnit) -> void:
	actor.take_damage(source.damage * _battery_damage_multiplier(), source.visual_role, source.position, source)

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
			_battery_hit(actor)
		else:
			slowed[actor] = actor.wave_move_speed_multiplier
			actor.wave_move_speed_multiplier *= NET_FACTOR
	if linked_net and running:
		_begin_followup()

func _begin_followup() -> void:
	if not is_instance_valid(cleaver) or not cleaver.alive or not cleaver.combat_started:
		return
	var nearest: BattleUnit
	var distance := INF
	for actor: BattleUnit in participants:
		if not slowed.has(actor) or not is_instance_valid(actor) or not actor.alive or actor.visual_role == "jack":
			continue
		var d := cleaver.position.distance_squared_to(actor.position)
		if d < distance:
			nearest = actor
			distance = d
	if not is_instance_valid(nearest):
		return
	followup_target = nearest
	followup_active = true
	followup_starts += 1
	if cleaver.target != nearest:
		followup_redirects += 1
	previous_cleaver_speed = cleaver.wave_move_speed_multiplier
	cleaver.wave_move_speed_multiplier *= FOLLOWUP_MOVE_FACTOR
	cleaver.target = nearest
	# Ordinary movement / range / cooldown / damage continue to be authoritative.

func _release_followup() -> void:
	if not followup_active:
		return
	if is_instance_valid(cleaver):
		cleaver.wave_move_speed_multiplier = previous_cleaver_speed
		if cleaver.target == followup_target:
			cleaver.target = null
			cleaver.target_refresh_cooldown = 0.0
	followup_active = false
	followup_target = null
	followup_releases += 1

func _observe_cleaver_attack(_attacker: BattleUnit, victim: BattleUnit) -> void:
	# Capture pre-impact ownership. A lethal strike may end battle and clear
	# the net synchronously before diagnostic_damage is emitted.
	_pending_victim_id = victim.get_instance_id()
	_pending_caught = slowed.has(victim)
	_pending_linked = followup_active and followup_target == victim and _pending_caught

func _observe_cleaver_damage(_attacker: BattleUnit, victim: BattleUnit, loss: float) -> void:
	if victim.get_instance_id() != _pending_victim_id:
		return
	if _pending_caught and loss > 0.0:
		caught_cleaver_hits += 1
		caught_cleaver_damage += loss
	if _pending_linked and loss > 0.0:
		linked_cleaver_hits += 1
		linked_cleaver_damage += loss
	_pending_victim_id = 0
	_pending_caught = false
	_pending_linked = false

func _restore_speed() -> void:
	_release_followup()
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
		if followup_active and is_instance_valid(cleaver) and is_instance_valid(followup_target):
			# QA evidence of the ACTUAL target, not a painted attack.
			draw_line(cleaver.position, followup_target.position, line, 2.0, true)
			draw_arc(followup_target.position, followup_target.body_radius+8.0, 0, TAU, 32, line, 2.0, true)
