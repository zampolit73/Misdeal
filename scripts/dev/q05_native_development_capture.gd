extends SceneTree
## Production reward screen, isolated post-combat fixtures (not campaign runs).
## No upgrade awarded, no save or artwork changed.
var output := ""
var state: Node
var observations: Array[Dictionary] = []
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> bool:
	if not ok:
		failures.append(message)
		push_error("Q05_DEVELOPMENT_FAIL: " + message)
	return ok

func _labels(node: Node, result: Array) -> void:
	if node is Label and node.is_visible_in_tree() and not node.text.is_empty():
		var r: Rect2 = node.get_global_rect()
		result.append({"path":str(node.get_path()),"text":node.text,"rect":[r.position.x,r.position.y,r.size.x,r.size.y],"size":node.get_theme_font_size("font_size"),"lines":node.get_line_count(),"visible_lines":node.get_visible_line_count()})
	for child in node.get_children():
		_labels(child,result)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not _check(args.size()==1 and DisplayServer.get_name()!="headless", "native renderer required"):
		quit(1)
		return
	output = args[0]
	DirAccess.make_dir_recursive_absolute(output)
	root.size = Vector2i(1280,720)
	state = root.get_node("RunState")
	var save: GDScript = load("res://scripts/core/run_save_service.gd")
	save.shared = save.new()
	load("res://scripts/memory/memory_profile.gd").shared = load("res://scripts/memory/memory_profile.gd").new()
	load("res://scripts/core/wizard_archive.gd").shared = load("res://scripts/core/wizard_archive.gd").new()
	for profile: String in ["knight","ranger","mage","trio"]:
		seed(731210)
		state.reset_run()
		var role := "knight" if profile=="trio" else profile
		if not _check(state.choose_protagonist(role), "choose real protagonist " + profile):
			quit(1)
			return
		if profile=="trio":
			_check(state.recruit_companion("ranger","Q05 isolated post-combat fixture"),"recruit ranger")
			_check(state.recruit_companion("mage","Q05 isolated post-combat fixture"),"recruit mage")
		state.active_card_id = "bone_patrol"
		var card: RunCardData = state.get_active_card()
		if not _check(card!=null and card.resolution_type=="combat" and card.tier==0,"valid first-tier combat fixture"):
			quit(1)
			return
		state.select_encounter(card.target_path)
		state.last_battle_won = true
		var before: Array = Array(state.hero_upgrade_ids)
		var reward: Control = load("res://scenes/reward/reward.tscn").instantiate()
		root.add_child(reward)
		current_scene=reward
		await create_timer(1.0).timeout
		var development: Control=reward.get_node_or_null("HeroDevelopment")
		if not _check(reward.reward_mode=="major_upgrade" and is_instance_valid(development) and not reward.rewards_root.visible,profile+" real production development active"):
			quit(1)
			return
		var ids: Array = Array(state.get_major_upgrade_offer_ids())
		_check(ids.size()==3,profile+" three actual available upgrades")
		var labels: Array = []
		var options: Array = []
		for i in ids.size():
			var button: Button=development.get_node_or_null("Option%d"%i)
			var upgrade: HeroUpgradeData=state.get_hero_upgrade(ids[i])
			if not _check(button!=null and upgrade!=null and state.party_roles.has(upgrade.target_role),profile+" option belongs to party"):
				continue
			_check(button.get_node("Title").text==upgrade.title,profile+" actual title")
			_check(not button.disabled and button.visible,profile+" option selectable")
			var interval_lines := 0
			for child in button.get_children():
				if child is Label and String(child.name).begins_with("Effect") and child.text.ends_with("ИНТЕРВАЛ АТАК"):
					interval_lines += 1
					var delta := roundi((upgrade.attack_interval_multiplier - 1.0) * 100.0)
					var expected := ("+" if delta > 0 else "−") + str(absi(delta)) + "% ИНТЕРВАЛ АТАК"
					_check(child.text == expected, profile+" actual interval modifier "+ids[i])
					var skin := preload("res://scripts/ui/unified_card_skin.gd")
					_check(child.get_theme_color("font_color") == (skin.NEGATIVE if delta > 0 else skin.POSITIVE),profile+" correct interval benefit color")
			_check(interval_lines == (0 if is_equal_approx(upgrade.attack_interval_multiplier,1.0) else 1),profile+" interval line count")
			options.append({"id":ids[i],"role":upgrade.target_role,"title":upgrade.title,"description":button.accessibility_description})
		await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		_check(image!=null and image.get_size()==Vector2i(1280,720),profile+" native framebuffer")
		if image!=null:
			_check(image.save_png(output.path_join(profile+".png"))==OK,profile+" capture")
		_labels(development,labels)
		for label in labels:
			_check(label.lines <= label.visible_lines,profile+" unclipped "+String(label.path))
		_check(Array(state.hero_upgrade_ids)==before and state.cards_resolved==0,profile+" no reward granted")
		observations.append({"profile":profile,"party":Array(state.party_roles),"options":options,"labels":labels})
		current_scene=null
		reward.free()
		await process_frame
	_check(save.shared.path.is_empty(),"no player save path")
	var file:=FileAccess.open(output.path_join("observations.json"),FileAccess.WRITE)
	if file==null:
		quit(1)
		return
	file.store_string(JSON.stringify({"observations":observations,"failures":failures,"scope":"synthetic post-combat state, actual production reward scene, no reward granted"},"\t"))
	file.close()
	if failures.is_empty():
		print("Q05_DEVELOPMENT_CAPTURE_PASS")
	quit(0 if failures.is_empty() else 1)
