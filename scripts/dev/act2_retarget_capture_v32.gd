extends "res://scripts/dev/act2_retarget_review_v32.gd"

# Render through the killing blow, including frames after battle_finished.
var current: Control
var frame_number := 0
var recording := false

func configure_trial(b: Control, version: String) -> void:
	super.configure_trial(b, version)
	current = b
	frame_number = 0
	recording = false

func snapshot(b: Control) -> PackedByteArray:
	if "MKR" in args or "MKRw" in args or "MK" in args or "RKM" in args or "RK" in args or b.combat_elapsed >= 3.70: recording = true
	var first_wound := injured and not initialized
	var state := super.snapshot(b)
	if first_wound:
		for actor: BattleUnit in b.units:
			if actor.team == 0 and actor.visual_role == "mage":
				actor.health_bar.set("value", actor.hp)
	return state

var blade_frame := -100
var blade_actor: BattleUnit
var blade_victim: BattleUnit

func strike(attacker: BattleUnit, victim: BattleUnit, amount: float, stage: Node2D) -> void:
	super.strike(attacker, victim, amount, stage)
	if attacker.visual_role == "royal_deserter_shield":
		if "MKR" in args or "MKRw" in args:
			for actor: BattleUnit in current.units:
				if is_instance_valid(actor) and actor.visual_role == "mage":
					print("MAGE_HP ", actor.hp, " HUD ", actor.health_bar.get("value"))
					assert(actor.hp == 1 if injured else actor.hp > 1)
		print("COUNTER ", version_index, " ", frame_number, " ", victim.visual_role, " ", stage.display_point(attacker), " ", stage.display_point(victim))
	if attacker.visual_role == "knight":
		if victim.visual_role == "royal_deserter_shield":
			blade_frame = frame_number
			blade_actor = attacker
			blade_victim = victim
		print("BLOW ", version_index, " ", frame_number, " ", current.combat_elapsed, " ", stage.display_point(attacker), " ", stage.display_point(victim))

func save_frame() -> void:
	if not recording or not is_instance_valid(current): return
	if version_index == 1 and current.battle_finished and not current.get_node("ResultOverlay").visible:
		for actor: BattleUnit in current.units:
			if is_instance_valid(actor):
				assert(not actor.name_label.is_visible_in_tree() and not actor.health_bar.is_visible_in_tree())
	if version_index == 1 and frame_number == blade_frame and is_instance_valid(blade_actor) and is_instance_valid(blade_victim):
		var stage: Node2D = current._ritual_stage
		var turn: int = stage.swing_turn
		var sword := pose(blade_actor, stage)
		var victim_pose := pose(blade_victim, stage)
		var basis: Transform2D = sword.inv.affine_inverse()
		var samples := 0
		for i in range(9, 32):
			var point := basis * (Vector2(58.5,43.5) + Vector2(30.5,11.8).rotated(deg_to_rad(float(maxi(0,turn)))) * float(i)/31.0)
			if opaque(sword, point) and opaque(victim_pose, point): samples += 1
		print("BLADE ", frame_number, " turn ", turn, " shared ", samples)
	var image := root.get_texture().get_image()
	assert(image.get_size() == size)
	image.convert(Image.FORMAT_RGB8)
	var output := FileAccess.open(args[0].path_join("%d.rgb" % version_index), FileAccess.READ_WRITE)
	assert(output != null)
	output.seek_end()
	output.store_buffer(image.get_data())
	output.close()
	frame_number += 1

func finish_capture() -> void:
	for i in 36:
		await process_frame
		var shown: bool = current.get_node("ResultOverlay").visible
		if i == 0 or i == 14 or i == 35:
			print("RESULT ", version_index, " ", i, " ", shown)
			assert(shown == (version_index == 0 or i == 35))
	recording = false
	print("FRAMES ", version_index, " ", frame_number)

