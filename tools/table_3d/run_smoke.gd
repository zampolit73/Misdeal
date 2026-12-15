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
	if FileAccess.get_sha256(MODEL) != "348487c802b61d53d1852e963547f125b1047520f9ff7a83686e013ebd173784":
		push_error("Packaged dealer differs from the pinned QA export")
		quit(3)
		return
	var dealer := BODY.new()
	stage.add_child(dealer)
	var start := Time.get_ticks_usec()
	if not dealer.mount() or dealer.rig.get_bone_count() != 25 or not dealer.check_motion():
		quit(4)
		return
	var mount_us := Time.get_ticks_usec()-start
	var painted := 0
	var groom := -1
	for i: int in range(dealer.portrait.mesh.get_surface_count()):
		var finish := dealer.portrait.mesh.surface_get_material(i) as StandardMaterial3D
		if finish != null and finish.resource_name == "Filament":
			groom = i
		if finish != null and finish.albedo_texture != null:
			painted += 1
	if painted != 5:
		push_error("Missing embedded portrait textures")
		quit(6)
		return
	# A switch in focus must be able to lead the neck during a turn.
	dealer.aim(-0.04, 0.0, 0.12)
	dealer.pose(0.0, -1, 0.0)
	var eye: int = dealer.irises[0]
	if dealer.rig.get_bone_pose_position(eye).x <= dealer.rig.get_bone_rest(eye).origin.x:
		quit(7)
		return
	var ink := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = "shader_type spatial; uniform sampler2D portrait;"
	ink.shader = shader
	ink.set_shader_parameter("portrait", ImageTexture.create_from_image(stage.approved_art.get_region(Rect2i(589,103,103,145))))
	dealer.reveal_head(ink)
	if groom < 0 or dealer.portrait.mesh.surface_get_array_len(groom) != 16828 or dealer.portrait.get_surface_override_material(groom) == null:
		push_error("Missing or incomplete tapered hair strips")
		quit(11)
		return
	if FABRIC.apply(dealer.rig,stage) != 10:
		quit(5)
		return
	var trims := 0
	var visibility_surfaces := 0
	for node: Node in dealer.rig.get_children():
		var garment := node as MeshInstance3D
		if garment == null:
			continue
		for i: int in range(garment.mesh.get_surface_count()):
			var base := garment.mesh.surface_get_material(i) as StandardMaterial3D
			if garment.mesh.surface_get_format(i) & Mesh.ARRAY_FORMAT_COLOR:
				var masks: PackedColorArray = garment.mesh.surface_get_arrays(i)[Mesh.ARRAY_COLOR]
				var low := Color.WHITE
				var high := Color(0,0,0,0)
				for m: Color in masks:
					for k: int in range(4):
						low[k] = minf(low[k],m[k])
						high[k] = maxf(high[k],m[k])
				for k: int in range(4):
					if high[k]-low[k] < 0.025:
						push_error("Empty visibility channel %d on %s" % [k,base.resource_name])
						quit(9)
						return
				visibility_surfaces += 1
			if base == null or base.resource_name not in ["Oxblood", "Madder"]:
				continue
			if base.albedo_texture != null and garment.get_surface_override_material(i) != null:
				trims += 1
	if visibility_surfaces != 20:
		push_error("Missing dealer visibility data")
		quit(10)
		return
	if trims != 5:
		push_error("Missing embroidery on one or more panels")
		quit(8)
		return
	start = Time.get_ticks_usec()
	for i in range(240):
		dealer.aim(0.17*sin(i*0.06),0.03)
		dealer.pose(i/24.0,0 if i<120 else 1,absf(sin(i*PI/60.0)))
		dealer.rig.force_update_all_bone_transforms()
	print("DEALER_PACK_PASS os=",OS.get_name()," masks=",visibility_surfaces," mount_us=",mount_us," poses_240_us=",Time.get_ticks_usec()-start)
	stage.queue_free()
	await process_frame
	quit()
