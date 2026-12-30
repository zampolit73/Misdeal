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


func _run():
	change_scene_to_file(HUB)
	var hub=await _wait_hub()
	var session=hub.session
	for y in [1.0,0.0]:
		for x in [458.595,444,436,428,420,410,395,380,360,335,310,270,220]:
			_search(hub,"court133")
			_choose(hub,"court133:negative")
			hub._launch.pressed.emit()
			var b=await _wait_fixture("negative")
			if not is_instance_valid(b): quit(1);return
			var court=b.court_verdict_controller
			for u:BattleUnit in b.units:
				if u.team!=0: continue
				var dest=Vector2(513,464+7*y) if u.visual_role=="mage" else Vector2(x,471-7*y)
				assert(u._clamp_to_placement_regions(dest).is_equal_approx(dest))
				u.position=dest
				u.z_index=int(u.position.y)
			for u:BattleUnit in b.units:
				if u.team==0:assert(not u._overlaps_friendly_unit())
			b.combat_plan_controller.ui.refresh_board()
			for i in range(60):await process_frame
			b.combat_plan_controller.ui.start_button.pressed.emit()
			var phases=[]
			var prior=""
			var prev=[]
			for i in range(3600):
				await process_frame
				if b.battle_finished:break
				if court.phase=="active" and prior=="warning":
					phases.append([i,court.marked_hero.visual_role,prev.duplicate(),court.bailiff_redirects])
				prior=court.phase
				prev.clear()
				for u in court.bailiffs:
					if u.alive and is_instance_valid(u.target) and u.target.alive:prev.append(u.target.visual_role)
			print("COURTTEST ",x," ",y," ",b.battle_finished," ",root.get_node("RunState").last_battle_won," ",court.bailiff_redirects," ",phases)
			_key(session,KEY_F10)
			hub=await _wait_hub()
	quit()
