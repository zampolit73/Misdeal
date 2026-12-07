extends "res://scripts/dev/armory_slot_reference_audit.gd"
## Recorded Act I builds, real F6 selected Battery B and an ordinary-only
## paired control, plus the original native encounter from each battle start.
const BATTERY_ROUTES := {"a":"diversity23:battery_a","b":"diversity63:battery_original_b"}
const POLICIES := ["packed","spread"]
const PLATE := "res://assets/pixel/battle/arenas/qa_combat_diversity_battery/b.webp"
var contact_hits := 0
var damage_ledger: Array[Dictionary] = []

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("BATTERY_SLOT_FAIL: "+description)

func _reference_opening(battle: Control, policy: String) -> void:
	# Same relative legal preparation used in both Battery variants and
	# native context (arena geometry differs). Only placement changes.
	var controller: Node = battle.combat_plan_controller
	PRESETS.apply(controller.plans,"assault")
	var i := 0
	for actor: BattleUnit in battle.units:
		if actor.team != 0 or actor.visual_role == "jack":
			continue
		var area: Rect2 = actor.placement_regions[0]
		var y := area.get_center().y
		if policy=="spread":
			y = area.position.y+actor.body_radius+1.0 if (i+battle.enemy_formation_variant)%2==0 else area.end.y-actor.body_radius-1.0
		var desired := Vector2(area.end.x-actor.body_radius-1.0-65.0*i,y)
		actor.position=actor._clamp_to_placement_regions(desired)
		_check(actor.placement_enabled,"legal editable preparation")
		controller.plans[actor.visual_role].orders.assign([PRESETS.step("defense","nearest","time",4),PRESETS.step("assault")])
		i+=1

func _observe_damage(attacker: BattleUnit,victim: BattleUnit,amount: float,battle: Control,original: bool) -> void:
	damage_ledger.append({"source":battle.units.find(attacker),"target":battle.units.find(victim),
		"source_role":attacker.visual_role,"target_role":victim.visual_role,"source_team":attacker.team,
		"target_team":victim.team,"loss":amount,"seconds":battle.combat_elapsed})
	if original and attacker.team==1 and amount>0.0:
		contact_hits+=1
		var dx := victim.global_position.x-attacker.global_position.x
		_check(attacker.frame_state=="attack" and attacker.art_sprite.texture==attacker.sprite_frames.get_frame_texture("attack",3)
			and (absf(dx)<=0.5 or attacker.art_sprite.flip_h==(dx<0)),"actual original ordinary contact pose")

