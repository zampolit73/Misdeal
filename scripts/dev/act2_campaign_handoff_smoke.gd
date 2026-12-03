extends SceneTree
## Real save writer/reader, actual completed RunState, exact inherited state,
## existing comic and Act II host. Act I completion and combat wins are controlled fixtures.
const SCENE := "res://scenes/dev/act2_campaign_handoff_preview.tscn"
const ENTRY_PATH := "res://scripts/core/act2_campaign_entry.gd"
const HISTORY := ["whispering_well", "moon_seal", "bone_patrol", "graveyard_ambush", "ash_rest", "rattling_bridge", "lost_purse", "bone_crush", "black_altar", "chained_prisoner", "iron_wall", "last_bell"]
const ROSTERS := [["knight"],["ranger"],["mage"],["ranger","mage"],["mage","knight"],["knight","ranger"],["ranger","mage","knight"]]
const STYLES := {"knight":"blood_oath","ranger":"shadow_hunter","mage":"ash_seer"}
const UPGRADES := {"knight":"knight_iron_oath","ranger":"ranger_longshot","mage":"mage_wildfire"}
var SAVE: GDScript
var MEMORY: GDScript
var ARCHIVE: GDScript
var ENTRY: GDScript
var state: Node
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("ACT II campaign: " + label)
	return ok

func _snapshot() -> Dictionary:
	return SAVE.new().snapshot(state).state

func _finish(source: Node, roles: Array, index: int) -> void:
	source.reset_run()
	source.choose_protagonist(roles[0])
	for role in roles.slice(1):
		source.recruit_companion(role, "QA joined")
	if roles.has("mage") and roles[0] != "mage":
		source.add_rescue_scar("mage")
		source.set_event_outcome("whispering_well","rescue_gold")
	elif not roles.has("mage"):
		source.lose_companion("mage","QA lost")
		source.set_event_outcome("whispering_well","leave_lost")
	source.resolve_whispering_well()
	if roles.has("ranger"):
		source.set_event_outcome("jack","recruited" if index != 1 else "token")
	# Simulate already unlocked character choices in a finished checkpoint;
	# this test does not grant archive progression or retest unlock gates.
	source.starting_style = STYLES[roles[0]]
	source.oath_rank = 1 + (index % 5)
	source.add_artifact("harvest_ring")
	source.add_artifact("cursed_hourglass")
	source.add_artifact("iron_rosary")
	source.add_artifact({"knight": "executioner_blade", "ranger": "watchful_eye", "mage": "ash_chalice"}[roles[0]])
	source.add_artifact("hermit_medallion" if roles.size() == 1 else "oath_banner")
	source.add_hero_upgrade(UPGRADES[roles[0]])
	source.party_hp_bonus = 5.0
	source.party_damage_bonus = 2.0
	source.last_deal_used = index % 2 == 0
	source.last_deal_hp_penalty = 15.0 if source.last_deal_used else 0.0
	source.last_deal_payment_text = "Клеймо сделки" if source.last_deal_used else ""
	source.fate_hold_used = index % 2 == 1
	source.sacrifice_order_ready = index == 6
	source.defiance_order_ready = index == 5
	source.wizard_wagers_accepted = 1
	source.wizard_wagers_declined = 2
	source.defiance_refusal_count = 1
	source.gold = 0 if index == 0 else 87 + index
	source.record_castle_fact("southern_march","rattling_bridge")
	for role in roles:
		source.hero_current_hp[role] = 1.0 if index == 0 else maxf(1.0,source.get_hero_max_hp(role)-21.0)
	for id in HISTORY:
		source.active_card_id = id
		source.last_battle_won = true
		source.complete_active_card()
		source.camp_stop.clear()
	source.active_card_id = "bone_warden"
	source.last_battle_won = true
	source.complete_active_card()
	# Explicit boundary fixture: if an old victory carries an unsettled
	# wizard wager, preserve it independently of the new road debt.
	source.wizard_debt_active = index == 6

