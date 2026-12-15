extends "res://scripts/dev/armory_manual_trial_smoke.gd"
## External replay driver for TWO stock checkouts. Requires a disposable Linux
## data directory. No stage injection, damage overrides or mock end states.
const PLANS := preload("res://scripts/battle/planning/battle_plan_presets.gd")
const CAMPAIGN := "res://scenes/battle/cursed_armory/battle.tscn"
const TRIAL := "res://scenes/dev/armory_falls.tscn"
const CARD := "cursed_armory"
const TAIL := 72
var k := false
var b: Control
var frames := 0
var events: Array = []
var clocks: Array = []
var masks := {}
var painted := 0
var covered := 0
var half_hidden := 0
var worst := 0.0
var worst_frame := -1

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not _check(OS.get_user_data_dir().begins_with("/tmp/misdeal-armory20-") and args.size() in [4,5], "isolated comparison directory and arguments"):
		return
	if not _check(args[0] in ["main","k"] and args[1] in ["solo","trio"] and args[2] in ["assault","focus"] and args[3] in ["0","1"], "version, party, plan and formation"):
		return
	k = args[0] == "k"
	var roles := ["knight"] if args[1] == "solo" else ["knight","ranger","mage"]
	var focus := args[2] == "focus"
	var lane := int(args[3])
	if args.size() == 5:
		captures = args[4]
	state = root.get_node("RunState")
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if hub == null:
		return
	session = hub.session
	var route := "combat19:armory_k" if k else "diversity412:armory_registered_3"
	var entry := {}
	for row: Dictionary in hub.get_entries():
		if row.id == route:
			entry = row.duplicate(true)
			break
	if not _check(not entry.is_empty(), "missing route " + route):
		return
	entry.variant = lane
	if not _check(session.launch_entry(entry, {"roles":roles,"upgrades":false,"gold":200,"seed":713,"recruitment":true}), "launch actual route"):
		return
	if not k:
		var table := await _wait_scene(TABLE)
		if table == null or not _check(session.armory_campaign_active() and state.cards_resolved == 2, "separate registered III profile"):
			return
		var card: Button
		for i in 3000:
			await _frame()
			if not table.can_open_table_modal():
				continue
			for button: Button in table.offer_buttons:
				if button.is_visible_in_tree() and not button.disabled and button.get_meta("card_id","") == CARD:
					card = button
					break
			if card != null:
				break
		if not _check(card != null and card.get_node("Art").texture == session.armory_profile.art, "registered card at the table"):
			return
		await _still("table")
		card.pressed.emit()
	b = await _wait_scene(TRIAL if k else CAMPAIGN)
	if b == null:
		return
	if k:
		if not _check(b.isolated_encounter_review and b.link_enabled and not state.has_active_card(), "isolated K"):
			return
	elif not _check(b.campaign_armory and not b.campaign_trial and not b.isolated_encounter_review and state.active_card_id == CARD and b.encounter.encounter_id == CARD, "live encounter"):
		return
	if not _check(b.original_art_ready and b.directional_ready and b.living_forge and b.enemy_formation_variant == lane and b.units.size() == roles.size()+3, "roster, lane and art"):
		return
	await _play(roles, focus, lane)

