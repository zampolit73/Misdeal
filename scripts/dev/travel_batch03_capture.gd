extends SceneTree
## Uses the live events and the real SceneRouter. The output is review evidence.
const BATCH := preload("res://scripts/travel/batch_03_catalog.gd")
const QA := preload("res://scripts/dev/travel_batch03_playtest.gd")
const VIS := preload("res://scripts/travel/travel_actor_visuals.gd")
const V5 := preload("res://scripts/travel/cinematic_v5/forge_v5.gd")
const TRAVEL := "res://scenes/travel/travel_transition.tscn"
const V5_BY_CARD := {
	"black_altar": "rescue_v5", "chained_prisoner": "rescue_v5", "jack": "rescue_v5",
	"whispering_well": "road_v5", "last_camp": "camp_v5", "ash_rest": "camp_v5",
	"bone_tax": "ritual_v5", "moon_seal": "ritual_v5", "echo_crypt": "ritual_v5",
	"faceless_card": "final_v5",
}
const V5_CAPTURE_TIMES := [0.65, 1.15, 2.50, 3.55, 5.12]
const V5_SAMPLE_TIMES := [0.65, 1.15, 2.50, 3.21, 3.22, 3.55, 5.12, 6.20]
const HUB := preload("res://scripts/dev/qa_hub_catalog.gd")
const EVENT := "res://scenes/event/act_choice.tscn"
const WELL := "res://scenes/event/whispering_well.tscn"
const TABLE := "res://scenes/table/table.tscn"
const RECRUIT := {"black_altar": "mage", "last_camp": "knight", "chained_prisoner": "knight",
	"ash_rest": "ranger", "whispering_well": "mage"}
const FILL_RELICS := ["chains_empty", "reveal_relic_empty", "scarred_empty", "empty_kept", "empty_plain", "pay_upgrade", "pay_refund"]
const FILL_UPGRADES := ["reveal_upgrade_empty", "riskbound_empty", "pay_refund"]

var _state: Node
var _dest := ""
var _render := false

func _initialize() -> void:
	preload("res://scripts/travel/travel_chrome.gd").full_capture = true
	call_deferred("run")

func _prepare(id: String, action: String, party: String, index: int) -> void:
	_state.reset_run()
	var recruit: String = RECRUIT.get(id, "")
	var wants_recruit := party.begins_with("+") or party.ends_with(" lost")
	var protagonist: String = "ranger" if id == "jack" else BATCH.ROLES[index % 3]
	if wants_recruit and protagonist == recruit:
		protagonist = "mage" if recruit == "knight" else "knight"
	_state.choose_protagonist(protagonist)
	if not recruit.is_empty() and not wants_recruit:
		if index % 2 == 0 or action == recruit or id == "whispering_well":
			_state.recruit_companion(recruit, "QA")
		else:
			_state.lose_companion(recruit, "QA")
	if action in BATCH.ROLES and action not in _state.party_roles:
		_state.recruit_companion(action, "QA")
	_state.gold = 200
	_state.active_card_id = id
	if action == "witnessless":
		for role in BATCH.ROLES:
			_state.lose_companion(role, "QA")
	if action.begins_with("scarred"):
		_state.add_rescue_scar("knight")
		_state.add_rescue_scar("ranger")
	if action.begins_with("riskbound"):
		_state.wizard_wagers_accepted = 2
	if action == "bribe_scar":
		_state.add_rescue_scar("ranger")
	if action == "scar":
		_state.add_rescue_scar("knight")
	if action == "burn_debt":
		_state.wizard_debt_active = true
	if action.ends_with("_kept"):
		_state.set_event_outcome("moon_seal", "kept")
	if id == "last_camp" and action == "rescue_gold":
		_state.record_castle_fact(_state.CASTLE_FACT_MARCH, "ash_rest")
	if id == "bone_tax" and action == "gold":
		_state.record_castle_fact(_state.CASTLE_FACT_RATIONS, "dead_rations")
	if action != "pay_refund":
		_fill_pools(action)

func _fill_pools(action: String) -> void:
	if action in FILL_RELICS:
		for id in _state.get_available_artifact_ids():
			_state.add_artifact(id)
	if action in FILL_UPGRADES:
		while not _state.add_extra_upgrade_to_least_developed_role().is_empty():
			pass