func _write_envelope(path: String, data: Dictionary) -> void:
	var payload := Marshalls.raw_to_base64(var_to_bytes(data))
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify({"payload":payload,"sha256":payload.sha256_text()}))
	file.close()

func _fixture_battle(deck: Control, expected: Dictionary) -> void:
	# Exact authored encounter, controlled fixture after the first live event.
	for card in deck.RUN.CATALOG.data:
		if card.id == "act2_sack_under_canvas":
			deck.route.offered.assign([card])
			break
	if not _check(deck.choose_card("act2_sack_under_canvas"),"actual encounter opens"):
		return
	var hp: Dictionary = state.hero_current_hp.duplicate(true)
	var gold: int = state.gold
	deck.start_battle()
	var battle: Control = deck.battle
	if not _check(is_instance_valid(battle) and battle.isolated_encounter_review,"native isolated battle"):
		return
	var heroes := []
	var jack := false
	for actor in battle.units:
		if actor.team != 0:
			continue
		if actor.visual_role == "jack":
			jack = true
		else:
			heroes.append(actor.visual_role)
			_check(is_equal_approx(actor.hp,float(hp[actor.visual_role])),"inherited wounds in actual spawned unit")
			_check(is_equal_approx(actor.max_hp,state.get_hero_max_hp(actor.visual_role)) and is_equal_approx(actor.damage,float(state.get_effective_hero_stats(actor.visual_role).damage)),"inherited equipment/build stats")
			_check(actor.relic_effects.has("opening_damage") and actor.relic_effects.has("opening_guard"),"inherited expansion combat effects")
	_check(heroes == state.party_roles and jack == state.has_jack_companion(),"actual carried heroes and Jack spawn")
	_check(state.wizard_debt_active == expected.wizard_debt_active,"old wager retains danger before battle")
	_check(battle.sacrifice_order_unlocked == expected.sacrifice_order_ready and battle.defiance_order_unlocked == expected.defiance_order_ready,"next battle orders retained")
	for actor in battle.units:
		if actor.team == 1:
			actor.hp = 0.0
			actor._die()
	_check(battle.battle_finished and state.last_battle_won,"controlled victory via death signals")
	battle.continue_button.pressed.emit()
	await process_frame
	await process_frame
	_check(deck.phase == "offer" and deck.route.history.size() == 2,"one battle resolution returns to road")
	_check(not state.wizard_debt_active and state.gold == gold + (18 if expected.wizard_debt_active else 9),"legacy debt doubles first paid win and settles once")
	_check(state.cards_resolved == 0 and not state.boss_defeated and state.deals_survived == expected.deals_survived,"Act I counters not reused")
	_check(state.last_deal_used == expected.last_deal_used and state.fate_hold_used == expected.fate_hold_used,"one-use state unchanged")

