extends SceneTree
const BODY := preload("res://scripts/qa/dealer_body.gd")
const FABRIC := preload("res://scripts/qa/dealer_fabric.gd")
const MODEL := "res://tools/table_3d/body.glb"
class Stand extends Node3D:
	var approved_art := Image.new()

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var stage := Stand.new()
	root.add_child(stage)
	if stage.approved_art.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://assets/pixel/table/d416_clean_center/table_clean.webp")) != OK:
		quit(2)
		return
	if FileAccess.get_sha256(MODEL) != "b10e2a387b2aada7dec0f960284915ea35a63608a3bb09ae437b739ecd0cb2d2":
		quit(3)
		return
	var dealer := BODY.new()
	stage.add_child(dealer)
	var start := Time.get_ticks_usec()
	if not dealer.mount() or dealer.rig.get_bone_count() != 25 or not dealer.check_motion():
		quit(4)
		return
	var mount_us := Time.get_ticks_usec()-start
	var ink := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = "shader_type spatial; uniform sampler2D portrait;"
	ink.shader = shader
	ink.set_shader_parameter("portrait", ImageTexture.create_from_image(stage.approved_art.get_region(Rect2i(589,103,103,145))))
	dealer.reveal_head(ink)
	if FABRIC.apply(dealer.rig,stage) != 10:
		quit(5)
		return
	start = Time.get_ticks_usec()
	for i in range(240):
		dealer.aim(0.17*sin(i*0.06),0.03)
		dealer.pose(i/24.0,0 if i<120 else 1,absf(sin(i*PI/60.0)))
		dealer.rig.force_update_all_bone_transforms()
	print("DEALER_PACK_PASS os=",OS.get_name()," mount_us=",mount_us," poses_240_us=",Time.get_ticks_usec()-start)
	stage.queue_free()
	await process_frame
	quit()
