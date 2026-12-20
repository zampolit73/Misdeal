extends SceneTree
## Test the imported PackedScene route with a synthetic mesh and animation.
## This is a test fixture, not a deliverable character asset.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var source := Node3D.new()
	source.name = "SyntheticWizard"
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	source.add_child(mesh)
	mesh.owner = source
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	source.add_child(player)
	player.owner = source
	var library := AnimationLibrary.new()
	var idle := Animation.new()
	idle.length = 1.0
	idle.loop_mode = Animation.LOOP_LINEAR
	library.add_animation(&"idle", idle)
	player.add_animation_library(&"", library)
	var packed := PackedScene.new()
	if packed.pack(source) != OK:
		source.free()
		_fail("fixture pack")
		return
	source.free()
	var scene := load("res://scenes/qa/table_3d_prototype.tscn") as PackedScene
	var prototype = scene.instantiate()
	prototype.wizard_model = packed
	prototype.wizard_model_offset = Vector3(0.1, 0.2, 0.3)
	prototype.wizard_model_scale = Vector3(0.7, 0.8, 0.9)
	prototype.wizard_idle_animation = &"idle"
	prototype.wizard_animation_player_path = NodePath("AnimationPlayer")
	root.add_child(prototype)
	await process_frame
	if not prototype.using_authored_wizard:
		_fail("external scene not mounted")
		return
	var model := prototype.wizard.get_node_or_null("SyntheticWizard") as Node3D
	if model == null:
		_fail("external scene missing")
		return
	var mounted_player := model.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if not model.position.is_equal_approx(Vector3(0.1,0.2,0.3)) or not model.scale.is_equal_approx(Vector3(0.7,0.8,0.9)):
		_fail("external transform")
		return
	if mounted_player == null or not mounted_player.is_playing() or mounted_player.current_animation != &"idle":
		_fail("explicit idle clip")
		return
	if not prototype.wizard.scale.is_equal_approx(Vector3.ONE):
		_fail("procedural breathing affected external model")
		return
	print("TABLE_3D_WIZARD_ASSET_PASS")
	quit()

func _fail(message: String) -> void:
	push_error("TABLE_3D_WIZARD_ASSET_FAIL: " + message)
	quit(1)
