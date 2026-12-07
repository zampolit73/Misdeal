extends "res://scripts/dev/armory_slot_reference_audit.gd"
## The actual 4.7 source builds and native-context battle runner, now tested
## against the exact owner-selected living Kennels B. No campaign mutation.
const KENNELS_ROUTE := "diversity52:kennels_courtyard_living"
const KENNELS_POLICIES := ["packed","spread_hunt"]
var damage_ledger: Array[Dictionary] = []
var kennel_contact_hits := 0
var kennel_correct_contacts := 0

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("KENNELS_SLOT_FAIL: "+description)

func _observe_damage(attacker: BattleUnit, victim: BattleUnit, amount: float, b: Control) -> void:
	var h: Node2D = b.kennels_tactics
	var lunge: bool = h.strike_source == attacker
	damage_ledger.append({"source":b.units.find(attacker),"target":b.units.find(victim),"source_role":attacker.visual_role,
		"target_role":victim.visual_role,"source_team":attacker.team,"target_team":victim.team,
		"amount":amount,"seconds":b.combat_elapsed,"lunge":lunge})
	if attacker.team==1 and amount>0.0:
		kennel_contact_hits+=1
		var same := attacker.art_sprite.texture==attacker.sprite_frames.get_frame_texture("attack",3) and attacker.frame_state=="attack"
		var dx := victim.global_position.x - attacker.global_position.x
		same=same and (absf(dx)<=0.5 or attacker.art_sprite.flip_h==(dx<0.0))
		kennel_correct_contacts+=int(same)
		_check(same,"real enemy hit uses original visible contact pose")

