extends Node2D
## An Iron Wall preview, scoped to one D412 Mage. No timers or combat queries.
signal landed(victim_id: int, primary: bool)

const OBSIDIAN := Color("361d50")
const AMETHYST := Color("9850d4")
const LILAC := Color("d899ff")
const ROSE := Color("ffc3ef")
const PEARL := Color("fff7e3")
const CAST := 0.22
const LIFE := 0.46
const SPLASH_LIFE := 0.30
const SHARD_COUNT := 8
const CRYSTAL := [Vector2(17,-30), Vector2(18.5,-30), Vector2(20.5,-31)]
# Only the painted pixels catch the last light. Sample the current pose, not
# the impact pose. No material, tint, or modulate changes on the actor itself.
const RIM := """
shader_type canvas_item;
render_mode unshaded, blend_add;
void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	float edge = min(texture(TEXTURE, UV + px * vec2(-1.6, -1.0)).a,
		texture(TEXTURE, UV + px * vec2(1.0, -1.6)).a);
	float metal = smoothstep(0.12, 0.76, dot(COLOR.rgb, vec3(0.4, 0.4, 0.2)));
	vec3 glow = vec3(0.27, 0.07, 0.41) + vec3(0.42, 0.25, 0.49) * metal;
	COLOR = vec4(glow * (1.0 + 0.52 * (1.0 - edge)), COLOR.a);
}
"""
var cast := {}
var marks: Array[Dictionary] = []
var _rim := Node2D.new()
var _bloom := GradientTexture2D.new()


func _ready() -> void:
	z_as_relative = false
	z_index = 1046
	process_priority = -2
	_bloom.width = 96
	_bloom.height = 96
	_bloom.fill = GradientTexture2D.FILL_RADIAL
	_bloom.fill_from = Vector2(0.5,0.5)
	_bloom.fill_to = Vector2(1,0.5)
	_bloom.gradient = Gradient.new()
	_bloom.gradient.offsets = PackedFloat32Array([0.0,0.19,0.52,1.0])
	_bloom.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0.72),Color(1,1,1,0.23),Color(1,1,1,0)])
	var shader := Shader.new()
	shader.code = RIM
	var material_rim := ShaderMaterial.new()
	material_rim.shader = shader
	_rim.material = material_rim
	_rim.z_index = -1
	_rim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_rim)
	_rim.draw.connect(_draw_residue)
	set_process(false)


func withdraw() -> void:
	if not cast.is_empty():
		cast.clear()
		queue_redraw()


func _chest(center: Vector2, side: float) -> Vector2:
	return center + Vector2(-side * 13, -18)


# Called only while the game is ticking a valid candidate's cooldown.
func prepare(staff: Sprite2D, offset: Vector2, victim: Node2D, center: Vector2, remaining: float) -> int:
	var side := -1.0 if staff.flip_h else 1.0
	var tip := to_local(staff.to_global(CRYSTAL[2] * Vector2(side,1)) + offset)
	var end := _chest(to_local(center), side)
	var span := tip.distance_to(end)
	var duration := clampf(span / 1280.0, 0.045, 0.10)
	var flight := clampf(1.0 - remaining / duration, 0.0, 1.0)
	var pose := 2 if flight > 0.0 else (1 if remaining <= 0.155 else 0)
	var pin: Vector2 = CRYSTAL[pose] * Vector2(side,1)
	cast = {"victim": weakref(victim), "start": to_local(staff.to_global(pin) + offset),
			"end": end, "side": side, "flight": flight, "charge": clampf((CAST - remaining) / (CAST - duration), 0, 1)}
	queue_redraw()
	return pose


func impact(source: Vector2, center: Vector2, victim: Node2D, loss: float, primary: bool) -> void:
	if primary:
		withdraw()
	if loss <= 0.0:
		return
	var side := -1.0 if source.x > center.x else 1.0
	var point := _chest(to_local(center), side)
	var origin := to_local(victim.global_position)
	var start := to_local(source) + Vector2(side * 30,-71)
	var d := start.direction_to(point)
	if d.is_zero_approx():
		d = Vector2(side,0)
	if marks.size() >= 6:
		marks.pop_front()
	marks.append({"victim": weakref(victim), "origin": origin, "point": point,
			"direction": d, "primary": primary, "age": 0.0, "life": LIFE if primary else SPLASH_LIFE})
	set_process(true)
	queue_redraw()
	_rim.queue_redraw()
	landed.emit(victim.get_instance_id(), primary)


