extends Node3D
## Isolated visual prototype. Never reads or writes campaign state.

const CARD_ART: Array[Texture2D] = [
	preload("res://assets/pixel/table/cards/bone_patrol.png"),
	preload("res://assets/pixel/table/cards/graveyard_ambush.png"),
]
const BACK_ART: Texture2D = preload("res://assets/pixel/table/card_back_runtime.svg")
const CARD_WIDTH: float = 1.32
const CARD_HEIGHT: float = 2.08
const CARD_ANGLE: float = -1.10

var camera: Camera3D
var wizard: Node3D
var cards: Array[Node3D] = []
var card_origins: Array[Vector3] = []
var flames: Array[MeshInstance3D] = []
var lights: Array[OmniLight3D] = []
var selected: int = -1
var hovered: int = -1
var clock: float = 0.0
var orbit: float = 0.0
var orbit_goal: float = 0.0
var status: Label
var stone: StandardMaterial3D
var gold: StandardMaterial3D
var wood: StandardMaterial3D
var leather: StandardMaterial3D
var cloth: StandardMaterial3D
var red: StandardMaterial3D
var ink: StandardMaterial3D
var paper: StandardMaterial3D
var wax: StandardMaterial3D

func _ready() -> void:
	stone = _mat(Color("27262d"), 0.0, 0.94)
	gold = _mat(Color("957141"), 0.65, 0.46)
	wood = _mat(Color("291510"), 0.0, 0.73)
	leather = _mat(Color("211416"), 0.0, 0.85)
	cloth = _mat(Color("190e17"), 0.0, 0.95)
	red = _mat(Color("6b2025"), 0.0, 0.88)
	ink = _mat(Color("291b17"), 0.0, 0.9)
	paper = _mat(Color("c6a478"), 0.0, 0.91)
	wax = _mat(Color("9c4430"), 0.0, 0.7)
	_build_environment()
	_build_room()
	_build_table()
	_build_wizard()
	_build_props()
	_build_cards()
	_build_camera()
	_build_overlay()
	var capture_dir := OS.get_environment("MISDEAL_TABLE3D_CAPTURE")
	if not capture_dir.is_empty():
		_capture_preview(capture_dir)

