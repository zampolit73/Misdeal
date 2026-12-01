extends SceneTree
var SAVE: GDScript
var MEMORY: GDScript
var ARCHIVE: GDScript
var BRIDGE: GDScript
var REVIEW: PackedScene
var COMIC: PackedScene
const HISTORY := ["whispering_well", "moon_seal", "bone_patrol", "graveyard_ambush", "ash_rest", "rattling_bridge", "lost_purse", "bone_crush", "black_altar", "chained_prisoner", "iron_wall", "last_bell"]
var checks := 0
var failures := 0
var filename := ""

func _initialize() -> void:
	call_deferred("_verify")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)

func _finish(state: Node, protagonist: String, outcome: String, trio := false) -> void:
	state.reset_run()
	state.choose_protagonist(protagonist)
	if outcome == "rescue":
		state.recruit_companion("mage", "QA: legacy confirmed fate")
		state.add_rescue_scar("mage")
	elif outcome == "lost":
		state.lose_companion("mage", "QA: legacy confirmed fate")
	if trio:
		state.recruit_companion("knight", "QA: joined")
	if protagonist == "ranger":
		state.set_event_outcome("jack", "recruited")
	state.resolve_whispering_well()
	state.add_artifact("harvest_ring")
	state.add_hero_upgrade(protagonist + ("_longshot" if protagonist == "ranger" else "_wildfire" if protagonist == "mage" else "_iron_oath"))
	state.gold = 87
	state.party_hp_bonus = 5.0
	state.party_damage_bonus = 2.0
	state.change_hero_hp(protagonist, -21.0)
	state.record_castle_fact("southern_march", "rattling_bridge")
	# Fast-forward authored card completion using actual RunState, not combat AI.
	for id in HISTORY:
		state.active_card_id = id
		state.last_battle_won = true
		state.complete_active_card()
		state.camp_stop.clear()
	state.active_card_id = "bone_warden"
	state.last_battle_won = true
	state.complete_active_card()

func _write_envelope(path: String, data: Dictionary) -> void:
	var payload := Marshalls.raw_to_base64(var_to_bytes(data))
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify({"payload": payload, "sha256": payload.sha256_text()}))
	file.close()

