extends Node2D
## Two painted roosts on graveyard_ambush_v2. The backdrop owns the clock.
const WIND := preload("res://shaders/ambush_wind.gdshader")
const PATCHES := [Rect2(652, 0, 318, 168), Rect2(730, 238, 46, 73), Rect2(780, 238, 47, 73)]
const PERCH := [Vector2(816, 80), Vector2(953, 99)]
const ROOF := Vector2(249, 48)
const FINISH := 4.4
var elapsed := 0.0
var flight := -1.0
var startled := false
var _plate: Texture2D
var _wind := ShaderMaterial.new()
var _birds: Node2D


func mount(view: TextureRect) -> void:
	_plate = view.texture
	material = _wind
	_wind.shader = WIND
	_wind.set_shader_parameter("source_plate", _plate)
	_birds = Node2D.new()
	_birds.name = "Roost"
	add_child(_birds)
	_birds.draw.connect(_paint)
	view.resized.connect(_fit.bind(view))
	_fit(view)


func _draw() -> void:
	for region: Rect2 in PATCHES:
		draw_texture_rect_region(_plate, region, region)


func _fit(view: TextureRect) -> void:
	scale = view.size / _plate.get_size()


func enable_motion(enabled: bool) -> void:
	visible = enabled
	if not enabled and startled:
		flight = FINISH
		_wind.set_shader_parameter("flight", flight)
		_birds.queue_redraw()


func first_arrow() -> void:
	if startled:
		return
	startled = true
	flight = 0.0 if visible else FINISH
	_wind.set_shader_parameter("flight", flight)


func advance(delta: float) -> void:
	elapsed += delta
	if flight >= 0.0:
		flight = minf(FINISH, flight + delta)
		_wind.set_shader_parameter("flight", flight)
	_wind.set_shader_parameter("elapsed", elapsed)
	_birds.queue_redraw()


func _paint() -> void:
	_raven(1, flight - 0.26)
	_raven(0, flight)
	_birds.draw_set_transform(Vector2.ZERO)
	if flight > 0.0 and flight < FINISH:
		_litter()


func _raven(index: int, age: float) -> void:
	var start: Vector2 = PERCH[index]
	var near_bird := index == 0
	var duration := 3.24 if near_bird else 3.81
	var t := clampf((age - 0.115) / duration, 0.0, 1.0)
	if not near_bird and t >= 1.0:
		return
	var beat := t * (64.0 if near_bird else 72.0) - 0.55
	var open := smoothstep(0.0, 0.05, t)
	var opacity := 1.0
	var size := 1.0
	var pos := start
	var tip := 0.0
	if near_bird:
		# Dive into the light, brake above the chapel and put both feet down.
		pos = start.bezier_interpolate(Vector2(681, 233), Vector2(369, 126), ROOF, t)
		open *= 1.0 - smoothstep(0.927, 1.0, t)
		size += 0.51 * sin(PI * t) - 0.19 * t
		tip = lerpf(-0.43, 0.53, smoothstep(0.09, 0.84, t))
	else:
		# The second bird turns away and recedes into the mist beyond the wall.
		pos = start.bezier_interpolate(Vector2(858, 200), Vector2(575, 93), Vector2(476, 194), t)
		opacity = 1.0 - smoothstep(0.71, 1.0, t)
		size = lerpf(1.05, 0.22, t)
		tip = -0.21 + 0.18 * sin(6.0*t)
	pos.y += sin(beat-0.65) * 3.1 * open
	if age >= 0.0 and age < 0.115:
		pos.y += 2.0 * sin(PI * age / 0.115)
	var pitch := lerpf(0.73, tip, open)
	var dark := Color(0.021,0.026,0.049,opacity)
	var sheen := Color(0.17,0.22,0.32,opacity*0.78)
	var feet := 1.0-open
	_birds.draw_set_transform(pos.round(), 0.0, Vector2.ONE * size)
	if feet > 0.02:
		for x in [-2, 2]:
			_birds.draw_line(Vector2(x,2), Vector2(x-1,8*feet), dark, 1.4)
	_birds.draw_set_transform(pos.round(), pitch, Vector2.ONE * size)
	if open > 0.02:
		_wing(beat - 0.38, open, true, Color(0.056,0.076,0.112,opacity))
	var tail := 2.0 + 1.35 * open
	_birds.draw_colored_polygon(PackedVector2Array([Vector2(2,-2),Vector2(13,-tail*0.92),
			Vector2(15.8,0.3),Vector2(13,tail*0.8),Vector2(2,2)]), dark)
	_birds.draw_colored_polygon(PackedVector2Array([Vector2(-8,-2),Vector2(-3,-5),Vector2(4,-4),
			Vector2(8,0),Vector2(3,4),Vector2(-3,5),Vector2(-7,2)]), dark)
	var glance := feet * sin(elapsed*2.8+float(index)*1.8)
	var head := Vector2(-7.8,-1.7+0.7*glance)
	_birds.draw_circle(head, 3.75, dark)
	_birds.draw_circle(head + Vector2(-1.0, -1.0), 0.72, sheen)
	var beak := head + Vector2(-7, 0.5+3.8*feet+glance)
	_birds.draw_colored_polygon(PackedVector2Array([head+Vector2(-2,-2),beak,head+Vector2(0,2)]),dark)
	_birds.draw_line(Vector2(-3,-3),Vector2(3,-2),sheen,0.82)
	if open > 0.02:
		_wing(beat, open, false, dark)


