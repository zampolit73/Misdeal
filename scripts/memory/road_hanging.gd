extends Button
## The Act II entry keeps the existing navigation target. No profile or route writes.
const READER := preload("res://scripts/memory/road_tapestry.gd")
const TYPE := preload("res://scripts/ui/misdeal_typography.gd")
const FRAME := preload("res://assets/story/road_loom/pavilion_hanging.webp")
const SATIN := preload("res://scripts/memory/road_mount.gdshader")
const GRID := Vector2i(28,22)
# Coordinates of the sewn inset and the blank leather band on the mount.
const SEAT := Rect2(194,252,870,665)
const TRIM := Rect2(0,51,1254,1164)
const PLATE_CENTER := Vector2(627,1051)
var _cloth := Control.new()
var _silk := Control.new()
var _surface := ShaderMaterial.new()
var _light := Color.WHITE
var _offsets := PackedVector2Array()
var _shade := PackedColorArray()
const THREAD_END := [9,11,15,18]
static var _fabric: Texture2D
var _rig: Node
var _chapter := 1
var _age := 0.0
var _bend := Vector3.ZERO
var _speed := Vector3.ZERO
var _pose := Vector3.ZERO
var _tie := 0.0
var _hot := 0.0
var _debt := 0.0
var _vertices := PackedVector2Array()
var _uv := PackedVector2Array()
var _tint := PackedColorArray()
var _indices := PackedInt32Array()
var _thread := Curve2D.new()
var _caption := Label.new()

func arrange(rect: Rect2, chapter: int, rig: Node) -> void:
	_rig = rig
	_chapter = clampi(chapter,1,4)
	name = "MemoryWindow"
	position = rect.position
	size = rect.size
	accessibility_name = "Полотно [M] %d/4" % _chapter
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	for mode in ["normal","hover","pressed","focus","hover_pressed","disabled"]:
		add_theme_stylebox_override(mode,StyleBoxEmpty.new())
	# One mip chain for the small woven landscape in both table cameras.
	if _fabric == null:
		var image := READER.MAP.get_image()
		if image != null and not image.is_compressed() and image.generate_mipmaps() == OK:
			_fabric = ImageTexture.create_from_image(image)
		else:
			_fabric = READER.MAP
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for y in GRID.y+1:
		for x in GRID.x+1:
			_uv.append(Vector2(x,y)/Vector2(GRID))
			if x<GRID.x and y<GRID.y:
				var a := y*(GRID.x+1)+x
				var b := a+GRID.x+1
				_indices.append_array(PackedInt32Array([a,b,a+1,a+1,b,b+1]))
	_vertices.resize(_uv.size())
	_tint.resize(_uv.size())
	for p: Vector2 in READER.SEAM:
		_thread.add_point(p / Vector2(1072.0,1080.0))
	_surface.shader = SATIN
	_surface.set_shader_parameter("panel",_fabric)
	_surface.set_shader_parameter("seat",Vector4(SEAT.position.x,SEAT.position.y,SEAT.size.x,SEAT.size.y)/1254.0)
	_cloth.material = _surface
	for layer in [_cloth,_silk]:
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(layer)
		layer.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_cloth.draw.connect(_draw_mount)
	_silk.draw.connect(_stitch)
	_offsets.resize(_uv.size())
	_shade.resize(_uv.size())
	_shade.fill(Color(0.023,0.010,0.013,0.46))
	_caption.name = "Caption"
	_caption.text = accessibility_name
	_caption.mouse_filter = MOUSE_FILTER_IGNORE
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption.size = Vector2(174,24)
	_caption.add_theme_font_override("font",TYPE.face(true))
	_caption.add_theme_font_size_override("font_size",17)
	_caption.add_theme_color_override("font_color", Color("f5dca7"))
	_caption.add_theme_color_override("font_shadow_color",Color("100905"))
	_caption.add_theme_constant_override("shadow_offset_y",1)
	add_child(_caption)

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_age += delta
	var gust := 0.46*sin(1.36*_age)+0.18*sin(2.73*_age)+0.12*cos(0.55*_age)
	if is_instance_valid(_rig) and _rig.enabled and _rig.country != null:
		var sky: ShaderMaterial = _rig.country.finish
		var air: Variant = sky.get_shader_parameter("gust")
		if air != null:
			gust = clampf(float(air),-1.4,1.4)
		var light: Vector4 = _rig.country.pavilion.rays.get_shader_parameter("power")
		var rain: float = _rig.country.traffic.shower
		_light = Color(0.96,0.94,0.94).lerp(Color(1.08,0.99,0.86),light.x)
		_light = _light.lerp(Color(0.81,0.90,1.01),rain)
		_light = _light.lerp(Color(1.08,0.89,0.78),light.y)
		_light = _light.lerp(Color(0.79,0.87,1.03),light.z)
	else:
		_light = Color(1.04,0.98,0.91)
	var focus := is_hovered() or has_focus()
	_hot = move_toward(_hot,1.0 if focus else 0.0,delta*5.4)
	# Forced, damped cloth. The pinned shoulder, heavy hem and fringe lag in turn.
	_debt += minf(0.1,delta)
	while _debt >= 1.0/90.0:
		var pull := Vector3(gust,0.35*gust+0.65*_bend.x,_bend.y)
		var spring := (pull-_bend)*Vector3(33.0,22.0,29.0)
		_speed += (spring-_speed*Vector3(5.4,4.6,3.9))/90.0
		_bend += _speed/90.0
		_debt -= 1.0/90.0
	# Bound the visible deflection without clipping momentum when a squall reverses.
	_pose = Vector3(tanh(_bend.x),tanh(_bend.y),tanh(_bend.z))
	_tie = 4.2*tanh(1.2*_bend.z+0.26*_speed.z)
	_surface.set_shader_parameter("focus",_hot)
	_caption.position = (_mount(PLATE_CENTER)-_caption.size*0.5).round()
	queue_redraw()
	_cloth.queue_redraw()
	_silk.queue_redraw()

