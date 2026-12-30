extends Node2D
## Only the Iron Wall encounter owns this machinery. The backdrop advances
## it on the same pause-aware clock as the original flame and smoke masks.
const IRON := preload("res://shaders/iron_gate.gdshader")
const PATCHES := [
	Rect2(42,208,188,109), Rect2(230,179,166,115),
	Rect2(296,70,100,109), Rect2(359,32,37,38),
	Rect2(463,29,104,230), Rect2(1074,0,102,230),
	Rect2(666,45,242,269),
]
const CYCLE := 5.0
var elapsed := 0.0
var age := -1.0
var released := false
var _iron := ShaderMaterial.new()
var _plate: Texture2D


func mount(view: TextureRect) -> void:
	_plate = view.texture
	_iron.shader = IRON
	_iron.set_shader_parameter("source_plate", _plate)
	var rig := Node2D.new()
	rig.name = "Machinery"
	rig.material = _iron
	rig.show_behind_parent = true
	add_child(rig)
	rig.draw.connect(_paint.bind(rig))
	view.resized.connect(_fit.bind(view))
	_fit(view)


func _fit(view: TextureRect) -> void:
	scale = view.size / _plate.get_size()


func _paint(rig: Node2D) -> void:
	for patch: Rect2 in PATCHES:
		rig.draw_texture_rect_region(_plate, patch, patch)


func enable_motion(enabled: bool) -> void:
	visible = enabled
	if not enabled:
		age = -1.0
		_iron.set_shader_parameter("age", age)
		queue_redraw()


func release_gate() -> void:
	if released:
		return
	released = true
	if visible:
		age = 0.0


func advance(delta: float) -> void:
	elapsed += delta
	_iron.set_shader_parameter("elapsed", elapsed)
	if age >= 0.0:
		age += delta
		if age >= CYCLE:
			age = -1.0
		_iron.set_shader_parameter("age", age)
	queue_redraw()


func _draw() -> void:
	# Deterministic cinders. No gameplay random draws or particle nodes.
	var beat := elapsed*2.75 + smoothstep(0.4,2.95,age)*TAU
	for i in 16:
		var t := fposmod(beat - i*0.093,TAU) / TAU
		if t > 0.48:
			continue
		var start := Vector2(124.0 + 14.0*sin(i*4.7), 302.0)
		var drift := Vector2(145.0*sin(i*7.3), -155.0 - 135.0*cos(i*1.5)*cos(i*1.5))
		var point := start + drift*t + Vector2(72,226)*t*t
		var alpha := (1.0-smoothstep(0.19,0.48,t))*0.89
		draw_line(point, point + (drift+Vector2(144,452)*t)*0.016,Color(1.0,0.56,0.15,alpha),1.35)
	if age < 0.6 or age >= 4.9:
		return
	for i in 33:
		var t := fposmod(age*0.7+float(i)*0.328,1.0)
		var x := 784.0 + 84.0*sin(float(i)*5.93) + 11.0*sin(6.0*t+i)
		var y := 311.0 - t*(68.0+53.0*sin(i*1.63))
		var fade := smoothstep(0.6,1.9,age)*(1.0-smoothstep(3.7,4.32,age))
		var alpha := fade*0.95*sin(PI*t)
		draw_line(Vector2(x,y), Vector2(x+0.7,y-2.6), Color(1.0,0.70,0.32,alpha),1.15)
		var hit := age-4.32-i*0.001
		if hit > 0.0 and hit < 0.42:
			var left := i%2 == 0
			var v := Vector2((1 if left else -1)*(14.0+88.0*sin(i*6.1)), -45.0-96.0*absf(sin(i*4.42)))
			var tip := Vector2(680 if left else 894,270) + v*hit + Vector2(0,225)*hit*hit
			draw_line(tip,tip+v*0.02,Color(1.0,0.55,0.18,1.0-hit/0.42),1.4)
