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

var pending_knight: BattleUnit
var pending_guard: BattleUnit
var verified_cuts := 0
var missed_cuts := 0

# Damage is signalled before presentation. Read the final texture and
# transforms at the next process_frame, before another simulation step.
func _check_cut(stage: Node2D) -> void:
	var turn: int = stage.swing_turn
	var shared := 0
	if turn >= 0 and is_instance_valid(pending_knight) and is_instance_valid(pending_guard):
		var blade := pose(pending_knight, stage)
		var body := pose(pending_guard, stage)
		var basis: Transform2D = blade.inv.affine_inverse()
		for i in range(9, 32):
			var local := Vector2(58.5,43.5) + Vector2(30.5,11.8).rotated(deg_to_rad(float(turn))) * float(i)/31.0
			var world := basis * local
			if opaque(blade, world) and opaque(body, world): shared += 1
	verified_cuts += 1
	if shared == 0: missed_cuts += 1
	print("EDGE ", turn, " ", shared, " ", stage.battle.combat_elapsed)
	pending_knight = null
	pending_guard = null

func snapshot(b: Control) -> PackedByteArray:
	if roster_review and pending_knight != null: _check_cut(b._ritual_stage)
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
		if roster_review and attacker.visual_role == "knight" and victim.visual_role == "royal_deserter_shield":
			pending_knight = attacker
			pending_guard = victim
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

var roster_review := false
var roster_counts := {}
var roster_cases := 0

func measure(b: Control) -> Array:
	var result := super.measure(b)
	if not roster_review: return result
	if result[1] > 0 and version_index == 1:
		var points := {}
		for unit: BattleUnit in b.units:
			if is_instance_valid(unit) and unit.alive:
				points[unit.visual_role] = b._ritual_stage.display_point(unit)
		print("CROSS ", b.combat_elapsed, " ", points)
	var data := {}
	for actor: BattleUnit in b.units:
		if is_instance_valid(actor) and actor.art_sprite.is_visible_in_tree() and actor.modulate.a > 0.05:
			data[actor] = pose(actor, b._ritual_stage)
	for actor: BattleUnit in data:
		if not actor.alive or not actor.name_label.is_visible_in_tree(): continue
		var tag: Rect2 = data[actor].tag
		if not Rect2(0, 0, 1280, 720).encloses(tag):
			_count_issue("edge:" + actor.visual_role)
		for other: BattleUnit in data:
			if other == actor: continue
			if other.alive and other.name_label.is_visible_in_tree() and slots[actor] < slots[other] and tag.intersects(data[other].tag):
				_count_issue("names:" + actor.visual_role + ":" + other.visual_role)
			if overlap(data[other], tag):
				_count_issue(("live:" if other.alive else "fallen:") + actor.visual_role + ":" + other.visual_role)
	return result

func _count_issue(key: String) -> void:
	roster_counts[key] = int(roster_counts.get(key, 0)) + 1

func finish_capture() -> void:
	if roster_review:
		print("LABELS ", version_index, " ", JSON.stringify(roster_counts))
		roster_counts.clear()

func _review_rosters() -> void:
	roster_review = true
	var key := "act2_sealed_granary"
	var parties := PARTIES.duplicate(true)
	parties.append_array([["ranger","knight"], ["mage","knight"], ["mage","ranger"],
		["knight","mage","ranger"], ["ranger","knight","mage"], ["mage","ranger","knight"]])
	group_counts[key] = [[0,0],[0,0],[0,0],[0,0],[0,0],[0,0]]
	for mode in ["standard","alternate","wounded"]:
		injured = mode == "wounded"
		trial_seed = 941 if mode == "alternate" else 283
		for party: Array in parties:
			if injured and not party.has("mage"): continue
			print("ROSTER ", mode, " ", JSON.stringify(party))
			await compare(key, party)
			roster_cases += 1
	assert(roster_cases == 41 and pairs == roster_cases)
	await root.get_node("SoundDirector").release_for_exit()
	slots.clear()
	history.clear()
	previous.clear()
	images.clear()
	for frame in 180: await process_frame
	OS.delay_msec(180)
	print("EDGE_TOTAL ", verified_cuts, " MISSED ", missed_cuts)
	print("ROSTER OK ", pairs, " pairs ", ticks, " ticks ", clipped)
	quit()

func run() -> void:
	for frame in 12: await process_frame
	root.size = size
	if "rosters" in args:
		await _review_rosters()
		return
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