func _battery_case(p: Dictionary,candidate: String,formation: int,policy: String) -> Dictionary:
	var entry: Dictionary=entries[candidate].duplicate(true)
	entry.variant=formation
	seed(CASE_SEED)
	var ok: bool=session.launch_entry(entry,{"roles":source.party,"gold":200,"upgrades":false,"recruitment":true})
	_check(ok,"actual isolated F6 route")
	if not ok:
		return {}
	_restore_build()
	_check(state.party_roles==source.party and state.protagonist_role==source.party[0],"actual recorded protagonist and party")
	var jack: bool=source.build.event_outcomes.get("jack","")=="recruited"
	_check(state.has_jack_companion()==jack and drift.is_empty(),"exact recorded build and Jack")
	var b := await _wait_scene(entry.scene) as Control
	if not is_instance_valid(b):
		_check(false,"scene mounted")
		return {}
	var h: Node2D=b.diversity_hazard
	_check(is_instance_valid(h) and h.variant==candidate and h.source.visual_role=="bone_archer" and b.mechanic_variant==candidate,"actual mechanic and source")
	_check(b.battle_backdrop.texture.resource_path==PLATE and b.preview_selected and b.battle_backdrop.living_material==null,"same selected arena B")
	_check(b.enemy_formation_variant==formation and b.units.size()==source.party.size()+int(jack)+3 and b.last_rite_controller==null,"actual roster/layout")
	_check(candidate=="a" or b.original_art_ready,"original roles B")
	_check(b.isolated_encounter_review and b.combat_plan_controller.editable() and not state.has_active_card() and save.shared.path.is_empty(),"isolated planner")
	_reference_opening(b,policy)
	var heroes: Dictionary={}
	for actor: BattleUnit in b.units:
		if actor.team==1:
			_check((actor.qa_contact_frames!=null)==(candidate=="b"),"expected original/stand-in art")
			continue
		heroes[actor.visual_role]=actor
		if actor.visual_role=="jack":
			continue
		var stats: Dictionary=expected_stats[actor.visual_role]
		_check(is_equal_approx(actor.hp,float(source.hp[actor.visual_role])) and is_equal_approx(actor.max_hp,float(stats.hp))
			and is_equal_approx(actor.damage,float(stats.damage)) and is_equal_approx(actor.attack_range,float(stats.attack_range))
			and is_equal_approx(actor.attack_interval,float(stats.attack_interval)) and is_equal_approx(actor.move_speed,float(stats.move_speed)),"mounted actual stats and carried HP")
	_check(heroes.size()==source.party.size()+int(jack),"actual human and companion roster")
	var start := _snapshot(b)
	damage_ledger=[]
	for actor: BattleUnit in b.units:
		actor.diagnostic_damage.connect(_observe_damage.bind(b,candidate=="b"))
	await _frame()
	b.combat_plan_controller.start_planned_battle()
	for frame in range(60*180):
		await _frame()
		if candidate=="b":
			_sample_captions(b)
		if b.battle_finished:
			break
	_check(b.battle_finished and not h.running and h.phase==h.WAIT and not h.held,"natural terminal cleanup")
	_check(h.warnings==h.resolves+h.cancellations and h.cycles.size()==h.warnings,"every warning resolved or cancelled")
	_check(candidate=="b" or (h.hits==0 and h.warnings==0),"ordinary-only control")
	_check(candidate=="a" or h.visual_discharges==h.resolves,"real discharge count")
	_check(not state.has_active_card() and state.cards_resolved==0 and state.gold==200 and save.shared.path.is_empty(),"no campaign progress")
	var end_hp: Dictionary={}
	var downed: Array[String]=[]
	var hp_loss:=0.0
	for role: String in heroes:
		var actor: BattleUnit=heroes[role]
		end_hp[role]=actor.hp
		if role!="jack":
			hp_loss+=float(expected_hp[role])-actor.hp
			if not actor.alive:
				downed.append(role)
	var row := {"profile":p.id,"next_slot":p.next_slot,"candidate":candidate,"formation":formation,"policy":policy,
		"seed":CASE_SEED,"start":start,"end":_snapshot(b),"start_hp":expected_hp.duplicate(true),"end_hp":end_hp,
		"hp_loss":hp_loss,"downed":downed,"win":state.last_battle_won,"seconds":b.combat_elapsed,"finished":b.battle_finished,
		"warnings":h.warnings,"resolves":h.resolves,"cancellations":h.cancellations,"contacts":h.hits,"bolt_damage":h.bolt_damage,
		"ordinary_hits":h.ordinary_hits,"ordinary_damage":h.ordinary_damage,"cycles":h.cycles.duplicate(true),
		"ledger":damage_ledger.duplicate(true),"historic_stat_drift":drift.duplicate(true)}
	print("BATTERY_SLOT_CASE "+JSON.stringify({"profile":p.id,"candidate":candidate,"formation":formation,"policy":policy,
		"win":row.win,"hp_loss":hp_loss,"resolves":h.resolves,"contacts":h.hits,"downed":downed}))
	await _back()
	return row

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or DisplayServer.get_name()!="headless":
		quit(1)
		return
	var fixture = JSON.parse_string(FileAccess.get_file_as_string(SLOT_FIXTURE))
	if not fixture is Dictionary or not fixture.has("profiles") or fixture.profiles.size()!=15:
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
		for candidate: String in BATTERY_ROUTES:
			if row.id==BATTERY_ROUTES[candidate]:
				entries[candidate]=row
	if entries.size()!=2:
		quit(1)
		return
	health_mode="carried"
	var references: Array[Dictionary]=[]
	var pairs:=0
	for p: Dictionary in fixture.profiles:
		source=p.source
		_check(source.slot+1==p.next_slot and not source.failed and not source.boss,"authentic pre-XIII build")
		for formation in [0,1]:
			for policy: String in POLICIES:
				var a := await _battery_case(p,"a",formation,policy)
				var b := await _battery_case(p,"b",formation,policy)
				if a.is_empty() or b.is_empty():
					quit(1)
					return
				_check(a.start==b.start,"matched every unit stat and starting position")
				results.append(a)
				results.append(b)
				pairs+=1
		if p.origin=="battle_start":
			for policy: String in POLICIES:
				references.append(await _reference(p,policy))
	_check(pairs==60 and references.size()==28,"complete authentic cohort")
	_check(contact_hits>0 and caption_rects>0 and caption_body_intersections==0 and caption_owner_errors==0,"actual role contacts and caption clarity")
	var summary := {"profiles":fixture.profiles.size(),"pairs":pairs,"cases":results.size(),"references":references.size(),
		"checks":checks,"failures":failures,"contact_hits":contact_hits,"caption_rects":caption_rects,
		"caption_body_intersections":caption_body_intersections,"caption_owner_errors":caption_owner_errors}
	var file := FileAccess.open(args[0],FileAccess.WRITE)
	if file==null:
		quit(1)
		return
	file.store_string(JSON.stringify({"summary":summary,"cases":results,"references":references})+"\n")
	file.close()
	print("BATTERY_SLOT_RESULT "+JSON.stringify(summary))
	quit(0 if failures==0 else 1)