func _button(event: Node, id: String, choice: String) -> Button:
	if id == "whispering_well":
		return {"accept": event.accept_button, "pay": event.pay_button, "leave": event.leave_button}[choice]
	if choice == "leave":
		return event.leave_button
	for button in event.find_children("*", "Button", true, false):
		for connection in button.get_signal_connection_list("pressed"):
			var call: Callable = connection.callable
			if call.get_method() == "_resolve_" + id and call.get_bound_arguments() == [choice]:
				return button
	return null

func _seed_reveal(action: String) -> void:
	var target := 0 if action == "reveal_gold" else (1 if action.begins_with("reveal_relic") else 2)
	for candidate in range(100):
		seed(candidate)
		if randi_range(0, 2) == target:
			seed(candidate)
			return
	assert(false, "RNG fixture missing")

func _wait_for(path: String, overlay: bool) -> CanvasLayer:
	var deadline := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < deadline:
		var view := root.get_node_or_null("TravelTransition") as CanvasLayer
		if overlay and view != null:
			return view
		if not overlay and current_scene != null and current_scene.scene_file_path == path and view == null:
			var transition := root.get_node_or_null("SceneTransition")
			if transition == null or not bool(transition.get("_busy")):
				return null
		await process_frame
	push_error("Batch 03 route timed out: " + path)
	quit(1)
	return null

func _economy() -> Array:
	return [_state.gold, _state.party_hp_bonus, _state.party_damage_bonus,
		_state.party_roles.duplicate(), _state.artifact_ids.duplicate(), _state.hero_upgrade_ids.duplicate(),
		_state.wizard_debt_active, _state.cards_resolved, _state.whispering_well_resolved,
		_state.rescue_scar_roles.duplicate()]

func _check_effect(id: String, action: String, before: Array, after: Array) -> bool:
	var gold := {
		"black_altar": {"rescue_gold": -35, "abandon_loot": 40},
		"chained_prisoner": {"loot_recruitment": 25, "mentor": -25, "chains_empty": 35, "loot": 25},
		"jack": {"recruited": -25},
		"whispering_well": {"rescue_gold": -25, "pay_relic": -25, "pay_upgrade": -25},
		"last_camp": {"rescue_gold": -30, "abandon_loot": 40},
		"ash_rest": {"loot": 20},
		"bone_tax": {"gold": -20},
		"faceless_card": {"reveal_gold": 60, "reveal_relic_empty": 35, "reveal_upgrade_empty": 35,
			"bribe": -30, "bribe_scar": -15, "burn_gold": 20, "witnessless": 50, "scarred_empty": 35, "riskbound_empty": 35},
		"moon_seal": {"keep": 10, "sell": 30},
		"echo_crypt": {"empty_kept": 35, "empty_plain": 35, "gold_kept": 40, "gold_plain": 25},
	}
	var hp := {
		"black_altar": {"knight": -20, "ranger": -15, "mage": -20},
		"chained_prisoner": {"chains_relic": -15, "chains_empty": -15, "loot": -10},
		"whispering_well": {"gift_upgrade": -15},
		"bone_tax": {"blood": -15, "force": -25},
		"moon_seal": {"burn": -10},
		"echo_crypt": {"relic_forced": -15, "listen_kept": -5, "listen_plain": -15},
	}
	assert(int(after[0]) - int(before[0]) == int(gold.get(id, {}).get(action, 0)), id + ":" + action + " gold")
	assert(is_equal_approx(float(after[1]) - float(before[1]), float(hp.get(id, {}).get(action, 0))), id + ":" + action + " HP")
	var damage := 1.5 if id == "echo_crypt" and action.begins_with("listen") else (1.0 if id == "moon_seal" and action == "burn" else 0.0)
	assert(is_equal_approx(float(after[2]) - float(before[2]), damage))
	var expected_artifact := action in ["chains_relic", "pay_relic", "reveal_relic", "scarred_relic", "relic_kept", "relic_forced"]
	assert(after[4].size() == before[4].size() + int(expected_artifact))
	var expected_upgrade := action in BATCH.ROLES or action in ["mentor", "gift_upgrade", "pay_upgrade", "force", "bribe", "bribe_scar", "reveal_upgrade", "riskbound_upgrade"]
	assert(after[5].size() == before[5].size() + int(expected_upgrade))
	assert(not after[6] and int(after[7]) == 1)
	assert(bool(after[8]) == (id == "whispering_well"))
	var scars := action == "rescue_blood" or (action == "recruit" and id in ["ash_rest", "chained_prisoner"])
	assert(after[9].size() == before[9].size() + int(scars))
	return true