func _mount(texel: Vector2) -> Vector2:
	var p := (texel-TRIM.position)/TRIM.size
	var height := clampf((p.y-0.108)*1.14,0.0,1.0)
	var travel := height*height
	var weight := smoothstep(0.69,0.84,p.y)
	var swing := (3.2*height*_pose.x+5.8*travel*_pose.y)
	var pleat := sin(17.7*p.x-2.4*height+_pose.x*0.8)
	var slack := height*(1.0-weight)
	var warp := Vector2(slack*pleat,slack*(1.9*pleat+0.7*sin(24.0*p.x)))
	# Rigid bar, free ties, weighted lower band, then separate fringe.
	var tassel := (1.0-smoothstep(0.048,0.084,minf(p.x,1.0-p.x)))*smoothstep(0.09,0.39,p.y)
	swing += tassel*_tie
	warp.x += smoothstep(0.90,1.0,p.y)*(2.5*_pose.z+sin(39.0*p.x+_pose.y))
	return size*p+Vector2(swing,-0.014*swing*swing)+warp

func _point(uv: Vector2) -> Vector2:
	return _mount(SEAT.position+SEAT.size*uv)

func _draw() -> void:
	# A pair of twined ties disappears under the valance, below the resource strip.
	for side in [-1,1]:
		var anchor := _mount(Vector2(627+side*352,108))
		var top := anchor+Vector2(side*11,-minf(51.0,anchor.y+position.y/scale.y))
		draw_line(top,anchor,Color("1e0d09"),6.0,true)
		draw_line(top,anchor,Color("884825"),3.6,true)
		draw_dashed_line(top-Vector2(1,0),anchor-Vector2(1,0),Color("ecbd79"),1.4,3.0,true)
	for i in _uv.size():
		var uv := _uv[i]
		var fall := smoothstep(0.12,0.34,uv.y)*(1.0-smoothstep(0.72,0.84,uv.y))
		var ridge := 18.3*uv.x-2.2*uv.y+0.85*_pose.x+0.4*_pose.y
		var shade := 1.0+fall*(0.145*sin(ridge)+0.05*cos(2.0*ridge))
		var wick := (1.0-uv.x)*uv.y*(0.09+0.026*sin(_age*5.4))
		var lit := _light*shade+Color(wick,wick*0.4,0.0,0.0)
		var gain := 1.0+0.09*_hot
		_tint[i] = Color(lit.r*gain,lit.g*gain,lit.b*gain,1.0)
		_vertices[i] = _mount(uv*1254.0)
		_offsets[i] = _vertices[i]+Vector2(3.5+2.0*uv.y,5.0+3.2*uv.y)
	_mesh(self,_offsets,_shade)

func _mesh(layer: Control, positions: PackedVector2Array, tones: PackedColorArray) -> void:
	RenderingServer.canvas_item_add_triangle_array(layer.get_canvas_item(),_indices,positions,tones,_uv,
			PackedInt32Array(),PackedFloat32Array(),FRAME.get_rid())

func _draw_mount() -> void:
	_mesh(_cloth,_vertices,_tint)

