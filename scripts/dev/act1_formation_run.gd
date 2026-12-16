extends "res://scripts/dev/ritual_replay.gd"
# One fresh profile per card and plan. Keep all timing and HP authoritative.
var incoming := 0.0
var first_hit := -1.0
var first_target := ""
var party_hits := 0
var enemy_hits := 0
var seen := {}
var actors := 0
var peak_obscured := 0
var longest := 0
var current := 0
var samples_live := 0
var affected := 0

func _frame() -> void:
	await process_frame
	RenderingServer.frame_post_draw.emit()
	if root.get_node("SceneTransition")._busy: OS.delay_msec(1)

func _attach() -> void:
	for u: BattleUnit in b.units:
		if not is_instance_valid(u) or seen.has(u.get_instance_id()): continue
		seen[u.get_instance_id()] = true
		u.diagnostic_damage.connect(_observe_damage)

func _observe_damage(a: BattleUnit, v: BattleUnit, loss: float) -> void:
	print("LOSS ", JSON.stringify([tick+1,ids[a],ids[v],loss,v.hp,a.frame_state,v.frame_state]))
	if loss <= 0.0: return
	if first_hit < 0.0: first_hit = b.combat_elapsed
	if a.team == 0:
		if first_target.is_empty(): first_target = v.visual_role
		party_hits += 1
	else:
		enemy_hits += 1
		incoming += loss

