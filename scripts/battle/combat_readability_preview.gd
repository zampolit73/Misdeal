extends Node2D
## A/B QA presentation only. Never call combat rules or generate random values.
## All positions arrive in the same 2D space used by authoritative attacks.

const FLOOR_Y := 36.0
const CHEST_Y := -18.0
const WINDUP := 0.22
const CONTACT_POSE_TIME := 0.105
const MAX_MARKS := 18
const CLEANUP_AFTER := 0.11
const STEEL := Color("efdbab")
const ARROW := Color("dbc990")
const AXE := Color("e4a279")
const INK := Color("34201c")
const BONE := Color("f4ddaa")

var enabled := true
var windups: Dictionary = {}
var marks: Array[Dictionary] = []
var clock := 0.0


static func supports(role: String, team: int) -> bool:
	return (team == 0 and role in ["knight", "ranger"]) or (team == 1 and role == "gart")


func set_preview(value: bool) -> void:
	enabled = value
	clear_all()


func clear_all() -> void:
	windups.clear()
	marks.clear()
	set_process(false)
	queue_redraw()


func clear_windup(id: int) -> void:
	if windups.erase(id):
		queue_redraw()


func show_windup(id: int, role: String, source: Vector2, target: Vector2, remaining: float, radius: float) -> void:
	if not enabled or remaining <= 0.0 or remaining > WINDUP:
		clear_windup(id)
		return
	windups[id] = {
		"role": role, "source": to_local(source), "target": to_local(target), "radius": radius,
		"progress": clampf(1.0 - remaining / WINDUP, 0.0, 1.0), "updated": clock,
	}
	set_process(true)
	queue_redraw()


func contact(role: String, source: Vector2, target: Vector2, mitigated: bool) -> void:
	if not enabled:
		return
	_add_mark({
		"role": role, "source": to_local(source), "target": to_local(target),
		"mitigated": mitigated, "age": 0.0, "lifetime": 0.19 if role == "knight" else 0.15,
	})


func gart_impact(center: Vector2, radius: float, actual_hits: Array[Vector2]) -> void:
	if not enabled:
		return
	var points := PackedVector2Array()
	for point in actual_hits:
		points.append(to_local(point))
	_add_mark({"role": "gart", "target": to_local(center), "radius": radius,
		"hits": points, "age": 0.0, "lifetime": 0.24})


func _add_mark(mark: Dictionary) -> void:
	if marks.size() >= MAX_MARKS:
		marks.pop_front()
	marks.append(mark)
	set_process(true)
	queue_redraw()


func _ready() -> void:
	set_process(false)


func _process(delta: float) -> void:
	clock += delta
	for id in windups.keys():
		if clock - float(windups[id].updated) > CLEANUP_AFTER:
			windups.erase(id)
	for i in range(marks.size() - 1, -1, -1):
		marks[i].age += delta
		if float(marks[i].age) >= float(marks[i].lifetime):
			marks.remove_at(i)
	queue_redraw()
	if windups.is_empty() and marks.is_empty():
		set_process(false)


func _draw() -> void:
	for entry: Dictionary in windups.values():
		var fade := lerpf(0.35, 0.78, entry.progress)
		var center: Vector2 = entry.target + Vector2(0.0, FLOOR_Y)
		match entry.role:
			"gart":
				# Dashes distinguish a conditional wind-up from a resolved hit.
				_ring(center, entry.radius, Color(AXE, fade), true)
			"ranger":
				# Aim marks stay on the ground; no across-screen target ray.
				_aim(center, Color(ARROW, fade * 0.8))
	for mark in marks:
		var progress := clampf(float(mark.age) / float(mark.lifetime), 0.0, 1.0)
		var fade := 1.0 - smoothstep(0.16, 1.0, progress)
		match mark.role:
			"knight":
				_slash(mark.source, mark.target, fade, mark.mitigated)
			"ranger":
				_arrow_contact(mark.source, mark.target, fade)
			"gart":
				var center: Vector2 = mark.target + Vector2(0.0, FLOOR_Y)
				_ring(center, mark.radius, Color(AXE, fade * 0.86), false)
				for point in mark.hits:
					# These ticks are for actual recorded HP loss, never inferred
					# by a second pass over the combat roster.
					_aim(point + Vector2(0.0, FLOOR_Y), Color(BONE, fade))


func _ring(center: Vector2, radius: float, tint: Color, dashed: bool) -> void:
	if radius <= 0.0:
		return
	for i in 12:
		var a := TAU * float(i) / 12.0
		var b := a + TAU / (16.0 if dashed else 12.0)
		draw_arc(center, radius, a, b, 6, Color(INK, tint.a * 0.76), 3.6, true)
		draw_arc(center, radius, a, b, 6, tint, 1.8, true)


func _aim(center: Vector2, tint: Color) -> void:
	for side: float in [-1.0, 1.0]:
		var a := center + Vector2(side * 18.0, -4.0)
		var b := center + Vector2(side * 22.0, 0.0)
		var c := center + Vector2(side * 18.0, 4.0)
		draw_polyline(PackedVector2Array([a, b, c]), Color(INK, tint.a), 3.8, true)
		draw_polyline(PackedVector2Array([a, b, c]), tint, 1.8, true)


func _slash(source: Vector2, target: Vector2, fade: float, mitigated: bool) -> void:
	var sign_x := -1.0 if target.x < source.x else 1.0
	var end := target + Vector2(-sign_x * 23.0, CHEST_Y)
	if mitigated:
		# An actual damage-reduction event: a small hard spark, not a claim
		# of immunity or a new blocking mechanic.
		draw_line(end + Vector2(-5, -9), end + Vector2(7, 7), Color(STEEL, fade), 2.0, true)
		draw_line(end + Vector2(-7, 5), end + Vector2(5, -5), Color(BONE, fade * 0.8), 1.5, true)
		return
	var points := PackedVector2Array([
		end + Vector2(-sign_x * 32.0, -18.0),
		end + Vector2(-sign_x * 19.0, -7.0),
		end + Vector2(-sign_x * 8.0, 0.0),
		end + Vector2(0.0, 3.0),
	])
	draw_polyline(points, Color(INK, fade * 0.84), 4.0, true)
	draw_polyline(points, Color(STEEL, fade * 0.92), 2.0, true)


func _arrow_contact(source: Vector2, target: Vector2, fade: float) -> void:
	var direction := source.direction_to(target)
	if direction == Vector2.ZERO:
		return
	# The game resolves ranged damage instantly. Only the terminal shaft
	# exists at the contact beat: never a false projectile arriving later.
	var end := target - direction * 17.0 + Vector2(0.0, CHEST_Y)
	var start := end - direction * minf(26.0, source.distance_to(target) * 0.48)
	draw_line(start, end, Color(INK, fade), 4.0, true)
	draw_line(start, end, Color(ARROW, fade * 0.96), 2.0, true)
	draw_line(end, end - direction * 6.0 + direction.orthogonal() * 2.3, Color(BONE, fade), 1.6, true)
