extends "res://scripts/dev/court_redirect133_smoke.gd"
## Actual F6 option B does not leak to A or the ordinary Court route.
func _run() -> void:
	change_scene_to_file(HUB)
	var hub:=await _wait_hub()
	if not _check(is_instance_valid(hub),"hub startup"):
		quit(1)
		return
	var session: Node=hub.session
	for key: String in FIXTURE.CASES:
		_search(hub,"court133")
		if not _check(_choose(hub,"court133:"+key),"actual fixed entry "+key):
			quit(1)
			return
		_check(hub._variant.visible and hub._variant.item_count==2,"A/B choice")
		hub._variant.select(1)
		hub._launch.pressed.emit()
		var b:=await _wait_fixture(key)
		if not _check(is_instance_valid(b),"B launch"):
			quit(1)
			return
		_check(b.court_verdict_controller.get_meta("qa_court_seal127_mode","")=="candidate","B explicit opt-in")
		_check(b.combat_plan_controller.editable() and not b.combat_started,"real preparation")
		var old_id:=b.get_instance_id()
		_key(session,KEY_F9)
		for i in range(300):
			await process_frame
			if not is_instance_valid(b): break
		b=await _wait_fixture(key)
		if not _check(is_instance_valid(b) and b.get_instance_id()!=old_id,"B F9 replay"):
			quit(1)
			return
		_check(b.court_verdict_controller.get_meta("qa_court_seal127_mode","")=="candidate","B preserved")
		_key(session,KEY_F10)
		hub=await _wait_hub()
		if not _check(is_instance_valid(hub),"F10 return"):
			quit(1)
			return
		_search(hub,"court133")
		_check(_choose(hub,"court133:"+key),"A entry")
		hub._variant.select(0)
		hub._launch.pressed.emit()
		b=await _wait_fixture(key)
		if not _check(is_instance_valid(b),"A launch"):
			quit(1)
			return
		_check(not b.court_verdict_controller.has_meta("qa_court_seal127_mode"),"A has no opt-in")
		_key(session,KEY_F10)
		hub=await _wait_hub()
		if not _check(is_instance_valid(hub),"A return"):
			quit(1)
			return
	_search(hub,"")
	_check(_choose(hub,"card:court_of_the_mute"),"ordinary Court")
	hub._launch.pressed.emit()
	for i in range(120):
		await process_frame
	var b:=current_scene as Control
	_check(is_instance_valid(b) and not b.has_node("CourtRedirect133Fixture") and not b.court_verdict_controller.has_meta("qa_court_seal127_mode"),"ordinary route opt-out")
	print("COURT134_HUB_", "PASS" if failures==0 else "FAIL", " checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
