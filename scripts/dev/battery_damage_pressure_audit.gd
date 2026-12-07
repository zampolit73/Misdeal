extends "res://scripts/dev/battery_tactical_audit.gd"
## Frozen legal 6.5 placements and neutral plans, one supplemental coefficient.
## Same actual F6 session / real terminal battle ledger, never post-start edits.
const DAMAGE_ROUTES := {170:"diversity63:battery_original_b",
	135:"diversity66:battery_damage_135",115:"diversity66:battery_damage_115"}
const FACTORS := [170,135,115]
const NEUTRAL_POLICIES := ["spread","quick"]
var chosen := 170
var proof: Array[Dictionary]
var positions_checked := 0
var proof_contacts := 0

func _reference_opening(b: Control, policy: String) -> void:
	super._reference_opening(b,policy)
	var h: Node2D=b.diversity_hazard
	_check(is_equal_approx(h._battery_damage_multiplier(),float(chosen)/100.0),"mounted actual coefficient")
	_check(h.INITIAL_DELAY==1.8 and h.WARNING_SECONDS==1.3 and h.REST_SECONDS==3.0 and h.IMPACT_SECONDS==0.2 and h.HALF_LANE==23.0,"frozen timing and footprint")
	_check(h.variant=="b" and not h.held and h.source.alive and b.original_art_ready,"frozen original B roster and ownership")
	if chosen!=170:
		_check(b.bolt_damage_percent==chosen and h.damage_percent==chosen,"real isolated candidate resource")
	positions_checked+=1

func _sample_captions(b: Control) -> void:
	super._sample_captions(b)
	if b.battle_finished and chosen!=170:
		proof=b.diversity_hazard.pressure_contacts.duplicate(true)

func _battery_case(p: Dictionary,candidate: String,formation: int,policy: String) -> Dictionary:
	proof=[]
	var row: Dictionary=await super._battery_case(p,candidate,formation,policy)
	if row.is_empty():
		return row
	row.damage_percent=chosen
	row.pressure_contacts=proof
	if chosen!=170:
		_check(proof.size()==row.contacts,"actual raw-to-applied proof for every contact")
		for hit: Dictionary in proof:
			_check(is_equal_approx(hit.raw,hit.source_damage*float(chosen)/100.0)
				and is_equal_approx(hit.loss,hit.before-hit.after)
				and hit.loss<=minf(hit.before,hit.raw*hit.incoming_multiplier)+0.001,"native damage guard and lethal cap")
			proof_contacts+=1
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
	var routes: Dictionary={}
	for entry: Dictionary in hub.get_entries():
		for factor: int in FACTORS:
			if entry.id==DAMAGE_ROUTES[factor]:
				routes[factor]=entry
	_check(routes.size()==3,"three actual isolated F6 routes")
	if routes.size()!=3:
		quit(1)
		return
	health_mode="carried"
	for p: Dictionary in fixture.profiles:
		if p.id not in SELECTED_PROFILES:
			continue
		source=p.source
		_check(source.slot+1==p.next_slot and not source.failed and not source.boss,"authentic pre-XIII build")
		for formation in [0,1]:
			for policy: String in NEUTRAL_POLICIES:
				var start: Array=[]
				for factor: int in FACTORS:
					chosen=factor
					entries.b=routes[factor]
					var row:=await _battery_case(p,"b",formation,policy)
					if row.is_empty():
						quit(1)
						return
					if start.is_empty():
						start=row.start
					_check(start==row.start,"exact all actors, stats and legal positions across factors")
					results.append(row)
	_check(results.size()==132 and positions_checked==132,"complete 44 matched triplets")
	_check(results.filter(func(r: Dictionary)->bool:return not r.adjustments.is_empty()).size()==6,"only known Jack overlap group corrected")
	_check(proof_contacts>0 and contact_hits>0 and caption_rects>0 and caption_body_intersections==0 and caption_owner_errors==0,"actual contact, coefficient and caption evidence")
	var summary: Dictionary={"profiles":SELECTED_PROFILES.size(),"triplets":44,"cases":results.size(),
		"checks":checks,"failures":failures,"contact_hits":contact_hits,"proof_contacts":proof_contacts,"caption_rects":caption_rects,
		"caption_body_intersections":caption_body_intersections,"caption_owner_errors":caption_owner_errors}
	var file:=FileAccess.open(args[0],FileAccess.WRITE)
	if file==null:
		quit(1)
		return
	file.store_string(JSON.stringify({"summary":summary,"cases":results})+"\n")
	file.close()
	print("BATTERY_DAMAGE_RESULT "+JSON.stringify(summary))
	quit(0 if failures==0 else 1)
