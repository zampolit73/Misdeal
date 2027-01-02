extends Node3D
## Isolated visual prototype. Never reads or writes campaign state.

const ART := preload("res://scripts/ui/card_art_catalog.gd")
const PRINTED := preload("res://scripts/ui/tarot_printed_face.gd")
const TYPE := preload("res://scripts/ui/misdeal_typography.gd")
const CARD_IDS: Array[String] = ["lost_purse", "rattling_bridge"]
const CARD_TITLES: Array[String] = ["КОШЕЛЬ\nМЕРТВЕЦА", "ГРЕМУЧИЙ\nМОСТ"]
const CARD_COPY: Array[String] = ["Монеты в кошеле.\nМёртвая рука\nсжимается.", "Костяной мост\nтрещит под ногами.\nНа другой стороне…"]
const BACK_ART: Texture2D = preload("res://assets/pixel/table/card_back_runtime.svg")
const CARD_WIDTH: float = 1.47
const CARD_HEIGHT: float = 2.355
const CARD_ANGLE: float = -0.80
const WIZARD_SCALE := Vector3(1.52, 1.32, 1.0)
const LOGO: Texture2D = preload("res://assets/pixel/table/misdeal_logo.png")

# Optional independently authored GLB/tscn. The fallback remains the V0.5
# technical blockout until a visually approved, rights-cleared asset exists.
@export_group("QA visual profile")
@export_enum("baseline", "table", "wizard", "both") var preview_art: String = "wizard"
@export var preview_atmosphere: bool = false
@export_group("Wizard asset")
@export var wizard_model: PackedScene
@export var wizard_model_offset := Vector3.ZERO
@export var wizard_model_scale := Vector3.ONE
@export var wizard_model_rotation_degrees := Vector3.ZERO
@export var wizard_animation_player_path: NodePath
@export var wizard_idle_animation: StringName = &""
var using_authored_wizard: bool = false
const APPROVED_TABLE_ART := "res://assets/pixel/table/d416_clean_center/table_clean.webp"
var approved_art: Image
var art_mode: String = ""
var atmosphere: bool = false
var candle_cores: Array[MeshInstance3D] = []
var candle_halos: Array[MeshInstance3D] = []
var halo_shader: Shader
var surface_shader: Shader
var face_viewports: Array[SubViewport] = []
var capture_mode: bool = false
var camera: Camera3D
const DEALER_BODY := preload("res://scripts/qa/dealer_body.gd")
@export var preview_body := false
@export var preview_head := false
@export var preview_fabric := false
var book_surfaces: Array[Array] = []
var costume_surfaces := 0
var gaze_yaw := 0.0
var eye_yaw := 0.0
# World direction to the low sun. Zero keeps the indoor light rig.
var morning_sun := Vector3.ZERO
var body_study: DEALER_BODY
var head_joint: Node3D
var arm_joints: Array[Node3D] = []
var gesture_age := 2.0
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
var voice_label: Label
var inspect_panel: Panel
var inspect_title: Label
var inspect_copy: Label
var inspected: int = -1
var right_drag_distance: float = 0.0
var right_down: bool = false
var book_scene: PackedScene
var stone: Material
var gold: Material
var masonry: Material
var wood: Material
var leather: Material
var cloth: Material
var red: Material
var ink: Material
var paper: Material
var wax: Material

func _ready() -> void:
	capture_mode = not OS.get_environment("MISDEAL_TABLE3D_CAPTURE").is_empty()
	get_window().focus_exited.connect(_cancel_camera_drag)
	art_mode = OS.get_environment("MISDEAL_TABLE3D_ART")
	# V0.11: retain the original table; use the reviewed wizard material by default.
	if art_mode.is_empty():
		art_mode = preview_art
	if art_mode in ["table", "wizard", "both"]:
		_load_approved_art()
	stone = _surface(Color("25242b"), 0.0, 0.93, 0)
	masonry = _surface(Color("24232a"), 0.0, 0.96, 5)
	gold = _surface(Color("af7941"), 0.58, 0.39, 1)
	wood = _surface(Color("442019"), 0.0, 0.57, 2)
	leather = _surface(Color("312020"), 0.0, 0.66, 3)
	cloth = _surface(Color("211923"), 0.0, 0.92, 4)
	red = _surface(Color("76202a"), 0.0, 0.86, 4)
	ink = _mat(Color("291b17"), 0.0, 0.9)
	paper = _surface(Color("c6a478"), 0.0, 0.91, 3)
	wax = _surface(Color("a53f29"), 0.0, 0.64, 3)
	var atmosphere_override := OS.get_environment("MISDEAL_TABLE3D_ATMOSPHERE")
	atmosphere = preview_atmosphere if atmosphere_override.is_empty() else atmosphere_override == "1"
	print("TABLE_3D_PROFILE ", art_mode, " atmosphere=", atmosphere)
	_build_environment()
	_build_room()
	_build_table()
	_build_wizard()
	_prepare_review_book()
	_build_props()
	if preview_fabric and body_study != null:
		var tailoring := preload("res://scripts/qa/dealer_fabric.gd")
		costume_surfaces = tailoring.apply(body_study.rig, self, morning_sun)
		body_study.sleeves = tailoring.elbow_panels(body_study.rig)
		_update_contact()
		if costume_surfaces == 10 and book_surfaces.size() == 2 and (not capture_mode or _check_book_contact()):
			print("TABLE_3D_FABRIC_PASS ", costume_surfaces)
		else:
			push_error("TABLE_3D_FABRIC_FAIL")
	_build_cards()
	_build_camera()
	_build_overlay()
	# UPDATE_ONCE is not reliably reflected in the exposed property on this
	# renderer. Freeze explicitly after real draws, never before the controls
	# have been rendered. A failed cache must not blank cards in interactive QA.
	if DisplayServer.get_name() != "headless":
		await _freeze_card_faces()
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

# During Continue the menu and the incoming road can share a World3D for
# one frame. Configure this stage's own environment even before it is active.
var table_environment: Environment

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("100e19")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a4a5c6")
	env.ambient_light_energy = 0.22
	table_environment = env
	world.environment = env
	add_child(world)
	var fill := DirectionalLight3D.new()
	fill.light_color = Color("a5b8ef")
	fill.light_energy = 0.23
	fill.rotation_degrees = Vector3(-40, -155, 0)
	add_child(fill)
	var key := OmniLight3D.new()
	key.position = Vector3(0, 3.4, 3.6)
	key.light_color = Color("ffce9b")
	key.light_energy = 1.00
	key.omni_range = 10.0
	key.shadow_enabled = true
	add_child(key)
	var rim := OmniLight3D.new()
	add_child(rim)
	rim.position = Vector3(-1.8, 4.3, -3.9)
	rim.light_color = Color("a1b8ff")
	rim.light_energy = 1.7
	rim.omni_range = 6.0
	if not morning_sun.is_zero_approx():
		fill.light_color = Color("dae4f2")
		key.light_color = Color("fff0dc")
		key.light_energy = 0.92
		rim.light_color = Color("e3e6eb")
		rim.light_energy = 0.85
	elif atmosphere:
		# Preserve readable cards and use the colder rear bays for depth.
		env.ambient_light_energy = 0.18
		key.light_energy = 0.84
		_add_bay_light(Vector3(-4.0, 3.1, -6.9), Color("6686ba"), 1.25, 5.0)
		_add_bay_light(Vector3(4.0, 3.1, -6.9), Color("577cae"), 1.10, 5.0)

func _build_room() -> void:
	_box(self, Vector3(20, 0.24, 20), Vector3(0, -0.12, 0), stone)
	if atmosphere:
		_build_recessed_wall()
	else:
		_box(self, Vector3(17, 8, 0.45), Vector3(0, 4, -6.3), masonry)
	_box(self, Vector3(0.45, 8, 14), Vector3(-8.4, 4, -0.3), masonry)
	_box(self, Vector3(0.45, 8, 14), Vector3(8.4, 4, -0.3), masonry)
	for side: float in [-1.0, 1.0]:
		for z: float in [-5.7, -2.5, 1.0]:
			var p := Vector3(side * 5.8, 0, z)
			_box(self, Vector3(0.94, 0.4, 0.94), p + Vector3.UP * 0.2, stone)
			_cylinder(self, 0.30, 0.43, 6.3, p + Vector3.UP * 3.35, stone, 12)
			_box(self, Vector3(0.9, 0.32, 0.9), p + Vector3.UP * 6.55, stone)
			for y: float in [0.43, 0.55, 6.20, 6.34]:
				_cylinder(self, 0.44, 0.46, 0.095, p + Vector3.UP * y, stone, 20)
			for i: int in range(8):
				var a := TAU * i / 8.0
				_cylinder(self, 0.045, 0.067, 5.68, p + Vector3(cos(a)*0.31, 3.38, sin(a)*0.31), stone, 8)
		_window(side * 3.75)
		_wall_relief(side)
		if atmosphere:
			_build_bay_details(side)
		for z: float in [-4.8, -1.2]:
			_gothic_arch(side * 4.75, z)
			_floor_candelabrum(Vector3(side * 4.4, 0.0, z))
		var banner := _box(self, Vector3(1.2, 3.8, 0.055), Vector3(side * 1.8, 4.6, -5.95), red)
		banner.rotation.z = side * 0.025
		_beam(self, Vector3(side * 1.8 - 0.78, 6.53, -5.86), Vector3(side * 1.8 + 0.78, 6.53, -5.86), 0.09, gold)