func _process(delta: float) -> void:
	for i in range(marks.size() - 1, -1, -1):
		marks[i].age += delta
		if marks[i].age >= marks[i].life:
			marks.remove_at(i)
	set_process(not marks.is_empty())
	queue_redraw()
	_rim.queue_redraw()


func _recipient(mark: Dictionary) -> Node2D:
	var unit := (mark.victim as WeakRef).get_ref() as Node2D
	if is_instance_valid(unit) and unit.is_inside_tree() and not unit.is_queued_for_deletion():
		return unit
	return null


func _draw_residue() -> void:
	for mark: Dictionary in marks:
		var unit := _recipient(mark)
		if unit == null or not unit.is_visible_in_tree() or to_local(unit.global_position).distance_to(mark.origin) > 34.0:
			continue
		var sprite := unit.get_node_or_null("ArtSprite") as Sprite2D
		if sprite == null or not sprite.visible or sprite.texture == null:
			continue
		var strength := (0.78 if mark.primary else 0.49) * (1.0 - smoothstep(0.035, mark.life, mark.age))
		var basis := _rim.global_transform.affine_inverse() * sprite.global_transform
		if sprite.flip_h:
			basis.x = -basis.x
		_rim.draw_set_transform_matrix(basis)
		_rim.draw_texture(sprite.texture, -sprite.texture.get_size() * 0.5, Color(Color.WHITE, strength * sprite.modulate.a))


func _haze(p: Vector2, radius: float, alpha: float, tone: Color, aspect := 1.0) -> void:
	var r := Vector2(radius, radius * aspect)
	draw_texture_rect(_bloom, Rect2(p - r, 2.0 * r), false, Color(tone, alpha))


func _line(a: Vector2, b: Vector2, tone: Color, width: float, alpha: float) -> void:
	draw_line(a.round(), b.round(), Color(tone, alpha), width)


# A point, a dark bevel and a lit facet. All geometry is in battle pixels.
func _shard(p: Vector2, d: Vector2, length: float, width: float, alpha: float, hot := false) -> void:
	var n := d.orthogonal()
	var a := p - d * length * 0.45
	var b := p + d * length
	var c := p + n * width
	var e := p - n * width * 0.72
	draw_colored_polygon(PackedVector2Array([a,c,b,e]),Color(AMETHYST if hot else OBSIDIAN,alpha))
	draw_colored_polygon(PackedVector2Array([a,e,b]),Color(PEARL if hot else LILAC,alpha))
	_line(c, b, ROSE if hot else AMETHYST, 1.0, alpha)


func _star(p: Vector2, r: float, alpha: float) -> void:
	_line(p - Vector2(r,0),p + Vector2(r,0), LILAC, 1.0, alpha)
	_line(p - Vector2(0,r * 0.77),p + Vector2(0,r * 0.77), PEARL, 1.0, alpha)
	_shard(p + Vector2(0,r * 0.14),Vector2.UP, r * 0.53, r * 0.24, alpha, true)


func _path(a: Vector2, b: Vector2, t: float) -> Vector2:
	# The crystal is above the chest. Drop into the last third of the arc.
	var arch := minf(15.0, absf(b.x - a.x) * 0.12)
	return a.lerp(b,t) + Vector2.UP * (4.0 * t * (1.0 - t) * arch)


