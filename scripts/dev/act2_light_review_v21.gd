extends "res://scripts/dev/act2_marks_review_v17.gd"

func configure_trial(b: Control, version: String) -> void:
	b.set_script(load("res://scripts/dev/act2_light_v21.gd"))
	b.light_enabled = version=="after"

func expects_stage(_version: String) -> bool:
	return true

var reported := {}

func snapshot(b: Control) -> PackedByteArray:
	if b.battle_finished and b.light_enabled and not reported.has(b.get_instance_id()):
		reported[b.get_instance_id()] = true
		print("PLANTS ",b.impressions," held ",b.held," pivots ",b.pivots)
	return super.snapshot(b)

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
		for path in ["act2_light_v21","act2_sole_v20"]:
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
	print("V21 OK ",pairs," pairs ",ticks," ticks")
	quit()
