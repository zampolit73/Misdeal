extends Node
## Physical Cards C 1.6: table-only projective pose; never owns input or rules.
## The same vertex projection is applied to the ORIGINAL live printed layers,
## including every glyph, so the face is one plane rather than independent UI.
const SKIN := preload("res://scripts/ui/unified_card_skin.gd")
const MOTION := preload("res://scripts/ui/ui_motion.gd")
const LIFT := 24.0
const RAISED_SCALE := 1.05
const PITCH := -9.0
const PITCH_RANGE := 6.0
const YAW_RANGE := 11.0
const FOCAL_LENGTH := 550.0
const PROJECTION_CODE := """
shader_type canvas_item;
render_mode world_vertex_coords;
uniform vec2 pivot;
uniform vec2 axis_x = vec2(1.0, 0.0);
uniform vec2 axis_y = vec2(0.0, 1.0);
uniform vec2 tilt;
uniform float height_px = 0.0;
uniform float face_scale = 1.0;
uniform float focal_length = 550.0;
void vertex() {
    vec2 d = VERTEX - pivot;
    vec2 p = vec2(dot(d, axis_x)/dot(axis_x, axis_x),
                  dot(d, axis_y)/dot(axis_y, axis_y)) * face_scale;
    float cy = cos(tilt.y);
    float sy = sin(tilt.y);
    float cx = cos(tilt.x);
    float sx = sin(tilt.x);
    vec3 r = vec3(cy*p.x, p.y, -sy*p.x);
    r = vec3(r.x, cx*r.y - sx*r.z, sx*r.y + cx*r.z);
    float k = focal_length / (focal_length - r.z);
    VERTEX = pivot + axis_x*r.x*k + axis_y*r.y*k - vec2(0.0, height_px);
}
"""
static var _shader: Shader

var button: Button
var frame: TextureRect
var stock: Panel
var rim: TextureRect
var cast_shadow: Panel
var cast_style: StyleBoxFlat
var projection: ShaderMaterial
var elevation := 0.0
var angles := Vector2.ZERO
var mode := 0
var _elevation_tween: Tween
var _lean_tween: Tween
var _target_angles := Vector2.ZERO
var _original_materials: Dictionary = {}
var _label_clips: Dictionary = {}
var _base_z := 2
var _engaged := false

func setup(card: Button) -> void:
	button = card
	frame = card.get_node("DS3CardFrame") as TextureRect
	stock = frame.get_node("PaperStock") as Panel
	rim = frame.get_node("PaperFocus") as TextureRect
	if _shader == null:
		_shader = Shader.new()
		_shader.code = PROJECTION_CODE
	projection = ShaderMaterial.new()
	projection.shader = _shader
	projection.set_shader_parameter("focal_length", FOCAL_LENGTH)
	cast_shadow = Panel.new()
	cast_shadow.name = String(card.name) + "CastShadow"
	cast_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cast_shadow.z_index = 1
	cast_shadow.pivot_offset = card.size * 0.5
	cast_shadow.size = card.size
	cast_style = StyleBoxFlat.new()
	cast_style.set_corner_radius_all(11)
	cast_style.bg_color = Color(0.025, 0.013, 0.008, 0.35)
	cast_shadow.add_theme_stylebox_override("panel", cast_style)
	card.get_parent().add_child(cast_shadow)
	cast_shadow.hide()
	button.visibility_changed.connect(_on_card_visibility)

func _on_card_visibility() -> void:
	if not button.is_visible_in_tree():
		reset()

func _exit_tree() -> void:
	if is_instance_valid(cast_shadow):
		cast_shadow.queue_free()

# Mouse coordinates are in the stationary, authored Button rect.
static func pointer(card: Button) -> Vector2:
	var pos := card.get_local_mouse_position() / card.size
	return (pos * 2.0 - Vector2.ONE).clamp(-Vector2.ONE, Vector2.ONE)

static func target_angles(point: Vector2) -> Vector2:
	return Vector2(deg_to_rad(PITCH + point.y * PITCH_RANGE), deg_to_rad(-point.x * YAW_RANGE))