func _shoot(tag: String) -> void:
	RenderingServer.force_draw(false)
	var img := root.get_texture().get_image()
	if img.save_jpg(OS.get_environment("PREFIX")+"-"+tag+".jpg",0.93) != OK: push_error("screen capture")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=2 or not OS.get_user_data_dir().begins_with("/tmp/misdeal-ritual-") or args[1] not in ["assault","hunt","staged"]:
		_fail("isolated profile and two args required")
		return
	var state := root.get_node("RunState")
	seed(int(OS.get_environment("REPLAY_SEED")))
	state.reset_run()
	var label := OS.get_environment("PARTY")
	var parties := {"hound_knight":["ranger","knight"],"hound_mage":["ranger","mage"],"hound_line":["knight","ranger"],"hound_scouts":["mage","ranger"],"hound_order":["ranger","mage","knight"],"hound_trio":["knight","ranger","mage"],"hound_last":["mage","knight","ranger"],"pet":["ranger"],"ritualist":["mage","ranger"],"veterans":["knight","ranger","mage"]}
	var roster: Array = parties[label] if parties.has(label) else TEAMS[label]
	state.choose_protagonist(roster[0])
	for hero in roster.slice(1): state.recruit_companion(hero, "Formation replay")
	var pet := int(label in ["pack","pet"] or label.begins_with("hound_"))
	if pet: state.set_event_outcome("jack","recruited")
	if label in ["ritualist","veterans"]:
		var caster := label == "ritualist"
		var upgrades := ["mage_glass_heart","mage_wildfire","mage_overload"] if caster else ["knight_cleaver","knight_executioner","knight_iron_oath"]
		var relics := ["blind_quiver","cracked_focus","cursed_hourglass"] if caster else ["mourning_knot"]
		for key in upgrades: state.add_hero_upgrade(key)
		for key in relics: state.add_artifact(key)
		state.claimed_upgrade_tiers.assign([0,1,2])
		state.cards_resolved = 8
		if caster:
			state.party_hp_bonus = -15.0
			state.wizard_mark_danger_active = true
			state.clamp_party_health()
	state.active_card_id = args[0]
	state.select_encounter(state.get_card(args[0]).target_path)
	change_scene_to_file(BATTLE)
	b = await _wait_scene(BATTLE)
	if b == null: return
	for i in 1800:
		if b.combat_plan_controller != null and b.warden_intro == null: break
		await _frame()
	stage = b.units_layer.get_node_or_null("RitualStage")
	projected = stage != null
	if not projected or b.units.size() != 5 + roster.size() + pet or not b._is_death_wager_encounter():
		_fail("stage or roster mismatch")
		return
	var movie := OS.get_environment("MOVIE") == "yes"
	var dog: BattleUnit
	var guard: BattleUnit
	for u: BattleUnit in b.units:
		if u.visual_role == "crypt_guard": guard = u
		if u.visual_role == "jack": dog = u
	var previous := {}
	var max_move := 0.0
	var foot_min := 1000.0
	var foot_max := 0.0
	var trace := HashingContext.new()
	trace.start(HashingContext.HASH_SHA256)
	var plan: Node = b.combat_plan_controller
	PLANS.apply(plan.plans,args[1])
	plan.ui.show_overview()
	plan.ui.preserve_deployment_view()
	for i in 24: await _frame()
	if plan.ui.field.is_visible_in_tree():
		plan.ui.open_plan_button.pressed.emit()
		await _frame()
	var initial := []
	for u: BattleUnit in b.units:
		ids[u] = u.visual_role+"_"+str(ids.size())
		u.diagnostic_attack.connect(_attack)
		u.diagnostic_damage.connect(_damage)
		u.diagnostic_heal.connect(_heal)
		u.diagnostic_audio_requested.connect(_sound)
		initial.append([u.team,u.visual_role,u.hp,u.damage,u.position.x,u.position.y])
	_attach()
	if not plan.ui.start_button.is_visible_in_tree() or plan.ui.start_button.disabled:
		_fail("start unavailable")
		return
	seed(int(OS.get_environment("REPLAY_SEED")))
	plan.ui.start_button.pressed.emit()
	var captured := false
	var wave := false
	while not b.battle_finished and tick < 7200:
		await _frame()
		tick += 1
		if movie:
			var start := int(OS.get_environment("START"))
			if tick >= start and tick < start + int(OS.get_environment("COUNT")):
				_shoot("%04d" % (tick - start + 1))
		for actor: BattleUnit in b.units:
			if b.combat_live and actor.alive and not b.battle_finished:
				var pt: Vector2 = stage.display_point(actor) if projected else actor.position
				if previous.has(actor):
					var move := pt - Vector2(previous[actor])
					var impulse: Vector2 = stage.impact_shifts.get(actor, Vector2.ZERO)
					print("STEP ", JSON.stringify([tick, ids[actor], pt.x, pt.y, move.x, move.y, impulse.x, actor.position.x, actor.position.y, ids.get(actor.target,"")]))
					max_move = maxf(max_move, pt.distance_to(previous[actor]))
				previous[actor] = pt
				foot_min = minf(foot_min,pt.y)
				foot_max = maxf(foot_max,pt.y)
			trace.update(var_to_bytes([actor.position,actor.hp,actor.attack_interval,actor.attack_cooldown,actor.hit_stop_time,actor.support_cooldown,actor.alive,b.units.find(actor.target)]))
		_attach()
		if b.wave_intermission and not wave and plan.ui.field.is_visible_in_tree():
			plan.ui.open_plan_button.pressed.emit()
		if b.wave_intermission and not wave and plan.ui.start_button.is_visible_in_tree() and not plan.ui.start_button.disabled:
			PLANS.apply(plan.plans,args[1])
			plan.ui.start_button.pressed.emit()
			wave = true
		if not b.combat_live or b.battle_finished: continue
		if not captured and first_hit >= 0.0 and b.combat_elapsed >= first_hit + 0.1:
			_shoot("contact")
			captured = true
		if is_instance_valid(dog) and dog.alive and is_instance_valid(guard) and guard.alive:
			var pa: Vector2 = stage.display_point(dog)
			var pg: Vector2 = stage.display_point(guard)
			var contact_gap := -1.0
			if stage.attacks.has(guard) and absf(b.combat_elapsed - float(stage.attacks[guard].at)) < 0.009:
				contact_gap = pg.distance_to(stage.display_point(stage.attacks[guard].target))
			print("JACK ",JSON.stringify([tick,pa.x,pa.y,pg.x,pg.y,b._jack_occlusion.ratio,b._jack_occlusion.active,contact_gap]))
		for who: BattleUnit in stage.attacks:
			var note: Dictionary = stage.attacks[who]
			if absf(b.combat_elapsed - float(note.at)) < 0.009:
				print("HIT ",JSON.stringify([tick, who.visual_role, note.target.visual_role,stage.display_point(who).distance_to(stage.display_point(note.target))]))
		for source: BattleUnit in stage.attacks:
			var note: Dictionary = stage.attacks[source]
			var receiver: BattleUnit = note.target
			if source.visual_role == "bone_thrall" and receiver.visual_role == "knight" and b.combat_elapsed - note.at < 0.12 and receiver.alive and source.alive:
				var start_pt: Vector2 = stage.display_point(source)
				var end_pt: Vector2 = stage.display_point(receiver)
				var a := source.art_sprite
				var c := receiver.art_sprite
				var mask := {}
				for p in _pixels(c):
					mask[Vector2i((p + end_pt + c.position + c.offset*c.scale)*0.5)] = true
				var overlap := 0
				var top := INF
				var bottom := -INF
				for p in _pixels(a):
					var at := Vector2i((p + start_pt + a.position + a.offset*a.scale)*0.5)
					if mask.has(at):
						overlap += 1
						top = minf(top, at.y*2 - end_pt.y)
						bottom = maxf(bottom, at.y*2 - end_pt.y)
				print("TOUCH ",JSON.stringify([tick, ids[source], ids[receiver], source.frame_state, receiver.frame_state, receiver.hp, start_pt.x-end_pt.x, start_pt.y-end_pt.y, start_pt.distance_to(end_pt), overlap, top if overlap else null, bottom if overlap else null, b.combat_elapsed-note.at]))
		if OS.get_environment("DENSE") != "yes" and tick % 3 != 0: continue
		var prior := half_hidden
		var high := worst
		_wager_overlap(tick)
		samples_live += 1
		if half_hidden > prior:
			current += 1
			affected += 1
			longest = maxi(longest,current)
			peak_obscured = maxi(peak_obscured,half_hidden-prior)
		else: current = 0
		if worst > high and worst >= 0.5: _shoot("peak")
	if not b.battle_finished:
		_fail("unsettled")
		return
	if projected and (stage.last_time <= 0.0 or stage.offsets.is_empty()):
		_fail("missing live layout")
		return
	print("PACE ",JSON.stringify({"gold":state.gold,"deal":state.last_deal_pending,"price":state.last_deal_offer_artifact_id,"debt":state.wizard_debt_active,"hidden_by_role":obscured,"events":JSON.stringify(events).sha256_text(),"count":events.size(),"max_step":max_move,"low_y":foot_min,"high_y":foot_max,"team":label,"trace":trace.finish().hex_encode(),"card":args[0],"plan":args[1],"initial":initial,"time":b.combat_elapsed,"won":state.last_battle_won,"first_hit":first_hit,"first_target":first_target,"incoming":incoming,"wave":wave,"party_hits":party_hits,"enemy_hits":enemy_hits,"samples":samples_live,"affected":affected,"consecutive":longest,"peak":worst,"peak_tick":worst_frame,"hidden":half_hidden,"painted":painted,"covered":covered}))
	for i in 60: await _frame()
	if state.last_battle_won and label in ["ritualist","veterans"]:
		if b.continue_button.disabled or not b.continue_button.is_visible_in_tree():
			_fail("continue unavailable")
			return
		b.continue_button.pressed.emit()
		var loot := await _wait_scene("res://scenes/reward/reward.tscn")
		if loot == null: return
		for i in 45: await _frame()
		if loot.reward_mode != "death_wager" or loot.option_ids[0] != "gold":
			_fail("wrong reward")
			return
		print("PAYOUT ",JSON.stringify([loot.reward_mode,loot.option_ids,state.gold,state.wizard_debt_active]))
		_shoot("reward")
		loot = null
	change_scene_to_file(HUB)
	b = null
	stage = null
	plan = null
	if await _wait_scene(HUB) == null: return
	for i in 35:
		OS.delay_msec(10)
		await _frame()
	quit(0)

var obscured := {}
func _wager_overlap(tick: int) -> void:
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
		var blockers := {}
		for p in pixels:
			var at := Vector2i((center+p)*0.5)
			if seen.has(at):
				hidden += 1
				blockers[seen[at]] = int(blockers.get(seen[at],0)) + 1
			seen[at] = u.visual_role
		painted += pixels.size()
		covered += hidden
		var fraction := float(hidden)/maxi(1,pixels.size())
		if u.visual_role == "jack":
			print("MASK ",JSON.stringify([tick,fraction,blockers]))
		if u.visual_role in ["ranger","knight","bone_thrall","jack"] and fraction > 0.10:
			var neighbours := []
			for other in ordered:
				var delta: Vector2 = stage.display_point(other) - foot
				if other != u and delta.length() < 130.0:
					neighbours.append([ids[other],roundi(delta.x),roundi(delta.y)])
			print("THRALL ",JSON.stringify([tick,ids[u],fraction,blockers,neighbours]))
		if fraction >= 0.50:
			half_hidden += 1
			obscured[u.visual_role] = int(obscured.get(u.visual_role,0))+1
		if fraction > worst:
			worst = fraction
			worst_frame = tick