func _window(x: float) -> void:
	var dark := _mat(Color("140e1a"))
	var lead := _surface(Color("453025"), 0.42, 0.63, 1)
	var colors: Array[Color] = [Color("8c2231"), Color("b85821"), Color("253b70"), Color("57345e"), Color("b17b31")]
	_box(self, Vector3(2.35, 3.3, 0.06), Vector3(x, 3.38, -6.02), dark)
	# Leaded diamond panes instead of the placeholder checkerboard.
	for row: int in range(7):
		for col: int in range(5):
			var cx := x + (col - 2.0) * 0.46 + (0.23 if row % 2 else 0.0)
			var cy := 1.97 + row * 0.43
			if absf(cx - x) > 1.02:
				continue
			var pane := _box(self, Vector3(0.305, 0.305, 0.035), Vector3(cx, cy, -5.96), _glow(colors[(row + col * 2) % colors.size()], 0.44))
			pane.rotation.z = PI / 4.0
	for side: float in [-1.0, 1.0]:
		_box(self, Vector3(0.19, 3.55, 0.23), Vector3(x + side * 1.19, 3.35, -5.85), lead)
		var last := Vector3(x + side * 1.19, 5.01, -5.84)
		for i: int in range(1, 19):
			var t := float(i) / 18.0
			var point := Vector3(x + side * 1.19 * cos(t * PI * 0.5), 5.01 + 1.51 * sin(t * PI * 0.5), -5.84)
			_beam(self, last, point, 0.19, lead)
			last = point
	# Rose tracery and narrow central lancet.
	var rose_center := Vector3(x, 4.97, -5.83)
	for radius: float in [0.34, 0.76]:
		var ring := _ring(self, radius, 0.065, rose_center, lead)
		ring.rotation.x = PI / 2.0
	for i: int in range(12):
		var a := TAU * i / 12.0
		var b := a + TAU / 12.0
		var v := Vector3(cos(a), sin(a), 0)
		_beam(self, rose_center + v * 0.32, rose_center + v * 0.75, 0.045, lead)
		var glass := _sphere(self, rose_center + Vector3(cos((a+b)*0.5),sin((a+b)*0.5),-0.035)*0.54, Vector3(0.25,0.25,0.035), _glow(colors[i % colors.size()],0.75))
		glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_beam(self, Vector3(x,1.76,-5.82), Vector3(x,4.20,-5.82), 0.06, lead)

func _build_table() -> void:
	_cylinder(self, 3.98, 3.98, 0.32, Vector3(0, 0.88, 0), wood, 96)
	_cylinder(self, 3.77, 3.77, 0.045, Vector3(0, 1.06, 0), leather, 96)
	_ring(self, 3.88, 0.095, Vector3(0, 1.05, 0), gold)
	_ring(self, 3.93, 0.052, Vector3(0, 0.79, 0), gold)
	_ring(self, 3.91, 0.15, Vector3(0, 0.90, 0), wood)
	_drape()
	for i: int in range(48):
		var a := TAU * i / 48.0
		_sphere(self, Vector3(cos(a) * 3.985, 0.88, sin(a) * 3.985), Vector3(0.075, 0.075, 0.075), gold)
	for x: float in [-2.5, 2.5]:
		for z: float in [-1.6, 1.6]:
			_cylinder(self, 0.25, 0.33, 0.8, Vector3(x, 0.4, z), wood, 12)
	if art_mode in ["table", "both"] and _mount_art_tabletop():
		return
	var rune := _glow(Color("771c20"), 0.11)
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
	for side: float in [-1.0, 1.0]:
		_crescent(Vector3(side * 2.05, 1.09, 0.26), side)

func _build_throne() -> void:
	# QA only: exact independently reviewed GLB in a temporary runner directory.
	var candidate := OS.get_environment("MISDEAL_TABLE3D_THRONE")
	if not candidate.is_empty():
		if _mount_review_throne(candidate):
			return
		push_error("TABLE_3D_THRONE_MOUNT_FAIL")
	_box(self, Vector3(2.48, 3.5, 0.35), Vector3(0, 2.35, -3.87), wood)
	_sphere(self, Vector3(0, 3.18, -3.63), Vector3(2.13, 2.1, 0.3), leather)
	for side: float in [-1.0, 1.0]:
		_cylinder(self, 0.12, 0.17, 3.45, Vector3(side * 1.27, 2.38, -3.73), gold, 12)
		_cylinder(self, 0.0, 0.22, 0.44, Vector3(side * 1.27, 4.28, -3.73), gold, 8)
	for i: int in range(24):
		var a := PI * i / 24.0
		var b := PI * (i + 1) / 24.0
		_beam(self, Vector3(cos(a) * 1.24, 3.35 + sin(a) * 1.04, -3.6), Vector3(cos(b) * 1.24, 3.35 + sin(b) * 1.04, -3.6), 0.105, gold)

func _build_wizard() -> void:
	_build_throne()
	wizard = Node3D.new()
	wizard.name = "Wizard"
	add_child(wizard)
	wizard.position = Vector3(0, 1.02, -2.91)
	if _mount_authored_wizard():
		return
	wizard.scale = WIZARD_SCALE
	var skin := _surface(Color("4b362e"), 0.0, 0.83, 3)
	var shadow := _mat(Color("140c12"))
	var beard := _surface(Color("67615c"), 0.0, 0.88, 4)
	var beard_high: Material = _surface(Color("938980"), 0.0, 0.91, 4)
	var face_skin: Material = skin
	var beard_material: Material = beard
	if art_mode in ["wizard", "both"] and approved_art != null:
		var face_map := ImageTexture.create_from_image(approved_art.get_region(Rect2i(589, 103, 103, 145)))
		face_skin = _wizard_print_material(face_map, Color("4b362e"))
		beard_material = _wizard_print_material(face_map, Color("67615c"))
		beard_high = _wizard_print_material(face_map, Color("938980"))
		print("TABLE_3D_ART_WIZARD_PASS")
	if preview_body:
		body_study = DEALER_BODY.new()
		body_study.morning_sun = morning_sun
		wizard.add_child(body_study)
		if body_study.mount() and body_study.check_motion():
			print("TABLE_3D_BODY_PASS")
		else:
			body_study.free()
			body_study = null
			push_error("TABLE_3D_BODY_FAIL")
	if preview_head and body_study != null and approved_art != null:
		var print_map := ImageTexture.create_from_image(approved_art.get_region(Rect2i(589, 103, 103, 145)))
		body_study.reveal_head(_portrait_material(print_map))
		print("TABLE_3D_HEAD_PASS")
		return
	if body_study == null:
		_loft(wizard, [Vector3(0, 0.0, 0), Vector3(0, 0.75, -0.03), Vector3(0, 1.32, 0), Vector3(0, 1.63, -0.05)], [Vector2(1.18, 0.54), Vector2(0.94, 0.51), Vector2(0.90, 0.48), Vector2(0.47, 0.33)], cloth, 0.10)
	# An actual open hood, not a sphere over a face. Its forward rim is
	# narrower at the chin and pointed above the forehead.
	head_joint = Node3D.new()
	wizard.add_child(head_joint)
	head_joint.position = Vector3(0, 1.58, 0)
	var head := Node3D.new()
	head_joint.add_child(head)
	head.position = -head_joint.position
	_hood(head)
	_sphere(head, Vector3(0, 1.97, 0.13), Vector3(0.76, 1.01, 0.35), shadow)
	_sculpt_face(head, face_skin)
	# The eyes remain mostly under the hood; a narrow, recessed upper face.
	for side: float in [-1.0, 1.0]:
		_sphere(head, Vector3(side * 0.123, 2.075, 0.625), Vector3(0.13, 0.037, 0.028), shadow)
		_loft(head, [Vector3(side*0.025,1.825,0.725),Vector3(side*0.13,1.79,0.74),Vector3(side*0.25,1.73,0.68)], [Vector2(0.045,0.038),Vector2(0.044,0.039),Vector2(0.005,0.005)], beard_high, 0.13, 12)
	# Layered tapering beard strands, with an irregular silhouette.
	for i: int in range(81):
		var x := float(i % 27 - 13) * 0.021
		var layer := float(floori(float(i) / 27.0))
		var length := 0.85 - absf(x) * 1.5 + sin(i * 2.4) * 0.105
		var z := 0.66 + layer * 0.05 - absf(x) * 0.25
		_loft(head, [Vector3(x, 1.77, z), Vector3(x * 1.08 + 0.018 * sin(i), 1.52, z + 0.10), Vector3(x * 0.78 + 0.032 * sin(i*1.7), 1.77 - length, z + 0.055)], [Vector2(0.024, 0.032), Vector2(0.018, 0.025), Vector2(0.001, 0.001)], beard_high if i % 7 == 0 else beard_material, 0.12, 10)
	if body_study != null:
		return
	for side: float in [-1.0, 1.0]:
		var joint := Node3D.new()
		wizard.add_child(joint)
		arm_joints.append(joint)
		joint.position = Vector3(side * 1.36, 0.58, 0.50)
		var arm := Node3D.new()
		joint.add_child(arm)
		arm.position = -joint.position
		_tailor_sleeve(arm, side)
		var hand := Node3D.new()
		arm.add_child(hand)
		hand.position = Vector3(-side * 0.05, 0.225, 0.08)
		_sculpt_hand(hand, side, _surface(Color("775045"), 0.0, 0.81, 3))

