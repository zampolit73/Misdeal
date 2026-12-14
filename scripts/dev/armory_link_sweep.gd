extends "res://scripts/dev/combat_diversity_armory_hazard.gd"
## Only the first windup is sustained by the Armorer. HP loss is authoritative.
const STAGGER := 3.0
const FLOOR := Vector2(0, BattleUnit.FLOOR_CONTACT_Y)
const SNAP_SECONDS := 0.38
var floor_view := Transform2D.IDENTITY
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
		if floor_view != Transform2D.IDENTITY:
			# Project the authoritative clipped polygon exactly once at sole height.
			draw_set_transform_matrix(floor_view.translated(FLOOR))
		super._draw()
		draw_set_transform_matrix(Transform2D.IDENTITY)
	var foot := floor_view * locked_origin + FLOOR
	if phase == WARN and warnings == 1 and is_instance_valid(smith) and smith.alive:
		var charge := 1.0 - remaining / WARNING_SECONDS
		_link(foot, floor_view * smith.position + FLOOR, charge)
	elif phase == RECOVER:
		if interrupted and warnings == 1 and not broken_early:
			var cut := (STAGGER - remaining) / SNAP_SECONDS
			if cut < 1.0:
				_link(foot, floor_view * severed_at + FLOOR, 1.0, cut)
				_sparks(floor_view * locked_origin.lerp(severed_at, 0.5) + FLOOR, cut)
		# Two open arcs count down the existing vulnerability on the floor.
		var duration := STAGGER if interrupted and warnings == 1 else RECOVERY_SECONDS
		var extent := clampf(remaining / duration, 0.0, 1.0) * 1.45
		# Match the flat foot rings. Actor positions are 36 px above the ground.
		draw_set_transform(foot, 0.0, Vector2(1.0, 0.46))
		for side in [0.0, PI]:
			draw_arc(Vector2.ZERO, source.body_radius+13.0, side-extent, side+extent, 28, Color("162128"), 6.0, true)
			draw_arc(Vector2.ZERO, source.body_radius+13.0, side-extent, side+extent, 28, Color("a8f6ee"), 3.0, true)
		draw_set_transform(Vector2.ZERO)

func _sparks(origin: Vector2, age: float) -> void:
	# Fragments fly out from the snapped link, entirely on the presentation clock.
	for velocity: Vector2 in [Vector2(-27,-39),Vector2(-9,-60),Vector2(11,-45),Vector2(28,-55),Vector2(37,-21)]:
		var offset := velocity * age + Vector2(0, 36 * age * age)
		var tangent := (velocity + Vector2(0, 72 * age)).normalized()
		var point := (origin + offset).round()
		draw_line(point, point - tangent * (9.0 - 6.0 * age), Color("ff9c38", 1.0-age), 3.0)
		draw_rect(Rect2(point-Vector2.ONE, Vector2(3,3)), Color("fff7c8", 1.0-age))

func _link(start: Vector2, finish: Vector2, charge: float, cut := 0.0) -> void:
	var span := start.distance_to(finish)
	var axis := start.direction_to(finish)
	var normal := axis.orthogonal()
	var ink := Color("251511", 1.0-cut)
	var bronze := Color("ffa844", 1.0-cut)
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
		var size := 6.0 if i == count or i == 0 else 4.0
		var points := PackedVector2Array([p-axis*size, p+normal*size, p+axis*size, p-normal*size, p-axis*size])
		draw_polyline(points, ink, 5.0)
		draw_polyline(points, bronze if t < 1.0-charge else Color("fff0b9", 1.0-cut), 2.0)
