extends SceneTree
## Prepared campaign control or the same battle with the F6 staging enabled.
const ROSTERS := {"knight":["knight"], "mage":["mage"], "ranger":["ranger"],
	"trio":["knight","ranger","mage"], "pack":["ranger","knight","mage"], "pet":["ranger"]}
var battle: Control
var tick := 0
var events := []
var ids := {}
var prior := {}
var jumps := 0
var peak := 0.0
var contacts := 0
var arrivals: Array[float] = []
var interrupted := false
var previous_labels := {}
var collisions := 0
var turns := 0
var facing := {}
var prior_positions := {}
var prior_time := 0.0
var enemy_speed := 0.0
var enemy_draw_speed := 0.0

func _initialize() -> void:
	_run.call_deferred()

func _watch(node: Node) -> void:
	var u := node as BattleUnit
	if u == null: return
	ids[u] = ids.size()
	u.diagnostic_attack.connect(_strike)
	u.diagnostic_damage.connect(_damage)
	u.diagnostic_audio_requested.connect(_sound)
	if u.team == 1:
		arrivals.append(battle.combat_elapsed)
		print("ARRIVAL ", ids[u], " at ", battle.combat_elapsed)

func _strike(a: BattleUnit, b: BattleUnit) -> void:
	events.append(["attack", ids[a], ids[b]])

func _damage(a: BattleUnit, b: BattleUnit, amount: float) -> void:
	events.append(["damage", ids[a], ids[b], amount])
	if amount > 0:
		contacts += 1
		print("HIT ", tick, " ", ids[a], ">", ids[b], " ", amount, " left ", b.hp)

