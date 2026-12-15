extends SceneTree
## Review the two candidate plates on a frozen instance. No change to live routes.
const BASE := "res://docs/qa/arena_scale_pass/v4/"
const ROOMS := {"cursed_armory":"armory", "defiled_laboratory":"laboratory",
	"act2_closing_market":"market", "threadbare_theatre":"theatre"}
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
	var ref := _poses(b)
	var market: bool = b.encounter.encounter_id == "act2_closing_market"
	if plate == null:
		await _save(label)
		if native and label == "armory_prep":
			var clock: float = bg.living_elapsed
			for t in [0.25,0.65,1.15,8.25]:
				bg.material.set_shader_parameter("elapsed",t)
				await _save("fire_%03d" % roundi(t*100))
			bg.material.set_shader_parameter("elapsed",clock)
	else:
		await _save(label+"_before")
		bg.texture = plate
		if market:
			b.market_screen.texture = plate
		await _save(label+"_after")
		if market:
			b.market_screen.texture = original
		bg.texture = original
	assert(_poses(b) == ref and bg.texture.get_size() == Vector2(1280,720))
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
		var plate: Texture2D
		if key in ["market","theatre"]:
			var image := Image.new()
			var error := image.load_webp_from_buffer(FileAccess.get_file_as_bytes(BASE+key+".webp"))
			assert(error == OK and image.get_size()==Vector2i(1280,720))
			plate = ImageTexture.create_from_image(image)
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
		if key == "market":
			b.set_script(load("res://scripts/dev/act2_red_sails_battle.gd"))
			b.isolated_encounter_review = true
		root.add_child(b)
		for n in 12: await process_frame
		assert(b.encounter.encounter_id==id and b.units.size()==(5 if key=="market" else 6))
		if key == "armory":
			assert(b.battle_backdrop.texture.resource_path.ends_with("/scale_v3/armory.webp"))
			assert(b.battle_backdrop.material.get_shader_parameter("fire_offset_y")==25.0)
		if key == "laboratory":
			var lab := Image.new()
			var decode := lab.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://assets/pixel/battle/arenas/scale_v3/laboratory.webp"))
			assert(decode==OK and lab.get_data()==b.battle_backdrop.texture.get_image().get_data())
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
	print("ARENA_SCALE_V4_OK ",captures)
	quit()
