extends SceneTree
## Review the two candidate plates on a frozen instance. No change to live routes.
const BASE := "res://docs/qa/arena_scale_pass/v3/"
const ROOMS := {"cursed_armory":"armory", "defiled_laboratory":"laboratory"}
var output: String
var native: bool
var captures := 0

func _initialize() -> void:
	call_deferred("_run")

func _save(label: String) -> void:
	if not native:
		return
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	assert(frame.get_size() == Vector2i(1280,720))
	var result := frame.save_png(output.path_join(label+".png"))
	assert(result == OK)
	captures += 1

func _poses(b: Control) -> Array:
	var result := []
	for u in b.units:
		result.append([u.visual_role,u.global_transform,u.art_sprite.global_transform,
				u.art_sprite.texture.get_instance_id(),u.hp])
	return result

func _compare(b: Control, plate: Texture2D, label: String) -> void:
	paused = true
	var bg: TextureRect = b.battle_backdrop
	var original := bg.texture
	var material := bg.material
	var ref := _poses(b)
	await _save(label+"_before")
	bg.texture = plate
	if b.encounter.encounter_id == "cursed_armory":
		# The grate moved from y=236 to 261. Local shader copy keeps the
		# approved profile and the production plate completely independent.
		var mat := material.duplicate() as ShaderMaterial
		var shader := Shader.new()
		var source := (material as ShaderMaterial).shader.code
		assert(source.contains("vec2 p = UV * PLATE;"))
		shader.code = source.replace("vec2 p = UV * PLATE;", "vec2 p = UV * PLATE - vec2(0.0,25.0);")
		mat.shader = shader
		bg.material = mat
		mat.set_shader_parameter("elapsed",bg.living_elapsed)
	await _save(label+"_after")
	assert(_poses(b) == ref and bg.texture.get_size() == Vector2(1280,720))
	if native and label == "armory_prep":
		for t in [0.25,0.65,1.15,8.25]:
			bg.material.set_shader_parameter("elapsed",t)
			await _save("fire_%03d" % roundi(t*100))
	bg.material = material
	bg.texture = original
	paused = false
	print("MATCH ",label," ",ref.size()," units")

func _run() -> void:
	root.size = Vector2i(1280,720)
	native = DisplayServer.get_name() != "headless"
	output = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	var state := root.get_node("RunState")
	for id: String in ROOMS:
		var key: String = ROOMS[id]
		var path := BASE+key+".webp"
		var image := Image.new()
		var error := image.load_webp_from_buffer(FileAccess.get_file_as_bytes(path))
		assert(error == OK and image.get_size()==Vector2i(1280,720))
		var plate := ImageTexture.create_from_image(image)
		state.reset_run()
		seed(283)
		state.choose_protagonist("knight")
		state.recruit_companion("ranger","Scale QA")
		state.recruit_companion("mage","Scale QA")
		state.active_card_id = id
		state.select_encounter("res://resources/encounters/"+id+".tres")
		state.combat_formation_by_card[id] = 0
		var scene := "res://scenes/battle/"+("cursed_armory/" if key=="armory" else "")+"battle.tscn"
		var b := load(scene).instantiate() as Control
		root.add_child(b)
		for n in 12: await process_frame
		assert(b.encounter.encounter_id==id and b.units.size()==6)
		await _compare(b,plate,key+"_prep")
		b.combat_plan_controller.start_planned_battle()
		for n in 240:
			await process_frame
			if b.combat_live and b.combat_elapsed>=2.3: break
		assert(b.combat_live and b.combat_elapsed>=2.3)
		await _compare(b,plate,key+"_fight")
		b.queue_free()
		await process_frame
		await process_frame
	# Fixed-FPS capture can finish before the mixer releases the final battle.
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	await process_frame
	print("ARENA_SCALE_V3_OK ",captures)
	quit()