func _case(index: int, path: String) -> Dictionary:
	var source: Node = state.get_script().new()
	_finish(source,ROSTERS[index],index)
	var writer: RefCounted = SAVE.new()
	writer.path = path
	var checkpoint: Dictionary = writer.snapshot(source)
	var stats := {}
	for role in source.party_roles:
		stats[role] = source.get_effective_hero_stats(role)
	_check(checkpoint.finished and writer.validate(checkpoint,source),"valid actual victory")
	_check(writer.write_slot(source),"production writer creates QA-only slot")
	checkpoint = writer.read_slot(source)
	source.free()
	var bytes := FileAccess.get_file_as_bytes(path)
	# Fresh F6 autoload unrelated to saved hero.
	state.reset_run()
	state.choose_protagonist("mage")
	var before := _snapshot()
	var previous_uid: String = MEMORY.instance().run_uid
	var prepared: Dictionary = ENTRY.prepare(state,checkpoint)
	if not _check(prepared.error.is_empty(),"prepare real finished checkpoint"):
		return checkpoint
	_check(_snapshot() == before and MEMORY.instance().run_uid == previous_uid,"preparation is read-only")
	var review: Control = load(SCENE).instantiate()
	review.checkpoint_path = path
	review.route_seed = 713
	root.add_child(review)
	await process_frame
	if not _check(is_instance_valid(review.comic) and review.handoff.checkpoint == checkpoint,"real save opens exact comic"):
		review.free()
		return checkpoint
	_check(review.comic.current_roles() == checkpoint.state.party_roles and review.comic.shows_jack() == (checkpoint.state.party_roles.has("ranger") and checkpoint.state.event_outcomes.get("jack") == "recruited"),"real party and Jack in comic")
	_check(not review.continue_button.visible and not review.continue_to_road(),"cannot enter before landing")
	_check(_snapshot() == before and MEMORY.instance().run_uid == previous_uid,"comic does not apply save")
	review.comic.step(4)
	await process_frame
	_check(review.continue_button.visible and review.comic.summary_label.visible and review.comic.summary_label.text.contains(str(checkpoint.state.gold)),"landing shows real summary and button")
	review.continue_button.pressed.emit()
	if not _check(is_instance_valid(review.deck) and review.deck.phase == "offer","button opens actual first deal"):
		review.free()
		return checkpoint
	var deck: Control = review.deck
	var expected: Dictionary = checkpoint.state
	for key in SAVE.FIELDS:
		if key not in ENTRY.ACT_LOCAL:
			_check(state.get(key) == expected[key],"exact inherited " + key)
		else:
			_check(state.get(key) == prepared.values[key],"act-local reset " + key)
	for role in state.party_roles:
		_check(state.get_effective_hero_stats(role) == stats[role] and state.get_hero_current_hp(role) == expected.hero_current_hp[role],"identical effective build and current HP")
	_check(deck.campaign_source == checkpoint and deck.campaign_source.state.resolved_card_ids.size() == 13,"Act I history archived exactly")
	_check(MEMORY.instance().run_uid == checkpoint.memory_run and not state.is_run_complete(),"same run UID, new act unfinished")
	_check(deck.route.history.is_empty() and deck.route.remaining.size() == 45 and deck.route.offered.size() == 2 and deck.route.debt == 0 and deck.route.facts.is_empty(),"separate clean Act II dealer")
	_check(deck.screen.get_node("SharedTableChrome/HudPanel/MetricValue0").text == "1/12" and deck.route.offered.all(func(c): return c.tier == 0 and c.has("options")),"I of actual first chapter")
	var arrived := _snapshot()
	_check(not review.continue_to_road() and not deck.start_from_checkpoint(checkpoint,999) and not deck.start_review(3,999) and _snapshot() == arrived,"double entry/reset rejected")
	# Take a genuine offered choice rather than a synthetic outcome.
	var id: String = deck.route.offered[0].id
	_check(deck.choose_card(id),"live first offer chosen")
	var chosen := false
	for option in deck.route.options(state):
		if option.enabled:
			chosen = deck.choose_event(option.id)
			break
	_check(chosen and deck.phase == "travel" and deck.route.history.size() == 1,"actual first event uses existing travel")
	if deck.phase == "travel":
		deck.screen.get_child(0)._finish()
		await process_frame
		await process_frame
	_check(deck.phase == "offer" and state.event_outcomes.has(id),"returns to next real deal")
	_check(deck.campaign_source == checkpoint and FileAccess.get_file_as_bytes(path) == bytes,"no mutation of original archive or file")
	if index in [0,5,6]:
		await _fixture_battle(deck,expected)
	_check(deck.campaign_source == checkpoint and FileAccess.get_file_as_bytes(path) == bytes,"battle/event cannot change original save")
	review.free()
	await process_frame
	return checkpoint

func _rejection(path: String, checkpoint: Dictionary, message: String) -> void:
	_write_envelope(path,checkpoint)
	var bytes := FileAccess.get_file_as_bytes(path)
	var before := _snapshot()
	var uid: String = MEMORY.instance().run_uid
	var review: Control = load(SCENE).instantiate()
	review.checkpoint_path = path
	root.add_child(review)
	await process_frame
	_check(is_instance_valid(review.error_label) and not is_instance_valid(review.comic) and not is_instance_valid(review.deck),message)
	_check(_snapshot() == before and MEMORY.instance().run_uid == uid and bytes == FileAccess.get_file_as_bytes(path),"rejection is read-only")
	review.free()

