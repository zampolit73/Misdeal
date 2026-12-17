extends "res://scripts/dev/act2_marks_review_v17.gd"

func configure_trial(b: Control, version: String) -> void:
	b.set_script(load("res://scripts/dev/act2_damage_v22.gd"))
	b.damage_enabled = version=="after"

func expects_stage(_version: String) -> bool:
	return true

func snapshot(b: Control) -> PackedByteArray:
	var data := super.snapshot(b)
	var captions := []
	for label in get_nodes_in_group("combat_float_readouts"):
		var holder := label.get_parent() as Node2D
		if holder == null or holder.get_parent()!=b.units_layer: continue
		captions.append([label.text,label.global_position,label.size,label.get_meta("lane_offset",Vector2.ZERO)])
		if native and b.road_card.id=="act2_white_dust" and label.text=="-9" and absf(b.combat_elapsed-2.3)<0.11:
			print("FADE ",clips," ",snappedf(b.combat_elapsed,0.001)," ",label.global_position," ",holder.modulate.a," ",label.self_modulate.a)
	data.append_array(var_to_bytes(captions))
	return data

func run() -> void:
	for frame in 12: await process_frame
	native = DisplayServer.get_name()!="headless"
	if "960" in args: size = Vector2i(960,540)
	root.size = size
	for key: String in ROOMS:
		group_counts[key] = [[0,0],[0,0],[0,0],[0,0],[0,0],[0,0]]
		if native: await compare(key,PARTIES[0])
		else:
			for party in PARTIES: await compare(key,party)
		print("ROOM ",key," ",group_counts[key])
	if not native:
		for path in ["act2_damage_v22","act2_light_v21"]:
			var menu = load("res://scenes/dev/"+path+".tscn").instantiate()
			root.add_child(menu)
			await process_frame
			for id in menu.card_ids():
				var ok: bool = menu.launch_review(id,3)
				assert(ok)
				await process_frame
				assert(menu.battle.encounter.encounter_id==id)
				assert(is_instance_valid(menu.battle._ritual_stage))
				menu._return_to_menu()
				await process_frame
				assert(menu.menu.visible)
			menu.queue_free()
			await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(180)
	print("V22 OK ",pairs," pairs ",ticks," ticks")
	quit()
