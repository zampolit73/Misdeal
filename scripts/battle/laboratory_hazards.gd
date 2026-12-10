class_name LaboratoryHazardController
extends Node2D

# D152-only staged controller. Never registered for other encounters.
const WAITING := 0
const WARNING := 1
const ACTIVE := 2
const RADIUS := 66.0
const WARNING_SECONDS := 1.2
const ACTIVE_SECONDS := 2.2
const COOLDOWN_SECONDS := 4.5
const PULSE_SECONDS := 0.65
const PULSE_DAMAGE := 6.0

var alchemist: BattleUnit
var homunculi: Array[BattleUnit] = []
var combat_units: Array[BattleUnit] = []
var zones: Array[Dictionary] = []
var phase := WAITING
var remaining := COOLDOWN_SECONDS
var warnings := 0
var pulses := 0
var spills := 0
var running := false
var _elapsed_pulse := 0.0
var _marked_position := Vector2.ZERO
# QA opt-in; visual source metadata does not participate in damage resolution.
var laboratory_spill_visuals := false


func _ready() -> void:
	set_process(false)
	z_index = 100


func configure(leader: BattleUnit, minions: Array[BattleUnit], participants: Array[BattleUnit]) -> void:
	stop_hazards()
	alchemist = leader
	homunculi = minions.duplicate()
	combat_units = participants.duplicate()
	for minion in homunculi:
		if is_instance_valid(minion) and not minion.died.is_connected(_on_minion_died):
			minion.died.connect(_on_minion_died)


func start_hazards() -> void:
	if not is_instance_valid(alchemist) or not alchemist.alive:
		return
	running = true
	phase = WAITING
	remaining = COOLDOWN_SECONDS
	set_process(true)


func stop_hazards() -> void:
	running = false
	zones.clear()
	set_process(false)
	queue_redraw()


func _process(delta: float) -> void:
	advance_battle(delta)


func advance_battle(delta: float) -> void:
	if not running:
		return
	var dt := maxf(delta, 0.0)
	for index in range(zones.size() - 1, -1, -1):
		zones[index]["remaining"] = float(zones[index]["remaining"]) - dt
		if float(zones[index]["remaining"]) <= 0.0:
			zones.remove_at(index)
	_elapsed_pulse += dt
	while _elapsed_pulse >= PULSE_SECONDS:
		_elapsed_pulse -= PULSE_SECONDS
		_damage_in_zones()
	if not is_instance_valid(alchemist) or not alchemist.alive:
		phase = WAITING
		queue_redraw()
		return
	remaining -= dt
	if remaining <= 0.0:
		if phase == WAITING:
			_marked_position = _choose_target_position()
			phase = WARNING
			remaining = WARNING_SECONDS
			warnings += 1
		else:
			zones.append({"position": _marked_position, "remaining": ACTIVE_SECONDS, "spill": false})
			phase = WAITING
			remaining = COOLDOWN_SECONDS
	queue_redraw()


# Target a cluster rather than always burning the first hero in the array.
# This rewards pre-battle spacing without changing player control or AI.
# Ties prefer the frontmost hero nearest the alchemist.
func _choose_target_position() -> Vector2:
	var best_position: Vector2 = alchemist.position
	var best_cluster_size: int = 0
	var best_distance_sq: float = INF
	for candidate in combat_units:
		if not is_instance_valid(candidate) or not candidate.alive or candidate.team != 0:
			continue
		var nearby_count: int = 0
		for friend in combat_units:
			if not is_instance_valid(friend) or not friend.alive or friend.team != 0:
				continue
			if candidate.position.distance_squared_to(friend.position) <= RADIUS * RADIUS:
				nearby_count += 1
		var distance_sq: float = candidate.position.distance_squared_to(alchemist.position)
		if nearby_count > best_cluster_size or (nearby_count == best_cluster_size and distance_sq < best_distance_sq):
			best_cluster_size = nearby_count
			best_distance_sq = distance_sq
			best_position = candidate.position
	return best_position


