extends Node2D
## Fly loft behind the playable stage. Driven by the backdrop's pausable clock.
const LIGHT := preload("res://shaders/theatre_loft.gdshader")
const WOOD := Color("633429")
const EDGE := Color("1b1219")
const BRASS := Color("b7874e")
const SHINE := Color("f3cf8f")
const TWINE := Color("8a6851")
var clock := 0.0
var pulls := Vector2.ZERO
var taut := [false, false]
var impulse := [0.0, 0.0]
var controller: Node2D
var _plate: Texture2D
var light := ShaderMaterial.new()


func mount(view: TextureRect) -> void:
	_plate = view.texture
	light.shader = LIGHT
	light.set_shader_parameter("source_plate", _plate)
	var beams := Node2D.new()
	beams.name = "ArchLight"
	beams.material = light
	beams.show_behind_parent = true
	add_child(beams)
	beams.draw.connect(_paint_light.bind(beams))
	view.resized.connect(_fit.bind(view))
	_fit(view)


func _fit(view: TextureRect) -> void:
	scale = view.size / _plate.get_size()


func _paint_light(beams: Node2D) -> void:
	for patch: Rect2 in [Rect2(505, 41, 229, 332), Rect2(1083, 377, 74, 100)]:
		beams.draw_texture_rect_region(_plate, patch, patch)


func advance(delta: float) -> void:
	clock += delta
	light.set_shader_parameter("elapsed", clock)
	if is_instance_valid(controller) and controller.marionettes.size() == 2:
		for i in 2:
			var held: bool = controller.running and controller.is_linked(controller.marionettes[i])
			if held != taut[i]:
				taut[i] = held
				impulse[i] = clock
			pulls[i] = move_toward(pulls[i], float(held), delta * (2.25 if held else 3.75))
	light.set_shader_parameter("turn", -1.35 * (pulls.x + pulls.y))
	queue_redraw()


func _bar(a: Vector2, b: Vector2) -> void:
	draw_line(a, b, EDGE, 10.0)
	draw_line(a, b, WOOD, 6.0)
	draw_line(a + Vector2.UP*2.0, b + Vector2.UP*2.0, BRASS, 1.45)
	for end: Vector2 in [a, b]:
		draw_circle(end, 5.0, EDGE)
		draw_circle(end, 3.5, BRASS)
		draw_circle(end, 1.9, WOOD)
		draw_line(end + Vector2(-2,-2), end + Vector2(1,-3), SHINE, 1.0)


func _draw() -> void:
	for i in 2:
		var phase := 2.7 * i + clock * (1.64 + i*0.22)
		var age: float = clock - impulse[i]
		var kick := sin(11.5*age)*exp(-2.35*age) if impulse[i] > 0.0 else 0.0
		var load_amount := smoothstep(0.0, 1.0, pulls[i])
		var root := Vector2(401 + 442*i, -14)
		var angle := 0.058*sin(phase) + kick*0.092
		var length := 203.0 + 13.0*i + 45.0*load_amount - 10.0*kick
		var pivot := root + Vector2.DOWN.rotated(angle) * length
		var tilt := 0.14*cos(phase) + (0.27 if i == 0 else -0.27) + kick*0.72
		draw_set_transform(Vector2.ZERO)
		draw_line(root, pivot, EDGE, 4.2)
		draw_line(root + Vector2.RIGHT, pivot + Vector2.RIGHT, TWINE, 1.1)
		for n in 5:
			var bead := root.lerp(pivot, 1.0-(n*9.0+10.0)/length)
			draw_line(bead + Vector2(-3,1), bead + Vector2(3,-1), EDGE, 4.0)
			draw_line(bead + Vector2(-2,0), bead + Vector2(2,-2), BRASS, 1.4)
		draw_set_transform(pivot, tilt)
		for side: float in [-1.0, 1.0]:
			var tip := Vector2(40.0*side,0.0)
			var swing := sin(phase-0.54 + side)*0.21 - tilt - kick*0.48
			var end := tip + Vector2.DOWN.rotated(swing)*(30.0+side*9.0-9.0*load_amount)
			draw_line(tip, end, EDGE, 2.8)
			draw_line(tip, end, BRASS, 0.95)
			draw_arc(end, 3.4, -PI, PI, 10, EDGE, 3.2)
			draw_arc(end, 3.4, -PI, PI, 10, BRASS, 1.25)
			for strand: int in [-1, 1]:
				draw_line(end+Vector2.DOWN*3, end + Vector2(strand*3, 10+strand*2), WOOD, 1.5)
		_bar(Vector2(-13,-18), Vector2(13,18))
		_bar(Vector2(-40,0), Vector2(40,0))
		draw_circle(Vector2.ZERO, 7.0, EDGE)
		draw_circle(Vector2.ZERO, 5.0, BRASS)
		draw_circle(Vector2.ZERO, 3.0, WOOD)
		draw_line(Vector2(-3,-2),Vector2(1,-4), SHINE, 1.6)
	draw_set_transform(Vector2.ZERO)
