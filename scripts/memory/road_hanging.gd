extends Button
## The Act II entry keeps the existing navigation target. No profile or route writes.
const READER := preload("res://scripts/memory/road_tapestry.gd")
const TYPE := preload("res://scripts/ui/misdeal_typography.gd")
const GRID := Vector2i(20,12)
const FACE := Rect2(42,23,169,125)
const BRASS := Color("bd8747")
const INK := Color("1c100e")
const SILK := Color("f7d495")
const THREAD_END := [9,11,15,18]
static var _fabric: Texture2D
var _rig: Node
var _chapter := 1
var _age := 0.0
var _bend := Vector3.ZERO
var _speed := Vector3.ZERO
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
	_caption.name = "Caption"
	_caption.text = accessibility_name
	_caption.mouse_filter = MOUSE_FILTER_IGNORE
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption.size = Vector2(164,26)
	_caption.add_theme_font_override("font",TYPE.face(true))
	_caption.add_theme_font_size_override("font_size",18)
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
		if air != null: gust = float(air)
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
	_caption.position = _point(Vector2(0.5,1.0)) + Vector2(-82,-3)
	queue_redraw()

func _point(uv: Vector2) -> Vector2:
	var y := uv.y
	var wave := sin(uv.x*14.1-y*1.83+0.53*_bend.x)
	var swing := 2.6*y*_bend.x+6.6*y*y*_bend.y
	var hem := y*(1.9*wave+1.1*sin(22.1*uv.x+1.85*_bend.y))
	return FACE.position+FACE.size*uv+Vector2(swing+y*wave,hem-0.015*swing*swing)

func _draw() -> void:
	var hem := _point(Vector2(0.5,1))
	var shadow := PackedVector2Array([Vector2(38,23),Vector2(218,23),hem+Vector2(95,25),hem+Vector2(-85,25)])
	draw_colored_polygon(shadow,Color("0d070765"))
	_rod()
	for i in _uv.size():
		var p := _uv[i]
		var fold := 13.6*p.x-1.33*p.y+0.62*_bend.x
		var light := 0.93+0.14*sin(fold)+0.07*cos(fold*2.06)+0.06*_hot
		var edge := minf(p.x,1.0-p.x)
		light *= 0.76+0.24*smoothstep(0,0.085,edge)
		_vertices[i] = _point(p)
		_tint[i] = Color(light,light*0.98,light*0.95)
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),_indices,_vertices,_tint,_uv,
			PackedInt32Array(),PackedFloat32Array(),_fabric.get_rid())
	_stitch()
	_fringe(hem)
	_band(hem)

func _rod() -> void:
	for x in [32,221]:
		var top := Vector2(x,-clampf(position.y/scale.y,0.0,58.0))
		var knot := Vector2(x,18)
		draw_line(top,knot,INK,6)
		draw_line(top,knot,Color("88623d"),3)
		draw_dashed_line(top-Vector2(1,0),knot-Vector2(1,0),SILK,1,3)
	var grain := ["1f0f0a","8a5730","cf9451","aa6834","7d4824","724124","643619","4c2415","381a0f","1a0e09","120b0999"]
	for j in 11:
		draw_line(Vector2(16,11+j),Vector2(237,11+j),Color(grain[j]),1.15)
	for side: int in [-1,1]:
		var end := Vector2(126.5+side*111.5,16)
		for offset in [0,13]:
			var p := end-Vector2(side*offset,0)
			draw_circle(p,8,INK,true,-1,true)
			draw_circle(p,6.8,BRASS,true,-1,true)
			draw_circle(p+Vector2(0,1),5.6,Color("714224"),true,-1,true)
			draw_circle(p-Vector2(1.3,2.8),2.2,SILK,true,-1,true)
		for j in 4:
			var x := end.x-side*(5+j*2)
			draw_line(Vector2(x,9),Vector2(x,23),[INK,BRASS,SILK,INK][j],2)
	for x in [51,89,127,165,202]:
		draw_rect(Rect2(x-7,10,14,16),INK)
		draw_rect(Rect2(x-6,11,12,14),Color("712e1e"))
		for dx in [-4,4]:
			draw_line(Vector2(x+dx,11),Vector2(x+dx,25),BRASS,1)
		draw_line(Vector2(x-5,12),Vector2(x+5,12),Color("cd874c"),2)

