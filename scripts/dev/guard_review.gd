extends SceneTree
## Native A/B recorder. Run unchanged against base and candidate in separate worktrees.
const BACKDROP := preload("res://scripts/battle/authored_backdrop.gd")
const CARD := "crypt_guard"
var dst: String
var trace: FileAccess
var frame := 0
var last_attack := -1000
var last_event := -1000

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not args[0].is_absolute_path():
		quit(1)
		return
	dst = args[0]
	if not OS.get_user_data_dir().simplify_path().begins_with(dst.path_join("profile").simplify_path()+"/"):
		quit(1)
		return
	root.size = Vector2i(1280,720)
	trace = FileAccess.open(dst.path_join("fight.jsonl"),FileAccess.WRITE)
	var plate := BACKDROP.new()
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.size = Vector2(1280,720)
	root.add_child(plate)
	plate.set_arena_id("crypt",CARD)
	for i in range(410):
		if i == 96:
			plate.cue_living_reaction(&"start")
		if i in [115,268] and plate.has_method("on_guard_impact"):
			plate.call("on_guard_impact",null,null)
		await RenderingServer.frame_post_draw
		if i in [12,86,108,116,119,125,135,144,159,177,206,232,264,280,304,360,390]:
			root.get_texture().get_image().save_png(dst.path_join("hall_%d.png"%i))
	plate.set_living_paused(true)
	for i in range(8):
		await RenderingServer.frame_post_draw
		if i in [1,7]:
			root.get_texture().get_image().save_png(dst.path_join("pause_%d.png"%i))
	plate.set_living_enabled(false)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dst.path_join("static.png"))
	plate.queue_free()
	for i in range(5):
		await process_frame
	if not await _fight(0) or not await _fight(1):
		push_error("GUARD incomplete fight")
		quit(3)
		return
	trace.close()
	print("GUARD_PASS")
	quit()

func _fight(party: int) -> bool:
	seed(713)
	var state := root.get_node("RunState")
	state.reset_run()
	state.choose_protagonist("ranger")
	if party == 1:
		state.recruit_companion("knight", "Guard visibility")
		state.recruit_companion("mage", "Guard visibility")
		state.active_card_id = "jack"
		state.gold = maxi(state.gold, state.JACK_RESCUE_PRICE)
		if not state.resolve_jack_event("recruited") or not state.has_jack_companion():
			return false
	state.active_card_id = CARD
	state.select_encounter("res://resources/encounters/crypt_guard.tres")
	state.combat_formation_by_card[CARD] = 0
	seed(713)
	var b := (load("res://scenes/battle/battle.tscn") as PackedScene).instantiate() as Control
	root.add_child(b)
	await process_frame
	if not b.combat_audio.enable_qa_recording_clock(60):
		return false
	var plan: Node = b.combat_plan_controller
	plan.PRESETS.apply(plan.plans,"assault")
	for u: BattleUnit in b.units:
		if u.team == 1 and u.visual_role == "crypt_guard":
			u.diagnostic_attack.connect(_log_attack)
	if b.units.size() != (7 if party == 1 else 4):
		return false
	var last := []
	last_event = -1000
	for f in range(4200):
		await process_frame
		frame = Engine.get_process_frames()
		if f == 144:
			print("GUARD start ",party," ",frame)
			plan.start_planned_battle()
		await RenderingServer.frame_post_draw
		var row := [party,frame,b.combat_live,b.battle_finished]
		for u: BattleUnit in b.units:
			var target := u.target.visual_role if is_instance_valid(u.target) else ""
			row.append([u.visual_role,u.position.x,u.position.y,u.hp,u.alive,u.frame_state,target])
		var counts := [int(b.battle_wave_index),bool(b.wave_intermission),bool(b.combat_live)]
		if counts != last:
			last_event = frame
			last = counts
			print("GUARD phase ",party," ",frame," ",counts)
		row.append([b._jack_occlusion.ratio,b._jack_occlusion.active,counts])
		trace.store_line(JSON.stringify(row))
		if f in [35,120] or frame-last_attack in [2,12,31,55] or frame-last_event in [0,24,64,96,142,175,202,240,300,420,540,660,780]:
			print("GUARD sample ",party," ",frame," ")
			root.get_texture().get_image().save_png(dst.path_join("fight_%d_%d.png"%[party,frame]))
		if b.battle_finished: break
	print("GUARD end ",party," ",frame," won ",state.last_battle_won)
	var ok: bool = b.enemy_formation_variant == 0 and b.battle_finished and b.battle_wave_index == 1 and state.has_jack_companion() == (party == 1)
	b.queue_free()
	for i in range(8):
		await process_frame
	return ok


func _log_attack(_unit: BattleUnit, _target: BattleUnit) -> void:
	last_attack = Engine.get_process_frames()
	print("GUARD attack ",last_attack)