func _wing(phase: float, extension: float, far: bool, color: Color) -> void:
	# A continuous, tapering arm. Primaries trail the wrist on the upstroke.
	var span := extension * (0.83 if far else 1.0)
	var skew := -5.7 if far else 3.1
	var elbow := Vector2(-5.1, -2.5 - 9.4*cos(phase)) * span
	var wrist := Vector2(skew-3.4, -1.5 - 18.7*cos(phase-0.43)) * span
	var tip := Vector2(skew+6.5, -0.8 - 27.0*cos(phase-0.76)) * span
	var shoulder := Vector2(-2.8, -0.9)
	var joint := shoulder.bezier_interpolate(elbow, wrist, wrist, 0.79)
	for i in 9:
		var t := float(i) / 8.0
		var joint_pos := shoulder.bezier_interpolate(elbow, wrist, wrist, t * 0.8)
		var radius := span * (3.7 + 1.4*sin(PI*t) - 1.0*t)
		_birds.draw_circle(joint_pos+Vector2(1.25*span,0),radius,color)
	for i in 6:
		var f := float(i) / 5.0
		var knuckle := joint + Vector2((-1.1 + 5.2*f)*span,0)
		var end := tip + Vector2(7.5*f, (9.5*f*f - 1.75*sin(PI*f))*cos(phase-0.76))*span
		var mid := knuckle.lerp(end,0.73)
		_birds.draw_line(knuckle,mid,color,2.24*span)
		_birds.draw_line(mid,end,color,1.38*span)


func _litter() -> void:
	# Leaves come from the oak. Stagger their release and change their apparent
	# width as they tumble. Keep the entire fall above the fighting lane.
	for i in 12:
		var f := float(i)
		var t := (flight - 0.12*f) / (2.15 + 0.55*sin(f*3.1))
		if t <= 0.0 or t >= 1.0:
			continue
		var x := 1010.0 + 74.0*sin(3.27*f) - (175.0+55.0*cos(f))*t + 11.0*sin(f+t*12.0)
		var y := lerpf(118.0+18.0*cos(f),280.0,t) + 5.0*sin(t*14.0+f)
		var leaf := Vector2(3.7*cos(f+17.0*t),2.7*sin(f+12.0*t))
		var fade := smoothstep(0.0,0.1,t)*(1.0-smoothstep(0.76,1.0,t))
		_birds.draw_line(Vector2(x,y),Vector2(x,y)+leaf,Color(0.54,0.24,0.095,fade),1.9)
