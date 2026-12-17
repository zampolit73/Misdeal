extends "res://scripts/dev/act2_recovery_review_v31.gd"

var trial_seed := 283
var injured := false
var initialized := false
var version_index := 0
var previous := {}

func configure_trial(b: Control, version: String) -> void:
	seed(trial_seed)
	initialized = false
	changed = false
	history.clear()
	previous.clear()
	version_index = int(version == "after")
	var path := "act2_retarget_v32" if version_index else "act2_recovery_v31"
	b.set_script(load("res://scripts/dev/" + path + ".gd"))

func snapshot(b: Control) -> PackedByteArray:
	if injured and not initialized:
		for unit: BattleUnit in b.units:
			if unit.team == 0 and unit.visual_role == "mage":
				unit.hp = 1
				initialized = true
		assert(initialized)
	return super.snapshot(b)

func strike(attacker: BattleUnit, victim: BattleUnit, amount: float, stage: Node2D) -> void:
	super.strike(attacker, victim, amount, stage)
	if version_index == 1:
		var target_pose := pose(victim, stage)
		assert(overlap(pose(attacker, stage), target_pose.rect, target_pose), "Missing melee contact")

func track_motion(actor: BattleUnit, b: Control, _side: int) -> void:
	if actor.team != 1 or actor.attack_range >= 100.0: return
	var target_id := actor.target.get_instance_id() if is_instance_valid(actor.target) else 0
	if history.has(actor) and b.combat_elapsed <= history[actor].time: return
	if target_id != 0:
		if previous.get(actor, target_id) != target_id:
			print("SWITCH ", version_index, " ", actor.visual_role, " ", actor.target.visual_role, " ", b.combat_elapsed, " gap ", int(history[actor].target == 0))
			history[actor].target = previous[actor]
		previous[actor] = target_id
	super.track_motion(actor, b, version_index)

func run() -> void:
	for frame in 12: await process_frame
	root.size = size
	for mode in ["standard", "alternate", "wounded", "forced"]:
		injured = mode == "wounded"
		forced = mode == "forced"
		trial_seed = 941 if mode == "alternate" else 283
		print("MODE ", mode)
		for key: String in ["act2_sack_under_canvas", "act2_sealed_granary"]:
			group_counts[key] = [[0,0],[0,0],[0,0],[0,0],[0,0],[0,0]]
			clipped = [0,0]
			above = [0,0]
			var count := 1 if forced else (3 if injured else 9)
			for index in count:
				await compare(key, PARTIES[index])
			print("ROOM ", key, " ", group_counts[key], " ", clipped, " ", above)
	var menu = load("res://scenes/dev/act2_retarget_v32.tscn").instantiate()
	root.add_child(menu)
	await process_frame
	for id in menu.card_ids():
		var ok: bool = menu.launch_review(id, 3)
		assert(ok)
		await process_frame
		assert(menu.battle.encounter.encounter_id == id)
		assert(menu.battle._ritual_stage.get_script() == load("res://scripts/dev/act2_retarget_stage_v32.gd"))
		menu._return_to_menu()
		await process_frame
	menu.queue_free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	print("V32 OK ", pairs, " pairs ", ticks, " ticks")
	quit()

func trial_side(_b: Control) -> int:
	return version_index