func _kennels_case(p: Dictionary, formation: int, policy: String) -> Dictionary:
	var entry: Dictionary=entries["kennels"].duplicate(true)
	entry.variant=formation
	seed(CASE_SEED)
	# Launch the actual F6 route; restore the recorded native build before
	# the queued Battle enters the tree, as in the existing 4.7 driver.
	var ok: bool=session.launch_entry(entry,{"roles":source.party,"gold":200,"upgrades":false,"recruitment":true})
	_check(ok,"actual isolated selected Kennels launch")
	if not ok:
		return {}
	_restore_build()
	_check(state.party_roles==source.party and state.protagonist_role==source.party[0],"recorded protagonist and recruitment order")
	var expected_jack: bool=source.build.event_outcomes.get("jack","")=="recruited"
	_check(state.has_jack_companion()==expected_jack and drift.is_empty(),"recorded Jack and effective stats")
	var b := await _wait_scene(entry.scene) as Control
	_check(is_instance_valid(b) and is_instance_valid(b.kennels_tactics),"actual battle/tactics mounted")
	if not is_instance_valid(b):
		return {}
	var h: Node2D=b.kennels_tactics
	_check(b.pair_art_ready and b.arena_review and b.living_courtyard and b.preview_label=="B" and b.battle_backdrop.living_material!=null,"selected B and original role art")
	_check(h.enabled and not h.individual_rest and h.hounds.size()==2 and is_instance_valid(h.handler),"exact sequential B mechanic and roster")
	_check(b.enemy_formation_variant==formation and b.units.size()==source.party.size()+int(expected_jack)+3,"actual formation and party size")
	_check(b.isolated_encounter_review and b.combat_plan_controller.editable() and not state.has_active_card() and save.shared.path.is_empty(),"real isolated planner")
	# Same opening policies as the old native reference: legal counterpart
	# positions per arena. Hunt changes both placement and orders vs packed.
	_reference_opening(b,policy)
	var heroes: Dictionary={}
	for a: BattleUnit in b.units:
		if a.team==1:
			_check(a.qa_contact_frames!=null and a.uses_polished_enemy_art,"original enemy frames")
			continue
		heroes[a.visual_role]=a
		if a.visual_role=="jack":
			continue
		var stats: Dictionary=expected_stats[a.visual_role]
		_check(is_equal_approx(a.hp,expected_hp[a.visual_role]) and is_equal_approx(a.hp,float(source.hp[a.visual_role]))
			and is_equal_approx(a.max_hp,float(stats.hp)) and is_equal_approx(a.damage,float(stats.damage))
			and is_equal_approx(a.attack_interval,float(stats.attack_interval)) and is_equal_approx(a.attack_range,float(stats.attack_range))
			and is_equal_approx(a.move_speed,float(stats.move_speed)),"mounted real carried health and effective stats")
	_check(heroes.size()==source.party.size()+int(expected_jack),"every recorded hero and pet entered")
	var start := _snapshot(b)
	damage_ledger=[]
	for a: BattleUnit in b.units:
		a.diagnostic_damage.connect(_observe_damage.bind(b))
	await _frame()
	_sample_captions(b)
	b.combat_plan_controller.start_planned_battle()
	for frame in range(60*180):
		await _frame()
		_sample_captions(b)
		if b.battle_finished:
			break
	_check(b.battle_finished and not h.running and not h.held and h.phase==h.WAIT and h.native_rest.is_empty(),"actual terminal battle and lunge cleanup")
	_check(not state.has_active_card() and state.cards_resolved==0 and state.gold==200 and save.shared.path.is_empty(),"no reward/save/progress")
	_check(b.battle_backdrop.living_finished and not b.battle_backdrop.is_processing(),"terminal living profile frozen")
	var end_hp: Dictionary={}
	var max_hp: Dictionary={}
	var downed: Array[String]=[]
	var hp_loss := 0.0
	for role: String in heroes:
		var a: BattleUnit=heroes[role]
		end_hp[role]=a.hp
		max_hp[role]=a.max_hp
		if role!="jack":
			hp_loss+=float(expected_hp[role])-a.hp
			if not a.alive:
				downed.append(role)
	var row := {"profile":p.id,"next_slot":p.next_slot,"origin":p.origin,"original_card":source.card,
		"formation":formation,"policy":policy,"seed":CASE_SEED,"encounter":"qa_diversity_cursed_kennels",
		"start":start,"end":_snapshot(b),"start_hp":expected_hp.duplicate(true),"end_hp":end_hp,"max_hp":max_hp,
		"hp_loss":hp_loss,"downed":downed,"win":state.last_battle_won,"finished":b.battle_finished,"seconds":b.combat_elapsed,
		"warnings":h.warnings,"launches":h.launches,"contacts":h.contacts,"misses":h.misses,"cancellations":h.cancellations,
		"intercepts":h.intercepts,"interrupted":h.interrupted,"lunge_hits":h.lunge_hits,"lunge_damage":h.lunge_damage,
		"ordinary_hits":h.ordinary_hits,"ordinary_damage":h.ordinary_damage,"paths":h.paths.duplicate(true),
		"ledger":damage_ledger.duplicate(true),"historic_stat_drift":drift.duplicate(true)}
	print("KENNELS_SLOT_CASE "+JSON.stringify({"profile":p.id,"formation":formation,"policy":policy,"win":row.win,"hp_loss":hp_loss,"warnings":h.warnings,"lunge_hits":h.lunge_hits,"downed":downed}))
	await _back()
	return row

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or DisplayServer.get_name()!="headless":
		push_error("Usage: --headless --fixed-fps 60 --script res://scripts/dev/kennels_slot_pressure_audit.gd -- output.json")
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
		if row.id==KENNELS_ROUTE: entries["kennels"]=row
	_check(entries.size()==1,"actual selected living route")
	if entries.size()!=1:
		quit(1)
		return
	health_mode="carried"
	var references: Array[Dictionary]=[]
	for p: Dictionary in fixture.profiles:
		source=p.source
		_check(source.slot+1==p.next_slot and not source.failed and not source.boss,"authentic pre-XIII checkpoint")
		for formation in [0,1]:
			for policy: String in KENNELS_POLICIES:
				var row := await _kennels_case(p,formation,policy)
				if row.is_empty():
					quit(1)
					return
				results.append(row)
		# One source is an actual table checkpoint, not a battle-start.
		# No fabricated native battle for that source.
		if p.origin=="battle_start":
			for policy: String in KENNELS_POLICIES:
				references.append(await _reference(p,policy))
	_check(results.size()==60 and references.size()==28,"complete real cohort")
	_check(kennel_contact_hits>0 and kennel_contact_hits==kennel_correct_contacts,"original real enemy contacts")
	# Observe caption issues separately: the ledger remains useful for
	# diagnosing inherited-party presentation even if the visual gate fails.
	_check(caption_samples>0 and caption_rects>0,"recorded real caption observations")
	var summary := {"cases":results.size(),"references":references.size(),"profiles":fixture.profiles.size(),
		"checks":checks,"failures":failures,"contact_hits":kennel_contact_hits,"correct_contacts":kennel_correct_contacts,
		"caption_rects":caption_rects,"caption_body_intersections":caption_body_intersections,"caption_owner_errors":caption_owner_errors}
	var file := FileAccess.open(args[0],FileAccess.WRITE)
	if file==null:
		quit(1)
		return
	file.store_string(JSON.stringify({"summary":summary,"cases":results,"references":references},"\t")+"\n")
	file.close()
	print("KENNELS_SLOT_RESULT "+JSON.stringify(summary))
	quit(0 if failures==0 else 1)