func run() -> void:
	if "960" in args: size = Vector2i(960, 540)
	print("VIEWPORT ", size)
	if "canvas" in args or "MKR" in args or "MKRw" in args or "MK" in args or "RKM" in args or "RK" in args:
		await run_direct_pair()
		return
	for frame in 12: await process_frame
	root.size = size
	var picker := load("res://scenes/dev/act2_retarget_v32.tscn").instantiate() as Control
	root.add_child(picker)
	await process_frame
	assert(picker._safe() and picker.wounded_index == 3)
	picker.party.select(picker.wounded_index + 2)
	picker._launch_from_menu("act2_sealed_granary")
	for side in 2:
		version_index = side
		frame_number = 0
		var covered := 0
		var checked := 0
		var changed_target := false
		var seen_mage := false
		var finished := 0
		var complete := false
		for step in 1500:
			await RenderingServer.frame_post_draw
			var trial: Control = picker.battle
			if not is_instance_valid(trial): continue
			if trial.get_script() != load("res://scripts/dev/act2_recovery_v31.gd" if side == 0 else "res://scripts/dev/act2_retarget_v32.gd"): continue
			current = trial
			var t: float = trial.combat_elapsed
			if t <= 0.0: continue
			for actor: BattleUnit in trial.units:
				if not is_instance_valid(actor) or actor.visual_role != "royal_deserter_shield": continue
				if not is_instance_valid(actor.target): continue
				if actor.target.visual_role == "mage": seen_mage = true
				if seen_mage and not changed_target and actor.target.visual_role == "ranger":
					changed_target = true
					print("TURN ", side, " ", t, " frame ", frame_number)
			if t >= 2.65 and t <= 4.2:
				var mage: BattleUnit
				var shield: BattleUnit
				for unit: BattleUnit in trial.units:
					if not is_instance_valid(unit): continue
					if unit.visual_role == "mage": mage = unit
					if unit.visual_role == "royal_deserter_shield": shield = unit
				if is_instance_valid(mage) and is_instance_valid(shield) and not mage.alive and mage.art_sprite.is_visible_in_tree() and shield.name_label.is_visible_in_tree():
					var fallen := pose(mage, trial._ritual_stage)
					var caption: Rect2 = pose(shield, trial._ritual_stage).tag
					var obscured := overlap(fallen, caption)
					checked += 1
					covered += int(obscured)
					print("CAPTION ", side, " ", frame_number, " ", caption.position, " ", mage.modulate.a, " ", int(obscured))
			if t >= 2.75 and t <= 5.55:
				for hero: BattleUnit in trial.units:
					if not is_instance_valid(hero) or hero.visual_role != "ranger": continue
					var stage: Node2D = trial._ritual_stage
					var label_pos: Vector2 = hero.name_label.global_position + stage._delta_at(hero)
					var pose_id := -1
					if side == 1: pose_id = int(stage.boot_pose.get(hero, -1))
					print("FOOT ", side, " ", frame_number, " ", hero.frame_state, " ", pose_id, " ", label_pos, " ", stage.display_point(hero))
			if trial.battle_finished:
				finished += 1
				if finished in [1, 15, 36]:
					var visible: bool = trial.get_node("ResultOverlay").visible
					print("RESULT ", side, " ", finished, " ", visible)
					assert(visible == (side == 0 or finished == 36))
			recording = t >= 1.7 or finished > 0
			save_frame()
			if finished == 36:
				print("GRANARY ", side, " frames ", frame_number, " end ", t)
				complete = true
				break
		print("FALL ", side, " ", covered, " of ", checked)
		if not complete or not changed_target or checked < 10 or (side == 1 and covered > 0):
			push_error("Granary replay incomplete or shield did not redirect")
			quit(1)
			return
	print("PAIR ", picker.error_label.text)
	assert(picker.error_label.text.contains("Совпали"))
	picker._return_to_menu()
	picker.queue_free()
	current = null
	await root.get_node("SoundDirector").release_for_exit()
	for frame in 180: await process_frame
	OS.delay_msec(180)
	print("CAPTURE OK granary")
	quit()

func run_direct_pair() -> void:
	for frame in 12: await process_frame
	assert(DisplayServer.get_name() != "headless")
	root.size = size
	injured = "canvas" in args or "MKRw" in args
	var key := "act2_sack_under_canvas" if "canvas" in args else "act2_sealed_granary"
	var party: Array = PARTIES[0]
	if "MKR" in args or "MKRw" in args: party = ["mage", "knight", "ranger"]
	if "RK" in args: party = ["ranger", "knight"]
	if "MK" in args: party = ["mage", "knight"]
	if "RKM" in args: party = ["ranger", "knight", "mage"]
	print("PARTY ", party, " wounded ", injured)
	group_counts[key] = [[0,0],[0,0],[0,0],[0,0],[0,0],[0,0]]
	RenderingServer.frame_post_draw.connect(save_frame)
	await compare(key, party)
	RenderingServer.frame_post_draw.disconnect(save_frame)
	current = null
	history.clear()
	previous.clear()
	slots.clear()
	images.clear()
	await root.get_node("SoundDirector").release_for_exit()
	# Let delayed death sounds and scene timers expire before shutting down.
	for i in 180: await process_frame
	OS.delay_msec(180)
	print("CAPTURE OK ", ticks)
	quit()