func _run() -> void:
	state = root.get_node("RunState")
	SAVE = load("res://scripts/core/run_save_service.gd")
	MEMORY = load("res://scripts/memory/memory_profile.gd")
	ARCHIVE = load("res://scripts/core/wizard_archive.gd")
	ENTRY = load(ENTRY_PATH)
	SAVE.shared = SAVE.new()
	MEMORY.shared = MEMORY.new()
	ARCHIVE.shared = ARCHIVE.new()
	var path := "user://act2_campaign_qa_%d.json" % Time.get_ticks_usec()
	var checkpoint := {}
	for index in ROSTERS.size():
		# Each case writes a fresh independent slot, no previous fixture backup.
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
		checkpoint = await _case(index,path)
	var bad := checkpoint.duplicate(true)
	bad.state.hero_current_hp.erase(bad.state.protagonist_role)
	await _rejection(path,bad,"missing historical HP rejected (no invented heal)")
	bad = checkpoint.duplicate(true)
	bad.state.hero_current_hp[bad.state.protagonist_role] = 99999.0
	await _rejection(path,bad,"over-max HP rejected")
	bad = checkpoint.duplicate(true)
	bad.state.boss_defeated = false
	bad.finished = false
	await _rejection(path,bad,"unfinished Act I rejected")
	bad = checkpoint.duplicate(true)
	bad.state.run_failed = true
	await _rejection(path,bad,"defeat rejected")
	bad = checkpoint.duplicate(true)
	bad.memory_run = ""
	await _rejection(path,bad,"missing run identity rejected")
	bad = checkpoint.duplicate(true)
	bad.state.last_deal_pending = true
	await _rejection(path,bad,"unsettled last-deal choice rejected")
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string("corrupt QA checkpoint")
	file.close()
	var corrupt := FileAccess.get_file_as_bytes(path)
	var review: Control = load(SCENE).instantiate()
	review.checkpoint_path = path
	root.add_child(review)
	await process_frame
	_check(is_instance_valid(review.error_label) and not is_instance_valid(review.comic) and corrupt == FileAccess.get_file_as_bytes(path),"corrupt file rejected without writing")
	review.free()
	DirAccess.remove_absolute(path)
	var before := _snapshot()
	var uid: String = MEMORY.instance().run_uid
	review = load(SCENE).instantiate()
	review.checkpoint_path = path
	root.add_child(review)
	await process_frame
	_check(is_instance_valid(review.error_label) and not is_instance_valid(review.comic),"missing file rejected, no synthetic hero")
	_check(_snapshot() == before and MEMORY.instance().run_uid == uid and not FileAccess.file_exists(path),"missing file rejection is read-only")
	review.free()
	_write_envelope(path,checkpoint)
	var preserved := FileAccess.get_file_as_bytes(path)
	SAVE.instance().path = path
	review = load(SCENE).instantiate()
	review.checkpoint_path = path
	root.add_child(review)
	await process_frame
	_check(is_instance_valid(review.error_label) and review.error_label.text.contains("F6") and not is_instance_valid(review.comic),"production save path blocks F6 continuation")
	_check(_snapshot() == before and FileAccess.get_file_as_bytes(path) == preserved,"safety rejection does not write")
	review.free()
	SAVE.instance().path = ""
	DirAccess.remove_absolute(path)
	_check(SAVE.instance().path.is_empty() and MEMORY.instance().path.is_empty() and ARCHIVE.instance().path.is_empty() and not SAVE.instance().loading,"no production save/profile writer enabled")
	print("ACT II campaign handoff: %d/%d checks; %d failures; %d rosters" % [checks-failures,checks,failures,ROSTERS.size()])
	quit(0 if failures == 0 else 1)
