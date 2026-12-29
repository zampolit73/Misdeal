extends Node2D
## The casting is a rigid cutout from the original painting. The iron clapper
## pivots inside the mouth and lags the casting. It never drives combat.
const HINGE := Vector2(800, 108)
const SOURCE_PIN := Vector2(1034, 55)
const REST := 0.075
const SETTLE := 3.6
const OUTLINE := [
	Vector2(1030,56), Vector2(1038,56), Vector2(1039,62), Vector2(1052,65),
	Vector2(1059,72), Vector2(1056,82), Vector2(1067,86), Vector2(1078,94),
	Vector2(1082,102), Vector2(1087,132), Vector2(1093,151), Vector2(1101,163),
	Vector2(1111,174), Vector2(1124,192), Vector2(1126,198), Vector2(1123,203),
	Vector2(1113,210), Vector2(1097,216), Vector2(1074,221), Vector2(1047,224),
	Vector2(1017,225), Vector2(994,223), Vector2(975,219), Vector2(967,214),
	Vector2(966,207), Vector2(971,195), Vector2(980,181), Vector2(987,166),
	Vector2(991,147), Vector2(992,121), Vector2(992,107), Vector2(995,99),
	Vector2(1006,89), Vector2(1015,85), Vector2(1010,77), Vector2(1017,68), Vector2(1030,62)
]
const FRACTURE := [
	Vector2(1059,106), Vector2(1052,115), Vector2(1055,120), Vector2(1050,129),
	Vector2(1045,135), Vector2(1049,144), Vector2(1047,149), Vector2(1042,152),
	Vector2(1041,162), Vector2(1051,165), Vector2(1056,175), Vector2(1054,181)
]
var struck := false
var age := 0.0
var _enabled := true
var _casting: Texture2D
var _beam: Texture2D
var _body := PackedVector2Array()
var _uv := PackedVector2Array()


func mount(source: Texture2D, plate: Texture2D) -> void:
	_beam = plate
	_casting = source
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for point: Vector2 in OUTLINE:
		_body.append(point - SOURCE_PIN)
		_uv.append(point / source.get_size())
	set_process(false)
	queue_redraw()


func strike() -> void:
	if struck or not _enabled:
		return
	struck = true
	set_process(true)


func sync_motion(enabled: bool, frozen: bool) -> void:
	if _enabled != enabled:
		_enabled = enabled
		queue_redraw()
	set_process(enabled and not frozen and struck and age < SETTLE)


func _process(delta: float) -> void:
	age = minf(SETTLE, age + delta)
	if age >= SETTLE:
		set_process(false)
	queue_redraw()


func _draw() -> void:
	if _casting == null:
		return
	# A wrought mounting strap spans the crossbeam. All distances are
	# 1280x720 artwork coordinates, with the origin on the fixed axle.
	# Reuse a riveted iron band from the same crossbeam.
	draw_rect(Rect2(-8,-24,16,27), Color("131013"))
	draw_texture_rect_region(_beam,Rect2(-10,-49,20,45),Rect2(701,59,18,40))
	draw_circle(Vector2.ZERO, 10.0, Color("131013"))
	var t := age if _enabled else 0.0
	var damping := exp(-1.05 * t) * (1.0 - smoothstep(2.8, SETTLE, t))
	var angle := REST + 0.286 * sin(5.20 * t) * damping
	draw_set_transform(Vector2.ZERO, angle)
	draw_colored_polygon(_body, Color.WHITE, _uv, _casting)
	# A faint warm catch inside the actual split. No screen flash.
	if t > 0.0 and t < 1.7:
		var heat := (1.0 - exp(-32.0 * t)) * exp(-2.9 * t)
		var seam := PackedVector2Array()
		for point: Vector2 in FRACTURE:
			seam.append(point - SOURCE_PIN)
		draw_polyline(seam, Color(0.94,0.39,0.12,0.30 * heat), 7.0, true)
		draw_polyline(seam, Color(1.0,0.79,0.42,heat), 2.1, true)
	# Occlude the painted striker inside the dark opening. The clapper
	# follows a shorter pendulum arc, checked by the sides of the bell.
	var mouth := Vector2(13,149).rotated(angle)
	draw_set_transform(mouth, angle-REST, Vector2(1,0.24))
	draw_circle(Vector2.ZERO, 66, Color(0.03,0.018,0.017,0.77))
	draw_circle(Vector2.ZERO, 29, Color("0b0707"))
	for radius in [61,68,72]:
		draw_arc(Vector2.ZERO, radius, 0.21, 2.72, 24, Color(0.40,0.22,0.12,0.29),2.0)
	draw_arc(Vector2.ZERO, 74, 1.02, 2.05, 12, Color(0.5,0.32,0.17,0.40),1.8)
	var lag := clampf(-0.66*sin(5.20*t)*damping + 0.16*sin(8.2*t)*exp(-1.8*t), -0.46,0.46)
	# Project the hidden upper part of the clapper into the visible aperture.
	var pin := mouth + Vector2(45.0 * sin(lag), -12.0).rotated(angle-REST)
	draw_set_transform(pin, angle - REST + lag)
	_draw_clapper()
	draw_set_transform(Vector2.ZERO)
	draw_circle(Vector2.ZERO,7.0,Color("281e1b"))
	draw_arc(Vector2.ZERO, 6.0, 3.1, 5.8, 10, Color("685345"), 1.5)
	draw_circle(Vector2(-1,-1),3.8,Color("443b35"))
	draw_circle(Vector2(-2,-3),1.6,Color("bc9461"))


func _draw_clapper() -> void:
	# Forged drop, two narrow collars and a worn edge on the moonlit side.
	var edge := PackedVector2Array([Vector2(-3,0),Vector2(-3,14),Vector2(-5,22),
		Vector2(-4,25),Vector2(-9,31),Vector2(-9,37),Vector2(-5,42),Vector2(-2,43),
		Vector2(-1,47),Vector2(2,47),Vector2(3,43),Vector2(7,41),Vector2(10,35),
		Vector2(8,30),Vector2(4,26),Vector2(5,23),Vector2(3,18),Vector2(3,0)])
	draw_colored_polygon(edge, Color("120e10"))
	draw_line(Vector2(-1,4), Vector2(-1,25), Color("523929"), 2.5)
	draw_line(Vector2(-3,18), Vector2(-3,24), Color("86613b"), 1.2)
	draw_colored_polygon(PackedVector2Array([Vector2(-3,26),Vector2(-7,31),Vector2(-7,36),
		Vector2(-4,40),Vector2(2,40),Vector2(7,36),Vector2(5,30),Vector2(2,27)]),Color("392920"))
	draw_arc(Vector2(0,34), 6.8, 2.45, 4.93, 8, Color("815435"), 1.7)
	draw_line(Vector2(-3,30),Vector2(-4,34),Color("c49458"),1.6)
	draw_line(Vector2(-4,25),Vector2(3,25),Color("957145"),1.3)
	draw_line(Vector2(-2,42),Vector2(1,44),Color("715237"),1.4)