func _check_jack_plates() -> bool:
	var scene := BATCH.scene_for("jack")
	for path: String in [scene.phases.entry, scene.phases.treatment, scene.states.passed.overlay, scene.states.token.overlay]:
		var image: Image = (load(BATCH.ROOT.path_join(scene.folder).path_join(path)) as Texture2D).get_image()
		if path != scene.states.token.overlay:
			assert(image.get_used_rect().size.y <= 80, path + " dog exceeds the shelter scale")
		var body := image.get_region(Rect2i(300, 420, 145, 124)).get_used_rect()
		assert(body.size.y >= 46 and body.size.y <= 80, path + " incorrect visible dog height")
		assert(absi(420 + body.end.y - 523) <= 9, path + " dog lost contact with the shelter floor")
	return true

func _check_legacy_frame(view: CanvasLayer, context: Dictionary, time: float) -> bool:
	view.elapsed = time
	view.update_frame()
	var state := BATCH.action_for(context.resolved_card_id, context.visual_action, context.party_roles)
	var scene := BATCH.scene_for(context.resolved_card_id)
	var has_join: bool = str(state.party).begins_with("+")
	var waiting: bool = has_join and time < float(scene.handoff[1])
	var expected_count: int = context.party_roles.size() + int(context.jack_companion) - int(waiting)
	assert(view.role_ids == context.party_roles)
	assert(view.panorama.actor_metrics.size() == expected_count)
	var ranger_height := 0.0
	var jack_height := 0.0
	for actor: Dictionary in view.panorama.actor_metrics:
		var height := float(actor.height)
		if actor.role == "jack":
			jack_height = height
		else:
			assert(height >= 76.0 and height <= 290.0, context.resolved_card_id + " adult outside frame scale")
			if context.resolved_card_id == "whispering_well" and has_join and is_equal_approx(time, 1.15) and actor.role == "mage":
				assert(height >= 145.0, "The emerging mage must keep the scale of the well landing")
			if actor.role == "ranger":
				ranger_height = height
	if jack_height > 0.0:
		assert(ranger_height > 0.0 and jack_height >= ranger_height * 0.42 and jack_height <= ranger_height * 0.64)
	for i in range(view.actors.size()):
		var actor: AnimatedSprite2D = view.actors[i]
		if actor.visible:
			var sole: float = view.panorama.soles[view.role_ids[i]][actor.frame]
			assert(is_equal_approx(actor.position.y + (sole - 48.0) * actor.scale.y, view.contacts[i].y))
			assert(actor.get_index() > view.ground_fx.get_index() and actor.get_index() < view.panorama.planes.Foreground.get_index())

	return true

func _check_legacy(context: Dictionary) -> bool:
	# Direct F6-style view: keep the original four frame/scale/sole assertions
	# without routing, resolving or saving the committed event a second time.
	var legacy: CanvasLayer = (load(TRAVEL) as PackedScene).instantiate()
	legacy.name = "Batch03LegacyProbe"
	legacy.context = context.duplicate(true)
	root.add_child(legacy)
	legacy.set_process(false)
	var passed: bool = legacy.available and not legacy.use_cinematic_v5 and legacy.panorama != null
	if passed:
		for time in [0.65, 1.15, 2.50, 3.55]:
			if not _check_legacy_frame(legacy, context, time):
				passed = false
				break
	legacy.free()
	return passed

