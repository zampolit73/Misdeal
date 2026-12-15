extends SceneTree
## Guard 3.6. Isolated card with normal campaign presentation. No player's profile.
const CARDS := ["crypt_guard", "ossuary_gate", "bone_ritual", "cursed_armory", "firing_square", "iron_wall", "death_wager"]
const HUB := "res://scenes/dev/qa_hub.tscn"
const BATTLE := "res://scenes/battle/battle.tscn"
const PLANS := preload("res://scripts/battle/planning/battle_plan_presets.gd")
const TEAMS := {
	"knight": ["knight"], "mage": ["mage"], "ranger": ["ranger"],
	"duo": ["knight", "mage"], "scouts": ["ranger", "mage"], "line": ["knight", "ranger"],
	"trio": ["knight", "ranger", "mage"], "pack": ["ranger", "knight", "mage"]
}
var b: Control
var stage: Node
var projected := false
var captures := ""
var tick := 0
var events := []
var card := OS.get_environment("CARD")
var traces := []
var samples := []
var ids := {}

func _initialize() -> void:
	call_deferred("_run")

func _frame() -> void:
	await process_frame
	if DisplayServer.get_name() == "headless":
		RenderingServer.frame_post_draw.emit()
		if root.get_node("SceneTransition")._busy:
			OS.delay_msec(1)

func _wait_scene(path: String) -> Node:
	for i in 5000:
		await _frame()
		if is_instance_valid(current_scene) and current_scene.scene_file_path == path and not root.get_node("SceneTransition")._busy:
			return current_scene
	_fail("scene timeout "+path)
	return null

func _fail(message: String) -> void:
	push_error("RITUAL_FAIL "+message)
	quit(1)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not OS.get_user_data_dir().begins_with("/tmp/misdeal-ritual-") or args.size() not in [3,4] or args[0] != "campaign" or card not in CARDS or not TEAMS.has(args[1]) or args[2] not in ["assault","hunt","defense","staged"]:
		_fail("disposable Linux profile and fixture required")
		return
	if args.size() == 4:
		captures = args[3]
	var state := root.get_node("RunState")
	var roster: Array = TEAMS[args[1]]
	seed(713)
	state.reset_run()
	state.choose_protagonist(roster[0])
	for role in roster.slice(1):
		state.recruit_companion(role, "Guard replay")
	state.gold = 200
	state.active_card_id = card
	state.select_encounter(state.get_card(card).target_path)
	change_scene_to_file(BATTLE)
	var pet := int(args[1]=="pack")
	if pet: state.set_event_outcome("jack","recruited")
	b = await _wait_scene(BATTLE)
	if b == null: return
	stage = b.units_layer.get_node_or_null("RitualStage")
	projected = stage != null
	if b.encounter.encounter_id != card or projected != (b.encounter.encounter_id in ["bone_ritual", "bone_swarm", "ossuary_gate"]):
		_fail("scene or roster mismatch")
		return
	var plan: Node = b.combat_plan_controller
	PLANS.apply(plan.plans,args[2])
	plan.ui.show_overview()
	plan.ui.preserve_deployment_view()
	for i in 24: await _frame()
	var hp := 0.0
	var initial := []
	for u: BattleUnit in b.units:
		ids[u] = u.visual_role+"_"+str(ids.size())
		initial.append([ids[u],u.hp,u.damage,u.position.x,u.position.y])
		if u.team == 0: hp += u.hp
		u.diagnostic_attack.connect(_attack)
		u.diagnostic_damage.connect(_damage)
		u.diagnostic_heal.connect(_heal)
		u.diagnostic_audio_requested.connect(_sound)
	var start: Button = plan.ui.start_button
	if not start.is_visible_in_tree() or start.disabled:
		_fail("no start button")
		return
	seed(713)
	start.pressed.emit()
	var intro := 0
	while not b.battle_finished and tick < 7500:
		if b.wave_intermission:
			b.fight_button.pressed.emit()
			for u: BattleUnit in b.units:
				if ids.has(u): continue
				ids[u] = u.visual_role+"_"+str(ids.size())
				u.diagnostic_attack.connect(_attack)
				u.diagnostic_damage.connect(_damage)
				u.diagnostic_heal.connect(_heal)
				u.diagnostic_audio_requested.connect(_sound)
		await _step()
		tick += 1
		var row := [b.combat_elapsed]
		var positions := []
		for u: BattleUnit in b.units:
			row.append([ids[u],u.position.x,u.position.y,u.hp,u.attack_cooldown,u.hit_stop_time,u.support_cooldown,ids.get(u.target,"")])
			var pt: Vector2 = stage.display_point(u) if projected else u.position
			positions.append([roundi(pt.x),roundi(pt.y),int(u.alive)])
		traces.append(JSON.stringify(row).sha256_text())
		samples.append(positions)
		if b.combat_live or b.battle_finished:
			for u: BattleUnit in b.units:
				if u.visual_role == "crypt_guard" and is_instance_valid(u.art_sprite):
					_sample(u)
		elif not b.battle_finished: intro += 1
	if not b.battle_finished:
		_fail("timeout")
		return
	var stamp: float = b.combat_elapsed
	var count := events.size()
	for u: BattleUnit in b.units:
		if u.team == 0: hp -= u.hp
	for i in 30: await _step()
	if b.combat_elapsed!=stamp or events.size()!=count or not b.get_node("ResultOverlay").visible:
		_fail("result did not settle")
		return
	print("RITUAL_CLOCK ",JSON.stringify(traces))
	print("RITUAL_EVENTS ",JSON.stringify(events))
	print("RITUAL_VIEW ",JSON.stringify(samples))
	print("RITUAL_REPORT ",JSON.stringify({"build":args[0],"team":args[1],"plan":args[2],"start":initial,"ticks":tick,"intro":intro,
		"loss":snappedf(hp,0.001),"won":state.last_battle_won,"events":count}))
	change_scene_to_file(HUB)
	if await _wait_scene(HUB)==null: return
	for i in 20:
		OS.delay_msec(10)
		await process_frame
	quit(0)

