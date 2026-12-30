extends SceneTree
## Test actual searchable F6 entries, real start button, legal target changes and replay.
const HUB := "res://scenes/dev/qa_hub.tscn"
const FIXTURE := preload("res://scripts/dev/court_redirect133_fixture.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, message: String) -> bool:
	checks+=1
	if not ok:
		failures+=1
		push_error("COURT133: "+message)
	return ok

func _wait_hub() -> Node:
	for i in range(300):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path==HUB and is_instance_valid(current_scene.session):
			return current_scene
	return null

func _wait_fixture(key: String) -> Control:
	for i in range(300):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.has_node("CourtRedirect133Fixture"):
			var helper: Node = current_scene.get_node("CourtRedirect133Fixture")
			if helper.case_id==key:
				return current_scene as Control
	return null

func _key(session: Node, code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode=code
	event.pressed=true
	session._input(event)

func _search(hub: Node, query: String) -> void:
	hub._search.text=query
	hub._search.text_changed.emit(query)

func _choose(hub: Node, id: String) -> bool:
	for i in range(hub._entries.size()):
		if hub._entries[i].id==id:
			var button: Button=hub._list.get_node_or_null("Scene"+str(i))
			if not is_instance_valid(button):
				return false
			button.pressed.emit()
			return true
	return false

func _verify_fixture(b: Control, key: String, session: Node) -> bool:
	var plan: Node=b.combat_plan_controller
	var ok := _check(b.enemy_formation_variant==1 and b.battle_wave_index==1,"fixed authored formation")
	ok=_check(plan.editable() and not b.combat_started and plan.ui.start_button.visible and not plan.ui.start_button.disabled,"real player-controlled start") and ok
	ok=_check(session.last_options.roles==["mage","knight"] and session.last_options.seed==713 and session.last_options.gold==200 and not session.last_options.upgrades,"fixed actual launch options") and ok
	ok=_check(b.combat_audio.get_qa_recording_clock_fps()==0 and not b.combat_readability_preview and not b.court_verdict_controller.has_meta("qa_court_seal127_mode"),"ordinary clock and live effects") and ok
	var heroes := {}
	for u: BattleUnit in b.units:
		if u.team==0 and u.alive:
			heroes[u.visual_role]=u
	ok=_check(heroes.size()==2 and heroes.has("knight") and heroes.has("mage"),"real Mage and Knight") and ok
	if not ok: return false
	var mage: BattleUnit=heroes.mage
	var knight: BattleUnit=heroes.knight
	var front_y: float=FIXTURE.CASES[key].y
	ok=_check(mage.position.is_equal_approx(Vector2(513.0,464.0+7.0*front_y)) and knight.position.is_equal_approx(Vector2(458.595 if key=="positive" else 442.8,471.0-7.0*front_y)),"exact verified legal positions") and ok
	ok=_check(mage.placement_enabled and knight.placement_enabled and not mage._overlaps_friendly_unit() and not knight._overlaps_friendly_unit(),"legal placement") and ok
	var mo: Array=plan.plans.mage.orders
	var ko: Array=plan.plans.knight.orders
	ok=_check(mo.size()==2 and mo[0].tactic=="defense" and mo[0].limit==12 and mo[1].tactic=="assault","actual Mage plan") and ok
	ok=_check(ko.size()==1 and ko[0].tactic==FIXTURE.CASES[key].tactic,"actual Knight plan") and ok
	if key=="negative":
		var target: BattleUnit=ko[0].target.get_ref()
		ok=_check(is_instance_valid(target) and target.visual_role=="ash_scrivener","real Hunt target") and ok
	return ok

func _fight(b: Control, key: String) -> void:
	var court: CourtVerdictController=b.court_verdict_controller
	for i in range(60):
		await process_frame
	var backdrop: TextureRect = b.battle_backdrop
	var hall := backdrop.material as ShaderMaterial
	if not _check(hall!=null and hall.shader==preload("res://shaders/court_of_the_mute.gdshader"),"D271 Court shader "+key): return
	var read_warning := false
	var read_active := false
	var old := {}
	var old_phase := court.phase
	var strict := 0
	var retained := 0
	b.combat_plan_controller.ui.start_button.pressed.emit()
	for i in range(3600):
		await process_frame
		if not is_instance_valid(b): break
		var measured: Vector3 = hall.get_shader_parameter("scales")
		if court.phase=="warning" and measured.x>0.65 and measured.x<1.0 and measured.y==0.0:
			read_warning = true
		if court.phase=="active" and measured.x==1.0 and measured.y>0.1:
			read_active = true
		var mark: BattleUnit=court.marked_hero
		if court.phase=="active" and old_phase=="warning" and is_instance_valid(mark) and mark.alive:
			for guard: BattleUnit in court.bailiffs:
				var before: BattleUnit=old.get(guard.get_instance_id()) as BattleUnit
				if guard.alive and is_instance_valid(before) and before.alive and before.visual_role=="mage" and guard.target==mark:
					if mark.visual_role=="knight":
						strict+=1
					elif before==mark:
						retained+=1
		old.clear()
		for guard: BattleUnit in court.bailiffs:
			if guard.alive and is_instance_valid(guard.target) and guard.target.alive:
				old[guard.get_instance_id()]=guard.target
		old_phase=court.phase
		if b.battle_finished: break
	_check(is_instance_valid(b) and b.battle_finished and root.get_node("RunState").last_battle_won,"real natural win "+key)
	_check(retained==(2 if key=="negative" else 0),"live Mage retained at verdict "+key+" count="+str(retained))
	_check(strict==(2 if key=="positive" else 0) and court.bailiff_redirects==(2 if key=="positive" else 0),"expected strict live-to-live result "+key+" count="+str(strict))
	_check(read_warning and read_active,"backdrop follows both phases "+key)
	_check(hall.get_shader_parameter("scales")==Vector3.ZERO,"no lingering judgement at finish "+key)
	print("COURT133_CASE ",key," strict=",strict," redirects=",court.bailiff_redirects)

func _run() -> void:
	change_scene_to_file(HUB)
	var hub:=await _wait_hub()
	if not _check(is_instance_valid(hub),"hub startup"):
		quit(1)
		return
	var session: Node=hub.session
	# Start with non-default ordinary settings, then verify they survive the fixed entries.
	hub._party.select(1)
	hub._gold.value=175
	hub._upgrades.button_pressed=true
	hub._seed.value=899
	for key: String in FIXTURE.CASES:
		_search(hub,"court133")
		if not _check(hub.get_visible_entries().size()==2 and _choose(hub,"court133:"+key),"search/select actual entry "+key):
			quit(1)
			return
		_check(hub._party.disabled and hub._party.selected==4 and not hub._gold.editable and hub._gold.value==200 and not hub._seed.editable and hub._seed.value==713 and hub._upgrades.disabled and not hub._upgrades.button_pressed,"visible fixed controls")
		hub._launch.pressed.emit()
		var b:=await _wait_fixture(key)
		if not _check(is_instance_valid(b),"real launch "+key+": "+session.error_message):
			quit(1)
			return
		if not _verify_fixture(b,key,session):
			quit(1)
			return
		await _fight(b,key)
		var old_id:=b.get_instance_id()
		_key(session,KEY_F9)
		for i in range(300):
			await process_frame
			if not is_instance_valid(b): break
		b=await _wait_fixture(key)
		if not _check(is_instance_valid(b) and b.get_instance_id()!=old_id,"F9 recreates fixture"):
			quit(1)
			return
		if not _verify_fixture(b,key,session):
			quit(1)
			return
		_key(session,KEY_F10)
		hub=await _wait_hub()
		if not _check(is_instance_valid(hub),"F10 hub return"):
			quit(1)
			return
	_search(hub,"")
	_check(_choose(hub,"card:court_of_the_mute"),"ordinary Court actual button")
	_check(not hub._party.disabled and hub._party.selected==1 and hub._gold.editable and hub._gold.value==175 and hub._upgrades.button_pressed and hub._seed.value==899,"ordinary controls restored")
	hub._launch.pressed.emit()
	for i in range(120):
		await process_frame
	var ordinary:=current_scene as Control
	_check(is_instance_valid(ordinary) and ordinary.scene_file_path=="res://scenes/battle/battle.tscn" and not ordinary.has_node("CourtRedirect133Fixture"),"normal Court has no fixture")
	_check(session.last_options.roles==["ranger"] and session.last_options.gold==175 and session.last_options.seed==899 and session.last_options.upgrades,"normal launch not overwritten")
	_key(session,KEY_F10)
	hub=await _wait_hub()
	_check(is_instance_valid(hub),"ordinary return")
	print("COURT133_", "PASS" if failures==0 else "FAIL", " checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
