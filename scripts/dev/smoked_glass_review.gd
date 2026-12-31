extends SceneTree
## Run on a disposable profile only. The scene claims a real upgrade.
const IDS: Array[String] = ["knight_executioner", "ranger_longshot", "mage_glass_heart"]

func _initialize() -> void:
	if OS.get_environment("MISDEAL_GLASS_REVIEW") != "1":
		quit(2)
		return
	create_timer(22.0).timeout.connect(func(): quit(1))
	call_deferred("review")

func point(at: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = at
	event.global_position = at
	root.push_input(event, true)

func click(at: Vector2) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = at
		event.global_position = at
		event.pressed = down
		root.push_input(event, true)

func review() -> void:
	var state := root.get_node("RunState")
	state.reset_run()
	assert(state.choose_protagonist("knight"))
	assert(state.recruit_companion("ranger", "QA"))
	assert(state.recruit_companion("mage", "QA"))
	state.active_card_id = "iron_wall"
	state.last_battle_won = true
	state.gold = 65
	state.cards_resolved = 4
	state.current_major_upgrade_offer_ids.assign(IDS)
	var scene := load("res://scenes/reward/reward.tscn").instantiate() as Control
	root.add_child(scene)
	current_scene = scene
	assert(scene.option_ids == IDS)
	var panel := scene.get_node("HeroDevelopment") as Control
	print("SQUAD ", scene.run_stats_label.text)
	for i in 3:
		print(IDS[i], " ", scene.upgrade_title_labels[i].text, " ", scene._development_effect(IDS[i]), "\n", scene._development_stat_projection(IDS[i]))
	var candidate := panel.has_node("SmokedGlass")
	var hold := 64 if candidate else 31
	var dest := Vector2.ZERO
	for i in [0, 1, 2, 1]:
		dest = (panel.get_node("Option%d" % i) as Button).get_global_rect().get_center()
		point(dest)
		for j in hold:
			await process_frame
			await RenderingServer.frame_post_draw
	click(dest)
	click(dest)
	for j in 14:
		await process_frame
		await RenderingServer.frame_post_draw
	assert(state.hero_upgrade_ids.size() == 1 and state.hero_upgrade_ids[0] == IDS[1])
	assert(state.claimed_upgrade_tiers.count(1) == 1)
	print("SMOKED_GLASS_PASS ", candidate, " ", state.hero_upgrade_ids)
	quit()
