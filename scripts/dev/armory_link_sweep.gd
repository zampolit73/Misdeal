extends "res://scripts/dev/combat_diversity_armory_hazard.gd"
## Only the first windup is sustained by the Armorer. HP loss is authoritative.
const STAGGER := WARNING_SECONDS + RECOVERY_SECONDS
var smith: BattleUnit
var interrupted := false
var broken_early := false
var severed_at := Vector2.ZERO

func configure(arena: Rect2, actors: Array[BattleUnit], sweep_enabled: bool) -> void:
	super.configure(arena, actors, sweep_enabled)
	for actor in participants:
		if actor.team == 1 and actor.visual_role == "bone_bailiff":
			smith = actor
			smith.damage_received.connect(_on_smith_damage)
			break

func _try_warning() -> void:
	super._try_warning()
	if phase == WARN and warnings == 1 and is_instance_valid(smith) and not smith.alive:
		broken_early = true
		_interrupt()

func _on_smith_damage(_actor: BattleUnit, loss: float) -> void:
	if loss > 0.0 and running and phase == WARN and warnings == 1:
		_interrupt()

func _interrupt() -> void:
	# Never emit sweep_resolving / sweep_damage on this edge. The ordinary
	# recovery clock owns the release, vulnerability and subsequent swings.
	interrupted = true
	severed_at = smith.position
	phase = RECOVER
	remaining = STAGGER
	source.damage_taken_multiplier = prior_damage_taken * RECOVERY_VULNERABILITY
	footprint.clear()
	last_hits = 0
	cancellations += 1
	queue_redraw()

func _draw() -> void:
	if not running:
		return
	if phase != RECOVER or impact_remaining > 0.0:
		super._draw()
	if phase == WARN and warnings == 1 and is_instance_valid(smith) and smith.alive:
		var charge := 1.0 - remaining / WARNING_SECONDS
		_link(locked_origin, smith.position, charge)
	elif phase == RECOVER:
		if interrupted and warnings == 1 and not broken_early:
			var cut := (STAGGER - remaining) / 0.26
			if cut < 1.0:
				_link(locked_origin, severed_at, 1.0, cut)
		# Two open arcs count down the existing vulnerability on the floor.
		var duration := STAGGER if interrupted and warnings == 1 else RECOVERY_SECONDS
		var extent := clampf(remaining / duration, 0.0, 1.0) * 1.45
		for side in [0.0, PI]:
			draw_arc(locked_origin, source.body_radius+11.0, side-extent, side+extent, 22, Color("162128"), 5.0, true)
			draw_arc(locked_origin, source.body_radius+11.0, side-extent, side+extent, 22, Color("9ee4de"), 2.0, true)

func _link(start: Vector2, finish: Vector2, charge: float, cut := 0.0) -> void:
	var span := start.distance_to(finish)
	var axis := start.direction_to(finish)
	var normal := axis.orthogonal()
	var ink := Color("251511", 1.0-cut)
	var bronze := Color("eeb46b", 1.0-cut)
	for part in [0, 1]:
		var anchor := start if part == 0 else finish
		var end := anchor.lerp(start.lerp(finish, 0.5), 1.0-cut)
		draw_line(anchor, end, ink, 5.0)
		draw_line(anchor, end, bronze, 2.0)
	var count := maxi(3, int(span / 14.0))
	for i in range(count + 1):
		var t := float(i) / count
		if cut > 0.0 and absf(t - 0.5) < 0.5 * cut:
			continue
		var p := start.lerp(finish, t)
		var size := 6.0 if i == count else 3.0
		var points := PackedVector2Array([p-axis*size, p+normal*size, p+axis*size, p-normal*size, p-axis*size])
		draw_polyline(points, ink, 5.0)
		draw_polyline(points, bronze if t < 1.0-charge else Color("fff0b9", 1.0-cut), 2.0)