# Cross sections from neck through elbow to wrist. The seam follows the
# outside of the arm, keeping the cuff weave continuous across the bend.
func _tailor_sleeve(arm: Node3D, side: float) -> void:
	var path: Array[Vector3] = [
		Vector3(0.48,1.38,-0.08), Vector3(0.77,1.32,0.0),
		Vector3(1.02,1.12,0.12), Vector3(1.19,0.82,0.25),
		Vector3(1.34,0.59,0.48), Vector3(1.53,0.56,0.79),
		Vector3(1.64,0.54,1.06), Vector3(1.70,0.52,1.27),
		Vector3(1.73,0.50,1.48)]
	var widths := PackedFloat32Array([0.26,0.37,0.39,0.35,0.34,0.32,0.29,0.24,0.19])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 48
	for i: int in range(path.size()):
		var axis := (path[mini(i+1,path.size()-1)] - path[maxi(0,i-1)]).normalized()
		var across := Vector3.UP.cross(axis).normalized()
		var up := axis.cross(across)
		for j: int in range(N+1):
			var theta := TAU * j / N
			var depth := 0.09 * sin(5.0*theta + i*0.45) + 0.045 * cos(8.0*theta - i)
			var point := path[i] + widths[i]*(1.0+depth)*(across*cos(theta)+up*sin(theta)*0.86)
			point.x *= side
			st.set_uv(Vector2(float(j)/N, float(i)/8.0))
			st.add_vertex(point)
			if i > 0 and j > 0:
				var k := i*(N+1)+j
				for idx: int in [k-N-2,k-N-1,k,k-N-2,k,k-1]:
					st.add_index(idx)
	st.generate_normals()
	var fabric := ShaderMaterial.new()
	fabric.shader = preload("res://scripts/qa/dealer_velvet.gdshader")
	_mesh(arm, st.commit(), Vector3.ZERO, fabric)

func _animate_dealer(delta: float) -> void:
	gesture_age += delta
	var focus := selected if selected >= 0 else (inspected if inspected >= 0 else hovered)
	var turn := 0.0 if focus < 0 else (-0.17 if focus == 0 else 0.17)
	if body_study != null:
		if focus < 0:
			turn = -0.21*body_study.window_glance
		elif selected >= 0:
			turn *= 1.0-smoothstep(0.66,1.12,gesture_age)
	var blend := 1.0 - exp(-5.5 * delta)
	var beat := sin(PI * clampf(gesture_age / 1.24, 0.0, 1.0))
	gaze_yaw = lerpf(gaze_yaw, turn, blend)
	eye_yaw = lerpf(eye_yaw, turn, 1.0 - exp(-19.0 * delta))
	var pitch := 0.014 * sin(clock*1.35) + beat*0.085
	if head_joint != null:
		head_joint.rotation.y = gaze_yaw
		head_joint.rotation.x = pitch
	elif body_study != null:
		body_study.acting.focus_on(focus if selected<0 else -1,delta)
		body_study.aim(gaze_yaw, pitch, eye_yaw)
	if body_study != null:
		body_study.pose(clock, selected, beat, clampf(gesture_age / 1.24, 0.0, 1.0))
		if preview_fabric:
			_update_contact()
		return
	for i: int in range(arm_joints.size()):
		var sweep := beat if selected >= 0 and i != selected else 0.0
		arm_joints[i].rotation.x = -0.18 * sweep
		arm_joints[i].rotation.y = (0.12 if i == 0 else -0.12) * sweep

func _book(pos: Vector3, angle: float) -> void:
	if book_scene != null and _mount_review_book(pos, angle):
		return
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
	for x: float in [-0.36, 0.36]:
		for z: float in [-0.49, 0.49]:
			_box(book, Vector3(0.14, 0.035, 0.14), Vector3(x, 0.30, z), gold)
	for i: int in range(8):
		_box(book, Vector3(0.82, 0.005, 0.009), Vector3(0, 0.045 + i * 0.023, 0.573), wood)
	_box(book, Vector3(0.12, 0.025, 1.18), Vector3(0.13, 0.31, 0.04), leather)

	if preview_fabric:
		# Duplicate each cover material once per book. No uniforms on the
		# original red/gold materials are modified by a moving hand.
		var copies := {}
		for child in book.get_children():
			var mesh := child as MeshInstance3D
			if mesh == null or not mesh.material_override is ShaderMaterial:
				continue
			var src := mesh.material_override
			if not copies.has(src):
				copies[src] = src.duplicate()
			mesh.material_override = copies[src]
		book_surfaces.append(copies.values())

func _update_contact() -> void:
	for i: int in range(book_surfaces.size()):
		var rig := body_study.rig
		var joint := rig.get_bone_global_pose(body_study.wrists[i])
		# Near the middle of the fingers, offset from the wrist in bind space.
		var center := rig.to_global(joint * Vector3(0, -0.105, 0.365))
		var weight := 1.0 - smoothstep(1.46, 1.70, center.y)
		var contact := Vector3(center.x, center.z, weight)
		for mat: ShaderMaterial in book_surfaces[i]:
			mat.set_shader_parameter("palm", contact)

func _check_book_contact() -> bool:
	# Verify the values actually sent to the cover shaders, in both directions.
	for pick: int in range(2):
		for frame: int in range(9):
			body_study.pose(0.0, pick, sin(PI * frame / 8.0), frame / 8.0)
			_update_contact()
			for i: int in range(2):
				if book_surfaces[i].is_empty():
					return false
				for mat: ShaderMaterial in book_surfaces[i]:
					var contact: Vector3 = mat.get_shader_parameter("palm")
					if (i == pick or frame in [0, 8]) and contact.z < 0.99:
						return false
					if i != pick and frame == 4 and contact.z > 0.01:
						return false
	body_study.pose(0.0, -1, 0.0)
	_update_contact()
	print("TABLE_3D_CONTACT_PASS")
	return true

func _candle(pos: Vector3, height: float, with_light: bool) -> void:
	_cylinder(self, 0.19, 0.26, 0.09, pos + Vector3.UP * 0.045, gold)
	_cylinder(self, 0.105, 0.12, height, pos + Vector3.UP * (height * 0.5 + 0.08), wax, 16)
	for i: int in range(4):
		var a := i * TAU / 4.0 + height
		_sphere(self, pos + Vector3(cos(a) * 0.10, height * 0.65 + 0.08, sin(a) * 0.10), Vector3(0.065, height * (0.35 + i * 0.09), 0.065), wax)
	_cylinder(self, 0.02, 0.02, 0.07, pos + Vector3.UP * (height + 0.11), ink, 8)
	var flame := _sphere(self, pos + Vector3.UP * (height + 0.23), Vector3(0.11, 0.30, 0.11), _glow(Color("ffbc55"), 2.2))
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flames.append(flame)
	if atmosphere:
		# Two nested flames and a soft localized optical bloom, no full-screen blur.
		flame.material_override = _glow(Color("e86720"), 1.65)
		var core := _sphere(self, flame.position - Vector3.UP * 0.035, Vector3(0.063, 0.185, 0.063), _glow(Color("fff0b4"), 2.7))
		core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		candle_cores.append(core)
		var halo := _make_candle_halo(flame.position)
		candle_halos.append(halo)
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
		_candle(Vector3(side * 3.42, 1.09, -0.50), 0.82, false)
		for i: int in range(3):
			_candle(Vector3(side * (3.18 + i * 0.16), 1.09, -1.95 + i * 0.28), 0.38 + (i % 2) * 0.22, i == 1)
		var stack := Node3D.new()
		add_child(stack)
		stack.position = Vector3(side * 2.63, 1.11, 1.3)
		stack.rotation.y = side * 0.10
		_box(stack, Vector3(1.22, 0.065, 1.76), Vector3.ZERO, gold)
		for i: int in range(18):
			var layer := _box(stack, Vector3(1.03, 0.018, 1.57), Vector3(sin(i * 1.7) * 0.012, 0.045 + i * 0.016, cos(i * 0.9) * 0.009), paper if i % 4 == 0 else leather)
			layer.rotation.y = sin(i * 1.9) * 0.012
		var back := Node3D.new()
		stack.add_child(back)
		back.position.y = 0.335
		back.rotation.x = -PI / 2.0
		_quad(back, BACK_ART, Vector2(1.03, 1.57), Vector3.ZERO)