func _stitch() -> void:
	var until: int = THREAD_END[_chapter-1]
	var gold := Color("e8ae51").lerp(Color("fff1a3"),_hot)
	var seam := PackedVector2Array()
	var tail := PackedVector2Array()
	var steps := 8
	for j in (READER.SEAM.size()-1)*steps+1:
		var p := _point(_thread.samplef(j/float(steps)))
		if j<=until*steps: seam.append(p)
		if j>=until*steps: tail.append(p)
	if tail.size()>1:
		draw_polyline(tail,Color("25151393"),3.75,true)
	draw_polyline(seam,Color("7c4119"),3.3,true)
	draw_polyline(seam,gold,1.95,true)
	var spark := seam[seam.size()-1]
	if _hot>0:
		var k := floori(fmod(_age*0.46,1.0)*(seam.size()-1))
		draw_circle(seam[k],2.0,Color("fff3be"),true,-1,true)
	var pulse := 0.8+0.2*sin(_age*3.0)
	for j in 5:
		draw_circle(spark,(3+j*1.6)*pulse,Color(1.0,0.64,0.11,0.12+0.08*_hot))
	for arm in [Vector2.RIGHT,Vector2.UP]:
		draw_line(spark-arm*5,spark+arm*5,Color("ffeb9c"),1.6,true)
	draw_circle(spark,2.1,Color("fff7d6"),true,-1,true)

func _fringe(center: Vector2) -> void:
	for i in 51:
		var p := center+Vector2(i*3.3-82.5,16)
		var shift := (_bend.z-_bend.y)*6.4+2.0*_bend.y
		var tip := p+Vector2(shift+sin(i*5.8),11+3.4*cos(i*3.7)+2.0*sin(i*9.8))
		draw_line(p,tip,INK,3.7,true)
		draw_line(p,tip,[BRASS,Color("815433"),Color("b56a34"),Color("dbaf66")][i%4],1.9,true)
	for side: int in [-1,1]:
		var x := 126.5+side*94
		var foot := Vector2(x+_bend.z*10,156+side*2)
		draw_line(Vector2(x,18),foot,INK,4,true)
		draw_line(Vector2(x,18),foot,BRASS,2,true)
		for i in 9:
			var tail := foot+Vector2(i*1.5-6+_bend.z*4,23+sin(float(i))*2)
			draw_line(foot,tail,[INK,Color("7d311e"),BRASS][i%3],2.0,true)
		draw_circle(foot,5.3,INK,true,-1,true)
		draw_circle(foot,4.2,BRASS,true,-1,true)
		draw_circle(foot-Vector2(1,2),1.5,SILK)
		draw_line(foot+Vector2(-4,6),foot+Vector2(4,6),BRASS,2)

func _band(center: Vector2) -> void:
	var plaque := Rect2(center+Vector2(-87,-4),Vector2(174,27))
	draw_rect(plaque.grow(1),INK)
	draw_rect(plaque,Color("381b13"))
	draw_rect(plaque.grow(-2),Color("271712"))
	var edge := BRASS.lerp(SILK,_hot)
	draw_rect(plaque,edge,false,1.4)
	for side: int in [-1,1]:
		var p := plaque.get_center()+Vector2(side*80,0)
		draw_circle(p,3.0,edge,true,-1,true)
		draw_circle(p+Vector2(0,0.6),1.6,INK,true,-1,true)

func unfurl(reader: Control) -> void:
	# The modal already owns input. Animate only the approach, never the save.
	var sheet := Unfold.new()
	sheet.name = "Unfold"
	sheet.panel = reader.stage
	sheet.fabric = _fabric
	var transform_to_panel := reader.get_global_transform().affine_inverse()*get_global_transform()
	sheet.origin = transform_to_panel*FACE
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
