extends "res://scripts/dev/act2_marks_review_v17.gd"

func configure_trial(b: Control, version: String) -> void:
	b.set_script(load("res://scripts/dev/act2_grain_v23.gd"))
	b.weather_enabled = version=="after"

func expects_stage(_version: String) -> bool:
	return false

func matches_plate(b: Control) -> bool:
	return b.battle_backdrop.texture == load(b._active_arena_profile().plate)

func still_ticks() -> Array:
	return [40,80,120,160,200]

func clip_ticks() -> int:
	return 216

func snapshot(b: Control) -> PackedByteArray:
	var data := super.snapshot(b)
	var captions := []
	for label in get_nodes_in_group("combat_float_readouts"):
		var holder := label.get_parent() as Node2D
		if holder == null or holder.get_parent()!=b.units_layer: continue
		captions.append([label.text,label.global_position,label.size,label.get_meta("lane_offset",Vector2.ZERO)])
	data.append_array(var_to_bytes(captions))
	return data

func run() -> void:
	for frame in 12: await process_frame
	native = DisplayServer.get_name()!="headless"
	if "960" in args: size = Vector2i(960,540)
	root.size = size
	for key: String in ["act2_sack_under_canvas","act2_sealed_granary"]:
		group_counts[key] = [[0,0],[0,0],[0,0],[0,0],[0,0],[0,0]]
		if native: await compare(key,PARTIES[0])
		else:
			for party in PARTIES: await compare(key,party)
		print("ROOM ",key," ",group_counts[key])
	if not native:
		for path in ["act2_grain_v23"]:
			var menu = load("res://scenes/dev/"+path+".tscn").instantiate()
			root.add_child(menu)
			await process_frame
			for id in menu.card_ids():
				var ok: bool = menu.launch_review(id,3)
				assert(ok)
				await process_frame
				assert(menu.battle.encounter.encounter_id==id)
				assert(is_instance_valid(menu.battle.grain_pass))
				menu._return_to_menu()
				await process_frame
				assert(menu.menu.visible)
			menu.queue_free()
			await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(180)
	print("V23 OK ",pairs," pairs ",ticks," ticks")
	quit()