func _face_texture(index: int) -> Texture2D:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(422, 676)
	viewport.disable_3d = true
	viewport.transparent_bg = false
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(viewport)
	face_viewports.append(viewport)
	var base := ColorRect.new()
	base.color = Color("725032")
	base.size = Vector2(422, 676)
	viewport.add_child(base)
	_face_image(base, PRINTED.rank_face("СОБЫТИЕ", false), Rect2(0, 0, 422, 676))
	_face_image(base, ART.get_run_card_texture(CARD_IDS[index]), Rect2(20, 58, 382, 362), true)
	_face_image(base, PRINTED.aperture(), Rect2(20, 58, 382, 362))
	_face_label(base, "I     СОБЫТИЕ     ◇", Rect2(20, 10, 382, 44), 28, true)
	_face_label(base, CARD_TITLES[index], Rect2(20, 417, 382, 78), 36, true)
	_face_label(base, CARD_COPY[index], Rect2(25, 496, 372, 120), 30, true, true)
	_face_image(base, PRINTED.seal(), Rect2(65, 621, 292, 42))
	# Allow the first two rendered frames before explicitly freezing.
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	return viewport.get_texture()

func _face_image(parent: Control, texture: Texture2D, area: Rect2, cover: bool = false) -> void:
	var image := TextureRect.new()
	parent.add_child(image)
	image.texture = texture
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_SCALE
	image.position = area.position
	image.size = area.size

func _face_label(parent: Control, value: String, area: Rect2, size_px: int, bold: bool = false, italic: bool = false) -> void:
	var label := Label.new()
	parent.add_child(label)
	label.text = value
	label.position = area.position
	label.size = area.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", TYPE.face(bold, italic))
	label.add_theme_color_override("font_color", PRINTED.INK)
	label.add_theme_font_size_override("font_size", size_px)

func _build_cards() -> void:
	for i: int in range(2):
		var card := Node3D.new()
		card.name = "Offer%d" % i
		add_child(card)
		card.position = Vector3(-0.91 + i * 1.82, 1.10 + CARD_HEIGHT * 0.5 * cos(CARD_ANGLE), 1.60)
		card.rotation.x = CARD_ANGLE
		cards.append(card)
		card_origins.append(card.position)
		_box(card, Vector3(CARD_WIDTH, CARD_HEIGHT, 0.035), Vector3.ZERO, paper)
		_quad(card, _face_texture(i), Vector2(CARD_WIDTH, CARD_HEIGHT), Vector3(0, 0, 0.019))
		var rear := Node3D.new()
		card.add_child(rear)
		rear.rotation.y = PI
		_quad(rear, BACK_ART, Vector2(CARD_WIDTH, CARD_HEIGHT), Vector3(0, 0, 0.019))

func _build_camera() -> void:
	camera = Camera3D.new()
	add_child(camera)
	camera.fov = 45.0
	camera.current = true
	_update_camera()

func _update_camera() -> void:
	camera.position = Vector3(sin(orbit) * 7.85, 4.85, cos(orbit) * 7.85)
	camera.look_at(Vector3(0, 2.31, -0.55))

func _build_overlay() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var overlay := Control.new()
	canvas.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var logo := TextureRect.new()
	overlay.add_child(logo)
	logo.texture = LOGO
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.position = Vector2(16, 14)
	logo.size = Vector2(205, 104)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var stats := _plaque(overlay, Rect2(304, 16, 672, 50))
	var bar := HBoxContainer.new()
	stats.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for entry: Array in [["КАРТА","1/12"],["ЗОЛОТО","0"],["ОТРЯД","1/3"],["РАЗВИТИЕ","0"],["РЕЛИКВИИ","0"]]:
		var column := VBoxContainer.new()
		bar.add_child(column)
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.alignment = BoxContainer.ALIGNMENT_CENTER
		column.add_theme_constant_override("separation", 0)
		_hud_label(column, str(entry[0]), 13, false)
		_hud_label(column, str(entry[1]), 22, true)
	var voice := _plaque(overlay, Rect2(322, 72, 636, 32))
	voice_label = _hud_label(voice, "ВОЛШЕБНИК   |   Выбери одну карту — другую сброшу.", 17, false, true)
	voice_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var footer := _plaque(overlay, Rect2(329, 684, 622, 26))
	status = _hud_label(footer, "", 16, false)
	status.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inspect_panel = _plaque(overlay, Rect2(430, 206, 420, 274))
	var close_hint := _hud_label(inspect_panel, "ПОДРОБНОСТИ  ·  ESC — закрыть", 15, true)
	close_hint.position = Vector2(12, 12)
	close_hint.size = Vector2(396, 32)
	inspect_title = _hud_label(inspect_panel, "", 27, true)
	inspect_title.position = Vector2(18, 52)
	inspect_title.size = Vector2(384, 76)
	inspect_copy = _hud_label(inspect_panel, "", 22, false, true)
	inspect_copy.position = Vector2(18, 135)
	inspect_copy.size = Vector2(384, 105)
	inspect_panel.hide()
	_update_status()

func _plaque(parent: Control, area: Rect2) -> Panel:
	var panel := Panel.new()
	parent.add_child(panel)
	panel.position = area.position
	panel.size = area.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("181011e8")
	style.border_color = Color("8c623e")
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _hud_label(parent: Control, value: String, font_px: int, bold: bool, italic: bool = false) -> Label:
	var label := Label.new()
	parent.add_child(label)
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", TYPE.face(bold, italic))
	label.add_theme_font_size_override("font_size", font_px)
	label.add_theme_color_override("font_color", Color("e9cda0"))
	return label

func _update_status() -> void:
	if selected == -1:
		status.text = "ЛКМ / 1–2 — выбор  ·  ПКМ — читать / тянуть камеру  ·  R — сброс"
	else:
		status.text = "Карта %d выбрана (демо)  ·  R — новая раздача  ·  ПКМ — читать" % (selected + 1)

func _pick_card(screen_pos: Vector2) -> int:
	var origin := camera.project_ray_origin(screen_pos)
	var direction := camera.project_ray_normal(screen_pos)
	var nearest := INF
	var result := -1
	for i: int in range(cards.size()):
		var card := cards[i]
		if not card.visible:
			continue
		var normal := card.global_basis.z.normalized()
		var denominator := normal.dot(direction)
		if absf(denominator) < 0.001:
			continue
		var t := normal.dot(card.global_position - origin) / denominator
		if t <= 0.0 or t >= nearest:
			continue
		var local := card.to_local(origin + direction * t)
		if absf(local.x) <= CARD_WIDTH * 0.5 and absf(local.y) <= CARD_HEIGHT * 0.5:
			nearest = t
			result = i
	return result

func _choose_card(index: int) -> void:
	if inspected != -1 or selected != -1 or index < 0 or index >= cards.size():
		return
	selected = index
	gesture_age = 0.0
	_update_status()

func _inspect_card(index: int) -> void:
	if index < 0 or index >= cards.size() or not cards[index].visible:
		return
	inspected = index
	inspect_title.text = CARD_TITLES[index]
	inspect_copy.text = CARD_COPY[index]
	inspect_panel.show()

func _close_inspect() -> void:
	inspected = -1
	inspect_panel.hide()

func _reset_demo() -> void:
	_close_inspect()
	selected = -1
	gesture_age = 2.0
	orbit_goal = 0.0
	for i: int in range(cards.size()):
		cards[i].show()
		cards[i].position = card_origins[i]
		cards[i].rotation = Vector3(CARD_ANGLE, 0, 0)
	_update_status()

