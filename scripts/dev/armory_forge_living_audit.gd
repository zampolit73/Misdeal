extends "res://scripts/dev/armorer_contact_audit.gd"
## Same actual selected B fights, exact 4.4 digests, no new gameplay.
const FORGE_ROUTE := "diversity472:armory_forge_living"
const FORGE_PLATE := "res://assets/pixel/battle/arenas/qa_combat_diversity_armory/b.webp"
const FORGE_SHADER := "res://shaders/armory_forge_living.gdshader"
var images: Dictionary = {}
var captures: Array[Dictionary] = []

func _directional_route() -> String:
	return FORGE_ROUTE

func _open(candidate: String, formation: int, party: Array) -> Control:
	var b := await super._open(candidate,formation,party)
	if not is_instance_valid(b):
		return b
	var bg: TextureRect = b.battle_backdrop
	_check(bg.texture.resource_path==FORGE_PLATE and bg.texture.get_size()==Vector2(1280,720),"exact selected B raster")
	_check(bg.living_profile_id.is_empty() and bg.living_material!=null and bg.material==bg.living_material and bg.living_material.shader.resource_path==FORGE_SHADER,"local forge material, no Iron Wall mask")
	_check(b.encounter.arena_id=="iron_wall" and b._get_combat_bounds()==Rect2(90,284,1080,158) and b.armory_hazard.enabled and not b.armory_hazard.narrow_sweep,"unchanged battlefield and 110 degree hazard")
	var clock: float=bg.living_elapsed
	bg.set_living_paused(true)
	bg.advance_living(0.25)
	_check(bg.living_elapsed==clock,"paused clock is fixed")
	bg.set_living_enabled(false)
	_check(bg.material==null and bg.texture.resource_path==FORGE_PLATE,"static rollback keeps exact plate")
	bg.set_living_enabled(true)
	_check(bg.material==bg.living_material and bg.living_elapsed==clock,"same material resumes without resetting")
	bg.set_living_paused(false)
	bg.advance_living(0.25)
	_check(is_equal_approx(bg.living_elapsed,clock+0.25) and is_equal_approx(float(bg.living_material.get_shader_parameter("elapsed")),bg.living_elapsed),"local time drives forge shader")
	return b

func _sample(b: Control,stage: String) -> void:
	super._sample(b,stage)
	if not drawn:
		return
	var phase := stage
	if stage=="combat":
		if b.armory_hazard.phase==b.armory_hazard.WARN:
			phase="warning"
		elif b.armory_hazard.phase==b.armory_hazard.RECOVER:
			phase="recovery"
	if phase in ["prep","combat","warning","recovery","result"] and not images.has(phase):
		var frame := root.get_texture().get_image()
		_check(frame!=null and frame.get_size()==Vector2i(1280,720) and frame.save_png(output.path_join("battle_"+phase+".png"))==OK,"actual native battle "+phase)
		images[phase]=true