func _check_v5_frame(view: CanvasLayer, film: Node2D, context: Dictionary, time: float, joining: String) -> bool:
	view.elapsed = time
	view.update_frame()
	var id: String = context.resolved_card_id
	var label := "%s:%s @ %.2f" % [id, context.visual_action, time]
	var after := time >= V5.HANDOFF
	var expected: Array = context.party_roles.duplicate()
	if not after and joining in expected:
		expected.erase(joining)
	assert(film.roles == context.party_roles and film.actors.size() == context.party_roles.size(), label + " exact party")
	assert(film.visible_roles.size() == expected.size(), label + " exact visible actor count")
	assert(is_equal_approx(film.elapsed, time), label + " movie follows clock")
	var camera: Transform2D = film.world.transform
	assert(camera.origin.x <= 0.01 and camera.origin.y <= 0.01 and camera.origin.x + 1280 * camera.x.length() >= 1279.9 and camera.origin.y + 720 * camera.y.length() >= 719.9, label + " camera covers frame")
	for role: String in context.party_roles:
		var actor: Sprite2D = film.actors.get(role)
		assert(is_instance_valid(actor) and actor.texture != null, label + " missing actor " + role)
		assert(actor.visible == (role in expected) and actor.visible == (role in film.visible_roles), label + " exact visible identity")
		var foot: Vector2 = film.party_feet[role]
		var info: Dictionary = film.current_frame[role]
		var height: float = info.height
		var bounds := VIS.logical_image(actor.texture).get_used_rect()
		assert(foot.is_finite() and actor.scale.is_finite() and actor.scale.y > 0.0 and is_equal_approx(actor.scale.x, actor.scale.y), label + " valid uniform projection")
		assert(info.clip != "death" and bounds.has_area() and actor.centered, label + " living authored pose")
		# V5 uses a metric ground plane, not the V4 pixel-height table.
		# Elevated altar/well anchors retain their landing stature.
		var support := foot.y
		if id == "black_altar" and (role == joining or role == film.order[0]):
			support = maxf(support, float(film.profile.elevated_support))
		if id == "whispering_well" and role == joining:
			support = maxf(support, float(film.profile.recruit_ground_y))
		var pixels_per_meter := maxf(1.0, (support - float(film.profile.horizon)) * float(film.profile.ppm_per_y))
		assert(is_equal_approx(height, float(V5.STATURE_M[role]) * pixels_per_meter), label + " adult ground scale")
		assert(height > 0.0 and height * camera.x.length() <= 390.0, label + " adult not oversized in native frame")
		if actor.visible and time in [2.50, 3.55]:
			assert(height * camera.x.length() >= 76.0, label + " adult not undersized at interaction")
		var body_reference := height / actor.scale.y
		var other_reference: float = film.side_heights[role] if id == "whispering_well" else film.rear_heights[role]
		assert(is_equal_approx(body_reference, float(film.walk_heights[role])) or is_equal_approx(body_reference, other_reference), label + " actual sprite uses authored body reference")
		assert(absf(actor.position.y + (float(bounds.end.y) - 48.0) * actor.scale.y - foot.y) < 0.03, label + " actual frame sole")
		assert(actor.z_index == 30 + int(foot.y) and actor.z_index > film.plate.z_index, label + " depth order")
		if is_instance_valid(film.foreground):
			assert(actor.z_index < film.foreground.z_index, label + " foreground occlusion")
		if id == "whispering_well" and role == joining and after:
			assert(height >= 145.0, label + " emerging Mage retains landing scale")
	if not joining.is_empty() and joining != "jack":
		assert(is_instance_valid(film.waiting_layer) and film.waiting_layer.visible == not after, label + " no duplicated waiting recruit")
	var has_jack: bool = context.jack_companion
	assert(is_instance_valid(film.jack) == has_jack, label + " exact committed companion")
	if has_jack:
		var dog: Sprite2D = film.jack
		assert(dog.visible == ("ranger" in expected and (id != "jack" or after)), label + " Jack joins only at handoff")
		var dog_foot: Vector2 = film.jack_shadow.position
		var dog_bounds := VIS.logical_image(dog.texture).get_used_rect()
		var dog_ppm := maxf(1.0, (dog_foot.y - float(film.profile.horizon)) * float(film.profile.ppm_per_y))
		assert(is_equal_approx(film.jack_body_px, 56.0) and absf(dog.scale.y * 56.0 - dog_ppm * 0.95) < 0.02, label + " adult dog at same depth")
		assert(absf(dog.position.y + (float(dog_bounds.end.y) - 48.0) * dog.scale.y - dog_foot.y) < 0.03, label + " Jack sole")
		assert(dog.z_index == 30 + int(dog_foot.y), label + " Jack depth order")
	return true

