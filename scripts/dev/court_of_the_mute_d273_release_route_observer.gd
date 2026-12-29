extends Node

# D273: newly released Court #39 normal-deal route; observer is OUTSIDE current_scene, so the normal
# SceneRouter is free to destroy Battle and Reward during actual navigation.
# No gameplay logic modified; all actions are real UI Button signals.
const BATTLE_SCENE := preload("res://scenes/battle/battle.tscn")
const LIBRARY := preload("res://scripts/battle/unit_animation_library.gd")
const CARD := "court_of_the_mute"
const FLOOR := preload("res://scripts/battle/court_of_the_mute_floor.gd")
const EXPECTED_SHA256 := "1eb45164d9c7418fb9c459d18c0640935452266aeecbb04d1e9d7bd527af8784"

# A headless Godot run has no real frame_post_draw signal. The normal
# SceneTransition awaits a real rendered frame before scene replacement.
# Drive that signal ONLY in this external QA observer to exercise navigation
# semantics without changing the production router. NOT a visual render test.
func _process(_delta: float) -> void:
	if DisplayServer.get_name() == "headless":
		RenderingServer.frame_post_draw.emit()

func _ready() -> void:
	call_deferred("_exercise")

func _exercise() -> void:
	# Check the released ACT1 catalog, not the old unreleased QA registry.
	if RunState.ACT1_CARD_IDS.size() != 46 or not RunState.ACT1_CARD_IDS.has(CARD):
		_fail("Court is missing from the regular 46-card pool")
		return
	var card := RunState.get_card(CARD)
	if card == null or card.resolution_type != "combat" or card.tier != 1:
		_fail("card resource missing or no longer Tier 1 combat")
		return
	if card.target_path != "res://resources/encounters/court_of_the_mute.tres":
		_fail("card has wrong encounter path")
		return

	# Set up a legitimate Tier 1 deal through RunState.get_offer_cards()
	# rather than manually assigning active_card_id / selected_encounter_path.
	# Limit the Tier 1 candidate subset to two combat cards (the others
	# remain in the deck by tier), making #39 discoverable deterministically.
	RunState.reset_run()
	if not RunState.choose_protagonist("knight"):
		_fail("protagonist setup failed")
		return
	RunState.recruit_companion("ranger", "D273 release route QA")
	RunState.recruit_companion("mage", "D273 release route QA")
	RunState.cards_resolved = 4
	RunState.forced_combat_slots.clear()
	RunState.wizard_meddling_slots.clear()
	RunState.wizard_wager_slots.clear()
	RunState.wizard_mark_slots.clear()
	var comparison := ""
	for id in RunState.remaining_card_ids:
		var candidate := RunState.get_card(id)
		if id != CARD and candidate != null and candidate.tier == 1 and candidate.resolution_type == "combat":
			comparison = id
			break
	if comparison.is_empty():
		_fail("no other authentic Tier 1 combat candidate to compare in dealt hand")
		return
	var filtered: Array[String] = []
	for id in RunState.remaining_card_ids:
		var candidate := RunState.get_card(id)
		if candidate == null:
			continue
		if candidate.tier != 1 or id == CARD or id == comparison:
			filtered.append(id)
	RunState.remaining_card_ids = filtered
	var dealt := RunState.get_offer_cards()
	var offered_ids: Array[String] = []
	for offered in dealt:
		offered_ids.append(offered.card_id)
	if not offered_ids.has(CARD):
		_fail("ordinary Tier 1 deal did not contain #39: %s" % [offered_ids])
		return
	if not RunState.choose_card(CARD):
		_fail("ordinary RunState.choose_card rejected released #39")
		return
	if RunState.active_card_id != CARD or RunState.selected_encounter_path != card.target_path:
		_fail("ordinary dealt combat card did not select real encounter")
		return
	RunState.combat_formation_by_card[CARD] = 1 # Two Bailiffs, second original Court layout
	var host := get_tree().current_scene
	if host == null:
		_fail("no current release-test scene")
		return
	var battle := BATTLE_SCENE.instantiate() as Control
	if battle == null:
		_fail("real Battle PackedScene not created")
		return
	host.add_child(battle)
	await get_tree().process_frame
	var units: Array = battle.get("units")
	if units.size() != 7 or battle.get("court_verdict_controller") == null:
		_fail("ordinary Court encounter missing 3 heroes, 4 original enemies or Verdict")
		return
	if battle.get("black_lantern_light_controller") != null:
		_fail("Black Lantern controller leaked into newly released Court")
		return
	var backdrop := battle.get_node_or_null("BattleBackdrop")
	if backdrop == null or str(backdrop.get("arena_id")) != CARD:
		_fail("ordinary dealt Court battle does not render its approved scene")
		return
	var painted_path := "res://assets/pixel/battle/arenas/court_of_the_mute_d271_painted_qa.webp.b64"
	var painted_bytes := Marshalls.base64_to_raw(FileAccess.get_file_as_string(painted_path).strip_edges())
	var hasher := HashingContext.new()
	hasher.start(HashingContext.HASH_SHA256)
	hasher.update(painted_bytes)
	if hasher.finish().hex_encode() != EXPECTED_SHA256:
		_fail("ordinary dealt Court failed accepted D271 painting signature")
		return
	var enemy_roles: Array[String] = []
	for candidate_unit in units:
		var actor := candidate_unit as BattleUnit
		if actor == null or actor.combat_bounds != FLOOR.COMBAT_BOUNDS:
			_fail("ordinary Battle Court unit or D264 locked floor mismatch")
			return
		if actor.team != 1:
			continue
		enemy_roles.append(actor.visual_role)
		if actor.sprite_frames == null or actor.sprite_frames != LIBRARY.get_frames(actor.visual_role,true,battle.use_polished_enemy_art):
			_fail("enemy not using the configured Court animation: " + actor.visual_role)
			return
		if LIBRARY.is_polished_enemy_frames(actor.visual_role,actor.sprite_frames) != battle.use_polished_enemy_art:
			_fail("unexpected Court animation fallback: " + actor.visual_role)
			return
		for state in ["idle", "walk", "attack", "hit", "death"]:
			if not actor.sprite_frames.has_animation(state):
				_fail("missing rich original Court animation " + state + " for " + actor.visual_role)
				return
	enemy_roles.sort()
	var expected := ["ash_scrivener", "bone_bailiff", "bone_bailiff", "mute_magistrate"]
	if enemy_roles != expected:
		_fail("expected Magistrate, Scrivener and two Bailiffs; got: %s" % [enemy_roles])
		return
	print("D273_COURT_REAL_DEAL_PASS: normal Tier1 RunState offer+choose, four Court actors, red verdict, approved D271 painting and D264 floor")
	if battle.combat_plan_controller == null:
		_fail("production Battle Planning absent")
		return
	battle.combat_plan_controller.start_planned_battle()
	if not await _battle_result(battle):
		return
	var continue_button := battle.get_node_or_null("ResultOverlay/ContinueButton") as Button
	if continue_button == null or not continue_button.visible:
		_fail("real battle did not expose ContinueButton after win")
		return
	print("D273_COURT_RELEASE_ROUTE: Battle win; triggering Continue -> Reward")
	continue_button.emit_signal("pressed")
	var reward := await _wait_for_scene("res://scenes/reward/reward.tscn", 30.0)
	if reward == null:
		_fail("real Battle did not navigate to Reward")
		return
	print("D273_COURT_RELEASE_ROUTE: Reward loaded")
	var rewards_chosen := 0
	var passed_time := 0.0
	while passed_time < 35.0:
		await get_tree().process_frame
		passed_time += get_process_delta_time()
		var active := get_tree().current_scene
		if active != reward:
			break
		if rewards_chosen >= 3:
			continue
		var buttons: Array = reward.get("reward_buttons")
		var ids: Array = reward.get("option_ids")
		if buttons.size() == 0 or ids.size() == 0:
			continue
		var btn := buttons[0] as Button
		if btn != null and btn.visible and not btn.disabled and not str(ids[0]).is_empty():
			btn.emit_signal("pressed")
			rewards_chosen += 1
			for _step in range(35):
				await get_tree().process_frame
	var table := get_tree().current_scene
	if table == null or table.scene_file_path != "res://scenes/table/table.tscn":
		_fail("Reward did not return to Table (scene %s; claims %d)" % [
			table.scene_file_path if table != null else "<null>", rewards_chosen
		])
		return
	if not RunState.resolved_card_ids.has(CARD):
		_fail("Reward-to-Table did not resolve released card #39")
		return
	if RunState.ACT1_CARD_IDS.size() != 46 or not RunState.ACT1_CARD_IDS.has(CARD):
		_fail("release disappeared from ordinary draw pool")
		return
	# The next deal is already playing when Reward hands control back.
	table.process_mode = Node.PROCESS_MODE_DISABLED
	await table.get_node("TableAudio").release_for_exit()
	print("D273_COURT_RELEASE_ROUTE_PASS: ordinary deal → Combat Planning → victory → Reward → Table")
	get_tree().quit(0)

func _battle_result(battle: Control) -> bool:
	var elapsed := 0.0
	while elapsed < 55.0:
		await get_tree().process_frame
		elapsed += get_process_delta_time()
		if not is_instance_valid(battle):
			_fail("Battle unexpectedly freed before result")
			return false
		if bool(battle.get("battle_finished")):
			if not RunState.last_battle_won:
				_fail("Court trio/two-Bailiffs lost ordinary dealt-card smoke")
				return false
			return true
	_fail("real Fight did not finish within 55 seconds")
	return false

func _wait_for_scene(path: String, seconds: float) -> Node:
	var elapsed := 0.0
	while elapsed < seconds:
		await get_tree().process_frame
		elapsed += get_process_delta_time()
		var scene := get_tree().current_scene
		if scene != null and scene.scene_file_path == path:
			return scene
	return null

func _fail(message: String) -> void:
	push_error("D273_COURT_RELEASE_ROUTE_FAIL: " + message)
	get_tree().quit(1)