func _stitch() -> void:
	var until: int = THREAD_END[_chapter-1]
	var gold := Color("efbc6a").lerp(Color("fff1a3"),_hot)
	var seam := PackedVector2Array()
	var tail := PackedVector2Array()
	var steps := 8
	for j in (READER.SEAM.size()-1)*steps+1:
		var p := _point(_thread.samplef(j/float(steps)))
		if j<=until*steps: seam.append(p)
		if j>=until*steps: tail.append(p)
	if tail.size()>1:
		_silk.draw_polyline(tail,Color("25151393"),3.75,true)
	_silk.draw_polyline(seam,Color("7c4119"),3.3,true)
	_silk.draw_polyline(seam,gold,2.25,true)
	var spark := seam[seam.size()-1]
	if _hot>0:
		var k := floori(fmod(_age*0.33,1.0)*(seam.size()-1))
		_silk.draw_circle(seam[k],2.0,Color("fff3be"),true,-1,true)
	var pulse := 0.8+0.2*sin(_age*3.0)
	for j in 5:
		_silk.draw_circle(spark,(3+j*1.6)*pulse,Color(1.0,0.64,0.11,0.09+0.06*_hot))
	for arm in [Vector2.RIGHT,Vector2.UP]:
		_silk.draw_line(spark-arm*5,spark+arm*5,Color("ffeb9c"),1.6,true)
	_silk.draw_circle(spark,2.1,Color("fff7d6"),true,-1,true)

func unfurl(reader: Control) -> void:
	# The modal already owns input. Animate only the approach, never the save.
	var sheet := Unfold.new()
	sheet.name = "Unfold"
	sheet.panel = reader.stage
	sheet.fabric = _fabric
	var transform_to_panel := reader.get_global_transform().affine_inverse()*get_global_transform()
	sheet.origin = transform_to_panel*Rect2(_point(Vector2.ZERO),_point(Vector2.ONE)-_point(Vector2.ZERO))
	reader.add_child(sheet)

class Unfold extends Control:
	const DURATION := 0.48
	var panel: Control
	var origin: Rect2
	var fabric: Texture2D
	var elapsed := 0.0

	func _ready() -> void:
		set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		mouse_filter = MOUSE_FILTER_STOP
		texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		panel.modulate.a = 0.0

	func _finish() -> void:
		panel.modulate.a = 1.0
		hide()
		queue_free()

	func _input(event: InputEvent) -> void:
		# Let the original reader handle the same key, including immediate Escape.
		if event is InputEventKey and event.pressed:
			_finish()

	func _process(delta: float) -> void:
		elapsed += delta
		if elapsed >= DURATION:
			_finish()
			return
		panel.modulate.a = smoothstep(0.52,1.0,elapsed/DURATION)
		queue_redraw()

	func _draw() -> void:
		var t := elapsed/DURATION
		var arrival := smoothstep(0.0,0.96,t)
		var tip := smoothstep(0.08,1.0,t)
		var dest := Rect2(panel.position,Vector2(720,720)*panel.scale)
		var shading := 0.58*smoothstep(0.0,0.45,t)*(1.0-panel.modulate.a)
		draw_rect(Rect2(Vector2.ZERO,size),Color(0.025,0.015,0.008,shading))
		# Top edge leads, followed by the heavy roll. Each strip has fixed UVs.
		var a := origin.position.lerp(dest.position,arrival)
		var span := lerpf(origin.size.x,dest.size.x,arrival)
		var length := lerpf(origin.size.y,dest.size.y,tip)
		var arc := sin(PI*t)
		var visible_part := minf(1.0,length/span+0.28*(1.0-t))
		var previous := a
		var last_light := Color.WHITE
		for row in range(1,25):
			var v := row/24.0
			var curl := smoothstep(0.71,1.0,v)
			var point := a + Vector2(arc*span*(0.10*v+0.04*sin(v*PI)),length*v)
			var light := 1.0 + 0.31*arc*sin(curl*TAU-0.28)
			var tone := Color(light,light,light)
			var across := Vector2(span,0)
			var uv0 := visible_part*(row-1)/24.0
			var uv1 := visible_part*v
			draw_polygon(PackedVector2Array([previous,previous+across,point+across,point]),
					PackedColorArray([last_light,last_light,tone,tone]),
					PackedVector2Array([Vector2(0,uv0),Vector2(1,uv0),Vector2(1,uv1),Vector2(0,uv1)]),fabric)
			previous = point
			last_light = tone
		if arc>0.02:
			draw_line(previous,previous+Vector2(span,0),Color(0.78,0.5,0.19,arc),3.0*arc,true)
