extends SceneTree
## Replay F6 routes or load a prepared battle without the hub session. Never touch a player profile.
const ROUTES := {"swing":"combat25:bone_ritual", "cast":"combat24:bone_ritual", "campaign":"card:bone_ritual", "main":"card:bone_ritual", "live":"combat22:bone_ritual", "impact":"combat23:bone_ritual"}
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
var masks := {}
var painted := 0
var covered := 0
var half_hidden := 0
var worst := 0.0
var worst_frame := -1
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
	if not OS.get_user_data_dir().begins_with("/tmp/misdeal-ritual-") or args.size() not in [3,4] or not ROUTES.has(args[0]) or not TEAMS.has(args[1]) or args[2] not in ["assault","hunt","defense","staged"]:
		_fail("disposable Linux profile and fixture required")
		return
	if args.size() == 4:
		captures = args[3]
	var state := root.get_node("RunState")
	var roster: Array = TEAMS[args[1]]
	var session: Node
	if args[0] == "campaign":
		state.reset_run()
		state.choose_protagonist(roster[0])
		for role in roster.slice(1):
			state.recruit_companion(role, "Ritual replay")
		state.gold = 200
		state.active_card_id = "bone_ritual"
		state.select_encounter(state.get_card("bone_ritual").target_path)
		change_scene_to_file(BATTLE)
	else:
		change_scene_to_file(HUB)
		var hub := await _wait_scene(HUB)
		if hub == null: return
		session = hub.session
		var entry := {}
		for row: Dictionary in hub.get_entries():
			if row.id == ROUTES[args[0]]:
				entry = row
				break
		if entry.is_empty() or not session.launch_entry(entry,{"roles":roster,"seed":713,"recruitment":true,"gold":200,"upgrades":false}):
			_fail("missing F6 route")
			return
	var pet := int(args[1]=="pack")
	if pet: state.set_event_outcome("jack","recruited")
	b = await _wait_scene(BATTLE)
	if b == null: return
	stage = b.units_layer.get_node_or_null("RitualStage")
	projected = stage != null
	if (args[0]!="main") != projected or (projected and stage.impact_enabled != (args[0] in ["campaign","impact","cast","swing"])) or b.encounter.encounter_id!="bone_ritual" or b.units.size()!=5+roster.size()+pet:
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
		if b.combat_live and not b.battle_finished:
			_overlap(tick)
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
		"loss":snappedf(hp,0.001),"won":state.last_battle_won,"events":count,"covered":covered,"total":painted,"half":half_hidden,"peak":worst,"at":worst_frame}))
	if args[0] == "campaign":
		change_scene_to_file(HUB)
	else:
		session.return_to_hub()
	if await _wait_scene(HUB)==null: return
	for i in 20:
		OS.delay_msec(10)
		await process_frame
	quit(0)

func _step() -> void:
	if not captures.is_empty():
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		if img.save_jpg(captures.path_join("%04d.jpg"%frames),0.97) != OK: _fail("write")
		frames += 1
	await _frame()

var frames := 0

func _attack(a: BattleUnit,v: BattleUnit) -> void:
	events.append([tick+1,"attack",ids[a],ids[v]])

func _damage(a: BattleUnit,v: BattleUnit,loss: float) -> void:
	events.append([tick+1,"damage",ids[a],ids[v],loss])

func _heal(a: BattleUnit,v: BattleUnit,gain: float) -> void:
	events.append([tick+1,"heal",ids[a],ids[v],gain])

func _sound(a: BattleUnit,cue: String) -> void:
	events.append([tick+1,"sound",ids[a],cue])

func _pixels(sprite: Sprite2D) -> PackedVector2Array:
	var frame := sprite.texture
	var key := Vector3i(frame.get_instance_id(),int(sprite.flip_h),roundi(sprite.scale.x*1000.0))
	if masks.has(key):
		return masks[key]
	var pixels := PackedVector2Array()
	# The headless renderer can return an ImageTexture's backing image.
	# Resizing an audit copy must not alter a later attack or its mask.
	var img := frame.get_image().duplicate() as Image
	if img.is_compressed():
		img.decompress()
	img.resize(roundi(img.get_width()*sprite.scale.x),roundi(img.get_height()*sprite.scale.y),Image.INTERPOLATE_NEAREST)
	if sprite.flip_h:
		img.flip_x()
	var middle := Vector2(img.get_size()) * 0.5
	# One sample per 2x2 block. Count opaque costume pixels, not atlas rectangles.
	for y in range(0,img.get_height(),2):
		for x in range(0,img.get_width(),2):
			if img.get_pixel(x,y).a >= 0.5:
				pixels.append(Vector2(x,y)-middle)
	masks[key] = pixels
	return pixels

func _overlap(tick: int) -> void:
	var ordered: Array[BattleUnit] = []
	for u: BattleUnit in b.units:
		if u.alive and u.art_sprite.is_visible_in_tree():
			ordered.append(u)
	ordered.sort_custom(func(a: BattleUnit,other: BattleUnit) -> bool:
		var za := int(stage.display_point(a).y) if projected else a.z_index
		var zb := int(stage.display_point(other).y) if projected else other.z_index
		return za > zb if za != zb else a.get_index() > other.get_index())
	var seen := {}
	for u in ordered:
		var sprite := u.art_sprite
		var foot: Vector2 = stage.display_point(u) if projected else u.position
		var center := foot + sprite.position + sprite.offset*sprite.scale
		var pixels := _pixels(sprite)
		var hidden := 0
		for p in pixels:
			var at := Vector2i((center+p)*0.5)
			if seen.has(at):
				hidden += 1
			seen[at] = true
		painted += pixels.size()
		covered += hidden
		var fraction := float(hidden)/maxi(1,pixels.size())
		if fraction >= 0.50:
			half_hidden += 1
		if fraction > worst:
			worst = fraction
			worst_frame = tick