func _sound(a: BattleUnit, cue: String) -> void:
	events.append(["audio", ids[a], cue])

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 6 or not args[0].is_absolute_path() or not OS.get_user_data_dir().simplify_path().begins_with(args[0].path_join("profile").simplify_path()+"/") \
			or args[1] not in ["bone_crush", "bone_swarm"] or not ROSTERS.has(args[2]) or args[3] not in ["0","1"] \
			or args[4] not in ["assault","hunt"] or args[5] not in ["control","preview"]:
		push_error("Use an isolated profile and the review arguments in docs/qa/swarm_staging.md")
		quit(1)
		return
	var out := args[0]
	var card := args[1]
	var roster: Array = ROSTERS[args[2]]
	var layout := int(args[3])
	var preview := args[5] == "preview"
	var native := DisplayServer.get_name() != "headless"
	var trace := FileAccess.open(out.path_join("combat.jsonl"),FileAccess.WRITE)
	var motion := FileAccess.open(out.path_join("motion.jsonl"),FileAccess.WRITE)
	var state := root.get_node("RunState")
	var run_seed := int(OS.get_environment("SWARM_SEED")) if OS.has_environment("SWARM_SEED") else 713
	seed(run_seed)
	state.reset_run()
	state.choose_protagonist(roster[0])
	for role in roster.slice(1):
		state.recruit_companion(role, "QA")
	if args[2] in ["pack","pet"]:
		state.set_event_outcome("jack","recruited")
	if OS.get_environment("SWARM_HALF_HP") == "1":
		for role in roster:
			state.change_hero_hp(role, -0.5 * state.get_hero_max_hp(role))
	state.active_card_id = card
	state.select_encounter(state.get_card(card).target_path)
	state.combat_formation_by_card[card] = layout
	seed(run_seed)
	battle = (load("res://scenes/battle/battle.tscn") as PackedScene).instantiate()
	if preview:
		battle.set_meta("swarm_review", true)
	root.add_child(battle)
	await process_frame
	var movie := not Engine.get_write_movie_path().is_empty()
	if movie and not battle.combat_audio.enable_qa_recording_clock(60):
		quit(4)
		return
	var plan: Node = battle.combat_plan_controller
	plan.PRESETS.apply(plan.plans, args[4])
	for u: BattleUnit in battle.units:
		_watch(u)
	battle.units_layer.child_entered_tree.connect(_watch)
	for i in 25: await process_frame
	seed(run_seed)
	plan.start_planned_battle()
	var valid := false
	for i in 2600:
		await process_frame
		tick = i
		if native:
			await RenderingServer.frame_post_draw
		else:
			await create_timer(0.0, true, false, true).timeout
		var row := [i,battle.combat_elapsed,battle.combat_live,battle.battle_finished,events]
		for u: BattleUnit in battle.units:
			row.append([u.visual_role,u.position.x,u.position.y,u.hp,u.alive,u.attack_cooldown,u.hit_stop_time,ids.get(u.target,-1),u.support_cooldown])
		trace.store_line(JSON.stringify(row))
		events.clear()
		if battle.wave_intermission: interrupted = true
		if battle.combat_live and not battle.battle_finished:
			_sample(motion)
			if native and prior.size() > 0 and (i % 90 == 0 or i in [110,165,209,240,267]):
				print("FRAME ",i, " engine=",Engine.get_process_frames())
			if native and not movie and i < 620:
				var img := root.get_texture().get_image()
				if img.save_jpg(out.path_join("%04d.jpg"%i),0.96) != OK:
					quit(2)
					return
		if battle.battle_finished:
			valid = true
			break
	trace.close()
	motion.close()
	for i in 40: await process_frame
	var stage: Node = battle._ritual_stage
	var expected_size := roster.size() + int(args[2] in ["pack","pet"]) + (6 if preview else (5 if card=="bone_crush" else 4))
	valid = valid and contacts > 0 and (ids.size()==expected_size or (not state.last_battle_won and ids.size()<expected_size)) and battle.enemy_formation_variant==layout and battle.get_node("ResultOverlay").visible
	valid = valid and (is_instance_valid(stage) and stage.has_method("_stage_swarm")) == preview
	if preview:
		var size := 2 if card == "bone_crush" else 3
		valid = valid and not interrupted and arrivals.size() >= size
		for index in arrivals.size():
			var due := 3.0 * floorf(float(index) / size)
			valid = valid and absf(arrivals[index] - due) < 0.04
		if card == "bone_crush" and state.last_battle_won:
			valid = valid and battle.side_objective_failed == (battle.combat_elapsed > battle.BONE_CRUSH_TIME_LIMIT)
		var ordinary: float = preload("res://resources/units/bone_thrall.tres").move_speed
		# Allow subpixel rounding of the two sampled positions.
		valid = valid and enemy_speed > 0.0 and enemy_draw_speed > 0.0 and maxf(enemy_speed, enemy_draw_speed) <= ordinary + 0.05
	print("Enemy speed (arena px/s) simulation=", enemy_speed, " draw=", enemy_draw_speed)
	print("SWARM ",args," ticks=",tick+1," hits=",contacts," won=",state.last_battle_won," jumps=",jumps," peak=",peak," turns=",turns," overlaps=",collisions," valid=",valid)
	var voices: Array[AudioStreamPlayer] = []
	voices.assign(battle.find_children("*","AudioStreamPlayer",true,false))
	await root.get_node("SoundDirector").release_for_exit(voices)
	battle.queue_free()
	for i in 18: await process_frame
	quit(0 if valid else 3)

func _sample(log_file: FileAccess) -> void:
	var stage: Node = battle._ritual_stage
	var dt: float = battle.combat_elapsed - prior_time
	prior_time = battle.combat_elapsed
	var frame := [tick]
	var bars: Array[Rect2] = []
	for u: BattleUnit in battle.units:
		if not u.alive: continue
		var at: Vector2 = stage.display_point(u) if stage != null else u.position
		var shift := at - u.position
		var hp := u.health_bar.global_position + shift
		var block := Rect2(hp-Vector2(15,5),u.health_bar.size+Vector2(15,10))
		for rect in bars:
			if block.intersects(rect): collisions += 1
		bars.append(block)
		var label := u.name_label.global_position+shift
		if prior.has(u):
			if facing[u] != u.art_sprite.flip_h: turns += 1
			if u.team == 1 and dt > 0.0:
				enemy_speed = maxf(enemy_speed, u.position.distance_to(prior_positions[u]) / dt)
				enemy_draw_speed = maxf(enemy_draw_speed, at.distance_to(prior[u]) / dt)
			peak = maxf(peak,at.distance_to(prior[u]))
			if hp.distance_to(previous_labels[u]) > 20.0: jumps += 1
		facing[u] = u.art_sprite.flip_h
		prior_positions[u] = u.position
		prior[u] = at
		previous_labels[u] = hp
		frame.append([ids[u],at.x,at.y,hp.x,hp.y,label.x,label.y,u.name_label.visible,u.frame_state,u.art_sprite.flip_h])
	log_file.store_line(JSON.stringify(frame))
