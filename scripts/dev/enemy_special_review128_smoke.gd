extends SceneTree
## Exercise the real QA hub controls and session. Never writes the player profile.
const HUB := "res://scenes/dev/qa_hub.tscn"
const REVIEW := preload("res://scripts/dev/enemy_special_review128.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, message: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("REVIEW128: "+message)
	return ok

func _wait_hub() -> Node:
	for i in range(180):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == HUB and is_instance_valid(current_scene.session):
			return current_scene
	return null

func _wait_battle(entry: Dictionary, review_required: bool) -> Control:
	for i in range(180):
		await process_frame
		if not is_instance_valid(current_scene) or current_scene.scene_file_path != entry.scene:
			continue
		var b: Control = (current_scene.get("battle") as Control) if entry.get("road_mode","") == "battle" else current_scene as Control
		if is_instance_valid(b) and (not review_required or b.has_node("EnemySpecialReview128")):
			return b
	return null

func _verify_flags(b: Control, kind: String, mode: String) -> void:
	var candidate := mode == "candidate"
	_check(bool(b.units_layer.get_meta("qa_firepot_ground125",false)) == (candidate and kind == "road"),"firepot flag isolated")
	if is_instance_valid(b.shepherd_whistle_controller):
		for lamb: BattleUnit in b.shepherd_whistle_controller.lambs:
			_check(bool(lamb.get_meta("qa_lamb_floor_rush124",false)) == (candidate and kind == "whistle"),"lamb flag isolated")
	if is_instance_valid(b.court_verdict_controller):
		_check(str(b.court_verdict_controller.get_meta("qa_court_seal127_mode","")) == (mode if kind == "court" else ""),"court flag isolated")

func _run() -> void:
	change_scene_to_file(HUB)
	var hub := await _wait_hub()
	if not _check(is_instance_valid(hub),"hub startup"):
		quit(1)
		return
	var session: Node = hub.session
	var entries := {}
	for row: Dictionary in hub.get_entries():
		entries[row.id] = row
	for key: String in REVIEW.CASES:
		var spec: Dictionary = REVIEW.CASES[key]
		var id := "review128:"+key
		if not _check(entries.has(id),"entry "+id):
			continue
		for mode: String in ["baseline","candidate"]:
			var entry: Dictionary = entries[id].duplicate(true)
			entry.variant = mode
			# Select the actual entry and A/B control, then press the real launch handler.
			var index: int = -1
			for i in range(hub._entries.size()):
				if hub._entries[i].id == id:
					index = i
					break
			if not _check(index >= 0,"entry index"):
				continue
			hub._select(index)
			_check(hub._party.disabled and not hub._gold.editable and not hub._seed.editable and hub._variant.visible,"fixed options in UI")
			hub._variant.select(0 if mode == "baseline" else 1)
			hub._launch_selected()
			var b := await _wait_battle(entry,true)
			if not _check(is_instance_valid(b),"launch "+key+" "+mode+": "+session.error_message):
				quit(1)
				return
			var helper := b.get_node("EnemySpecialReview128")
			_check(helper.case_id == key and helper.mode == mode,"correct fixed fixture")
			_check(session.last_options.roles == spec.roles and session.last_options.seed == spec.seed,"fixed roles and seed")
			_check(b.combat_plan_controller.editable() and not b.combat_started,"real player-controlled plan ready")
			_verify_flags(b,spec.kind,mode)
			if spec.kind == "road":
				b.combat_plan_controller.start_planned_battle()
				for i in range(3600):
					await process_frame
					if b.battle_finished or helper.wave2_prepared or not helper.setup_error.is_empty():
						break
				_check(helper.wave2_prepared and b.wave_intermission and helper.setup_error.is_empty(),"real wave II with legal layout")
				_verify_flags(b,spec.kind,mode)
			if mode == "candidate":
				var old_id: int = b.get_instance_id()
				session.replay()
				for i in range(180):
					await process_frame
					if not is_instance_valid(b):
						break
				b = await _wait_battle(entry,true)
				_check(is_instance_valid(b) and b.get_instance_id() != old_id,"F9 recreates fixed fixture")
				if is_instance_valid(b):
					_verify_flags(b,spec.kind,mode)
			session.return_to_hub()
			hub = await _wait_hub()
			if not _check(is_instance_valid(hub),"return to hub"):
				quit(1)
				return
		# A normal entry must not inherit any experimental flags or fixed options.
		var normal: Dictionary = entries[spec.scene]
		var normal_options := {"roles":["knight","ranger","mage"],"gold":175,"seed":713,"upgrades":false}
		if not _check(session.launch_entry(normal,normal_options),"normal launch"):
			quit(1)
			return
		var ordinary := await _wait_battle(normal,false)
		if not _check(is_instance_valid(ordinary),"normal battle"):
			quit(1)
			return
		_check(not ordinary.has_node("EnemySpecialReview128") and session.last_options.gold == 175,"ordinary options and helper isolated")
		_verify_flags(ordinary,"","")
		session.return_to_hub()
		hub = await _wait_hub()
		if not _check(is_instance_valid(hub),"return after ordinary battle"):
			quit(1)
			return
	print("REVIEW128_", "PASS" if failures==0 else "FAIL", " checks=", checks, " failures=", failures)
	quit(0 if failures==0 else 1)