func pose(target_mode: int, point: Vector2 = Vector2.ZERO) -> void:
	if target_mode != 0 and (button.disabled or not button.is_visible_in_tree()):
		return
	if mode == target_mode:
		if mode == 1:
			lean(point)
		return
	mode = target_mode
	_begin()
	var pressed := mode == -1
	var duration := 0.085 if pressed else (0.20 if mode == 1 else 0.18)
	var end := float(mode)
	_elevation_tween = MOTION.replace_tween(button, &"table_lift_elevation")
	_elevation_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_elevation_tween.tween_method(_set_elevation, elevation, end, duration)
	_animate_angles(target_angles(point) if mode == 1 else Vector2.ZERO, duration, true)
	if mode == 0:
		_elevation_tween.tween_callback(_finish_rest)
	SKIN.set_card_shadow(frame, mode == 1, pressed)

func lean(point: Vector2) -> void:
	if mode == 1:
		_animate_angles(target_angles(point), 0.12)

func _animate_angles(target: Vector2, duration: float, force := false) -> void:
	if not force and target.distance_to(_target_angles) < 0.004:
		return
	_target_angles = target
	_lean_tween = MOTION.replace_tween(button, &"table_lift_lean")
	_lean_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_lean_tween.tween_method(_set_angles, angles, target, duration)

func _begin() -> void:
	if _engaged:
		return
	_engaged = true
	_base_z = button.z_index
	button.z_index = 20
	# All card surfaces remain in their original tree at original positions.
	# Save original materials so deal, stamp, selection or exit can restore them.
	for child in button.get_children():
		_project_tree(child)
	stock.hide()
	cast_shadow.show()
	_paint()

func _project_tree(node: Node) -> void:
	if node is CanvasItem and node != stock:
		var item := node as CanvasItem
		_original_materials[item] = item.material
		item.material = projection
		# Godot's fixed screen-space Label clip rect does not follow a custom
		# vertex shader. The fitted, line-limited live copy stays in its authored
		# rect; disable only its render clip while projecting, then restore.
		if item is Label:
			_label_clips[item] = [item.clip_text, item.size]
			item.clip_text = false
	for child in node.get_children():
		_project_tree(child)

func _set_elevation(value: float) -> void:
	elevation = value
	_paint()

func _set_angles(value: Vector2) -> void:
	angles = value
	_paint()

func _paint() -> void:
	if not _engaged:
		return
	var height := maxf(elevation, 0.0)
	var contact := maxf(-elevation, 0.0)
	var tx := button.get_global_transform()
	projection.set_shader_parameter("pivot", tx * (button.size * 0.5))
	projection.set_shader_parameter("axis_x", tx.x)
	projection.set_shader_parameter("axis_y", tx.y)
	projection.set_shader_parameter("tilt", angles)
	projection.set_shader_parameter("height_px", LIFT * height - 2.0 * contact)
	projection.set_shader_parameter("face_scale", 1.0 + (RAISED_SCALE - 1.0) * height - 0.012 * contact)
	# This is a sibling, not a projected child: the table-space shadow stays
	# below the original card even while the complete printed plane rises.
	cast_shadow.position = button.position + Vector2(3.0 + 8.0 * height, 5.0 + 11.0 * height - 3.0 * contact)
	cast_shadow.rotation = button.rotation
	cast_shadow.scale = Vector2.ONE * (1.0 + 0.025 * height)
	cast_style.shadow_size = roundi(7.0 + 15.0 * height - 4.0 * contact)
	cast_style.shadow_offset = Vector2.ZERO
	cast_style.bg_color.a = 0.36 - 0.18 * height + 0.10 * contact
	cast_style.shadow_color = Color(0.012, 0.006, 0.002, 0.66 - 0.22 * height)
	# Directional matte edge light, confined to the approved alpha edge.
	rim.visible = height > 0.025
	rim.self_modulate = Color(0.94, 0.80, 0.63, height * clampf(0.66 - angles.y * 1.0, 0.42, 0.88))

func _finish_rest() -> void:
	if mode == 0:
		reset()

func reset() -> void:
	MOTION.stop(button, &"table_lift_elevation")
	MOTION.stop(button, &"table_lift_lean")
	mode = 0
	elevation = 0.0
	angles = Vector2.ZERO
	_target_angles = Vector2.ZERO
	if not _engaged:
		return
	_engaged = false
	for item in _original_materials:
		if is_instance_valid(item):
			item.material = _original_materials[item]
	_original_materials.clear()
	for label in _label_clips:
		if is_instance_valid(label):
			var original: Array = _label_clips[label]
			label.clip_text = original[0]
			label.size = original[1]
	_label_clips.clear()
	stock.show()
	rim.hide()
	rim.self_modulate = Color("edc69aa8")
	cast_shadow.hide()
	button.z_index = _base_z
	SKIN.set_card_shadow(frame, false, false, true)
