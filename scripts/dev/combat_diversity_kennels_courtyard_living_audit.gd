extends "res://scripts/dev/combat_diversity_kennels_pair_audit.gd"
## Real matched static/living B fights, with a separate native material probe.
const REVIEW_ROUTES := {
	"pair_static_b":"diversity50:kennels_arena_b",
	"pair_living_b":"diversity52:kennels_courtyard_living",
}
const PLATE := "res://assets/pixel/battle/arenas/qa_combat_diversity_kennels/b.webp"
const SHADER := "res://shaders/kennels_courtyard_living.gdshader"
const BANNER := Rect2i(66,37,60,240)
const LANTERN := Rect2i(1030,57,230,243)
var probes: Array[Dictionary] = []

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("DIVERSITY52: "+description)

func _open(candidate: String, formation: int, party: Array) -> Control:
	var b := await super._open(candidate,formation,party)
	if not is_instance_valid(b):
		return null
	var bg: TextureRect = b.battle_backdrop
	var live := candidate == "pair_living_b"
	_check(b.arena_review and b.preview_label=="B" and b.living_courtyard==live and bg.texture.resource_path==PLATE and bg.texture.get_size()==Vector2(1280,720),"exact approved B scene and raster")
	_check(bg.living_profile_id.is_empty(),"no shared crypt mask")
	if not live:
		_check(bg.living_material==null and bg.material==null and not bg.living_enabled,"exact static B rollback")
		return b
	_check(bg.living_enabled and bg.living_material!=null and bg.material==bg.living_material and bg.living_material.shader.resource_path==SHADER,"scene-local courtyard material")
	if bg.living_material==null:
		return b
	var clock: float=bg.living_elapsed
	bg.set_living_paused(true)
	bg.advance_living(0.25)
	_check(bg.living_elapsed==clock,"pause freezes time")
	bg.set_living_enabled(false)
	_check(bg.material==null and bg.texture.resource_path==PLATE,"disable restores static plate")
	bg.set_living_enabled(true)
	_check(bg.material==bg.living_material and bg.living_elapsed==clock,"enable retains exact prior time")
	bg.set_living_paused(false)
	bg.advance_living(0.25)
	_check(is_equal_approx(bg.living_elapsed,clock+0.25) and is_equal_approx(float(bg.living_material.get_shader_parameter("elapsed")),bg.living_elapsed),"existing local clock drives shader")
	return b

func _back() -> void:
	var b := current_scene as Control
	if is_instance_valid(b) and b.living_courtyard:
		var bg: TextureRect = b.battle_backdrop
		var clock: float = bg.living_elapsed
		bg.advance_living(1.0)
		_check(bg.living_finished and not bg.is_processing() and bg.living_elapsed==clock,"real terminal result freezes time")
		if not native_dir.is_empty() and probes.is_empty() and bg.living_material!=null:
			await _probe(bg)
	await super._back()

