extends Node2D
## D412 Ranger on Iron Wall. The shaft has no physics, timer or damage callback.
signal landed(role: String)

const INK := Color("301d18")
const WOOD := Color("c18c54")
const LINEN := Color("e1c493")
const FLINT := Color("fff4cf")
const COPPER := Color("e3742c")
const GOLD := Color("ffc462")
const IVORY := Color("efdfbc")
const SHADE := Color("917a64")
const LIFE := 0.32
var preparation := {}
var impacts: Array[Dictionary] = []


func _ready() -> void:
	z_as_relative = false
	z_index = 1045
	process_priority = -2
	set_process(false)


func withdraw() -> void:
	if not preparation.is_empty():
		preparation.clear()
		queue_redraw()


func _edge(center: Vector2, side: float, armor: bool, bow: Vector2) -> Vector2:
	var edge := center.x - side * (37.0 if armor else 13.0)
	# At close range aim higher on the same shield. Never pitch the shaft
	# vertically when the weapon itself overlaps the recipient.
	var near_y := clampf(bow.y, center.y - 35, center.y - 14)
	return Vector2(edge, lerpf(near_y, center.y - 18, smoothstep(26, 104, (edge - bow.x) * side)))


# Atlas coordinates relative to the centre of each painted 96px cell.
func aim(sprite: Sprite2D, shift: Vector2, victim: Node2D, center: Vector2, remaining: float) -> int:
	var side := -1.0 if sprite.flip_h else 1.0
	var origin := to_local(sprite.global_position + shift)
	var scale_x := to_local(sprite.to_global(Vector2.RIGHT) + shift) - origin
	var scale_y := to_local(sprite.to_global(Vector2.DOWN) + shift) - origin
	var basis := Transform2D(scale_x * side, scale_y, origin)
	var start := basis * Vector2(29, -12)
	var end := _edge(to_local(center), side, victim.get("visual_role") == "crypt_guard", start)
	var gap := maxf(0, (end.x - start.x) * side)
	# Never draw through a shield that is already touching the bow.
	var travel := clampf(gap / 1580.0, 0.028, 0.084) if gap > 22.0 else 0.0
	var flight := 1.0 - remaining / travel if travel > remaining else 0.0
	var cel := 2 if remaining > 0.13 else (3 if flight == 0.0 else 4)
	preparation = {"basis": basis, "cel": cel, "victim": weakref(victim), "start": start, "end": end,
			"flight": flight, "gap": gap}
	queue_redraw()
	return cel


func contact(source: Vector2, center: Vector2, victim: Node2D, loss: float) -> void:
	withdraw()
	if loss <= 0.0:
		return
	var role: String = victim.get("visual_role")
	var side := -1.0 if source.x > center.x else 1.0
	var bow := to_local(source) + Vector2(side * 41, -40)
	var point := _edge(to_local(center), side, role == "crypt_guard", bow)
	var gap := absf(center.x - source.x)
	var run := maxf((point.x - bow.x) * side, 45.0)
	var direction := Vector2(side, clampf((point.y - bow.y) / run, -0.35, 0.46)).normalized()
	if impacts.size() >= 4:
		impacts.pop_front()
	impacts.append({"point": point, "direction": direction, "age": 0.0, "side": side, "armor": role == "crypt_guard",
			"length": clampf(gap - 56.0, 14.0, 38.0), "origin": to_local(victim.global_position), "victim": weakref(victim)})
	set_process(true)
	queue_redraw()
	landed.emit(role)


func _process(delta: float) -> void:
	for i in range(impacts.size() - 1, -1, -1):
		impacts[i].age += delta
		if impacts[i].age >= LIFE:
			impacts.remove_at(i)
	set_process(not impacts.is_empty())
	queue_redraw()


func _stroke(a: Vector2, b: Vector2, color: Color, width: float, alpha := 1.0) -> void:
	draw_line(a.round(), b.round(), Color(color, alpha), width)


func _shaft(tip: Vector2, d: Vector2, length: float, alpha: float, bend := 0.0) -> void:
	var n := d.orthogonal()
	var tail := tip - d * length + n * bend
	var mid := tip.lerp(tail, 0.48) - n * bend * 0.65
	_stroke(tail, mid, INK, 4, alpha)
	_stroke(mid, tip, INK, 4, alpha)
	_stroke(tail, mid, WOOD, 2, alpha)
	_stroke(mid, tip, LINEN, 2, alpha)
	_stroke(tip - d * 6 + n * 2, tip, FLINT, 2, alpha)
	_stroke(tip - d * 6 - n * 2, tip, SHADE, 2, alpha)
	for side in [-1.0, 1.0]:
		_stroke(tail + n * side * 3, tail + d * 7, IVORY, 2, alpha)
	_stroke(tail + d * 7, tail + d * 10, COPPER, 2, alpha)


