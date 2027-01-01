extends SceneTree
## Read-only camera for the presentation branch. No change to combat or inventory.
const PRESETS := preload("res://scripts/battle/planning/battle_plan_presets.gd")
var battle: Control
var director: Node
var clear := false
var ticks := 0
var timeline: FileAccess
var phase := "warmup"
var enabled := false
var place := ""


func _initialize() -> void:
	call_deferred("_shoot")


func _sample() -> void:
	ticks += 1
	if not enabled:
		return
	if clear:
		battle.tempo.selector.hide()
		for layer in battle.get_children():
			if layer is CanvasLayer:
				layer.visible = false
			elif layer is Control and layer.name not in ["Background", "BattleBackdrop", "Arena", "BattleMotionFx"]:
				layer.modulate.a = 0.0
		for actor in battle.units:
			if not is_instance_valid(actor):
				continue
			for item in [actor.name_label, actor.health_bar, actor.get_node_or_null("HealthLeader")]:
				if item != null:
					item.modulate.a = 0.0
	var actors := []
	for actor in battle.units:
		if not is_instance_valid(actor):
			continue
		var p: Vector2 = actor.get_global_transform_with_canvas().origin
		var key: String = actor.visual_role
		var record := {"id": actor.get_instance_id(), "role": key, "team": actor.team,
			"name": actor.display_name, "x": p.x, "y": p.y, "hp": actor.hp, "max": actor.max_hp,
			"live": actor.alive, "height": actor.health_bar_anchor.y, "strike": actor.attack_animating,
			"target": actor.target.get_instance_id() if is_instance_valid(actor.target) else -1}
		if actor.team == 0 and director.executors.has(key):
			var runner: RefCounted = director.executors[key]
			if runner.index >= 0:
				record.step = runner.index
				record.elapsed = runner.elapsed
				record.tactic = runner.orders[runner.index].tactic
				record.timer = director.ui.timer_text(runner.orders[runner.index], runner.elapsed, runner.index == runner.orders.size()-1)
		actors.append(record)
	var data := {"f": ticks, "phase": phase,"wave": battle.battle_wave_index, "clock": battle.combat_elapsed,
		"speed": battle.tempo.speed_index, "combat_step": battle.tempo.ticks,
		"live": battle.combat_live, "interval": battle.wave_intermission, "objective": battle.side_objective_label.text, "units": actors}
	timeline.store_line(JSON.stringify(data))


func _wait(n: int) -> void:
	for i in n:
		await process_frame


func _shoot() -> void:
	var args := OS.get_cmdline_user_args()
	place = args[0]
	clear = args[1] == "clean"
	timeline = FileAccess.open(args[2], FileAccess.WRITE)
	RenderingServer.frame_pre_draw.connect(_sample)
	seed(713)
	var state := root.get_node("RunState")
	state.reset_run()
	assert(state.choose_protagonist("knight"))
	assert(state.recruit_companion("ranger", "Studio"))
	assert(state.recruit_companion("mage", "Studio"))
	state.select_encounter("res://resources/encounters/" + place + ".tres")
	assert(change_scene_to_file("res://scenes/battle/battle.tscn") == OK)
	await scene_changed
	await _wait(3)
	battle = current_scene
	director = battle.combat_plan_controller
	assert(director != null and battle.encounter.encounter_id == place)
	PRESETS.apply(director.plans, "staged" if place == "grave_bell" else "assault")
	director.ui.show_overview()
	director.ui.refresh()
	print("REEL_START ", place," ", args[1], " ", ticks)
	enabled = true
	phase = "plan"
	await _wait(104)
	phase = "intro"
	director.start_planned_battle()
	while not battle.combat_live:
		await process_frame
	phase = "fight"
	print("REEL_LIVE ", ticks)
	for i in 1000:
		if battle.battle_finished:
			break
		if battle.wave_intermission:
			phase = "interval"
			print("REEL_INTERVAL ", ticks)
			director.ui.show_overview()
			director.ui.refresh()
			await _wait(78)
			phase = "second"
			director.start_planned_battle()
			while not battle.combat_live:
				await process_frame
			phase = "wave2"
			print("REEL_SECOND ", ticks)
			await _wait(148)
			break
		if place == "grave_bell" and i >= 274:
			break
		await process_frame
	enabled = false
	timeline.close()
	print("REEL_END ", ticks)
	RenderingServer.frame_pre_draw.disconnect(_sample)
	await root.get_node("SoundDirector").release_for_exit()
	unload_current_scene()
	battle = null
	director = null
	await _wait(6)
	quit()