func _on_minion_died(unit: BattleUnit) -> void:
	if not running or not is_instance_valid(unit):
		return
	zones.append({"position": unit.position, "remaining": ACTIVE_SECONDS, "spill": true})
	spills += 1
	queue_redraw()


func _damage_in_zones() -> void:
	for unit in combat_units:
		if not is_instance_valid(unit) or not unit.alive or unit.team != 0:
			continue
		for zone in zones:
			if unit.position.distance_to(zone["position"]) <= RADIUS:
				unit.take_damage(PULSE_DAMAGE, "plague_alchemist", zone["position"])
				pulses += 1
				break


func _draw() -> void:
	if laboratory_spill_visuals:
		_draw_grounded_hazards()
		return
	for zone in zones:
		draw_circle(zone["position"], RADIUS, Color(0.32, 0.64, 0.17, 0.16))
		draw_arc(zone["position"], RADIUS, 0.0, TAU, 36, Color(0.54, 0.86, 0.21, 0.82), 2.0)
	if running and phase == WARNING and is_instance_valid(alchemist) and alchemist.alive:
		draw_arc(_marked_position, RADIUS, 0.0, TAU, 36, Color(0.94, 0.53, 0.15, 0.95), 3.0)


# Preserve the full actual damage circle. Only internal texture, source
# distinction and the existing warning's time visualization change.
func _draw_grounded_hazards() -> void:
	for zone in zones:
		var center: Vector2 = zone["position"]
		var age := ACTIVE_SECONDS - float(zone["remaining"])
		var spill: bool = zone.get("spill", false)
		var pigment := Color(0.31, 0.53, 0.13, 0.18) if spill else Color(0.26, 0.45, 0.19, 0.13)
		draw_circle(center, RADIUS, pigment)
		# Irregular nested puddle, bounded well inside the authoritative radius.
		# Deterministic geometry: no RNG or simulation changes.
		var reach := lerpf(0.48, 0.88, clampf(age / 0.24, 0.0, 1.0))
		if not spill:
			reach = 0.82
		for band in range(2):
			var shape := PackedVector2Array()
			for i in range(40):
				var angle := TAU * float(i) / 40.0
				var uneven := 0.82 + 0.08 * sin(angle * 5.0 + float(band)) + 0.06 * cos(angle * 9.0)
				var radius := RADIUS * reach * uneven * (1.0 - 0.26 * float(band))
				shape.append(center + Vector2.from_angle(angle) * radius)
			var ink := Color(0.43, 0.61, 0.17, 0.19) if spill else Color(0.32, 0.55, 0.25, 0.14)
			draw_colored_polygon(shape, ink)
		# Exact collision boundary never shrinks, even as the stain dissipates.
		draw_arc(center, RADIUS, 0.0, TAU, 64, Color(0.67, 0.77, 0.30, 0.85), 1.7, true)
		if spill and age < 0.30:
			var splash := clampf(age / 0.30, 0.0, 1.0)
			for i in range(7):
				var angle := TAU * float(i) / 7.0 + 0.23
				var point := center + Vector2.from_angle(angle) * RADIUS * lerpf(0.22, 0.73, splash)
				draw_circle(point, lerpf(3.0, 1.0, splash), Color(0.73, 0.85, 0.37, 0.75 * (1.0 - splash)))
	if running and phase == WARNING and is_instance_valid(alchemist) and alchemist.alive:
		# Full amber boundary is visible from the first warning frame.
		draw_circle(_marked_position, RADIUS, Color(0.67, 0.38, 0.12, 0.075))
		draw_arc(_marked_position, RADIUS, 0.0, TAU, 64, Color(0.94, 0.53, 0.15, 0.65), 1.8, true)
		var progress := clampf(1.0 - remaining / WARNING_SECONDS, 0.0, 1.0)
		if progress > 0.0:
			draw_arc(_marked_position, RADIUS, -PI / 2.0, -PI / 2.0 + TAU * progress, 64, Color(1.0, 0.71, 0.28, 0.97), 3.0, true)
