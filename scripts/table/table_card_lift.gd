extends Node
## Physical Cards C 1.7: shared projective pose; never owns input or rules.
## The same vertex projection is applied to the ORIGINAL live printed layers,
## including every glyph, so the face is one plane rather than independent UI.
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
uniform vec3 crease;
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
    if(crease.z>0.0){
        vec2 sheet_pos=clamp(p/crease.xy,vec2(-1.0),vec2(1.0));
        r.z+=crease.z*(1.0-sheet_pos.y*sheet_pos.y)*(1.0-0.21*sheet_pos.x);
        r.y-=crease.z*0.23*sheet_pos.x*sheet_pos.y;
    }
    float k = focal_length / (focal_length - r.z);
    VERTEX = pivot + axis_x*r.x*k + axis_y*r.y*k - vec2(0.0, height_px);
}
"""
static var _shader: Shader

var button: Control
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
var _skin: Script
var _layers: Array = []
var _table := false
var _printed_offer := false
var _rise := LIFT
var _raised_scale := RAISED_SCALE
var _pitch := PITCH
var _pitch_range := PITCH_RANGE
var _yaw_range := YAW_RANGE
var _focal := FOCAL_LENGTH
var _clearance := 1000.0
var _shadow_factor := 1.0
var _host_clip := false
var _control_clips: Dictionary = {}
var _hover_z := 20
var _mute := false


func setup(card: Control, skin: Script, card_frame: TextureRect, layers: Array = [],
		profile := "card", table_sibling := false) -> void:
	button = card
	_skin = skin
	frame = card_frame
	_table = table_sibling
	_printed_offer = card.has_node("PrintedOfferRule") and OS.get_environment("MISDEAL_CARDS51") != "0"
	if _printed_offer:
		frame.set_meta("printed_offer_depth", true)
		_skin.set_card_shadow(frame, false, false, true)
	_layers = layers
	stock = frame.get_node("PaperStock") as Panel
	rim = frame.get_node("PaperFocus") as TextureRect
	# Keep the accepted Table profile exactly; reserve less excursion where
	# neighbouring copy or small physical Fate slots leave little clearance.
	match profile:
		"table":
			pass
		"event":
			_rise = 14.0
			_raised_scale = 1.023
			_pitch = 7.0
			_pitch_range = 3.0
			_yaw_range = 6.0
			_focal = 760.0
			_clearance = 4.0
		"compact":
			_rise = 14.0
			_raised_scale = 1.025
			_pitch = 5.0
			_pitch_range = 4.0
			_yaw_range = 7.0
			_focal = 760.0
			_clearance = 12.0
		"training":
			_rise = 7.0
			_raised_scale = 1.012
			_pitch = 3.0
			_pitch_range = 2.0
			_yaw_range = 3.0
			_focal = 900.0
			_clearance = 9.0
		"mini", "spread":
			_rise = clampf(frame.size.x * 0.065, 4.0, 10.0)
			_raised_scale = 1.035
			_pitch = -6.0
			_pitch_range = 4.0
			_yaw_range = 8.0
			_focal = maxf(220.0, frame.size.y * 1.55)
			_clearance = 12.0
			_hover_z = 30
			# Fixed Roman numerals touch the upper edge of live Fate slots.
			# Tilt away at the top and cap their upward excursion exactly to
			# the printed card boundary, rather than cover the numeral.
			if profile == "spread":
				_pitch = 6.0
				_pitch_range = 3.0
				_clearance = 0.0
		_:
			_rise = 18.0
			_raised_scale = 1.035
			_pitch = -6.0
			_pitch_range = 4.0
			_yaw_range = 8.0
			_focal = 760.0
			_clearance = 20.0
	_shadow_factor = clampf(frame.size.x / 272.0, 0.33, 1.0)
	if _shader == null:
		_shader = Shader.new()
		_shader.code = PROJECTION_CODE
	projection = ShaderMaterial.new()
	projection.shader = _shader
	projection.set_shader_parameter("focal_length", _focal)
	cast_shadow = Panel.new()
	cast_shadow.name = "CardCastShadow" if not _table else String(card.name) + "CastShadow"
	cast_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cast_shadow.pivot_offset = frame.size * 0.5
	cast_shadow.size = frame.size
	cast_style = StyleBoxFlat.new()
	cast_style.set_corner_radius_all(maxi(3, roundi(11.0 * _shadow_factor)))
	cast_style.bg_color = Color(0.025, 0.013, 0.008, 0.35)
	cast_shadow.add_theme_stylebox_override("panel", cast_style)
	if _table:
		cast_shadow.z_index = 1
		card.get_parent().add_child(cast_shadow)
	else:
		# An unprojected child of the fixed host. Unlike a sibling Control in
		# an HBoxContainer it cannot create an extra layout slot. Draw behind
		# the actual face but after the old baked-plate mask if one exists.
		card.add_child(cast_shadow)
		card.move_child(cast_shadow, frame.get_index())
	cast_shadow.hide()
	button.visibility_changed.connect(_on_card_visibility)
	set_process(false)

func _on_card_visibility() -> void:
	if not button.is_visible_in_tree():
		reset()

func _exit_tree() -> void:
	if _table and is_instance_valid(cast_shadow):
		cast_shadow.queue_free()

# Mouse coordinates are in the stationary, authored Button rect.
static func pointer(card: Control) -> Vector2:
	var pos := card.get_local_mouse_position() / card.size.max(Vector2.ONE)
	return (pos * 2.0 - Vector2.ONE).clamp(-Vector2.ONE, Vector2.ONE)

func target_angles(point: Vector2) -> Vector2:
	return Vector2(deg_to_rad(_pitch + point.y * _pitch_range), deg_to_rad(-point.x * _yaw_range))

func pose(target_mode: int, point: Vector2 = Vector2.ZERO) -> void:
	if target_mode != 0 and ((button is BaseButton and button.disabled) or not button.is_visible_in_tree()
			or not frame.is_visible_in_tree() or not _skin.is_open_face(frame)):
		reset()
		return
	if mode == target_mode:
		if mode == 1:
			lean(point)
		return
	mode = target_mode
	if not _table and not _mute and mode != -1 and button.is_inside_tree():
		var sound := button.get_tree().root.get_node_or_null("SoundDirector")
		if sound != null:
			sound.play_card_touch(mode == 0)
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
	_skin.set_card_shadow(frame, mode == 1, pressed)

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
	button.z_index = maxi(_base_z, _hover_z)
	set_process(true)
	_host_clip = button.clip_contents
	button.clip_contents = false
	# All card surfaces remain in their original tree at original positions.
	# Save original materials so deal, stamp, selection or exit can restore them.
	var roots: Array = button.get_children() if _table else _layers
	for child in roots:
		if is_instance_valid(child) and child != cast_shadow:
			_project_tree(child)
	stock.hide()
	cast_shadow.show()
	_paint()

func _project_tree(node: Node) -> void:
	if node == stock or node == cast_shadow or node is BaseButton:
		return
	if node is CanvasItem:
		var item := node as CanvasItem
		_original_materials[item] = item.material
		item.material = projection
		if item is Control and item.clip_contents:
			_control_clips[item] = true
			item.clip_contents = false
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

# CPU mirror of the shader's corner projection: limit upward excursion to
# the clearance of dense rows without changing card dimensions or input.
func _limited_rise(tx: Transform2D, scale_value: float, request: float) -> float:
	if _table or request <= 0.0:
		return request
	var center := tx * (frame.size * 0.5)
	var rest_top := INF
	var warped_top := INF
	for x in [-0.5, 0.5]:
		for y in [-0.5, 0.5]:
			var p := Vector2(frame.size.x * x, frame.size.y * y)
			rest_top = minf(rest_top, (center + tx.x * p.x + tx.y * p.y).y)
			p *= scale_value
			var r := Vector3(cos(angles.y) * p.x, p.y, -sin(angles.y) * p.x)
			r = Vector3(r.x, cos(angles.x) * r.y - sin(angles.x) * r.z,
				sin(angles.x) * r.y + cos(angles.x) * r.z)
			var k := _focal / (_focal - r.z)
			warped_top = minf(warped_top, (center + tx.x * r.x * k + tx.y * r.y * k).y)
	return minf(request, warped_top - rest_top + _clearance)

func _process(_delta: float) -> void:
	# Entrance/parent transforms, HBox layout and viewport shifts can change
	# while the cursor is stationary; the shader must track the live plane.
	if _engaged:
		if (button is BaseButton and button.disabled) or not frame.is_visible_in_tree() or not _skin.is_open_face(frame):
			reset()
		else:
			_paint()

func _paint() -> void:
	if not _engaged:
		return
	var height := maxf(elevation, 0.0)
	var contact := maxf(-elevation, 0.0)
	var tx := frame.get_global_transform()
	projection.set_shader_parameter("pivot", tx * (frame.size * 0.5))
	projection.set_shader_parameter("axis_x", tx.x)
	projection.set_shader_parameter("axis_y", tx.y)
	projection.set_shader_parameter("tilt", angles)
	var face_scale := 1.0 + (_raised_scale - 1.0) * height - 0.012 * contact
	projection.set_shader_parameter("height_px", _limited_rise(tx, face_scale, _rise * height) - 2.0 * contact * _shadow_factor)
	projection.set_shader_parameter("face_scale", face_scale)
	var seated := button.has_meta("fate_seated")
	if seated:
		var flex := height*(6.0+10.0*(1.0-height))
		projection.set_shader_parameter("crease",Vector3(frame.size.x*0.5,frame.size.y*0.5,flex))
	else:
		projection.set_shader_parameter("crease",Vector3.ZERO)
	# The shadow remains in the stationary host's plane, not in the shader.
	var offset := Vector2(3.0 + 8.0 * height, 5.0 + 11.0 * height - 3.0 * contact) * _shadow_factor
	if _printed_offer:
		# A low light from the dealer casts the raised silhouette toward the player.
		# Attenuate lateral motion on contact, independently of cursor velocity.
		offset = Vector2(1.5 + height * (4.0 - sin(angles.y) * 26.0), 4.0 + 13.0 * height - 2.0 * contact)
	cast_shadow.position = button.position + offset if _table else frame.position + offset
	cast_shadow.rotation = button.rotation if _table else frame.rotation
	cast_shadow.scale = Vector2.ONE * (1.0 + 0.025 * height)
	cast_style.shadow_size = maxi(1, roundi((7.0 + 15.0 * height - 4.0 * contact) * _shadow_factor))
	cast_style.shadow_offset = Vector2.ZERO
	cast_style.bg_color.a = 0.36 - 0.18 * height + 0.10 * contact
	cast_style.shadow_color = Color(0.012, 0.006, 0.002, 0.66 - 0.22 * height)
	if _printed_offer:
		cast_style.shadow_size = roundi(5.0 + 14.0 * height - 3.0 * contact)
		cast_style.bg_color.a = 0.58 - 0.28 * height + 0.08 * contact
		cast_style.shadow_color = Color(0.045, 0.016, 0.006, 0.71 - 0.20 * height)
	if seated:
		# The live offers are seated at reduced scale, and the candle
		# throws the right-hand shadow away from the tray.
		if _table:
			cast_shadow.scale *= button.scale
		var away := -1.0 if button.position.x>490.0 else 0.46
		cast_shadow.position.x += away*height*13.0
		cast_shadow.position.y += 3.0*height
		cast_style.shadow_size = roundi(4.0+16.0*height)
	rim.visible = height > 0.025
	rim.self_modulate = Color(0.94, 0.80, 0.63, height * clampf(0.66 - angles.y * 1.0, 0.42, 0.88))

func set_rest_z(value: int) -> void:
	_base_z = value
	button.z_index = maxi(value, _hover_z) if _engaged else value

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
	set_process(false)
	button.clip_contents = _host_clip
	for item in _original_materials:
		if is_instance_valid(item):
			item.material = _original_materials[item]
	_original_materials.clear()
	for item in _control_clips:
		if is_instance_valid(item):
			item.clip_contents = true
	_control_clips.clear()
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
	_skin.set_card_shadow(frame, false, false, true)
