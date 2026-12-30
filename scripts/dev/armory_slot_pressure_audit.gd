extends "res://scripts/dev/armory_inherited_pressure_audit.gd"
## Actual pre-slot player builds from ordinary Act I campaign routes.
## Project them into existing isolated F6 A and owner-selected B encounters.
## This does not replace a live campaign card or award campaign progress.
const SLOT_FIXTURE := "res://docs/qa/combat_diversity_47/profiles.json"
const SLOT_POLICIES := ["packed","spread_assault","spread_hunt"]
var pre_slot: Dictionary

var _slot_wildfire := preload("res://scripts/dev/armory_slot_wildfire.gd").new()

func _initialize() -> void:
	if not _slot_wildfire.begin():
		quit(1)
		return
	super._initialize()

func _finalize() -> void:
	_slot_wildfire.restore()

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ARMORY_SLOT_FAIL: "+description)

func _opening(battle: Control, policy: String) -> void:
	# Same legal separated positions for Assault and Hunt. Change only real
	# planner order for Hunt, so these pairs isolate the actual order choice.
	super._opening(battle,"spread_assault" if policy=="spread_hunt" else policy)
	if policy=="spread_hunt":
		PRESETS.apply(battle.combat_plan_controller.plans,"hunt")

func _record(candidate: String, formation: int, party: Array, policy: String) -> Dictionary:
	var row := await super._record(candidate,formation,party,policy)
	if not row.is_empty():
		row["next_slot"]=pre_slot.next_slot
		row["original_card"]=source.card
		row["origin"]=pre_slot.origin
		row["route"]=pre_slot.route
		_check(row.historic_stat_drift.is_empty(),"current prepared build has no recorded stat drift")
		_check(row.start_hp.keys().size()==party.size(),"every recorded party member entered")
		print("ARMORY_SLOT_CASE "+JSON.stringify(row))
	return row

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or DisplayServer.get_name()!="headless":
		push_error("Usage: --headless --fixed-fps 60 --script res://scripts/dev/armory_slot_pressure_audit.gd -- output.json")
		quit(1)
		return
	var fixture = JSON.parse_string(FileAccess.get_file_as_string(SLOT_FIXTURE))
	if not fixture is Dictionary or not fixture.has("profiles") or fixture.profiles.size()!=15:
		push_error("Missing authentic 15 pre-slot profiles")
		quit(1)
		return
	state=root.get_node("RunState")
	save=load("res://scripts/core/run_save_service.gd")
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session=hub.session
	for row: Dictionary in hub.get_entries():
		for key: String in ["original_a","original_b"]:
			if row.id==PRESSURE_ROUTES[key]:
				entries[key]=row
	_check(entries.size()==2,"actual existing A and selected B routes available")
	if entries.size()!=2:
		quit(1)
		return
	var pairs := 0
	health_mode="carried"
	for p: Dictionary in fixture.profiles:
		pre_slot=p
		profile=p.id
		source=p.source
		_check(source.slot+1==p.next_slot and not source.failed and not source.boss,"authentic pre-XIII checkpoint")
		var party: Array=source.party.duplicate()
		if source.build.event_outcomes.get("jack","")=="recruited":
			party.append("jack")
		for formation in [0,1]:
			for policy: String in SLOT_POLICIES:
				var a := await _record("original_a",formation,party,policy)
				var b := await _record("original_b",formation,party,policy)
				if a.is_empty() or b.is_empty():
					quit(1)
					return
				_check(a.start==b.start,"matched actual preparation and every unit stat")
				pairs+=1
	_check(pairs==90 and results.size()==180,"complete 90 matched pairs")
	_check(caption_samples>0 and caption_body_intersections==0 and caption_owner_errors==0,"actual caption clearances")
	var summary := {"cases":results.size(),"pairs":pairs,"profiles":fixture.profiles.size(),"checks":checks,"failures":failures,
		"caption_rects":caption_rects,"caption_body_intersections":caption_body_intersections,"caption_owner_errors":caption_owner_errors}
	var file := FileAccess.open(args[0],FileAccess.WRITE)
	if file==null:
		quit(1)
		return
	file.store_string(JSON.stringify({"summary":summary,"cases":results},"\t")+"\n")
	file.close()
	print("ARMORY_SLOT_RESULT "+JSON.stringify(summary))
	quit(0 if failures==0 else 1)