func _verify() -> void:
	COMIC = load("res://scenes/dev/act2_gateway_comic.tscn")
	REVIEW = load("res://scenes/dev/act2_gateway_completed_run.tscn")
	BRIDGE = load("res://scripts/core/act2_gateway_handoff.gd")
	ARCHIVE = load("res://scripts/core/wizard_archive.gd")
	MEMORY = load("res://scripts/memory/memory_profile.gd")
	SAVE = load("res://scripts/core/run_save_service.gd")
	SAVE.shared = SAVE.new()
	MEMORY.shared = MEMORY.new()
	ARCHIVE.shared = ARCHIVE.new()
	var service: RefCounted = SAVE.new()
	var state: Node = root.get_node("RunState").get_script().new()
	filename = "user://act2_gateway_qa_%d.json" % Time.get_ticks_usec()
	check(BRIDGE.from_state(state).is_empty(), "Unstarted state blocked")
	check(not BRIDGE.read_completed_slot(state, filename).error.is_empty(), "Missing file blocked")
	var scenarios := [
		["knight", "", false, "", 1, false],
		["ranger", "rescue", false, "rescue", 2, true],
		["ranger", "lost", false, "leave_lost", 1, true],
		["ranger", "rescue", true, "rescue", 3, true],
		["mage", "", false, "", 1, false],
	]
	for item in scenarios:
		_finish(state, item[0], item[1], item[2])
		check(state.cards_resolved == 12 and state.boss_defeated and state.last_battle_won, "Actual completion methods reached XIII")
		var checkpoint: Dictionary = service.snapshot(state)
		check(service.validate(checkpoint, state), "Valid actual RunState snapshot")
		var data: Dictionary = BRIDGE.from_state(state)
		check(not data.is_empty(), "Actual victory accepted")
		if data.is_empty():
			continue
		check(data.checkpoint.state == checkpoint.state, "Entire checkpoint copied")
		check(data.checkpoint.memory_run == checkpoint.memory_run, "Memory UID retained")
		check(data.from_act == 1 and data.to_act == 2, "Bridge phase")
		check(data.presentation.roles == state.party_roles and data.presentation.roles.size() == item[4], "Exact party")
		check(data.presentation.well == item[3], "Confirmed old Well outcome")
		check(data.presentation.jack == item[5], "Jack only when recruited")
		check(data.presentation.summary.contains("87"), "Actual balance")
		check(data.checkpoint.state.artifact_ids == state.artifact_ids, "Relics not lost")
		check(data.checkpoint.state.hero_upgrade_ids == state.hero_upgrade_ids, "Upgrades not lost")
		check(data.checkpoint.state.hero_current_hp == state.hero_current_hp, "Wounds not healed")
		check(data.checkpoint.state.castle_memory_facts == state.castle_memory_facts, "Castle facts retained")
		check(data.checkpoint.state.event_outcomes == state.event_outcomes, "Decisions retained")
		data.checkpoint.state.gold = 0
		data.presentation.roles.clear()
		check(state.gold == 87 and state.party_roles.size() == item[4], "No alias mutation")
		check(checkpoint.state.gold == 87, "Original checkpoint unchanged")
		_write_envelope(filename, checkpoint)
		var original_bytes := FileAccess.get_file_as_bytes(filename)
		var read: Dictionary = BRIDGE.read_completed_slot(state, filename)
		check(read.error.is_empty() and not read.handoff.is_empty(), "Real slot read")
		check(read.handoff.checkpoint == checkpoint, "Disk exact roundtrip")
		check(FileAccess.get_file_as_bytes(filename) == original_bytes, "Read does not rewrite")
		check(not service.apply_slot(state, checkpoint), "Finished save remains ineligible for Continue")
		check(SAVE.instance().path.is_empty() and not SAVE.instance().loading, "Global save reader untouched")
		check(MEMORY.instance().run_uid == checkpoint.memory_run, "Memory collection untouched")
		# Explicit loss contradicting actual saved party must not make up a recap.
		var inconsistent := checkpoint.duplicate(true)
		inconsistent.state.event_outcomes["whispering_well"] = "leave_lost"
		if item[3] == "rescue":
			check(BRIDGE.from_checkpoint(state, inconsistent).presentation.well.is_empty(), "Contradictory Well fact is neutral")
		var broken := checkpoint.duplicate(true)
		broken.state.last_battle_won = false
		check(BRIDGE.from_checkpoint(state, broken).is_empty(), "Not a boss victory")
		broken = checkpoint.duplicate(true)
		broken.state.run_failed = true
		check(BRIDGE.from_checkpoint(state, broken).is_empty(), "Defeat blocked")
		broken = checkpoint.duplicate(true)
		broken.state.cards_resolved = 11
		check(BRIDGE.from_checkpoint(state, broken).is_empty(), "Before XIII blocked")
		broken = checkpoint.duplicate(true)
		broken.state.resolved_card_ids.pop_back()
		check(BRIDGE.from_checkpoint(state, broken).is_empty(), "No real XIII resolution blocked")
		broken = checkpoint.duplicate(true)
		broken.state.party_roles.append(item[0])
		check(BRIDGE.from_checkpoint(state, broken).is_empty(), "Duplicate role blocked")
		var comic = COMIC.instantiate()
		comic.configure_completion(read.handoff.presentation)
		root.add_child(comic)
		await process_frame
		check(comic.missing.is_empty() and comic.jack_cel != null, "Exact source art including Jack")
		check(comic.current_roles() == checkpoint.state.party_roles, "Actual party reaches comic")
		check(comic.shows_jack() == item[5], "Actual Jack reaches road")
		comic.playing = false
		comic.set_frame(1)
		check(comic.confirmed_well() == (not item[3].is_empty()), "Actual narrative gate")
		comic.set_fixture(2)
		check(comic.current_roles() == checkpoint.state.party_roles and comic.frame_index == 1, "Fixtures cannot replace real data")
		comic.set_frame(4)
		check(comic.table_foreground.visible and comic.summary_label.visible, "Real landing")
		check(comic.summary_label.text.contains("87") and comic.summary_label.text.contains("HP"), "Arrival snapshot rendered")
		comic.queue_free()
		await process_frame
		check(service.snapshot(state).state == checkpoint.state, "Comic did not mutate actual state")
	# Test a genuine legacy migration, unknown historical wounds are not invented.
	var legacy: Dictionary = service.snapshot(state)
	legacy.version = 1
	for key in ["hero_current_hp", "camp_stop", "starting_style", "oath_rank"]:
		legacy.state.erase(key)
	_write_envelope(filename, legacy)
	var migrated: Dictionary = BRIDGE.read_completed_slot(state, filename)
	check(migrated.error.is_empty(), "Legacy finished slot migrated by existing reader")
	if not migrated.handoff.is_empty():
		check(migrated.handoff.presentation.health.contains("— HP"), "Unknown legacy HP remains unknown")
	# Exercise actual wrapper from disk with fresh default global RunState.
	var valid: Dictionary = service.snapshot(state)
	# Exercise the same atomic writer as the real game, against this QA-only file.
	service.path = filename
	check(service.write_slot(state), "Production writer creates a finished checkpoint")
	var written: Dictionary = service.read_slot(state)
	check(not written.is_empty() and written.state == valid.state, "Real finished save written")
	valid = written
	var wrapper = REVIEW.instantiate()
	wrapper.checkpoint_path = filename
	root.add_child(wrapper)
	await process_frame
	check(not wrapper.handoff.is_empty() and is_instance_valid(wrapper.comic), "Completed save opens wrapper")
	if is_instance_valid(wrapper.comic):
		check(wrapper.comic.current_roles() == valid.state.party_roles, "Wrapper passes actual snapshot")
	wrapper.queue_free()
	await process_frame
	var file := FileAccess.open(filename, FileAccess.WRITE)
	file.store_string("broken save")
	file.close()
	var rejected: Dictionary = BRIDGE.read_completed_slot(state, filename)
	check(rejected.handoff.is_empty() and not rejected.error.is_empty(), "Corrupt save blocked")
	check(FileAccess.get_file_as_string(filename) == "broken save", "Corrupt original untouched")
	wrapper = REVIEW.instantiate()
	wrapper.checkpoint_path = filename
	root.add_child(wrapper)
	await process_frame
	check(not is_instance_valid(wrapper.comic) and is_instance_valid(wrapper.error_label), "Error view, not synthetic fallback")
	wrapper.queue_free()
	await process_frame
	for suffix in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(filename + suffix):
			DirAccess.remove_absolute(filename + suffix)
	state.free()
	print("ACT2_GATEWAY_HANDOFF_SMOKE: %d/%d" % [checks - failures, checks])
	quit(0 if failures == 0 else 1)
