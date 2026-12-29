extends SceneTree
## Offline A/B only. Use a fresh user data directory for each Movie Maker run.
const BACKDROP := preload("res://scripts/battle/authored_backdrop.gd")
## Default Grave Crossfire. Use --gallows or --bell for the other paired captures.
## --alternate uses formation two.
const START_FRAME := 105
var trace: FileAccess
var hits := 0
var first_heal := -1
var live_frame := -1
var end_frame := -1


func _initialize() -> void:
	call_deferred("_run")


func _damage(attacker: BattleUnit, target: BattleUnit, value: float) -> void:
	hits += 1
	trace.store_line(JSON.stringify([Engine.get_process_frames(), "damage", attacker.visual_role, target.visual_role, value]))


func _heal(healer: BattleUnit, target: BattleUnit, value: float) -> void:
	var frame := Engine.get_process_frames()
	if first_heal < 0:
		first_heal = frame
	print("HEAL ", frame, " ", target.visual_role, " +", value)
	trace.store_line(JSON.stringify([frame, "heal", healer.visual_role, target.visual_role, value]))


func _previous_plate(view: TextureRect, arena: String) -> void:
	view.set_arena_id(arena)
	if arena == "graveyard":
		view.texture = view._get_runtime_texture(arena, "res://assets/pixel/battle/arenas/qa_art_correction_84/grave_bell_b.webp")
		view.living_profile_id = ""
		view._configure_living_arena()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2 or not args[0].is_absolute_path() or not args[1] in ["A","B"]:
		push_error("Provide an absolute output directory and A or B.")
		quit(1)
		return
	var dst := args[0]
	if not OS.get_user_data_dir().simplify_path().begins_with(dst.path_join("profile/").simplify_path().trim_suffix("/") + "/"):
		push_error("Use a fresh XDG_DATA_HOME under the output directory (profile/).")
		quit(1)
		return
	var original := args[1] == "A"
	var small := args.has("--small")
	var gallows := args.has("--gallows")
	var encounter_id := "gallows_volley" if gallows else "grave_crossfire"
	var arena_id := "gallows" if gallows else encounter_id
	var bell := args.has("--bell")
	if bell:
		encounter_id = "grave_bell"
		arena_id = "graveyard"
	var formation := 1 if args.has("--alternate") else 0
	var size := Vector2i(960,540) if small else Vector2i(1280,720)
	root.size = size
	DirAccess.make_dir_recursive_absolute(dst)
	trace = FileAccess.open(dst.path_join("fight.jsonl"), FileAccess.WRITE)
	var view := BACKDROP.new()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.size = Vector2(1280,720)
	root.add_child(view)
	if original:
		_previous_plate(view, arena_id)
	else:
		view.set_arena_id(arena_id, encounter_id)
	var art := view.texture
	if bell:
		assert(view.living_profile_id.is_empty() and view.material == null)
	else:
		assert(view.living_profile_id == arena_id and view.material != null)
		assert(view.material.get_shader_parameter("source_plate") == art)
	view.set_living_enabled(false)
	assert(view.texture == art and view.material == null)
	view.set_living_enabled(true)
	view.set_living_paused(true)
	view.advance_living(1.0)
	assert(view.living_elapsed == 0.0)
	view.set_living_paused(false)
	print("PLATE ", view.runtime_textures.find_key(art))
	for frame in range(156 if not small else 4):
		await RenderingServer.frame_post_draw
		if frame == 2:
			assert(root.get_texture().get_image().get_size() == size)
			root.get_texture().get_image().save_png(dst.path_join("plate.png"))
	view.queue_free()
	await process_frame
	seed(713)
	var state := root.get_node("RunState")
	state.reset_run()
	state.choose_protagonist("ranger")
	state.recruit_companion("knight", "Arena review")
	state.recruit_companion("mage", "Arena review")
	state.set_event_outcome("jack", "recruited")
	state.active_card_id = encounter_id
	state.select_encounter("res://resources/encounters/%s.tres" % encounter_id)
	state.combat_formation_by_card[encounter_id] = formation
	seed(713)
	var b := (load("res://scenes/battle/battle.tscn") as PackedScene).instantiate() as Control
	root.add_child(b)
	if original:
		_previous_plate(b.battle_backdrop, arena_id)
	assert(b.encounter.encounter_id == encounter_id and b.units.size() == 7)
	assert(b.enemy_formation_variant == formation)
	print("ENCOUNTER ", encounter_id, " formation ", b.enemy_formation_variant)
	assert(b.battle_backdrop.living_profile_id == ("" if bell else arena_id))
	assert(b.battle_backdrop.texture.get_image().get_data() == art.get_image().get_data())
	for u: BattleUnit in b.units:
		u.diagnostic_damage.connect(_damage)
		if bell:
			u.diagnostic_heal.connect(_heal)
	await process_frame
	if not Engine.get_write_movie_path().is_empty() and not b.combat_audio.enable_qa_recording_clock(60):
		push_error("The mixer requires a fixed 60 Hz recording.")
		quit(1)
		return
	for f in range(1800):
		await process_frame
		if f == START_FRAME:
			b.combat_plan_controller.start_planned_battle()
		await RenderingServer.frame_post_draw
		if b.combat_live and live_frame < 0:
			live_frame = f
			print("LIVE ", f, " engine ", Engine.get_process_frames())
		if b.battle_finished and end_frame < 0:
			end_frame = f
			print("END ", f, " engine ", Engine.get_process_frames())
		var row := [f, b.combat_live, b.battle_finished]
		for u: BattleUnit in b.units:
			row.append([u.visual_role, u.global_position.x, u.global_position.y, u.hp, u.alive, u.frame_state])
		trace.store_line(JSON.stringify(row))
		if (first_heal >= 0 and Engine.get_process_frames() - first_heal in [0, 12, 25, 40, 58, 80, 120]) or f in [20, 100, 160] or (live_frame >= 0 and f-live_frame in [5, 45, 82, 112, 155, 210, 270, 360]):
			root.get_texture().get_image().save_png(dst.path_join("frame_%04d.png" % f))
			print("SAMPLE ", f, " engine ", Engine.get_process_frames())
		if end_frame >= 0 and f >= end_frame + 38:
			break
	trace.close()
	print("RESULT ", state.last_battle_won, " hits ", hits)
	b.queue_free()
	for k in range(8):
		await process_frame
	quit(0 if hits > 0 and end_frame >= 0 and live_frame >= 0 else 1)