func _play(roles: Array, focus: bool, lane: int) -> void:
	var smith: BattleUnit
	var initial := []
	var start_hp := 0.0
	for unit: BattleUnit in b.units:
		if unit.visual_role == "bone_bailiff":
			smith = unit
		if unit.team == 0:
			start_hp += unit.hp
		initial.append([unit.team,unit.visual_role,unit.hp,unit.max_hp,unit.damage,unit.attack_interval,unit.attack_range,unit.move_speed,unit.position.x,unit.position.y])
	if not _check(smith != null and b.combat_plan_controller.editable(), "editable roster"):
		return
	var plan: Node = b.combat_plan_controller
	var assigned := "ranger" if roles.has("ranger") else "knight"
	if k and focus:
		if not _check(b.prepare_example(), "K shortcut"):
			return
	else:
		PLANS.apply(plan.plans,"assault")
		if focus:
			# Match K's shortcut with an ordinary two-step order in the live planner.
			var first := PLANS.step("assault","nearest","personal_kill",6)
			first.target = weakref(smith)
			plan.plans[assigned].orders.assign([first, PLANS.step("assault")])
		plan.ui.show_overview()
		plan.ui.preserve_deployment_view()
	var orders := {}
	for role: String in plan.plans:
		orders[role] = []
		for order: Dictionary in plan.plans[role].orders:
			var target: String = order.target.get_ref().visual_role if order.target else ""
			orders[role].append([order.tactic,order.priority,order.condition,order.limit,target])
	for i in 24:
		await _frame()
	await _still("prep")
	await _frame()
	for actor: BattleUnit in b.units:
		actor.diagnostic_attack.connect(_attack)
		actor.damage_received.connect(_damage)
		actor.diagnostic_audio_requested.connect(_sound)
	var start: Button = plan.ui.start_button
	if not _check(start.is_visible_in_tree() and not start.disabled, "start button"):
		return
	seed(713)
	start.pressed.emit()
	var h: Node2D = b.armory_hazard
	var warning_at := -1
	var break_at := -1
	var swing_at := -1
	var panel_at := -1
	var deaths := {}
	var tick := 0
	var intro := 0
	while not b.battle_finished and tick < 2400:
		await _step()
		tick += 1
		if warning_at < 0 and h.warnings > 0:
			warning_at = tick
		if break_at < 0 and k and h.interrupted:
			break_at = tick
		if swing_at < 0 and h.resolves > 0:
			swing_at = tick
		var row := [b.combat_elapsed,h.phase,h.resolves,h.remaining,h.damage_dealt]
		for actor: BattleUnit in b.units:
			var target: String = actor.target.visual_role if is_instance_valid(actor.target) else ""
			row.append([actor.position.x,actor.position.y,actor.hp,actor.attack_cooldown,actor.hit_stop_time,actor.damage_taken_multiplier,target])
			if not actor.alive and not deaths.has(actor.visual_role):
				deaths[actor.visual_role] = tick
		clocks.append(JSON.stringify(row).sha256_text())
		if b.combat_live and not b.battle_finished:
			_overlap(tick)
		elif not b.battle_finished:
			intro += 1
	if not _check(b.battle_finished and state.last_battle_won and not h.running, "finished normally"):
		return
	var end_hp := 0.0
	for unit: BattleUnit in b.units:
		if unit.team == 0:
			end_hp += unit.hp
	var duration: float = b.combat_elapsed
	var count := events.size()
	for i in TAIL+1:
		if panel_at < 0 and b.get_node("ResultOverlay").visible:
			panel_at = i
		if i < TAIL:
			await _step()
	if not _check(panel_at == (42 if k else 0) and b.continue_button.is_visible_in_tree() and b.combat_elapsed == duration and count == events.size(), "result and frozen clock at 60 Hz"):
		return
	await _still("result")
	if k:
		if not _check(not state.has_active_card() and state.cards_resolved == 0, "K has no progression"):
			return
	else:
		if not _check(session.armory_profile.save.read_slot(state).scene == REWARD, "real reward checkpoint"):
			return
	print("ARMORY_CLOCK ",JSON.stringify(clocks))
	print("ARMORY_EVENTS ",JSON.stringify(events))
	print("ARMORY_COMPARE ",JSON.stringify({"version":"k" if k else "main","party":roles,"formation":lane,
		"orders":orders,"start":initial,"intro":intro,"ticks":tick,"elapsed":duration,"lost":snappedf(start_hp-end_hp,0.001),
		"first_warning":warning_at,"interrupted":break_at,"first_sweep":swing_at,"sweeps":h.resolves,
		"sweep_damage":h.damage_dealt,"hits":h.hits,"deaths":deaths,"panel":panel_at,"tail":TAIL,
		"events":events.size(),"coverage":[covered,painted],"half_hidden":half_hidden,
		"peak":worst,"peak_tick":worst_frame,"frames":frames,"checks":checks,"failures":failures}))
	session.return_to_hub()
	if await _wait_scene(HUB) == null:
		return
	# Dummy audio finishes on wall time, independently of --fixed-fps.
	for i in 20:
		OS.delay_msec(10)
		await process_frame
	quit(0)

func _attack(actor: BattleUnit, target: BattleUnit) -> void:
	events.append([b.combat_elapsed,"attack",actor.visual_role,target.visual_role])

func _damage(actor: BattleUnit, loss: float) -> void:
	events.append([b.combat_elapsed,"damage",actor.visual_role,loss])

func _sound(actor: BattleUnit, cue: String) -> void:
	events.append([b.combat_elapsed,"sound",actor.visual_role,cue])

func _still(label: String) -> void:
	if captures.is_empty():
		return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image.get_size() == Vector2i(1280,720) and image.save_jpg(captures.path_join(label+".jpg"),0.96) == OK, "capture " + label)

func _step() -> void:
	if not captures.is_empty():
		await _still("%04d" % frames)
		frames += 1
	await _frame()

# Same two-pixel opaque costume survey as Armory 1.9. Reproduce it here
# because the campaign checkout predates the choreography audit.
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
		var za := int(b.display_point(a).y) if k else a.z_index
		var zb := int(b.display_point(other).y) if k else other.z_index
		return za > zb if za != zb else a.get_index() > other.get_index())
	var seen := {}
	for u in ordered:
		var sprite := u.art_sprite
		var foot: Vector2 = b.display_point(u) if k else u.position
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
