extends "res://scripts/dev/battery_damage_pressure_audit.gd"
## Actual F6 launch, terminal result, F9 and back to Hub, all coefficients
## and both formations in a single isolated QA session.
func _wait_new(path: String, different: int) -> Control:
	for frame in range(180):
		await _frame()
		if is_instance_valid(current_scene) and current_scene.scene_file_path==path and current_scene.get_instance_id()!=different:
			await _frame()
			return current_scene as Control
	_check(false,"fresh replay scene")
	return null

func _inspect(b: Control,factor: int,formation: int) -> void:
	_check(b!=null and b.original_art_ready and b.isolated_encounter_review and b.preview_selected,"actual isolated original B")
	if b==null:
		return
	var h: Node2D=b.diversity_hazard
	_check(h.variant=="b" and is_equal_approx(h._battery_damage_multiplier(),float(factor)/100.0)
		and h.warnings==0 and h.resolves==0 and h.hits==0 and h.cycles.is_empty(),"correct factor and fresh hazard")
	_check(b.enemy_formation_variant==formation and b.combat_plan_controller.editable() and not b.combat_started,"correct editable formation")
	_check(not state.has_active_card() and state.cards_resolved==0 and state.gold==200 and save.shared.path.is_empty(),"no live campaign or save")
	if factor!=170:
		_check(h.pressure_contacts.is_empty() and b.deal_label.text.contains(b._factor_label()),"candidate label and clean contact proof")

func _run() -> void:
	if DisplayServer.get_name()!="headless":
		quit(2)
		return
	state=root.get_node("RunState")
	save=load("res://scripts/core/run_save_service.gd")
	change_scene_to_file(HUB)
	var hub:=await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session=hub.session
	var routes: Dictionary={}
	for entry: Dictionary in hub.get_entries():
		for factor: int in FACTORS:
			if entry.id==DAMAGE_ROUTES[factor]:
				routes[factor]=entry
	_check(routes.size()==3,"three catalog entries present")
	if routes.size()!=3:
		quit(1)
		return
	var starts: Dictionary={}
	for formation in [0,1]:
		for factor: int in FACTORS:
			var entry: Dictionary=routes[factor].duplicate(true)
			entry.variant=formation
			hub._open_act("АКТ I")
			hub._show_group("БОЙ")
			var search: LineEdit=hub.get_node("Search")
			search.text=entry.id
			search.text_changed.emit(search.text)
			var visible: Array=hub.get_visible_entries()
			_check(visible.size()==1 and visible[0].id==entry.id,"real F6 exact-ID search")
			if visible.size()!=1 or visible[0].id!=entry.id or hub._launch.disabled:
				quit(1)
				return
			hub._apply_control_values({"roles":["knight","ranger"],"gold":200,"upgrades":false,"recruitment":true})
			hub._variant.select(formation)
			seed(CASE_SEED)
			search.text_submitted.emit(search.text)
			_check(session.last_entry.get("id", "")==entry.id and session.last_entry.get("variant")==formation,"real F6 search Enter launch")
			var b:=await _wait_scene(entry.scene) as Control
			if b==null:
				quit(1)
				return
			_inspect(b,factor,formation)
			var opened:=_snapshot(b)
			if not starts.has(formation):
				starts[formation]=opened
			_check(starts[formation]==opened,"actual resource stats and placement unchanged across routes")
			b.combat_plan_controller.start_planned_battle()
			for frame in range(60*180):
				await _frame()
				if b.battle_finished:
					break
			_check(b.battle_finished and not b.diversity_hazard.running and b.diversity_hazard.visual_discharges==b.diversity_hazard.resolves,"real natural finish")
			if factor!=170:
				_check(b.result_subtitle.text.contains(b._factor_label()) and b.diversity_hazard.pressure_contacts.size()==b.diversity_hazard.hits,"actual labelled result and contact accounting")
			var instance:=b.get_instance_id()
			session.replay()
			b=await _wait_new(entry.scene,instance)
			if b==null:
				quit(1)
				return
			_inspect(b,factor,formation)
			_check(_snapshot(b)==opened and session.last_entry.id==entry.id and session.last_entry.variant==formation,"F9 preserves isolated factor and resets preparation")
			session.return_to_hub()
			hub=await _wait_scene(HUB)
			_check(is_instance_valid(hub),"actual F10 return")
			if not is_instance_valid(hub):
				quit(1)
				return
	print("BATTERY_DAMAGE_ROUTE_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"routes":6,"replays":6}))
	quit(0 if failures==0 else 1)