func _draw_cast() -> void:
	var victim := _recipient(cast)
	if victim == null or not victim.get("alive"):
		return
	var pin: Vector2 = cast.start
	var end: Vector2 = cast.end
	var t: float = cast.flight
	var charge: float = cast.charge
	var side: float = cast.side
	if t == 0.0:
		# Three coiling fragments converge from below the health bar.
		for i in 3:
			var angle := 0.3 + i * 1.05 + 1.6 * charge
			var radius := (1.0 - charge) * (19 + 3 * i) + 4.0
			var p := pin + Vector2(cos(angle) * side, sin(angle) * 0.68 + 0.47) * radius
			_shard(p, p.direction_to(pin), 3.7 + i, 2.0, 0.48 + 0.50 * charge)
		_haze(pin, 13 + 11 * charge, 0.26 + charge * 0.54, AMETHYST, 0.74)
		_star(pin, 5.0 + 9.0 * charge, 0.50 + 0.50 * charge)
		return
	var head := _path(pin,end,t)
	var d := (_path(pin,end,t + 0.02) - head).normalized()
	var fade := 1.0 - smoothstep(0,0.68,t)
	_haze(pin, 20, 0.76 * fade, LILAC)
	_star(pin, 12, fade)
	# A taper of broken, offset strands terminates behind the travelling core.
	var length := minf(0.51, 62.0 / maxf(1.0,pin.distance_to(end)))
	var prev := head
	for i in range(1,10):
		var u := float(i) / 9.0
		var step_t := maxf(0,t - u * length)
		var next := _path(pin,end,step_t)
		var n := d.orthogonal() * sin(12.0 * u - t * 7) * (3 + 4 * u)
		var alpha := 1.0 - u * 0.96
		_line(prev,next,AMETHYST, 9 * alpha + 1, alpha * 0.77)
		_line(prev,next,LILAC, 3 * alpha + 0.6, alpha)
		if i % 3 != 0:
			_line(prev + n, next + n * 0.78, ROSE, 1.4, alpha * 0.86)
		prev = next
		if step_t <= 0: break
	_haze(head, 21, 0.88, AMETHYST)
	_shard(head - d * 4, d, 12, 6, 1.0, true)
	_line(head - d * 6,head + d * 3,PEARL, 3, 1.0)


func _draw_impact(mark: Dictionary) -> void:
	var p: Vector2 = mark.point
	var d: Vector2 = mark.direction
	var primary: bool = mark.primary
	var age: float = mark.age
	var power := 1.0 if primary else 0.56
	var flash := 1.0 - smoothstep(0.0, 0.116, age)
	var spread := 1.0 - pow(1.0 - minf(age / 0.28,1.0), 2.7)
	var drift := 1.0 - smoothstep(0.06,mark.life,age)
	var actor := _recipient(mark)
	var offset := Vector2.ZERO
	if actor != null:
		offset = (to_local(actor.global_position) - Vector2(mark.origin)).limit_length(24)
	# Ground light is narrow enough to leave the unit captions clear.
	_haze(p + offset + Vector2(0,51), 58 * power, drift * 0.52, AMETHYST, 0.19)
	_haze(p + offset, 37 * power, drift * 0.45, AMETHYST)
	if flash > 0.0:
		_haze(p, (28 + 22 * spread) * power, 0.87 * flash, LILAC)
		_star(p, (21 + 13 * spread) * power, flash)
		if primary:
			_shard(p, d.rotated(0.4), 20, 5, flash, true)
			_shard(p, -d.rotated(0.35), 15, 4, flash, true)
	var count := SHARD_COUNT if primary else 4
	for i in count:
		var v := d.rotated((TAU * i / count) + 0.23 * sin(i * 2.1 + 0.3))
		var dist := (24 + (i * 17) % 25) * power
		var head := p + v * (dist * spread + 4.0) + Vector2.DOWN * 265 * age * age
		var a := 1.0 - smoothstep(0.07, (0.23 + 0.035 * (i % 3)) * power, age)
		if a > 0.01:
			var along := v.rotated(age * (3.2 if i % 2 else -4.1))
			_shard(head, along, (5.8 + i % 4) * power, 3.4 * power, a, age < 0.048)
			_line(head - v * 5, head - v * 11, LILAC, 1.2, a * 0.59)
		if i % 2 == 0 and drift > 0.04:
			var mote := p + offset + Vector2(v.x * 18, v.y * 14 - age * 60) * power
			_line(mote, mote + Vector2(-1, 3), ROSE, 2, drift)


func _draw() -> void:
	for mark: Dictionary in marks:
		_draw_impact(mark)
	if not cast.is_empty():
		_draw_cast()
