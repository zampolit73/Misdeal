extends RefCounted
## QA only. Retain the existing living clock and the production off switch.
const ROOT := "res://docs/qa/arena_scale_pass/v12/"

static func load_plate(key: String) -> Texture2D:
	var image := Image.new()
	var err := image.load_webp_from_buffer(FileAccess.get_file_as_bytes(ROOT + key + ".webp"))
	assert(err == OK and image.get_size() == Vector2i(1280, 720))
	return ImageTexture.create_from_image(image)

static func apply(bg, key: String, plate: Texture2D, control: ShaderMaterial, candidate: bool) -> void:
	assert(key == "gart_xiii" or (control != null and control.get_shader_parameter("visible_motion_v2")))
	var active := control
	if candidate:
		var shader := Shader.new()
		shader.code = FileAccess.get_file_as_string(ROOT + ("gate.gdshader" if key == "gart_xiii" else "cloth.gdshader"))
		assert(not shader.code.is_empty())
		active = ShaderMaterial.new()
		active.shader = shader
		active.set_shader_parameter("visible_motion_v2", true)
	bg.texture = plate
	bg.living_material = active
	if active: active.set_shader_parameter("elapsed", bg.living_elapsed)
	bg.set_living_enabled(bg.living_enabled)
	assert(bg.material == active and bg.living_enabled)
