extends "res://scripts/dev/battery_slot_pressure_audit.gd"
## Factorial test using only real preparation options. Frozen encounter B;
## no manual orders after combat starts. Same 6.4 spread deployment.
const SELECTED_PROFILES := ["early_knight_solo","early_ranger_solo","early_mage_solo",
	"mid_knight_solo","mid_ranger_solo","mid_mage_ranger","mid_mage_trio","mid_ranger_mage",
	"late_knight_solo","late_mage_trio","late_mage_ranger_jack"]
const TACTICAL_POLICIES := ["spread","quick","focus","quick_focus"]
const EXECUTOR := preload("res://scripts/battle/planning/battle_plan_executor.gd")
var actual_orders: Dictionary
var history: Dictionary
var operator_name: String
var operator_death: float
var adjustments: Array[Dictionary]

func _reference_opening(b: Control, policy: String) -> void:
	super._reference_opening(b,"spread")
	var c: Node=b.combat_plan_controller
	var operator: BattleUnit=b.diversity_hazard.source
	operator_name=EXECUTOR.name_of(operator)
	var spawn: int=c.first_wave_enemies.find(operator)
	_check(spawn>=0 and operator.alive and operator.team==1,"real selectable battery crew")
	actual_orders={}
	for role: String in source.party:
		var orders: Array=c.plans[role].orders
		if policy in ["quick","quick_focus"]:
			orders[0].limit=2 # actual legal minimum in the planner UI
		if policy in ["focus","quick_focus"]:
			# Exact same encounter-local weak reference and spawn ID as the
			# real choose-target action, on the second (Assault) order only.
			orders[1].target=weakref(operator)
			orders[1].spawn_slot=spawn
		var recorded: Array[Dictionary]=[]
		for order: Dictionary in orders:
			var row: Dictionary=order.duplicate()
			row.target=operator_name if order.target is WeakRef and order.target.get_ref()==operator else null
			recorded.append(row)
		actual_orders[role]=recorded
	adjustments=[]
	for actor: BattleUnit in b.units:
		if actor.team==0 and actor.visual_role!="jack":
			# 6.4 set positions programmatically without the native drag release
			# overlap check. In the known Jack case move only the overlapping
			# hero back along the same lane, never the companion or enemy.
			var before:=actor.position
			if actor._overlaps_friendly_unit():
				for distance in range(16,193,16):
					actor.position=actor._clamp_to_placement_regions(before-Vector2(float(distance),0.0))
					if not actor._overlaps_friendly_unit():
						break
				adjustments.append({"role":actor.visual_role,"from":[before.x,before.y],"to":[actor.position.x,actor.position.y]})
			_check(actor.position.is_equal_approx(actor._clamp_to_placement_regions(actor.position)) and not actor._overlaps_friendly_unit(),"legal non-overlapping prepared placement")

func _sample_captions(b: Control) -> void:
	super._sample_captions(b)
	if operator_death<0.0 and not b.diversity_hazard.source.alive:
		operator_death=b.combat_elapsed
	if b.battle_finished:
		history={}
		for role: String in b.combat_plan_controller.executors:
			history[role]=b.combat_plan_controller.executors[role].journal.duplicate(true)

func _battery_case(p: Dictionary,candidate: String,formation: int,policy: String) -> Dictionary:
	operator_death=-1.0
	history={}
	var row: Dictionary=await super._battery_case(p,candidate,formation,policy)
	if row.is_empty():
		return row
	row.adjustments=adjustments.duplicate(true)
	row.orders=actual_orders
	row.history=history
	row.operator=operator_name
	row.operator_death_second=operator_death
	_check(history.size()==source.party.size(),"actual executed human journals")
	for role: String in source.party:
		var journal: Array=history.get(role,[])
		_check(not journal.is_empty() and journal[0].kind=="start" and journal[0].stage==1,"actual Defense order began")
		for event: Dictionary in journal:
			if event.kind=="start" and event.stage==2:
				_check(event.assigned==(operator_name if policy in ["focus","quick_focus"] else "—"),"actual planned target on second order")
	return row

func _run() -> void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1 or DisplayServer.get_name()!="headless":
		quit(2)
		return
	var fixture=JSON.parse_string(FileAccess.get_file_as_string(SLOT_FIXTURE))
	if not fixture is Dictionary or fixture.profiles.size()!=15:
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
	for entry: Dictionary in hub.get_entries():
		if entry.id==BATTERY_ROUTES.b:
			entries.b=entry
	if entries.size()!=1:
		quit(1)
		return
	health_mode="carried"
	for p: Dictionary in fixture.profiles:
		if p.id not in SELECTED_PROFILES:
			continue
		source=p.source
		_check(source.slot+1==p.next_slot and not source.failed and not source.boss,"authentic pre-XIII build")
		for formation in [0,1]:
			var start: Array=[]
			for policy: String in TACTICAL_POLICIES:
				var row:=await _battery_case(p,"b",formation,policy)
				if row.is_empty():
					quit(1)
					return
				if start.is_empty():
					start=row.start
				_check(start==row.start,"exact start stats and legal positions across 2x2 policies")
				results.append(row)
	_check(results.size()==88,"complete predefined cohort")
	_check(results.filter(func(r: Dictionary) -> bool: return not r.adjustments.is_empty()).size()==4,"only the known Jack overlap group changed")
	_check(contact_hits>0 and caption_rects>0 and caption_body_intersections==0 and caption_owner_errors==0,"role contacts and caption clarity")
	var summary: Dictionary={"profiles":SELECTED_PROFILES.size(),"groups":22,"cases":results.size(),
		"checks":checks,"failures":failures,"contact_hits":contact_hits,"caption_rects":caption_rects,
		"caption_body_intersections":caption_body_intersections,"caption_owner_errors":caption_owner_errors}
	var file:=FileAccess.open(args[0],FileAccess.WRITE)
	if file==null:
		quit(1)
		return
	file.store_string(JSON.stringify({"summary":summary,"cases":results})+"\n")
	file.close()
	print("BATTERY_TACTICAL_RESULT "+JSON.stringify(summary))
	quit(0 if failures==0 else 1)