func _draw_probe(bg: TextureRect) -> void:
	# Native-only exact source + the actual installed material, rendered alone.
	# This isolates the pixel locality test from moving actors and HUD.
	var viewport := SubViewport.new()
	viewport.size=Vector2i(1280,720)
	viewport.disable_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var plate := TextureRect.new()
	plate.texture=bg.texture
	plate.texture_filter=bg.texture_filter
	plate.size=Vector2(1280,720)
	viewport.add_child(plate)
	await process_frame
	await RenderingServer.frame_post_draw
	var baseline_image := viewport.get_texture().get_image()
	_check(baseline_image.save_png(output.path_join("plate_static.png"))==OK,"static native plate")
	var mat := bg.living_material.duplicate() as ShaderMaterial
	plate.material=mat
	var area := Rect2i(178,187,148,111)
	var protected_regions := [Rect2i(0,0,1280,187),Rect2i(0,298,1280,422),Rect2i(0,187,178,111),Rect2i(326,187,954,111)]
	var first: Image
	var previous: Image
	for t: float in [0.25,0.65,1.15,1.85,8.25]:
		mat.set_shader_parameter("elapsed",t)
		await process_frame
		await RenderingServer.frame_post_draw
		var img := viewport.get_texture().get_image()
		_check(img.get_size()==Vector2i(1280,720),"full native plate dimensions")
		for region: Rect2i in protected_regions:
			_check(img.get_region(region).get_data()==baseline_image.get_region(region).get_data(),"outside forge exact static pixels")
		var crop := img.get_region(area)
		_check(crop.get_data()!=baseline_image.get_region(area).get_data(),"visible local variation")
		if previous!=null:
			_check(crop.get_data()!=previous.get_data(),"distinct local poses")
		var name := "plate_"+str(t)+".png"
		_check(img.save_png(output.path_join(name))==OK,"native sample saved")
		if first==null: first=crop
		if t==8.25:
			# Floating-point raster rounding may differ by one color value.
			var max_delta := 0.0
			for y in range(crop.get_height()):
				for x in range(crop.get_width()):
					var d := crop.get_pixel(x,y)-first.get_pixel(x,y)
					max_delta=maxf(max_delta,maxf(absf(d.r),maxf(absf(d.g),absf(d.b))))
			_check(max_delta<=2.0/255.0,"8 second seamless loop")
			captures.append({"loop_max_channel_delta_8bit":max_delta*255.0})
		previous=crop
	viewport.queue_free()
	await process_frame

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	drawn=DisplayServer.get_name()!="headless"
	if args.size()!=1 and args.size()!=2:
		quit(1)
		return
	if drawn and (args.size()!=2 or not args[1] in ["0","1"]):
		quit(1)
		return
	output=args[0]
	DirAccess.make_dir_recursive_absolute(output)
	var old = JSON.parse_string(FileAccess.get_file_as_string(NATIVE_BASELINE if drawn else BASELINE))
	for row: Dictionary in old.cases:
		baseline[_key(row.candidate,row.formation,row.party,row.policy)]=row
	state=root.get_node("RunState")
	save=load("res://scripts/core/run_save_service.gd")
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session=hub.session
	for row: Dictionary in hub.get_entries():
		for key in ROUTES:
			if row.id==ROUTES[key]:
				entries[key]=row
	_check(entries.size()==6,"original routes retained")
	var specs: Array=[]
	if drawn:
		specs.append([int(args[1]),PARTIES_BY_NAME.trio,"packed"])
	else:
		for f in [0,1]:
			specs.append([f,PARTIES_BY_NAME.trio,"packed"])
			specs.append([f,PARTIES_BY_NAME.jack,"spread_assault"])
	var results: Array=[]
	for spec: Array in specs:
		images.clear()
		var row := await _fight("original_b",spec[0],spec[1],spec[2])
		if row.is_empty():
			quit(1)
			return
		results.append(row)
		var bg: TextureRect=current_scene.battle_backdrop
		_check(bg.living_finished and not bg.is_processing(),"terminal stops the forge clock")
		var clock: float=bg.living_elapsed
		bg.advance_living(1.0)
		_check(bg.living_elapsed==clock,"no terminal clock drift")
		if drawn:
			_check(images.size()==5,"five actual battle phases")
			await _draw_probe(bg)
		await _back()
	_check(exact_cases==specs.size() and caption_body_intersections==0 and caption_owner_errors==0 and caption_samples>0,"exact matching fights and readable captions")
	var report := {"cases":results,"checks":checks,"failures":failures,"display":DisplayServer.get_name(),"exact":exact_cases,"caption_rects":caption_rects,"caption_body_intersections":caption_body_intersections,"caption_owner_errors":caption_owner_errors,"probe":captures}
	var file := FileAccess.open(output.path_join("forge.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report))
	file.close()
	print("FORGE_LIVING_RESULT "+JSON.stringify({"cases":results.size(),"checks":checks,"failures":failures,"exact":exact_cases}))
	quit(0 if failures==0 else 1)