func _cancel_camera_drag() -> void:
	right_down = false
	right_drag_distance = 0.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_R:
				_reset_demo()
			KEY_ESCAPE:
				_close_inspect()
			KEY_1:
				_choose_card(0)
			KEY_2:
				_choose_card(1)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		if event.pressed:
			right_down = true
			right_drag_distance = 0.0
		else:
			if right_down and right_drag_distance < 6.0:
				if inspected != -1:
					_close_inspect()
				else:
					_inspect_card(_pick_card(event.position))
			right_down = false
	elif event is InputEventMouseMotion and right_down:
		right_drag_distance += event.relative.length()
		if inspected == -1 and right_drag_distance >= 6.0:
			orbit_goal = clampf(orbit_goal - event.relative.x * 0.003, -0.22, 0.22)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if inspected != -1:
			_close_inspect()
		else:
			_choose_card(_pick_card(event.position))

func _process(delta: float) -> void:
	clock += delta
	var blend := 1.0 - exp(-10.0 * delta)
	orbit = lerpf(orbit, orbit_goal, blend)
	_update_camera()
	hovered = -1 if capture_mode else _pick_card(get_viewport().get_mouse_position())
	for i: int in range(cards.size()):
		var card := cards[i]
		var raised := i == selected or (selected == -1 and inspected == -1 and i == hovered)
		var target := card_origins[i] + Vector3(0, 0.34 if raised else 0.0, 0)
		var target_angle := -0.65 if raised else CARD_ANGLE
		if selected != -1 and i != selected:
			target = Vector3(2.63, 1.49, 1.3)
			target_angle = -PI * 0.5
		card.position = card.position.lerp(target, blend)
		card.rotation.x = lerpf(card.rotation.x, target_angle, blend)
		if selected != -1 and i != selected and card.position.distance_to(target) < 0.04:
			card.hide()
	if not using_authored_wizard:
		_animate_dealer(delta)
	for i: int in range(flames.size()):
		flames[i].scale.y = 0.30 * (1.0 + sin(clock * 8.0 + i * 2.7) * 0.11)
		flames[i].rotation.z = sin(clock * 4.0 + i) * 0.12
	for i: int in range(lights.size()):
		lights[i].light_energy = 1.3 + sin(clock * 7.0 + i * 2.3) * 0.15
	if atmosphere:
		for i: int in range(candle_cores.size()):
			var pulse := 1.0 + sin(clock * 8.0 + i * 2.7) * 0.11
			candle_cores[i].scale.y = 0.185 * pulse
			candle_cores[i].rotation.z = flames[i].rotation.z
			candle_halos[i].scale = Vector3.ONE * (1.0 + sin(clock * 5.0 + i * 1.9) * 0.055)

func _capture_preview(directory: String) -> void:
	# Record the actual generated textures; a successful screenshot alone
	# cannot detect a blank or continuously updating face render target.
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if not _check_card_face_cache():
		get_tree().quit(1)
		return
	if not _check_offer_framing():
		get_tree().quit(1)
		return
	# Native-only evidence. Capture the initial view and a visibly different angle.
	await get_tree().create_timer(0.75).timeout
	await RenderingServer.frame_post_draw
	var first := get_viewport().get_texture().get_image()
	if first.is_empty() or first.save_png(directory.path_join("table_3d_front.png")) != OK:
		push_error("TABLE_3D_CAPTURE_FRONT_FAILED")
		get_tree().quit(1)
		return
	orbit = 0.22
	orbit_goal = 0.22
	_update_camera()
	_choose_card(0)
	await get_tree().create_timer(0.70).timeout
	await RenderingServer.frame_post_draw
	var second := get_viewport().get_texture().get_image()
	if second.is_empty() or second.save_png(directory.path_join("table_3d_angle.png")) != OK:
		push_error("TABLE_3D_CAPTURE_ANGLE_FAILED")
		get_tree().quit(1)
		return
	# Sample the actual pose driver with a fixed camera for game-scale
	# inspection independent of runner FPS. Not a real-time playback test.
	if body_study != null and first.get_width() == 1280:
		set_process(false)
		for frame: int in range(9):
			gesture_age = frame * 1.24 / 8.0
			_animate_dealer(0.0)
			await RenderingServer.frame_post_draw
			var sample := get_viewport().get_texture().get_image()
			if sample.save_png(directory.path_join("gesture_%02d.png" % frame)) != OK:
				get_tree().quit(1)
				return
		set_process(true)
	if not await _check_demo_interactions():
		get_tree().quit(1)
		return
	await RenderingServer.frame_post_draw
	var inspect_frame := get_viewport().get_texture().get_image()
	if inspect_frame.is_empty() or inspect_frame.save_png(directory.path_join("table_3d_inspect.png")) != OK:
		push_error("TABLE_3D_INSPECT_CAPTURE_FAIL")
		get_tree().quit(1)
		return
	if not _check_card_face_cache():
		get_tree().quit(1)
		return
	if atmosphere:
		if candle_cores.size() != flames.size() or candle_halos.size() != flames.size():
			push_error("TABLE_3D_ATMOSPHERE_FAIL")
			get_tree().quit(1)
			return
		print("TABLE_3D_ATMOSPHERE_PASS ", flames.size())
	print("TABLE_3D_NATIVE_CAPTURE_PASS")
	get_tree().quit()

# Procedural, world-scale materials. No imported or generated raster assets.
func _surface(color: Color, metallic: float, rough: float, kind: int) -> ShaderMaterial:
	if surface_shader == null:
		surface_shader = Shader.new()
		surface_shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec4 base_color : source_color = vec4(0.3,0.2,0.15,1.0);