func _draw_bow(p: Dictionary) -> void:
	var target := (p.victim as WeakRef).get_ref() as Node2D
	if not is_instance_valid(target) or not target.is_inside_tree() or target.is_queued_for_deletion() or not target.get("alive"):
		return
	var basis: Transform2D = p.basis
	var t: float = p.flight
	var rising: bool = p.cel == 2
	var upper := Vector2(16, -36) if rising else Vector2(18, -33)
	var lower := Vector2(17, 12) if rising else Vector2(20, 14)
	var nock := Vector2(-5, -15) if rising else Vector2(-16, -12)
	if p.cel == 4:
		upper = Vector2(21, -27)
		lower = Vector2(21, 20)
		nock = Vector2(21 + sin(t * TAU * 1.4) * (1.0 - t) * 5.0, -4)
	var pin := basis * nock
	for end: Vector2 in [basis * upper, basis * lower]:
		_stroke(end, pin, INK, 2, 0.58)
		_stroke(end, pin, LINEN, 1, 0.65 if rising else 0.88)
	if rising:
		# The first cel has its own arrow painted all the way to the tip.
		_stroke(basis * Vector2(23,-15), basis * Vector2(31,-15), FLINT, 1, 0.7)
	elif p.cel == 3:
		_shaft(p.start, basis.x.normalized(), pin.distance_to(p.start), 0.93)
	else:
		var start: Vector2 = p.start
		var end: Vector2 = p.end
		var rise := minf(p.gap * 0.042, 7.0)
		var tip := start.lerp(end, t) + Vector2.UP * 4 * rise * t * (1 - t)
		var tangent := end - start + Vector2.UP * 4 * rise * (1 - 2 * t)
		tangent.y = clampf(tangent.y, -0.46 * p.gap, 0.53 * p.gap)
		var d := tangent.normalized()
		var length := minf(44, 25 + p.gap * 0.2)
		var trail := minf(43.0, start.distance_to(tip) * 0.52)
		var tail := tip - d * length
		_stroke(tail - d * trail, tail, LINEN, 3, 0.23)
		_stroke(tail - d * trail * 0.72, tail, FLINT, 1, 0.68)
		_stroke(tail - d * trail * 0.4 + Vector2.DOWN * 4, tail + Vector2.DOWN * 3, WOOD, 1, 0.65)
		_shaft(tip, d, length, 1.0, 1.7 * sin(TAU * t))
		_stroke(tip - d * 7, tip + d, FLINT, 3)


func _impact(m: Dictionary) -> void:
	var p: Vector2 = m.point
	var d: Vector2 = m.direction
	var side: float = m.side
	var age: float = m.age
	var fade := 1.0 - smoothstep(0.14, LIFE, age)
	var flash := 1.0 - smoothstep(0.0, 0.085, age)
	if m.armor:
		# The point catches, slips down the rim and kicks the fletching up.
		var slip := maxf(0, age - 0.024)
		var tip := p + Vector2(-side * 106 * slip, 115 * slip + 590 * slip * slip)
		_shaft(tip, d.rotated(side * slip * 8), m.length, fade, sin(60 * age) * 3 * flash)
		if flash > 0.0:
			_stroke(p + Vector2(-side * 2, -15), p + Vector2(side * 3, 17), GOLD, 6, flash * 0.50)
			_stroke(p + Vector2(-side * 2, -12), p + Vector2(side * 3, 10), FLINT, 2, flash)
	else:
		var actor := (m.victim as WeakRef).get_ref() as Node2D
		if is_instance_valid(actor) and actor.is_inside_tree() and not actor.is_queued_for_deletion():
			var offset: Vector2 = to_local(actor.global_position) - m.origin + actor.get("hit_kick_offset")
			var bury := smoothstep(0, 0.055, age)
			_shaft(p + offset.limit_length(24) + d * (3 * bury), d, m.length - 4 * bury,
					fade, sin(age * 88) * 4.5 * exp(-age * 12))
	if flash > 0.0:
		_stroke(p - d * 12, p + d * 5, GOLD if m.armor else IVORY, 7, flash * 0.65)
		_stroke(p - d * 7, p + d * 5, FLINT, 3, flash)
	# Fixed, asymmetric fan. Ballistic flecks stay at the impact origin.
	for i in (9 if m.armor else 7):
		var speed := (225.0 + float((i * 59) % 140)) if m.armor else (165.0 + float((i * 47) % 112))
		var angle := -1.47 + i * (0.314 if m.armor else 0.435)
		var velocity := Vector2(-side * cos(angle), sin(angle)) * speed
		if not m.armor and i in [2, 4, 5]:
			velocity.x *= -0.91
		var elapsed := age + 0.023
		var head := p + velocity * elapsed + Vector2.DOWN * 565 * elapsed * elapsed
		var alpha := fade * (1 - smoothstep(0.105, 0.20 + 0.017 * (i % 5), age))
		if alpha <= 0.0:
			continue
		if m.armor:
			var tail := head - (velocity + Vector2.DOWN * 1130 * elapsed) * (0.02 + (i % 3) * 0.012) * alpha
			_stroke(tail, head, COPPER, 3, alpha * 0.96)
			_stroke(tail.lerp(head, 0.32), head, GOLD, 2, alpha)
			draw_rect(Rect2(head.round(), Vector2(2, 2)), Color(FLINT, alpha))
		else:
			var facet := Vector2.from_angle(i + age * (14 + i * 3)) * (2.5 + i % 3)
			_stroke(head - facet, head + facet, INK, 6, alpha * 0.86)
			_stroke(head - facet, head + facet, SHADE, 4, alpha)
			_stroke(head - facet, head + facet * 0.52, FLINT, 3, alpha)


func _draw() -> void:
	if not preparation.is_empty():
		_draw_bow(preparation)
	for mark: Dictionary in impacts:
		_impact(mark)