func _mat(color: Color, metallic: float = 0.0, roughness: float = 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	return m

func _glow(color: Color, energy: float) -> StandardMaterial3D:
	var m := _mat(color)
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	return m

func _mesh(parent: Node3D, shape: Mesh, pos: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = shape
	instance.material_override = material
	parent.add_child(instance)
	instance.position = pos
	return instance

func _box(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
	var shape := BoxMesh.new()
	shape.size = size
	return _mesh(parent, shape, pos, material)

func _cylinder(parent: Node3D, top: float, bottom: float, height: float, pos: Vector3, material: Material, sides: int = 32) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.top_radius = top
	shape.bottom_radius = bottom
	shape.height = height
	shape.radial_segments = sides
	return _mesh(parent, shape, pos, material)

func _sphere(parent: Node3D, pos: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var shape := SphereMesh.new()
	shape.radius = 0.5
	shape.height = 1.0
	shape.radial_segments = 24
	shape.rings = 12
	var instance := _mesh(parent, shape, pos, material)
	instance.scale = size
	return instance

func _ring(parent: Node3D, radius: float, thickness: float, pos: Vector3, material: Material) -> MeshInstance3D:
	var shape := TorusMesh.new()
	shape.inner_radius = radius - thickness * 0.5
	shape.outer_radius = radius + thickness * 0.5
	shape.rings = 64
	shape.ring_segments = 8
	return _mesh(parent, shape, pos, material)

func _beam(parent: Node3D, a: Vector3, b: Vector3, width: float, material: Material) -> MeshInstance3D:
	var direction := b - a
	var instance := _box(parent, Vector3(width, direction.length(), width), (a + b) * 0.5, material)
	instance.quaternion = Quaternion(Vector3.UP, direction.normalized())
	return instance

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("100e19")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a4a5c6")
	env.ambient_light_energy = 0.32
	world.environment = env
	add_child(world)
	var fill := DirectionalLight3D.new()
	fill.light_color = Color("a5b8ef")
	fill.light_energy = 0.36
	fill.rotation_degrees = Vector3(-40, -155, 0)
	add_child(fill)
	var key := OmniLight3D.new()
	key.position = Vector3(0, 4.7, 3.0)
	key.light_color = Color("ffce9b")
	key.light_energy = 1.35
	key.omni_range = 10.0
	key.shadow_enabled = true
	add_child(key)

func _build_room() -> void:
	_box(self, Vector3(20, 0.24, 20), Vector3(0, -0.12, 0), stone)
	_box(self, Vector3(17, 8, 0.45), Vector3(0, 4, -6.3), stone)
	_box(self, Vector3(0.45, 8, 14), Vector3(-8.4, 4, -0.3), stone)
	_box(self, Vector3(0.45, 8, 14), Vector3(8.4, 4, -0.3), stone)
	for side: float in [-1.0, 1.0]:
		for z: float in [-5.7, -2.5, 1.0]:
			var p := Vector3(side * 5.8, 0, z)
			_box(self, Vector3(0.94, 0.4, 0.94), p + Vector3.UP * 0.2, stone)
			_cylinder(self, 0.30, 0.43, 6.3, p + Vector3.UP * 3.35, stone, 12)
			_box(self, Vector3(0.9, 0.32, 0.9), p + Vector3.UP * 6.55, stone)
		_window(side * 3.75)
		var banner := _box(self, Vector3(1.2, 3.8, 0.055), Vector3(side * 1.8, 4.6, -5.95), red)
		banner.rotation.z = side * 0.025
		_beam(self, Vector3(side * 1.8 - 0.78, 6.53, -5.86), Vector3(side * 1.8 + 0.78, 6.53, -5.86), 0.09, gold)

func _window(x: float) -> void:
	var dark := _mat(Color("100c1b"))
	var glass_colors: Array[Color] = [Color("732136"), Color("aa5927"), Color("263e73"), Color("63305c")]
	_box(self, Vector3(2.35, 3.3, 0.06), Vector3(x, 3.38, -6.02), dark)
	for column: int in range(4):
		for row: int in range(6):
			var hue := glass_colors[(column + row * 3) % glass_colors.size()]
			_box(self, Vector3(0.48, 0.48, 0.07), Vector3(x + (column - 1.5) * 0.54, 2.0 + row * 0.54, -5.96), _glow(hue, 0.42))
	for sign_value: float in [-1.0, 1.0]:
		_box(self, Vector3(0.2, 3.5, 0.23), Vector3(x + sign_value * 1.19, 3.35, -5.85), gold)
	for i: int in range(18):
		var a := PI * float(i) / 18.0
		var b := PI * float(i + 1) / 18.0
		_beam(self, Vector3(x + cos(a) * 1.19, 5.03 + sin(a) * 1.5, -5.84), Vector3(x + cos(b) * 1.19, 5.03 + sin(b) * 1.5, -5.84), 0.19, gold)

func _build_table() -> void:
	_cylinder(self, 3.98, 3.98, 0.32, Vector3(0, 0.88, 0), wood, 96)
	_cylinder(self, 3.77, 3.77, 0.045, Vector3(0, 1.06, 0), leather, 96)
	_ring(self, 3.88, 0.095, Vector3(0, 1.05, 0), gold)
	_ring(self, 3.93, 0.052, Vector3(0, 0.79, 0), gold)
	for x: float in [-2.5, 2.5]:
		for z: float in [-1.6, 1.6]:
			_cylinder(self, 0.25, 0.33, 0.8, Vector3(x, 0.4, z), wood, 12)
	var rune := _mat(Color("70272d"), 0.0, 0.91)
	for radius: float in [0.95, 2.15, 2.95, 3.38]:
		var ring := _ring(self, radius, 0.022, Vector3(0, 1.088, 0), rune)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i: int in range(12):
		var a := TAU * i / 12.0
		var b := a + TAU * 5.0 / 12.0
		_beam(self, Vector3(cos(a) * 2.95, 1.09, sin(a) * 2.95), Vector3(cos(b) * 2.95, 1.09, sin(b) * 2.95), 0.014, rune)
		var p := Vector3(cos(a) * 3.18, 1.09, sin(a) * 3.18)
		var mark := _box(self, Vector3(0.075, 0.015, 0.2), p, rune)
		mark.rotation.y = -a

func _build_wizard() -> void:
	_box(self, Vector3(1.92, 3.4, 0.25), Vector3(0, 2.3, -3.8), wood)
	_box(self, Vector3(2.14, 0.15, 0.4), Vector3(0, 4.06, -3.8), gold)
	wizard = Node3D.new()
	wizard.name = "WizardSilhouette"
	add_child(wizard)
	wizard.position = Vector3(0, 1.02, -3.05)
	_cylinder(wizard, 0.68, 1.02, 1.6, Vector3(0, 0.75, 0), cloth, 12).scale.z = 0.65
	_sphere(wizard, Vector3(0, 1.28, 0), Vector3(2.22, 0.89, 0.98), cloth)
	var skin := _mat(Color("82614e"))
	var face_shadow := _mat(Color("160f15"))
	var beard := _mat(Color("85817c"))
	_sphere(wizard, Vector3(0, 2.05, -0.04), Vector3(1.40, 1.65, 1.1), cloth)
	_sphere(wizard, Vector3(0, 2.02, 0.40), Vector3(0.91, 1.18, 0.35), face_shadow)
	_sphere(wizard, Vector3(0, 1.94, 0.54), Vector3(0.62, 0.77, 0.36), skin)
	_box(wizard, Vector3(0.72, 0.15, 0.24), Vector3(0, 2.18, 0.62), cloth)
	_sphere(wizard, Vector3(0, 1.97, 0.75), Vector3(0.18, 0.28, 0.24), skin)
	for i: int in range(7):
		var offset := float(i - 3) * 0.083
		var length := 0.76 - absf(offset) * 0.65
		var tuft := _sphere(wizard, Vector3(offset, 1.55 - length * 0.15, 0.72), Vector3(0.19, length, 0.25), beard)
		tuft.rotation.z = offset * 0.55
	for side: float in [-1.0, 1.0]:
		_beam(wizard, Vector3(side * 0.88, 1.25, 0.1), Vector3(side * 1.45, 0.23, 1.17), 0.55, cloth)
		_beam(wizard, Vector3(side * 0.88, 1.29, 0.38), Vector3(side * 1.42, 0.28, 1.44), 0.065, red)
		_sphere(wizard, Vector3(side * 1.47, 0.21, 1.50), Vector3(0.38, 0.18, 0.46), skin)
		for i: int in range(4):
			_sphere(wizard, Vector3(side * 1.47 + (i - 1.5) * 0.09, 0.15, 1.76), Vector3(0.075, 0.12, 0.34), skin)
		_beam(wizard, Vector3(side * 0.61, 2.34, 0.43), Vector3(side * 0.35, 1.60, 0.64), 0.065, red)

func _book(pos: Vector3, angle: float) -> void:
	var book := Node3D.new()
	add_child(book)
	book.position = pos
	book.rotation.y = angle
	_box(book, Vector3(0.87, 0.20, 1.13), Vector3(0, 0.12, 0), paper)
	for y: float in [0.025, 0.245]:
		_box(book, Vector3(0.94, 0.06, 1.2), Vector3(0, y, 0), red)
	_box(book, Vector3(0.13, 0.27, 1.19), Vector3(-0.43, 0.13, 0), leather)
	_box(book, Vector3(0.87, 0.025, 0.075), Vector3(0, 0.29, 0.32), gold)
	_box(book, Vector3(0.87, 0.025, 0.075), Vector3(0, 0.29, -0.32), gold)
	_ring(book, 0.18, 0.04, Vector3(0, 0.30, 0), gold)
	_box(book, Vector3(0.12, 0.025, 1.18), Vector3(0.13, 0.31, 0.04), leather)

func _candle(pos: Vector3, height: float, with_light: bool) -> void:
	_cylinder(self, 0.19, 0.26, 0.09, pos + Vector3.UP * 0.045, gold)
	_cylinder(self, 0.105, 0.12, height, pos + Vector3.UP * (height * 0.5 + 0.08), wax, 16)
	_cylinder(self, 0.02, 0.02, 0.07, pos + Vector3.UP * (height + 0.11), ink, 8)
	var flame := _sphere(self, pos + Vector3.UP * (height + 0.23), Vector3(0.11, 0.30, 0.11), _glow(Color("ffbc55"), 2.2))
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flames.append(flame)
	if with_light:
		var light := OmniLight3D.new()
		add_child(light)
		light.position = flame.position + Vector3.UP * 0.1
		light.light_color = Color("ff953f")
		light.light_energy = 1.3
		light.omni_range = 4.0
		light.shadow_enabled = true
		lights.append(light)

func _quad(parent: Node3D, texture: Texture2D, size: Vector2, pos: Vector3) -> void:
	var shape := QuadMesh.new()
	shape.size = size
	var material := _mat(Color.WHITE)
	material.albedo_texture = texture
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mesh(parent, shape, pos, material)

func _build_props() -> void:
	for side: float in [-1.0, 1.0]:
		_book(Vector3(side * 2.65, 1.09, -1.15), side * -0.22)
		for i: int in range(3):
			_candle(Vector3(side * (2.8 + i * 0.24), 1.09, -1.95 + i * 0.28), 0.38 + (i % 2) * 0.22, i == 1)
		var stack := Node3D.new()
		add_child(stack)
		stack.position = Vector3(side * 2.63, 1.11, 1.3)
		stack.rotation.y = side * 0.10
		_box(stack, Vector3(1.22, 0.065, 1.76), Vector3.ZERO, gold)
		for i: int in range(12):
			_box(stack, Vector3(1.03, 0.027, 1.57), Vector3(0, 0.06 + i * 0.023, 0), paper if i % 3 == 0 else leather)
		var back := Node3D.new()
		stack.add_child(back)
		back.position.y = 0.335
		back.rotation.x = -PI / 2.0
		_quad(back, BACK_ART, Vector2(1.03, 1.57), Vector3.ZERO)

func _printed_text(parent: Node3D, text: String, pos: Vector3, font_size: int, pixel_size: float) -> void:
	var label := Label3D.new()
	parent.add_child(label)
	label.position = pos
	label.text = text
	label.font_size = font_size
	label.pixel_size = pixel_size
	label.modulate = Color("362117")
	label.outline_size = 0
	label.no_depth_test = false

func _build_cards() -> void:
	var titles: Array[String] = ["КОСТЯНОЙ\nПАТРУЛЬ", "ЗАСАДА НА\nКЛАДБИЩЕ"]
	for i: int in range(2):
		var card := Node3D.new()
		card.name = "Offer%d" % i
		add_child(card)
		card.position = Vector3(-0.77 + i * 1.54, 1.61, 1.52)
		card.rotation.x = CARD_ANGLE
		cards.append(card)
		card_origins.append(card.position)
		_box(card, Vector3(CARD_WIDTH, CARD_HEIGHT, 0.047), Vector3.ZERO, paper)
		_box(card, Vector3(CARD_WIDTH - 0.075, CARD_HEIGHT - 0.075, 0.008), Vector3(0, 0, 0.027), gold)
		_box(card, Vector3(CARD_WIDTH - 0.12, CARD_HEIGHT - 0.12, 0.008), Vector3(0, 0, 0.033), paper)
		_quad(card, CARD_ART[i], Vector2(1.14, 0.94), Vector3(0, 0.23, 0.040))
		_printed_text(card, "I     СОБЫТИЕ     I", Vector3(0, 0.83, 0.044), 25, 0.004)
		_printed_text(card, titles[i], Vector3(0, -0.50, 0.044), 34, 0.0048)
		_printed_text(card, "◇  MISDEAL  ◇", Vector3(0, -0.88, 0.044), 23, 0.004)
		var rear := Node3D.new()
		card.add_child(rear)
		rear.rotation.y = PI
		_quad(rear, BACK_ART, Vector2(CARD_WIDTH, CARD_HEIGHT), Vector3(0, 0, 0.026))

func _build_camera() -> void:
	camera = Camera3D.new()
	add_child(camera)
	camera.fov = 47.0
	camera.current = true
	_update_camera()

func _update_camera() -> void:
	camera.position = Vector3(sin(orbit) * 9.2, 5.75, cos(orbit) * 9.2)
	camera.look_at(Vector3(0, 1.58, -0.8))

func _build_overlay() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var overlay := Control.new()
	canvas.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title := Label.new()
	overlay.add_child(title)
	title.position = Vector2(24, 18)
	title.text = "MISDEAL  /  TABLE 3D"
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color("e9cda0"))
	status = Label.new()
	overlay.add_child(status)
	status.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	status.offset_top = -52
	status.offset_bottom = -12
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 18)
	status.add_theme_color_override("font_color", Color("e9cda0"))
	_update_status()

func _update_status() -> void:
	if selected == -1:
		status.text = "ПКМ + движение — камера  •  ЛКМ — выбрать карту  •  R — сброс"
	else:
		status.text = "Карта %d выбрана (демо)  •  R — сброс  •  ПКМ — камера" % (selected + 1)

func _pick_card(screen_pos: Vector2) -> int:
	var origin := camera.project_ray_origin(screen_pos)
	var direction := camera.project_ray_normal(screen_pos)
	for i: int in range(cards.size()):
		var card := cards[i]
		var normal := card.global_basis.z.normalized()
		var denominator := normal.dot(direction)
		if absf(denominator) < 0.001:
			continue
		var t := normal.dot(card.global_position - origin) / denominator
		if t <= 0.0:
			continue
		var local := card.to_local(origin + direction * t)
		if absf(local.x) <= CARD_WIDTH * 0.5 and absf(local.y) <= CARD_HEIGHT * 0.5:
			return i
	return -1

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		orbit_goal = clampf(orbit_goal - event.relative.x * 0.003, -0.36, 0.36)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var hit := _pick_card(event.position)
		if hit >= 0:
			selected = hit
			_update_status()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		selected = -1
		orbit_goal = 0.0
		_update_status()

func _process(delta: float) -> void:
	clock += delta
	var blend := 1.0 - exp(-10.0 * delta)
	orbit = lerpf(orbit, orbit_goal, blend)
	_update_camera()
	hovered = _pick_card(get_viewport().get_mouse_position())
	for i: int in range(cards.size()):
		var card := cards[i]
		var raised := i == hovered or i == selected
		var target := card_origins[i] + Vector3(0, 0.34 if raised else 0.0, 0)
		card.position = card.position.lerp(target, blend)
		card.rotation.x = lerpf(card.rotation.x, -0.92 if raised else CARD_ANGLE, blend)
	wizard.scale.y = 1.0 + sin(clock * 1.35) * 0.012
	for i: int in range(flames.size()):
		flames[i].scale.y = 0.30 * (1.0 + sin(clock * 8.0 + i * 2.7) * 0.11)
		flames[i].rotation.z = sin(clock * 4.0 + i) * 0.12
	for i: int in range(lights.size()):
		lights[i].light_energy = 1.3 + sin(clock * 7.0 + i * 2.3) * 0.15

func _capture_preview(directory: String) -> void:
	# Native-only evidence. Capture the initial view and a visibly different angle.
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var first := get_viewport().get_texture().get_image()
	if first.is_empty() or first.save_png(directory.path_join("table_3d_front.png")) != OK:
		push_error("TABLE_3D_CAPTURE_FRONT_FAILED")
		get_tree().quit(1)
		return
	orbit = 0.30
	orbit_goal = 0.30
	_update_camera()
	selected = 0
	_update_status()
	await get_tree().create_timer(0.55).timeout
	await RenderingServer.frame_post_draw
	var second := get_viewport().get_texture().get_image()
	if second.is_empty() or second.save_png(directory.path_join("table_3d_angle.png")) != OK:
		push_error("TABLE_3D_CAPTURE_ANGLE_FAILED")
		get_tree().quit(1)
		return
	print("TABLE_3D_NATIVE_CAPTURE_PASS")
	get_tree().quit()
