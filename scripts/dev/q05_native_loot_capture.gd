extends SceneTree
## Native production reward screens; isolated post-combat fixtures, no claims.
var output := ""
var state: Node
var failures: Array[String] = []
var observations: Array[Dictionary] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> bool:
	if not ok:
		failures.append(message)
		push_error("Q05_LOOT_FAIL: " + message)
	return ok

func _labels(node: Node, result: Array) -> void:
	if node is Label and node.is_visible_in_tree() and not node.text.is_empty():
		var r: Rect2 = node.get_global_rect()
		result.append({"path":str(node.get_path()),"text":node.text,"rect":[r.position.x,r.position.y,r.size.x,r.size.y],"font_size":node.get_theme_font_size("font_size"),"lines":node.get_line_count(),"visible_lines":node.get_visible_line_count()})
	for child in node.get_children():
		_labels(child,result)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not _check(args.size()==1 and DisplayServer.get_name()!="headless", "native renderer required"):
		quit(1)
		return
	output=args[0]
	DirAccess.make_dir_recursive_absolute(output)
	root.size=Vector2i(1280,720)
	state=root.get_node("RunState")
	var save: GDScript=load("res://scripts/core/run_save_service.gd")
	save.shared=save.new()
	load("res://scripts/memory/memory_profile.gd").shared=load("res://scripts/memory/memory_profile.gd").new()
	load("res://scripts/core/wizard_archive.gd").shared=load("res://scripts/core/wizard_archive.gd").new()
	for profile: String in ["loot","debt_loot","elite","wager"]:
		seed(731210)
		state.reset_run()
		_check(state.choose_protagonist("ranger"), "Ranger fixture")
		_check(state.recruit_companion("knight","Q05 isolated reward fixture"),"Knight fixture")
		_check(state.recruit_companion("mage","Q05 isolated reward fixture"),"Mage fixture")
		state.active_card_id="crypt_guard" if profile=="elite" else ("death_wager" if profile=="wager" else "bone_patrol")
		var card: RunCardData=state.get_active_card()
		if not _check(card!=null and card.resolution_type=="combat",profile+" actual card"):
			quit(1)
			return
		state.select_encounter(card.target_path)
		state.last_battle_won=true
		state.claimed_upgrade_tiers.assign([0,1,2])
		state.wizard_debt_active=profile in ["debt_loot","wager"]
		var before_gold: int=state.gold
		var before_artifacts: Array=Array(state.artifact_ids)
		var before_upgrades: Array=Array(state.hero_upgrade_ids)
		var before_debt: bool=state.wizard_debt_active
		var reward: Control=load("res://scenes/reward/reward.tscn").instantiate()
		root.add_child(reward)
		current_scene=reward
		await create_timer(1.1).timeout
		var expected_mode: String="elite_artifact" if profile=="elite" else ("death_wager" if profile=="wager" else "normal_loot")
		_check(reward.reward_mode==expected_mode,profile+" actual reward mode")
		var options: Array=[]
		for id in reward.option_ids:
			if not id.is_empty():
				options.append(id)
		if expected_mode=="normal_loot":
			var amount: Label=reward.get_node_or_null("LootAmount")
			_check(amount!=null and amount.text==("+50 золота" if profile=="debt_loot" else "+25 золота"),profile+" exact gold")
			_check(options==["blood_coin"],profile+" normal loot option")
			if profile=="debt_loot":
				_check(reward.title_label.text=="ДВОЙНАЯ ДОБЫЧА" and reward.summary_label.text.contains("чтобы погасить долг") and state.wizard_debt_active,"debt promise remains prospective until claim")
		elif profile=="elite":
			_check(reward.has_node("EliteTrophy") and options.size()==3,"actual elite trophy options")
			for id in options:
				_check(state.get_available_artifact_ids().has(id),"eligible relic "+String(id))
			var quiver: ArtifactData=state.get_artifact("blind_quiver")
			_check(options.has("blind_quiver") and is_equal_approx(quiver.attack_interval_multiplier,0.78),"actual quiver modifier retained")
			var description: Label=reward.get_node("EliteTrophy/Option%d/Description"%options.find("blind_quiver"))
			_check(description.text==quiver.description and description.text.contains("Интервал атак") and description.text.contains("22%"),"exact quiver copy")
		else:
			_check(reward.has_node("DeathWager") and options.size()==3,"actual wager options")
			_check(options[0]=="gold" and String(options[1]).begins_with("artifact:") and options[2]=="bonus_upgrade","actual wager semantics")
		await process_frame
		await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		_check(image!=null and image.get_size()==Vector2i(1280,720),profile+" framebuffer")
		if image!=null:
			_check(image.save_png(output.path_join(profile+".png"))==OK,profile+" capture")
		var labels: Array=[]
		_labels(reward,labels)
		for label in labels:
			_check(label.lines<=label.visible_lines,profile+" unclipped "+String(label.path))
		_check(state.gold==before_gold and Array(state.artifact_ids)==before_artifacts and Array(state.hero_upgrade_ids)==before_upgrades and state.wizard_debt_active==before_debt,profile+" no reward claimed or debt consumed")
		observations.append({"profile":profile,"mode":reward.reward_mode,"options":options,"labels":labels,"debt":before_debt})
		current_scene=null
		reward.free()
		await process_frame
	_check(save.shared.path.is_empty(),"no player save path")
	var file:=FileAccess.open(output.path_join("observations.json"),FileAccess.WRITE)
	if file==null:
		quit(1)
		return
	file.store_string(JSON.stringify({"observations":observations,"failures":failures,"scope":"synthetic post-combat fixtures, production reward scenes, no claims"},"\t"))
	file.close()
	if failures.is_empty():
		print("Q05_LOOT_CAPTURE_PASS")
	quit(0 if failures.is_empty() else 1)