uniform float metal = 0.0;
uniform float rough = 0.8;
uniform int kind = 0;
uniform vec3 palm = vec3(0.0);
varying vec3 surface_pos;
varying vec3 surface_normal;
float hash3(vec3 p) { return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453); }
float n3(vec3 p) {
	vec3 i=floor(p); vec3 f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(mix(hash3(i),hash3(i+vec3(1,0,0)),f.x),mix(hash3(i+vec3(0,1,0)),hash3(i+vec3(1,1,0)),f.x),f.y),
	mix(mix(hash3(i+vec3(0,0,1)),hash3(i+vec3(1,0,1)),f.x),mix(hash3(i+vec3(0,1,1)),hash3(i+vec3(1,1,1)),f.x),f.y),f.z);
}
void vertex(){ surface_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; surface_normal=normalize(MODEL_NORMAL_MATRIX*NORMAL); }
void fragment(){
	vec3 p=surface_pos;
	float broad=n3(p*3.0);
	float fine=n3(p*52.0);
	float tone=0.72+0.45*broad+0.16*fine;
	if(kind==2){
		float grain=n3(p*vec3(3.0,20.0,48.0));
		tone=0.62+0.52*grain+0.2*broad;
	} else if(kind==4){
		float weave=sin(p.x*230.0)*sin(p.y*190.0);
		tone=0.76+0.26*broad+0.06*weave;
	} else if(kind==1){
		tone=0.66+0.43*broad+0.1*fine;
	}
	if(kind==5){
		float u=abs(surface_normal.x)>0.5?p.z:p.x;
		float row=floor(p.y/0.48);
		vec2 cell=vec2(u/0.94+mod(row,2.0)*0.5,p.y/0.48);
		vec2 edge=min(fract(cell),1.0-fract(cell));
		float joint=smoothstep(0.015,0.050,min(edge.x,edge.y));
		tone=mix(0.55,0.76+0.28*hash3(vec3(floor(cell),0.0))+0.16*broad,joint);
	}
	if(palm.z>0.0){
		vec2 delta=(p.xz-palm.xy)/vec2(0.48,0.49);
		float shade=(1.0-smoothstep(0.04,1.0,dot(delta,delta)))*palm.z;
		tone*=1.0-0.59*shade;
	}
	ALBEDO=base_color.rgb*tone;
	ROUGHNESS=clamp(rough+(fine-0.5)*0.16,0.05,1.0);
	METALLIC=metal;
}
"""
	var m := ShaderMaterial.new()
	m.shader = surface_shader
	m.set_shader_parameter("base_color", color)
	m.set_shader_parameter("metal", metallic)
	m.set_shader_parameter("rough", rough)
	m.set_shader_parameter("kind", kind)
	return m

func _loft(parent: Node3D, centers: Array, radii: Array, material: Material, folds: float, segments: int = 32) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[PackedVector3Array] = []
	for i: int in range(centers.size()):
		var center: Vector3 = centers[i]
		var before: Vector3 = centers[maxi(0, i - 1)]
		var after: Vector3 = centers[mini(centers.size() - 1, i + 1)]
		var axis := (after - before).normalized()
		var u := axis.cross(Vector3.FORWARD).normalized()
		if u.length_squared() < 0.01:
			u = Vector3.RIGHT
		var v := axis.cross(u).normalized()
		var radius: Vector2 = radii[i]
		var ring := PackedVector3Array()
		for j: int in range(segments):
			var angle := TAU * j / segments
			var ripple := 1.0 + folds * (sin(angle * 7.0 + i * 0.55) + 0.35 * cos(angle * 11.0 - i))
			ring.append(center + (u * cos(angle) * radius.x + v * sin(angle) * radius.y) * ripple)
		rings.append(ring)
	for i: int in range(rings.size() - 1):
		for j: int in range(segments):
			var k := (j + 1) % segments
			for point: Vector3 in [rings[i][j], rings[i+1][j], rings[i+1][k], rings[i][j], rings[i+1][k], rings[i][k]]:
				st.add_vertex(point)
	st.generate_normals()
	_mesh(parent, st.commit(), Vector3.ZERO, material)

func _hood(parent: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[PackedVector3Array] = []
	for i: int in range(5):
		var ring := PackedVector3Array()
		var radius_x: float = [0.06, 0.43, 0.57, 0.49, 0.36][i]
		var radius_y: float = [0.07, 0.59, 0.79, 0.68, 0.43][i]
		var center_y: float = [2.10, 2.10, 2.06, 1.99, 1.84][i]
		var depth: float = [-0.60, -0.35, -0.02, 0.40, 0.78][i]
		for j: int in range(48):
			var a := TAU * j / 48.0
			var x := cos(a) * radius_x
			var y := sin(a) * radius_y
			if sin(a) > 0.0 and i < 4:
				y += pow(sin(a), 8.0) * 0.15
			var lip := 0.18 * maxf(0.0, sin(a)) if i == 4 else 0.0
			ring.append(Vector3(x * (1.0 + 0.045 * sin(a*9.0+i)), center_y + y, depth + lip))
		rings.append(ring)
	for i: int in range(4):
		for j: int in range(48):
			var k := (j+1)%48
			for p: Vector3 in [rings[i][j], rings[i+1][j], rings[i+1][k], rings[i][j], rings[i+1][k], rings[i][k]]:
				st.add_vertex(p)
	st.generate_normals()
	_mesh(parent, st.commit(), Vector3.ZERO, cloth)
	for j: int in range(48):
		_beam(parent, rings[4][j], rings[4][(j+1)%48], 0.018, red)

func _drape() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array[PackedVector3Array] = []
	for i: int in range(4):
		var t := float(i) / 3.0
		var row := PackedVector3Array()
		for j: int in range(128):
			var a := TAU * j / 128.0
			var radius := 3.78 + t * 0.23 + sin(a*20.0) * 0.10 * t
			row.append(Vector3(cos(a)*radius, 1.07 - t*(0.44+0.10*sin(a*7.0)), sin(a)*radius))
		rows.append(row)
	for i: int in range(3):
		for j: int in range(128):
			var k := (j+1)%128
			for p: Vector3 in [rows[i][j],rows[i+1][j],rows[i+1][k],rows[i][j],rows[i+1][k],rows[i][k]]:
				st.add_vertex(p)
	st.generate_normals()
	_mesh(self, st.commit(), Vector3.ZERO, red)

func _crescent(center: Vector3, side: float) -> void:
	for i: int in range(22):
		var a := -1.05 + i * 3.8 / 22.0
		var b := -1.05 + (i + 1) * 3.8 / 22.0
		_beam(self, center + Vector3(side*cos(a)*0.32,0,sin(a)*0.32), center + Vector3(side*cos(b)*0.32,0,sin(b)*0.32), 0.045, gold)

func _gothic_arch(x: float, z: float) -> void:
	var a := Vector3(x - 0.85, 0.2, z)
	var b := Vector3(x + 0.85, 0.2, z)
	for p: Vector3 in [a,b]:
		_cylinder(self,0.20,0.26,4.2,p+Vector3.UP*2.1,stone,12)
	for side: float in [-1.0,1.0]:
		var last := Vector3(x + side*0.85,4.4,z)
		for i: int in range(1,13):
			var t := float(i)/12.0
			var next := Vector3(x+side*0.85*cos(t*PI*0.5),4.4+1.4*sin(t*PI*0.5),z)
			_beam(self,last,next,0.25,stone)
			last=next

# A continuous anatomical face surface rather than intersecting facial spheres.
# Local +Z is the visible face; shadowed areas remain under the real hood mesh.
func _sculpt_face(parent: Node3D, skin: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array[PackedVector3Array] = []
	var steps := 64
	for j: int in range(41):
		var t := PI * float(j) / 40.0
		var y := 1.99 + cos(t) * 0.35
		var row := PackedVector3Array()
		for i: int in range(steps):
			var a := TAU * i / steps
			var x := sin(t) * cos(a) * 0.27
			var front := maxf(0.0, sin(a))
			var z := 0.40 + sin(t) * sin(a) * 0.205
			# Orbital depression, cheekbones, hooked nose and chin.
			var eye := exp(-pow((absf(x)-0.125)/0.060,2.0)-pow((y-2.075)/0.042,2.0))
			var brow := exp(-pow((absf(x)-0.13)/0.085,2.0)-pow((y-2.14)/0.038,2.0))
			var cheek := exp(-pow((absf(x)-0.17)/0.055,2.0)-pow((y-1.97)/0.058,2.0))
			var bridge := exp(-pow(x/0.052,2.0)-pow((y-2.025)/0.105,2.0))
			var tip := exp(-pow(x/0.074,2.0)-pow((y-1.936)/0.045,2.0))
			var lip := exp(-pow(x/0.145,2.0)-pow((y-1.835)/0.027,2.0))
			z += pow(front, 4.0) * (-0.065*eye+0.043*brow+0.054*cheek+0.12*bridge+0.10*tip+0.025*lip)
			row.append(Vector3(x,y,z))
		rows.append(row)
	for j: int in range(rows.size()-1):
		for i: int in range(steps):
			var k := (i+1)%steps
			for p: Vector3 in [rows[j][i],rows[j+1][i],rows[j+1][k],rows[j][i],rows[j+1][k],rows[j][k]]:
				st.add_vertex(p)
	st.generate_normals()
	_mesh(parent, st.commit(), Vector3.ZERO, skin)

func _sculpt_hand(parent: Node3D, side: float, skin: Material) -> void:
	# Each knuckle spans four columns of the same palm. Side walls start
	# only at the web. Fixed transverse axes avoid twisting at the joints.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ends := [1.94, 1.99, 1.95, 1.88]
	for digit: int in range(4):
		var last: Array[Vector3] = []
		var end: float = ends[digit]
		var axis := float(digit) - 1.5
		for row: int in range(10):
			var loop: Array[Vector3] = []
			var z: float = [1.32,1.45,1.55,1.62,1.69,1.75,end-0.085,end-0.04,end-0.012,end][row]
			var y: float = [0.23,0.20,0.18,0.17,0.165,0.158,0.144,0.118,0.115,0.115][row]
			var height: float = [0.11,0.111,0.108,0.091,0.064,0.057,0.06,0.047,0.035,0.006][row]
			var width: float = [0.036,0.044,0.048,0.049,0.046,0.042,0.043,0.039,0.031,0.005][row]
			for j: int in range(10):
				var u := float(j if j < 5 else 9-j)*0.5-1.0
				var sign_y := 1.0 if j < 5 else -1.0
				var x := (2.0*axis+u)*width
				var profile := 1.0 - 0.38*pow(x/0.20,2.0)
				if row >= 4:
					x = axis*(0.098 + 0.002*(row-4)) + u*width
					profile = sqrt(1.0-0.96*u*u)
				elif row >= 2:
					profile += (1.0-u*u)*0.14
				loop.append(Vector3(side*(1.78+x),y+sign_y*height*profile,z))
			if row > 0:
				for j: int in range(10):
					if row <= 3 and ((j == 4 and digit < 3) or (j == 9 and digit > 0)):
						continue
					var k := (j+1)%10
					for p: Vector3 in [last[j],loop[j],loop[k],last[j],loop[k],last[k]]:
						st.add_vertex(p)
			last = loop
		for j: int in range(1,9):
			for p: Vector3 in [last[0],last[j],last[j+1]]:
				st.add_vertex(p)
	st.index()
	st.generate_normals()
	_mesh(parent, st.commit(), Vector3.ZERO, skin)
	var ring := _ring(parent,0.061,0.024,Vector3(side*1.83,0.165,1.69),gold)
	ring.rotation.x = PI/2.0
	_sphere(parent,Vector3(side*1.83,0.228,1.69),Vector3(0.078,0.043,0.078),red)
	_loft(parent,[Vector3(side*1.65,0.19,1.47),Vector3(side*1.56,0.155,1.59),Vector3(side*1.53,0.116,1.72),Vector3(side*1.54,0.115,1.76)],[Vector2(0.082,0.072),Vector2(0.066,0.056),Vector2(0.046,0.043),Vector2(0.018,0.018)],skin,0.0,16)

func _floor_candelabrum(p: Vector3) -> void:
	# All rear flames now have a continuous physical path to the floor.
	_cylinder(self,0.16,0.38,0.12,p+Vector3.UP*0.06,gold,24)
	_cylinder(self,0.10,0.16,0.23,p+Vector3.UP*0.20,gold,16)
	_cylinder(self,0.05,0.08,1.48,p+Vector3.UP*1.0,gold,16)
	_sphere(self,p+Vector3.UP*1.71,Vector3(0.22,0.24,0.22),gold)
	for side: float in [-1.0,1.0]:
		var a := p+Vector3(0,1.58,0)
		for i: int in range(1,11):
			var t := float(i)/10.0
			var b := p+Vector3(side*0.38*t,1.58-0.16*sin(t*PI)+0.28*t,0)
			_beam(self,a,b,0.055,gold)
			a=b
		_candle(p+Vector3(side*0.38,1.86,0),0.46,false)
	_candle(p+Vector3.UP*1.89,0.67,false)

func _wall_relief(side: float) -> void:
	# Stone base course and pilasters behind the window, leaving the glass open.
	_box(self,Vector3(7.9,0.24,0.22),Vector3(side*4.15,0.32,-5.98),stone)
	_box(self,Vector3(7.9,0.11,0.15),Vector3(side*4.15,1.42,-5.99),stone)
	for x: float in [1.25,6.0,7.65]:
		_box(self,Vector3(0.34,6.7,0.27),Vector3(side*x,3.65,-5.94),stone)
		_box(self,Vector3(0.56,0.24,0.34),Vector3(side*x,0.55,-5.88),stone)
		_box(self,Vector3(0.56,0.22,0.34),Vector3(side*x,6.74,-5.88),stone)

# Check the complete projected physical card, not just its center. Keep the
# playable card faces clear of the fixed HUD at both capture resolutions.
func _check_offer_framing() -> bool:
	var saved_orbit := orbit
	var size_px := get_viewport().get_visible_rect().size
	for angle: float in [-0.22, 0.0, 0.22]:
		orbit = angle
		_update_camera()
		for i: int in range(cards.size()):
			var card := cards[i]
			var rest_pos := card.position
			var rest_angle := card.rotation.x
			for raised: bool in [false, true]:
				card.position = card_origins[i] + Vector3(0, 0.34 if raised else 0.0, 0)
				card.rotation.x = -0.65 if raised else CARD_ANGLE
				for x: float in [-CARD_WIDTH*0.5, CARD_WIDTH*0.5]:
					for y: float in [-CARD_HEIGHT*0.5, CARD_HEIGHT*0.5]:
						var point := camera.unproject_position(card.to_global(Vector3(x, y, 0.019)))
						if point.x < size_px.x * 0.015 or point.x > size_px.x * 0.985 or point.y < size_px.y * 0.15 or point.y > size_px.y * 0.94:
							push_error("TABLE_3D_CARD_FRAMING_FAIL: %s %s %s %s" % [angle, i, raised, point])
							return false
			card.position = rest_pos
			card.rotation.x = rest_angle
	orbit = saved_orbit
	_update_camera()
	print("TABLE_3D_CARD_FRAMING_PASS")
	return true

func _mount_authored_wizard() -> bool:
	if wizard_model == null:
		return false
	var instance := wizard_model.instantiate()
	if not instance is Node3D:
		instance.free()
		push_warning("Table 3D: wizard asset requires a Node3D root; using blockout")
		return false
	var model := instance as Node3D
	if not model is MeshInstance3D and model.find_children("*", "MeshInstance3D", true, false).is_empty():
		model.free()
		push_warning("Table 3D: wizard asset has no mesh; using blockout")
		return false
	wizard.add_child(model)
	model.position = wizard_model_offset
	model.scale = wizard_model_scale
	model.rotation_degrees = wizard_model_rotation_degrees
	using_authored_wizard = true
	if not wizard_idle_animation.is_empty():
		var player: AnimationPlayer
		if not wizard_animation_player_path.is_empty():
			player = model.get_node_or_null(wizard_animation_player_path) as AnimationPlayer
		else:
			var players := model.find_children("*", "AnimationPlayer", true, false)
			if players.size() == 1:
				player = players[0] as AnimationPlayer
		if player != null and player.has_animation(wizard_idle_animation):
			player.play(wizard_idle_animation)
		else:
			push_warning("Table 3D: explicit idle clip/player missing; imported model remains static")
	return true

func _mount_review_throne(path: String) -> bool:
	const EXPECTED_SHA := "40f06baa125ed9a95b2295fc47bfbf50f55219d777cf5e9ee578919c10a61fca"
	if FileAccess.get_sha256(path) != EXPECTED_SHA:
		return false
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	if document.append_from_file(path, state) != OK:
		return false
	var model := document.generate_scene(state) as Node3D
	if model == null:
		return false
	var mount := Node3D.new()
	mount.name = "ReviewedThrone"
	add_child(mount)
	mount.add_child(model)
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	if model is MeshInstance3D:
		meshes.append(model)
	var bounds := AABB()
	var first := true
	for child in meshes:
		var mesh := child as MeshInstance3D
		var box := mesh.global_transform * mesh.get_aabb()
		bounds = box if first else bounds.merge(box)
		first = false
	if first or bounds.size.y < 0.01:
		mount.queue_free()
		return false
	# Keep uniform proportions. Center X/Z and rest the chair on the floor.
	var factor := 4.52 / bounds.size.y
	var base := Vector3(bounds.get_center().x, bounds.position.y, bounds.get_center().z)
	mount.scale = Vector3.ONE * factor
	mount.position = Vector3(0, 0, -3.87) - base * factor
	print("TABLE_3D_THRONE_MOUNT_PASS ", factor)
	return true

func _prepare_review_book() -> void:
	var path := OS.get_environment("MISDEAL_TABLE3D_GRIMOIRE")
	if path.is_empty():
		return
	const EXPECTED_SHA := "74a123f3db3e1563df3ed5281d424c766e83bead50d11d9582b674c43e02970a"
	if FileAccess.get_sha256(path) != EXPECTED_SHA:
		push_error("TABLE_3D_GRIMOIRE_HASH_FAIL")
		return
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	if document.append_from_file(path, state) != OK:
		push_error("TABLE_3D_GRIMOIRE_PARSE_FAIL")
		return
	var model := document.generate_scene(state) as Node3D
	if model == null:
		push_error("TABLE_3D_GRIMOIRE_GENERATE_FAIL")
		return
	var packed := PackedScene.new()
	if packed.pack(model) == OK:
		book_scene = packed
	else:
		push_error("TABLE_3D_GRIMOIRE_PACK_FAIL")
	model.free()

func _mount_review_book(pos: Vector3, angle: float) -> bool:
	var model := book_scene.instantiate() as Node3D
	if model == null:
		push_error("TABLE_3D_GRIMOIRE_MOUNT_FAIL")
		return false
	var mount := Node3D.new()
	add_child(mount)
	mount.add_child(model)
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	if model is MeshInstance3D:
		meshes.append(model)
	var bounds := AABB()
	var first := true
	for child in meshes:
		var mesh := child as MeshInstance3D
		var box := mesh.global_transform * mesh.get_aabb()
		bounds = box if first else bounds.merge(box)
		first = false
	if first or bounds.size.z < 0.01:
		mount.queue_free()
		push_error("TABLE_3D_GRIMOIRE_MOUNT_FAIL")
		return false
	var factor := 1.20 / bounds.size.z
	var base := Vector3(bounds.get_center().x, bounds.position.y, bounds.get_center().z)
	mount.scale = Vector3.ONE * factor
	mount.rotation.y = angle
	mount.position = pos - (Basis(Vector3.UP, angle) * base) * factor
	print("TABLE_3D_GRIMOIRE_MOUNT_PASS")
	return true

func _check_demo_interactions() -> bool:
	_reset_demo()
	orbit = 0.0
	_update_camera()
	# Drive real input handlers; projected center must resolve to the correct mesh.
	for i: int in range(cards.size()):
		var center := camera.unproject_position(cards[i].global_position)
		if _pick_card(center) != i:
			push_error("TABLE_3D_INTERACTION_FAIL: ray pick")
			return false
		var right := InputEventMouseButton.new()
		right.button_index = MOUSE_BUTTON_RIGHT
		right.position = center
		right.pressed = true
		_unhandled_input(right)
		right.pressed = false
		_unhandled_input(right)
		if inspected != i or not inspect_panel.visible or inspect_title.text != CARD_TITLES[i]:
			push_error("TABLE_3D_INTERACTION_FAIL: inspect")
			return false
		var escape := InputEventKey.new()
		escape.keycode = KEY_ESCAPE
		escape.pressed = true
		_unhandled_input(escape)
		if inspected != -1 or inspect_panel.visible:
			push_error("TABLE_3D_INTERACTION_FAIL: close reader")
			return false
	var choose := InputEventKey.new()
	choose.keycode = KEY_2
	choose.pressed = true
	_unhandled_input(choose)
	await get_tree().create_timer(0.85).timeout
	if selected != 1 or cards[0].visible or not cards[1].visible:
		push_error("TABLE_3D_INTERACTION_FAIL: select and discard")
		return false
	choose.keycode = KEY_1
	_unhandled_input(choose)
	if selected != 1:
		push_error("TABLE_3D_INTERACTION_FAIL: double selection")
		return false
	choose.keycode = KEY_R
	_unhandled_input(choose)
	if selected != -1 or not cards[0].visible or not cards[1].visible:
		push_error("TABLE_3D_INTERACTION_FAIL: reset")
		return false
	_inspect_card(0)
	print("TABLE_3D_INTERACTION_PASS")
	return true

# Reuse the existing approved game art, not a new external texture or a
# full-screen plate. The table remains a spatial mesh with a planar UV map;
# the face and beard retain their sculpted vertices and view-dependent depth.
func _load_approved_art() -> void:
	var source := Image.new()
	if source.load_webp_from_buffer(FileAccess.get_file_as_bytes(APPROVED_TABLE_ART)) != OK or source.get_size() != Vector2i(1280, 720):
		push_error("TABLE_3D_ART_SOURCE_FAIL")
		return
	approved_art = source

func _mount_art_tabletop() -> bool:
	if approved_art == null:
		return false
	# This ellipse is entirely on the existing painted tabletop, clear of
	# baked HUD, cards, holders and wizard. Use only its circular UV domain.
	var patch := approved_art.get_region(Rect2i(243, 323, 794, 332))
	var texture := ImageTexture.create_from_image(patch)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = texture
	mat.roughness = 0.82
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	# Small emission floor preserves dark ink in ambient light. Physical
	# lighting and real shadows still respond to the moving scene lights.
	mat.emission_enabled = true
	mat.emission_texture = texture
	mat.emission = Color.WHITE
	mat.emission_energy_multiplier = 0.20
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const RADIUS := 3.75
	for i: int in range(128):
		var a := TAU * float(i) / 128.0
		var b := TAU * float(i+1) / 128.0
		for p: Vector3 in [Vector3.ZERO, Vector3(cos(a), 0.0, sin(a)), Vector3(cos(b), 0.0, sin(b))]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(p.x, p.z) * 0.5 + Vector2(0.5, 0.5))
			st.add_vertex(p * RADIUS)
	var tabletop := _mesh(self, st.commit(), Vector3(0, 1.086, 0), mat)
	tabletop.name = "ApprovedArtTabletop"
	tabletop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	print("TABLE_3D_ART_TABLE_PASS")
	return true

func _wizard_print_material(texture: Texture2D, fallback_color: Color) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D print_map : source_color, filter_linear, repeat_disable;
uniform vec4 fallback_color : source_color;
varying vec3 sculpt_position;
void vertex(){
	sculpt_position = VERTEX;
}
void fragment(){
	vec2 uv = vec2(sculpt_position.x / 0.72 + 0.5, (2.20 - sculpt_position.y) / 1.27);
	vec2 margin = min(uv, vec2(1.0)-uv);
	float edge = smoothstep(0.0,0.07,min(margin.x,margin.y));
	float front = smoothstep(0.38,0.58,sculpt_position.z);
	float weight = edge * front * 0.86;
	vec3 ink = texture(print_map, clamp(uv, vec2(0.0), vec2(1.0))).rgb;
	ALBEDO = mix(fallback_color.rgb, ink, weight);
	ROUGHNESS = 0.88;
	EMISSION = ink * weight * 0.24;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("print_map", texture)
	mat.set_shader_parameter("fallback_color", fallback_color)
	return mat

func _freeze_card_faces() -> void:
	for i: int in range(2):
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
	for viewport in face_viewports:
		var image := viewport.get_texture().get_image()
		if not _valid_card_face(image):
			push_warning("TABLE_3D_FACE_CACHE_FALLBACK: keep rendering invalid face")
			continue
		viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED

func _valid_card_face(image: Image) -> bool:
	if image == null or image.is_empty() or image.get_size() != Vector2i(422, 676):
		return false
	var min_luma := 1.0
	var max_luma := 0.0
	for y: int in range(24, 652, 16):
		for x: int in range(16, 406, 16):
			var luma := image.get_pixel(x, y).get_luminance()
			min_luma = minf(min_luma, luma)
			max_luma = maxf(max_luma, luma)
	return max_luma - min_luma >= 0.15

func _check_card_face_cache() -> bool:
	for viewport in face_viewports:
		if viewport.render_target_update_mode != SubViewport.UPDATE_DISABLED:
			push_error("TABLE_3D_FACE_CACHE_FAIL: viewport still updating")
			return false
		var image := viewport.get_texture().get_image()
		if not _valid_card_face(image):
			push_error("TABLE_3D_FACE_CACHE_FAIL: missing or uniform face pixels")
			return false
	print("TABLE_3D_FACE_CACHE_PASS ", face_viewports.size())
	return true

# Opt-in atmosphere pass. A/B keeps the same camera, cards, wizard and table.
func _add_bay_light(pos: Vector3, tint: Color, energy: float, radius: float) -> void:
	var light := OmniLight3D.new()
	add_child(light)
	light.position = pos
	light.light_color = tint
	light.light_energy = energy
	light.omni_range = radius
	light.shadow_enabled = false

func _build_recessed_wall() -> void:
	# Actual spaces behind the front pilasters, rather than painted depth.
	_box(self, Vector3(17, 8, 0.4), Vector3(0, 4, -9.0), masonry)
	_box(self, Vector3(3.7, 8, 0.45), Vector3(0, 4, -6.3), masonry)
	for side: float in [-1.0, 1.0]:
		_box(self, Vector3(2.2, 8, 0.45), Vector3(side * 7.4, 4, -6.3), masonry)
		_box(self, Vector3(4.45, 1.45, 0.45), Vector3(side * 4.05, 0.725, -6.3), masonry)
		_box(self, Vector3(4.45, 1.1, 0.45), Vector3(side * 4.05, 7.45, -6.3), masonry)
		_box(self, Vector3(0.35, 8, 2.6), Vector3(side * 2.15, 4, -7.55), stone)
		_box(self, Vector3(0.35, 8, 2.6), Vector3(side * 6.2, 4, -7.55), stone)
		_box(self, Vector3(4.0, 0.2, 2.6), Vector3(side * 4.15, 1.43, -7.55), stone)

func _build_bay_details(side: float) -> void:
	for offset: float in [-1.65, 1.65]:
		var x := side * 4.05 + offset
		for z: float in [-6.35, -7.55, -8.5]:
			_cylinder(self, 0.16, 0.22, 4.75, Vector3(x, 3.85, z), stone, 12)
			_box(self, Vector3(0.55, 0.19, 0.55), Vector3(x, 6.16, z), stone)
	# Repeated arches at different world depths are revealed by camera orbit.
	for z: float in [-6.35, -7.55, -8.5]:
		_gothic_arch(side * 4.05, z)
	_add_bay_light(Vector3(side * 4.7, 2.65, -4.8), Color("ed712c"), 0.65, 3.0)

func _make_candle_halo(pos: Vector3) -> MeshInstance3D:
	if halo_shader == null:
		halo_shader = Shader.new()
		halo_shader.code = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	float r = length((UV - vec2(0.5))*2.0);
	float a = exp(-r*r*7.0)*(1.0-smoothstep(0.55,1.0,r));
	ALBEDO = vec3(1.0,0.27,0.045);
	ALPHA = a*0.19;
}
"""
	var material := ShaderMaterial.new()
	material.shader = halo_shader
	var quad := QuadMesh.new()
	quad.size = Vector2(0.64, 0.64)
	var halo := _mesh(self, quad, pos, material)
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return halo

# UVs are authored in the rest mesh so turning the head never slides
# the approved ink across the moving surface.
func _portrait_material(texture: Texture2D) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D portrait : source_color, filter_linear, repeat_disable;
void fragment(){
	vec3 ink = texture(portrait, clamp(UV, vec2(0.001), vec2(0.999))).rgb;
	float fade = smoothstep(0.0, 0.10, UV.y) * (1.0 - smoothstep(0.88, 0.975, UV.y));
	float silver = smoothstep(0.30, 0.46, UV.y);
	vec3 tint = mix(vec3(1.0,0.93,0.88),vec3(0.85,1.0,1.13),silver);
	ALBEDO = ink * tint * fade;
	EMISSION = ink * tint * fade * 0.29;
	ROUGHNESS = 0.91;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("portrait", texture)
	return mat