func _probe(bg: TextureRect) -> void:
	# Render the installed source/material alone, never compare battle frames
	# with moving units or HUD to infer the changed pixels of the shader.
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
	var base := viewport.get_texture().get_image()
	_check(base!=null and base.get_size()==Vector2i(1280,720) and base.save_png(native_dir.path_join("plate_static.png"))==OK,"native static plate")
	var mat := bg.living_material.duplicate() as ShaderMaterial
	plate.material=mat
	var outside := [Rect2i(0,0,1280,37),Rect2i(0,37,66,240),Rect2i(126,37,904,240),Rect2i(1030,37,250,20),Rect2i(1260,57,20,243),Rect2i(0,277,1030,23),Rect2i(0,300,1280,420)]
	var first: Array[Image] = []
	var previous: Array[Image] = []
	var max_delta := 0.0
	var frames := 0
	for t: float in [0.25,0.8,1.65,2.45,12.25]:
		mat.set_shader_parameter("elapsed",t)
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := viewport.get_texture().get_image()
		_check(frame!=null and frame.get_size()==Vector2i(1280,720),"native full plate dimensions")
		for region: Rect2i in outside:
			_check(frame.get_region(region).get_data()==base.get_region(region).get_data(),"protected pixels are exactly static")
		var crops: Array[Image] = [frame.get_region(BANNER),frame.get_region(LANTERN)]
		for i in range(2):
			var region := BANNER if i==0 else LANTERN
			_check(crops[i].get_data()!=base.get_region(region).get_data(),"both authored regions show actual motion")
			if not previous.is_empty():
				_check(crops[i].get_data()!=previous[i].get_data(),"both regions change over time")
			if t==12.25:
				for y in range(crops[i].get_height()):
					for x in range(crops[i].get_width()):
						var d := crops[i].get_pixel(x,y)-first[i].get_pixel(x,y)
						max_delta=maxf(max_delta,maxf(absf(d.r),maxf(absf(d.g),absf(d.b))))
		if first.is_empty():
			first=crops
		previous=crops
		_check(frame.save_png(native_dir.path_join("plate_"+str(t)+".png"))==OK,"native material sample")
		frames+=1
	_check(max_delta<=2.0/255.0,"12-second seamless cycle")
	probes.append({"frames":frames,"loop_max_channel_delta_8bit":max_delta*255.0,"regions":2,"floor_exact":true})
	viewport.queue_free()
	await process_frame

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		native_dir=args[0]
		if DisplayServer.get_name()=="headless":
			push_error("Native capture requires display")
			quit(1)
			return
		DirAccess.make_dir_recursive_absolute(native_dir)
	state=root.get_node("RunState")
	save=load("res://scripts/core/run_save_service.gd")
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session=hub.session
	for row: Dictionary in hub.get_entries():
		for key in REVIEW_ROUTES:
			if row.id==REVIEW_ROUTES[key]: entries[key]=row
	_check(entries.size()==REVIEW_ROUTES.size(),"separate static and living F6 routes")
	if entries.size()!=REVIEW_ROUTES.size():
		quit(1)
		return
	var parties: Array=[["knight"],["ranger"],["mage"],["knight","ranger","mage"]]
	if not native_dir.is_empty(): parties=[["knight"],["knight","ranger","mage"]]
	var pairs := 0
	var exact_pairs := 0
	for party: Array in parties:
		for formation in [0,1]:
			var static_row := await _natural("pair_static_b",formation,party,"packed")
			var live_row := await _natural("pair_living_b",formation,party,"packed")
			pairs+=1
			var same := not static_row.is_empty() and static_row==live_row
			exact_pairs+=int(same)
			_check(same,"exact real stats, positions, time, paths, harm, outcome: "+str(party)+" "+str(formation))
	_check(contact_hits>0 and contact_good==contact_hits and lunge_hits>0 and handler_hits>0 and hound_hits>0,"real contact on original hounds and keeper")
	_check(caption_samples>0 and caption_rects>0 and caption_body_intersections==0 and caption_active_enemy_names==0 and caption_joined_names>0 and caption_owner_errors==0,"caption and target identity")
	_check(command_violations==0,"command obeys actual state")
	if not native_dir.is_empty(): _check(probes.size()==1,"actual native material probe")
	var result := {"checks":checks,"failures":failures,"cases":pairs*2,"pairs":pairs,"exact_pairs":exact_pairs,"contact_hits":contact_hits,"correct_contact":contact_good,"lunge_hits":lunge_hits,"caption_rects":caption_rects,"caption_body_intersections":caption_body_intersections,"caption_owner_errors":caption_owner_errors,"native_frames":native_frames.size(),"probes":probes}
	if not native_dir.is_empty():
		var manifest := FileAccess.open(native_dir.path_join("manifest.json"),FileAccess.WRITE)
		manifest.store_string(JSON.stringify({"result":result,"frames":native_frames},"\t"))
	print("DIVERSITY52_RESULT "+JSON.stringify(result))
	quit(0 if failures==0 else 1)