func run() -> void:
	_render = DisplayServer.get_name() != "headless"
	if not _render:
		# The real SceneTransition awaits a draw that the dummy renderer never emits.
		# Only this logic-only harness supplies the signal; native still uses real draws.
		process_frame.connect(func() -> void: RenderingServer.frame_post_draw.emit())
	_dest = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "res://.tmp/batch03"
	DirAccess.make_dir_recursive_absolute(_dest)
	Engine.time_scale = 10.0
	_state = root.get_node("RunState")
	# Load only after autoload registration (RunSaveService depends on RunState).
	var save_service := load("res://scripts/core/run_save_service.gd") as Script
	assert(_check_jack_plates())
	var cases := QA.cases()
	var counted := 0
	for entry in HUB.entries():
		if entry.get("batch") == 3:
			counted += int(entry.case_count)
	assert(counted == 72 and cases.size() == 72)
	for index in range(cases.size()):
		var id: String = cases[index][0]
		var action: String = cases[index][1]
		var state: Dictionary = BATCH.scene_for(id).states[action]
		_prepare(id, action, state.party, index)
		var event_path := WELL if id == "whispering_well" else EVENT
		change_scene_to_file(event_path)
		await _wait_for(event_path, false)
		var event := current_scene
		var button := _button(event, id, state.choice)
		assert(button != null and not button.disabled, id + ":" + action + " button unavailable")
		if action == "pay_refund":
			_fill_pools(action)
		var before := _economy()
		if action.begins_with("reveal_"):
			_seed_reveal(action)
		button.pressed.emit()
		var result := _economy()
		button.pressed.emit()
		assert(_economy() == result, "Repeated button must preserve result")
		assert(event.travel_context.get("visual_action") == action, id + ":" + action)
		if id in ["whispering_well", "black_altar"]:
			assert(event.travel_context.outcome_id == action and _state.get_event_outcome(id) == action, id + " choice committed before Travel")
		event.continue_button.pressed.emit()
		event.continue_button.pressed.emit()
		var view := await _wait_for("", true)
		assert(view != null and view.available, id + ":" + action + " panorama unavailable")
		view.set_process(false)
		assert(view.context.visual_action == action)
		assert(view.context.party_roles == _state.party_roles)
		assert(bool(view.context.jack_companion) == _state.has_jack_companion())
		var after := _economy()
		assert(_check_effect(id, action, before, after))
		assert(_check_legacy(view.context), id + ":" + action + " legacy V4 geometry")
		assert(_economy() == after)
		var film: Node2D = view.get(V5_BY_CARD[id])
		assert(view.use_cinematic_v5 and is_instance_valid(film) and film.available and view.panorama == null, id + ":" + action + " production V5, no fallback")
		assert(film.scene_id == id and film.action == action and is_equal_approx(view.duration(), V5.DURATION))
		var joining: String = str(state.party).substr(1) if str(state.party).begins_with("+") else ""
		if joining == "jack animal":
			joining = "jack"
		assert(film.joining == ("" if joining == "jack" else joining))
		for time in V5_SAMPLE_TIMES:
			assert(_check_v5_frame(view, film, view.context, time, joining))
			if _render and time in V5_CAPTURE_TIMES:
				await RenderingServer.frame_post_draw
				var file := _dest.path_join("%02d_%s_%s_%03d.jpg" % [index + 1, id, action, roundi(time * 100)])
				var image := root.get_texture().get_image()
				assert(image.get_size() == Vector2i(1280, 720) and image.save_jpg(file, 0.91) == OK)
			assert(_economy() == after)
		paused = true
		var clock: float = view.elapsed
		view._process(0.9)
		assert(view.elapsed == clock)
		paused = false
		var finishes := [0]
		view.finished.connect(func(): finishes[0] += 1)
		if index % 3 == 0:
			var skip := InputEventKey.new()
			skip.pressed = true
			skip.keycode = KEY_ESCAPE
			view._input(skip)
			view._input(skip)
		elif index % 3 == 1:
			view.skip_button.pressed.emit()
			view.skip_button.pressed.emit()
		else:
			view.elapsed = view.duration() - 0.03
			view.set_process(true)
		await _wait_for(TABLE, false)
		assert(finishes[0] == 1 and _economy() == after)
		var save: RefCounted = save_service.new()
		var snapshot: Dictionary = save.snapshot(_state)
		assert(save.validate(snapshot, _state))
		assert(not snapshot.state.has("visual_action") and not snapshot.state.has("batch_03_action"))
		assert(save.apply_slot(_state, snapshot))
		if id in ["whispering_well", "black_altar"]:
			assert(snapshot.state.event_outcomes.get(id) == action and _state.get_event_outcome(id) == action, id + " choice after Travel and reload")
		change_scene_to_file(TABLE)
		await process_frame
		await process_frame
		assert(not root.has_node("TravelTransition") and _economy() == after)
		print("BATCH03_ROUTE_PASS: " + id + ":" + action)
	# The last route returns during the deal. Use the same mixer drain as Save & Exit.
	await current_scene.get_node("TableAudio").release_for_exit()
	print("BATCH03_%s_PASS: %d/%d live V5 Event → Travel → Table routes; %d legacy V4 samples; %d V5 samples; %d native frames" % ["NATIVE" if _render else "HEADLESS", cases.size(), cases.size(), cases.size() * 4, cases.size() * V5_SAMPLE_TIMES.size(), cases.size() * V5_CAPTURE_TIMES.size() if _render else 0])
	quit(0)
