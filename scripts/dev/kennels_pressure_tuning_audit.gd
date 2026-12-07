extends "res://scripts/dev/kennels_tactical_audit.gd"
## Full factorial comparison on frozen pre-III builds and both layouts.
## Each case launches a real F6 scene; no after-start edits.
var boost := 0
var hunter_role := ""

func _reference_opening(b: Control, policy: String) -> void:
	super._reference_opening(b,"default")
	hunter_role = ""
	if policy != "staged":
		return
	var c: Node = b.combat_plan_controller
	var h: Node2D = b.kennels_tactics
	# Knight (or Ranger in a ranged duo) keeps fighting the hounds.
	# The remaining hero, or a solo protagonist, goes after the handler only
	# after their own first kill, with the native 5-second timeout.
	hunter_role = "mage" if c.plans.has("mage") else ("ranger" if c.plans.has("ranger") else "knight")
	var first := PRESETS.step("assault","nearest","personal_kill",5)
	var next := PRESETS.step("hunt","support")
	next.target = weakref(h.handler)
	next.spawn_slot = c.first_wave_enemies.find(h.handler)
	c.plans[hunter_role].orders.assign([first,next])
	var clean := next.duplicate()
	clean.target = handler_name
	actual_orders[hunter_role] = [first.duplicate(),clean]

func _kennels_case(p: Dictionary, formation: int, policy: String) -> Dictionary:
	var row: Dictionary = await super._kennels_case(p,formation,policy)
	if row.is_empty():
		return row
	row.hound_hp_percent = boost
	row.hunter_role = hunter_role
	var original: UnitData = load("res://resources/units/bone_raider.tres")
	_check(is_equal_approx(original.max_hp,62.0),"shared original dog resource unchanged")
	if policy == "staged":
		_check(row.history.has(hunter_role),"staged hunter executed")
		for stage in row.history.get(hunter_role,[]):
			if stage.kind == "start" and stage.stage == 2:
				_check(stage.assigned == row.handler,"actual delayed assignment to handler")
	return row

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or DisplayServer.get_name() != "headless" or not OS.get_user_data_dir().begins_with("/tmp/misdeal-kennels58-") or str(args[1]) not in ["0","25","50"]:
		push_error("KENNELS_PRESSURE_FAIL: isolated headless output and 0/25/50 required")
		quit(2)
		return
	boost = int(args[1])
	var fixture = JSON.parse_string(FileAccess.get_file_as_string(TACTICAL_FIXTURE))
	if not fixture is Dictionary or fixture.profiles.size() != 27:
		quit(2)
		return
	state = root.get_node("RunState")
	save = load("res://scripts/core/run_save_service.gd")
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session = hub.session
	var route := KENNELS_ROUTE if boost == 0 else "diversity58:kennels_hp_"+str(boost)
	for entry: Dictionary in hub.get_entries():
		if entry.id == route: entries["kennels"] = entry
	_check(entries.size()==1,"actual isolated pressure route")
	if entries.size()!=1:
		quit(1)
		return
	health_mode = "carried"
	for p: Dictionary in fixture.profiles:
		source = p.source
		_check(source.slot==2 and p.next_slot==3 and not source.failed and not source.boss,"real pre-III source")
		for formation in [0,1]:
			for policy in ["default","staged"]:
				var row := await _kennels_case(p,formation,policy)
				if row.is_empty():
					quit(1)
					return
				results.append(row)
	_check(results.size()==108,"all 27 profiles x 2 formations x 2 policies")
	_check(kennel_contact_hits>0 and kennel_contact_hits==kennel_correct_contacts,"all real enemy contacts match original pose")
	_check(caption_samples>0 and caption_rects>0,"caption observations")
	var summary := {"hound_hp_percent":boost,"cases":results.size(),"profiles":fixture.profiles.size(),"checks":checks,"failures":failures,"contact_hits":kennel_contact_hits,"correct_contacts":kennel_correct_contacts,"caption_rects":caption_rects,"caption_body_intersections":caption_body_intersections,"caption_owner_errors":caption_owner_errors}
	var file := FileAccess.open(args[0],FileAccess.WRITE)
	if file==null:
		quit(1)
		return
	file.store_string(JSON.stringify({"summary":summary,"cases":results})+"\n")
	file.close()
	print("KENNELS_PRESSURE_RESULT "+JSON.stringify(summary))
	quit(0 if failures==0 else 1)