func _sample(u: BattleUnit) -> void:
	var anim := ""
	var cel := -1
	for label in u.sprite_frames.get_animation_names():
		for index in u.sprite_frames.get_frame_count(label):
			if u.art_sprite.texture == u.sprite_frames.get_frame_texture(label,index):
				cel = index
				anim = label
				break
		if cel >= 0: break
	var tx: Transform2D = u.art_sprite.global_transform
	if projected:
		tx.origin += stage.display_point(u) - u.position
	var gap := u.global_position.distance_to(u.target.global_position) - u.attack_range - u.target.body_radius if is_instance_valid(u.target) else 9999.0
	var a := {"uid":ids[u],"tick":tick,"engine_frame":Engine.get_process_frames(),"anim":u.frame_state,
		"displayed_anim":anim,"displayed_cel":cel,"alive":u.alive,"flip_x":u.art_sprite.flip_h,
		"art_global":[tx.x.x,tx.x.y,tx.y.x,tx.y.y,tx.origin.x,tx.origin.y],"offset":[u.art_sprite.offset.x,u.art_sprite.offset.y],
		"moving":u.visual_moving,"flash":u.hit_flash_time,"stop":u.hit_stop_time,"kick":[u.hit_kick_offset.x,u.hit_kick_offset.y],
		"gap":gap,"target":ids.get(u.target,""),"cooldown":u.attack_cooldown,"attacking":u.attack_animating}
	print("POSE ",JSON.stringify(a))
	if anim == "attack" and u.alive: print("BODY ",ids[u]," ",tick," ",cel)

func _step() -> void:
	if not captures.is_empty():
		await RenderingServer.frame_post_draw
		var moments := [484,733] if card == "crypt_guard" else [520,1125]
		for moment: int in moments:
			if tick + 1 >= moment - 24 and tick + 1 <= moment + 15:
				var img := root.get_texture().get_image()
				if img.save_png(captures.path_join("still_%04d.png"%(tick+1))) != OK: _fail("write")
				print("SCREEN ",tick+1," ",Engine.get_process_frames()," ",img.get_size())
	await _frame()

func _attack(a: BattleUnit,v: BattleUnit) -> void:
	events.append([tick+1,"attack",ids[a],ids[v]])

func _damage(a: BattleUnit,v: BattleUnit,loss: float) -> void:
	events.append([tick+1,"damage",ids[a],ids[v],loss])

func _heal(a: BattleUnit,v: BattleUnit,gain: float) -> void:
	events.append([tick+1,"heal",ids[a],ids[v],gain])

func _sound(a: BattleUnit,cue: String) -> void:
	events.append([tick+1,"sound",ids[a],cue])
