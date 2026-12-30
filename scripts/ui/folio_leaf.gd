extends Node2D
## Flexible leaf. Two photographs are never blended: the signed surface normal
## selects old recto or live verso. The underlying new page stays interactive.
const HINGE := 666.0
const FIRST := 46.0
const LAST := 1224.0
const TOP := 74.0
const BOTTOM := 619.0
const LENGTH := 0.76
const COLUMNS := 60
const ROWS := 10
const INK := preload("res://shaders/folio_leaf.gdshader")

var direction := 1
var elapsed := 0.0
var prior: ImageTexture
var bounds: Vector2
var mesh := ArrayMesh.new()
var copy: BackBufferCopy
var coord := Transform2D.IDENTITY
var origin_frame := -10

func _ready() -> void:
	name = "TurningLeaf"
	z_index = 40
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var ink := ShaderMaterial.new()
	ink.shader = INK
	material = ink
	copy = BackBufferCopy.new()
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	copy.show_behind_parent = true
	add_child(copy)
	finish()

func finish() -> void:
	hide()
	set_process(false)
	prior = null
	mesh.clear_surfaces()
	queue_redraw()

func lift(sign_x: int) -> void:
	# Rapid changes always reach the requested character. Never capture a
	# half-turned sheet, a transient entrance frame or a headless viewport.
	if visible or Engine.get_frames_drawn() - origin_frame < 2:
		origin_frame = Engine.get_frames_drawn()
		finish()
		return
	if DisplayServer.get_name() == "headless" or get_parent().modulate.a < 0.99:
		return
	var viewport := get_viewport()
	var image := viewport.get_texture().get_image()
	if image == null or image.is_empty():
		return
	bounds = Vector2(image.get_size())
	coord = get_global_transform_with_canvas()
	prior = ImageTexture.create_from_image(image)
	direction = sign_x
	elapsed = 0.0
	show()
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= LENGTH or Vector2(get_viewport().get_texture().get_size()) != bounds:
		origin_frame = Engine.get_frames_drawn()
		finish()
		return
	queue_redraw()

func _uv(x: float, y: float) -> Vector2:
	return (coord * Vector2(x,y)) / bounds

# Integrate the local tangent along each row. The outer tip begins to curl
# first, the bottom corner leads the top, and the spine is fixed. Arc length
# is conserved along each row before projection through the virtual lens.
func _draw() -> void:
	if prior == null: return
	var t := elapsed / LENGTH
	var phase := t*t*(3.0-2.0*t)
	var lift_amount := sin(PI*phase)
	var start := LAST if direction > 0 else FIRST
	var end := FIRST if direction > 0 else LAST
	var width := lerpf(absf(start-HINGE), absf(end-HINGE), phase)
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var colors := PackedColorArray()
	var index := PackedInt32Array()
	# Keep the stationary half of the previous spread under the moving page.
	var still := Rect2(minf(end,HINGE), TOP, absf(end-HINGE), BOTTOM-TOP)
	var src := Rect2(coord*still.position, coord.basis_xform(still.size))
	draw_texture_rect_region(prior, still, src, Color(1,0,0,1))
	# Feathered cast shadow, longer at the loose edge, diminishing on landing.
	var mid := HINGE + direction*width*cos(PI*phase)
	for j in range(9):
		var blur := (12.0 + j*10.0)*lift_amount
		var rim := mid + 62.0*lift_amount
		draw_rect(Rect2(minf(HINGE,rim)-blur,TOP,absf(rim-HINGE)+2*blur,BOTTOM-TOP), Color(0,0,1,0.049*lift_amount))
	for row in range(ROWS+1):
		var v := float(row)/ROWS
		var y := lerpf(TOP,BOTTOM,v)
		var point := Vector3(HINGE,y,0.0)
		for col in range(COLUMNS):
			var u := (float(col)+0.5)/COLUMNS
			var angle := PI*phase + lift_amount*(1.13*(u-0.5) + 0.31*(v-0.5)*u)
			var tangent := Vector3(direction*cos(angle), 0.0, sin(angle))
			var prev := point
			point += tangent * (width/COLUMNS)
			var verso := cos(angle) < 0.0
			var lum := 0.64+0.36*absf(cos(angle))
			lum += direction*(0.15 if verso else -0.22)*sin(angle)
			for side in 2:
				var vec := prev if side == 0 else point
				var f := float(col+side)/COLUMNS
				var projection := 2900.0/(2900.0-vec.z)
				var pos := Vector2(640,360)+(Vector2(vec.x,vec.y)-Vector2(640,360))*projection
				pos.y += 12.0*lift_amount*f*f*(v-0.85)
				xy.append(pos)
				uv.append(_uv(lerpf(HINGE, end if verso else start,f),y))
				colors.append(Color(clampf(lum,0.0,1.0), 1.0 if verso else 0.0, 0.0, 1.0))
	# Outer quads are closer to the eye than inner ones at the curl.
	for col in COLUMNS:
		for row in ROWS:
			var a := 2*(row*COLUMNS+col)
			var b := a+2*COLUMNS
			index.append_array(PackedInt32Array([a,a+1,b,b,a+1,b+1]))
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = xy
	data[Mesh.ARRAY_TEX_UV] = uv
	data[Mesh.ARRAY_COLOR] = colors
	data[Mesh.ARRAY_INDEX] = index
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	draw_mesh(mesh,prior)
