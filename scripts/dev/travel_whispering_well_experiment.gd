extends "res://scripts/travel/cinematic_v5/road_v5.gd"
## Isolated visual alternative for the Whispering Well.
## Keeps the production film, actors, outcome and timing; only camera and
## a restrained low-ground mist layer differ.
const MIST_SHADER := preload("res://shaders/travel_well_experiment_mist.gdshader")
static var _mist_texture_cache: Texture2D
var experiment_mist: Sprite2D

func configure_scene(id: String, party: Array, resolved_action: String, has_jack := false, preview_well_mage := false) -> bool:
	if id != "whispering_well":
		return false
	experiment_mist = null
	if not super.configure_scene(id, party, resolved_action, has_jack, preview_well_mage):
		return false
	experiment_mist = Sprite2D.new()
	experiment_mist.name = "ExperimentLowGroundMist"
	experiment_mist.texture = _mist_texture()
	experiment_mist.centered = false
	experiment_mist.position = Vector2.ZERO
	experiment_mist.scale = Vector2(1280.0, 720.0)
	experiment_mist.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	experiment_mist.z_index = 22
	var material := ShaderMaterial.new()
	material.shader = MIST_SHADER
	experiment_mist.material = material
	world.add_child(experiment_mist)
	seek(0.0)
	return true


static func _mist_texture() -> Texture2D:
	if _mist_texture_cache == null:
		var image := Image.create(1, 1, false, Image.FORMAT_RGBA8)
		image.fill(Color.WHITE)
		_mist_texture_cache = ImageTexture.create_from_image(image)
	return _mist_texture_cache


func _experiment_camera(time: float) -> Transform2D:
	# A longer, more deliberate hold on the well and the Mage's emergence.
	# The entry and exit still begin/end on the exact current V5 framing.
	var push := smoothstep(0.72, 2.45, time)
	var release := smoothstep(4.42, 6.35, time)
	var envelope := push * (1.0 - release)
	var handoff_breath := exp(-pow((time - 3.62) / 0.42, 2.0)) * 0.003
	var zoom := 1.012 + envelope * 0.105 + handoff_breath
	var focus := Vector2(530.0, 420.0)
	var camera_focus := Vector2(640.0, 360.0).lerp(focus, 0.82 * envelope)
	var origin := Vector2(
		clampf(640.0 - camera_focus.x * zoom, 1280.0 - 1280.0 * zoom, 0.0),
		clampf(360.0 - camera_focus.y * zoom, 720.0 - 720.0 * zoom, 0.0)
	)
	return Transform2D(0.0, Vector2.ONE * zoom, 0.0, origin)


func seek(time: float) -> void:
	super.seek(time)
	if not available:
		return
	world.transform = _experiment_camera(elapsed)
	if is_instance_valid(experiment_mist):
		var material := experiment_mist.material as ShaderMaterial
		material.set_shader_parameter("elapsed", elapsed)
