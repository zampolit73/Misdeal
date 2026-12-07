extends "res://scripts/dev/kennels_slot_pressure_audit.gd"
## One factor at a time: legal placement, explicit target, staged screen.
## No post-start edits to actors, orders, hazards, or stats.
const TACTICAL_FIXTURE := "res://docs/qa/combat_diversity_57/profiles.json"
var actual_orders: Dictionary
var handler_name: String
var handler_death: float
var history: Dictionary

func _reference_opening(b: Control, policy: String) -> void:
	var c: Node = b.combat_plan_controller
	var h: Node2D = b.kennels_tactics
	PRESETS.apply(c.plans, "assault")
	var lane: float = h.hounds[0].position.y
	var opposite: float = 405.0 if lane < 365.0 else 325.0
	for actor: BattleUnit in b.units:
		if actor.team != 0 or actor.visual_role == "jack":
			continue
		if policy == "offset":
			var desired := Vector2(485 if actor.visual_role == "knight" else 240, opposite)
			if actor.visual_role == "mage" and source.party.has("ranger"):
				desired = Vector2(180, 365.0 if source.party.has("knight") else lane)
			actor.position = actor._clamp_to_placement_regions(desired)
		elif policy == "screen":
			var desired := Vector2(510 if actor.visual_role == "knight" else 365, lane)
			if actor.visual_role == "mage" and source.party.has("ranger"):
				desired = Vector2(330, opposite)
			actor.position = actor._clamp_to_placement_regions(desired)
			c.plans[actor.visual_role].orders.assign([PRESETS.step("defense","nearest","time",3),PRESETS.step("assault")])
		elif policy == "handler_hunt":
			var order := PRESETS.step("hunt","support")
			order.target = weakref(h.handler)
			order.spawn_slot = c.first_wave_enemies.find(h.handler)
			c.plans[actor.visual_role].orders.assign([order])
		_check(actor.placement_enabled and actor.position.is_equal_approx(actor._clamp_to_placement_regions(actor.position)), "native legal deployment")
	for actor: BattleUnit in b.units:
		if actor.team == 0 and actor.visual_role != "jack":
			_check(not actor._overlaps_friendly_unit(), "drag release would accept placement")
	handler_name = load("res://scripts/battle/planning/battle_plan_executor.gd").name_of(h.handler)
	actual_orders = {}
	for role in c.plans:
		var orders: Array[Dictionary] = []
		for order in c.plans[role].orders:
			var row: Dictionary = order.duplicate()
			row.target = handler_name if order.target is WeakRef and order.target.get_ref() == h.handler else null
			orders.append(row)
		actual_orders[role] = orders

func _sample_captions(b: Control) -> void:
	super._sample_captions(b)
	if b.combat_started and handler_death < 0.0 and not b.kennels_tactics.handler.alive:
		handler_death = b.combat_elapsed
	if b.battle_finished:
		history = {}
		for role in b.combat_plan_controller.executors:
			var journal: Array = b.combat_plan_controller.executors[role].journal
			history[role] = journal.filter(func(row: Dictionary) -> bool: return row.kind in ["start","kill","result","end","death"])

func _kennels_case(p: Dictionary, formation: int, policy: String) -> Dictionary:
	handler_death = -1.0
	history = {}
	var row: Dictionary = await super._kennels_case(p, formation, policy)
	if row.is_empty():
		return row
	row.orders = actual_orders
	row.handler = handler_name
	row.handler_death_second = handler_death
	row.history = history
	_check(not history.is_empty(), "actual executed planner journal")
	if policy == "handler_hunt":
		for role in actual_orders:
			_check(history.has(role) and not history[role].is_empty() and history[role][0].get("assigned","") == handler_name, "actual handler assignment executed")
	return row

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() not in [1,2] or DisplayServer.get_name() != "headless" or not OS.get_user_data_dir().begins_with("/tmp/misdeal-kennels57-"):
		push_error("KENNELS_SLOT_FAIL: isolated headless output required")
		quit(2)
		return
	var fixture = JSON.parse_string(FileAccess.get_file_as_string(TACTICAL_FIXTURE))
	if not fixture is Dictionary or not fixture.has("profiles"):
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
	for entry: Dictionary in hub.get_entries():
		if entry.id == KENNELS_ROUTE: entries["kennels"] = entry
	_check(entries.size() == 1, "actual selected B route")
	health_mode = "carried"
	for p: Dictionary in fixture.profiles:
		if args.size() == 2 and p.id != args[1]:
			continue
		source = p.source
		_check(source.slot == 2 and p.next_slot == 3 and not source.failed and not source.boss, "real pre-III state")
		var policies := ["default","offset","handler_hunt"]
		if source.party.has("knight") and source.party.size() > 1:
			policies.append("screen")
		for formation in [0,1]:
			for policy: String in policies:
				var row := await _kennels_case(p,formation,policy)
				if row.is_empty():
					quit(1)
					return
				results.append(row)
	_check(kennel_contact_hits > 0 and kennel_contact_hits == kennel_correct_contacts, "all real enemy contacts match original attack cel")
	_check(caption_samples > 0 and caption_rects > 0, "caption observations")
	var summary := {"cases":results.size(),"profiles":fixture.profiles.size() if args.size() == 1 else 1,"checks":checks,"failures":failures,"contact_hits":kennel_contact_hits,"correct_contacts":kennel_correct_contacts,"caption_rects":caption_rects,"caption_body_intersections":caption_body_intersections,"caption_owner_errors":caption_owner_errors}
	var file := FileAccess.open(args[0], FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify({"summary":summary,"cases":results})+"\n")
	file.close()
	print("KENNELS_TACTICAL_RESULT "+JSON.stringify(summary))
	quit(0 if failures == 0 else 1)
