extends "res://scripts/dev/act1_control_run.gd"
## Off-deck pilot from Main, with ordinary F5 RNG/handlers and actual outcomes.
## The sole candidate write is appending its ID before class confirmation.
const CARD := "last_battery"
const BATTLE := "res://scenes/battle/last_battery/battle.tscn"
const TABLE := "res://scenes/table/table.tscn"
const REWARD := "res://scenes/reward/reward.tscn"
const MAIN := "res://scenes/main/main.tscn"
const ART := "res://assets/pixel/card_unification_v1/qa_battery/last_battery_candidate.webp"
const CARRY := ["hero_current_hp","party_roles","gold","artifact_ids","hero_upgrade_ids","cards_resolved","resolved_card_ids","rejected_card_ids","remaining_card_ids","combat_formation_by_card","active_card_id","fate_choice_history","last_deal_used"]
var save: RefCounted
var prepared := false
var checks := 0
var failed := false
var slot := 0
var offer: Array = []
var choice := ""
var opposite := ""
var mode := ""
var attempts: Array = []
var formation := -1
var reward_resumed := false
var table_resumed := false
var resume_phase := ""
var clicked := false
var checkpoint: Dictionary = {}
var completed := false

func _ok(condition: bool, message: String) -> bool:
	checks += 1
	if not condition:
		failed=true
		push_error("BATTERY_NATURAL_FAIL: "+message)
		quit(1)
	return condition

func _natural_renderer_allowed() -> bool:
	return DisplayServer.get_name()=="headless"

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not _ok(OS.is_debug_build() and _natural_renderer_allowed() and OS.get_user_data_dir().simplify_path().begins_with("/tmp/misdeal-control-") and args.size()==5 and args[4] in ["choose","reject"],"isolated candidate args"): return
	mode=args[4]
	save=load("res://scripts/core/run_save_service.gd").instance()
	await super._run()

func _choose_control_offer(options: Array, default_pick: Array) -> Array:
	for option in options:
		if option[1].card_id!=CARD: continue
		var position: int=state.cards_resolved+1
		if not _ok(position in [6,7,8] and slot==0 and prepared and state.current_offer_ids.has(CARD) and state.remaining_card_ids.count(CARD)==1,"first natural eligible offer VI–VIII"):return default_pick
		if not _ok(selected.size()==position-1 and state.resolved_card_ids.size()==position-1,"actual completed prefix from Main"):return default_pick
		var art: Texture2D=option[0].get_node("Art").texture
		if not _ok(option[0].get_node("Title").text=="ПОСЛЕДНЯЯ БАТАРЕЯ" and art!=null and art.resource_path==ART,"canonical card title and art on ordinary Table"):return default_pick
		if mode=="choose":return option
		for alternative in options:
			if alternative[1].card_id!=CARD:return alternative
		_ok(false,"missing alternative")
	return default_pick

func _log(kind: String, fields: Dictionary = {}) -> void:
	super._log(kind,fields)
	if not is_instance_valid(state) or failed:return
	if kind=="deal" and CARD in fields.offered:
		slot=int(fields.slot)
		offer=fields.offered.duplicate()
		choice=fields.chosen
		for value in offer:
			if value!=choice:opposite=value
		_ok(choice==CARD if mode=="choose" else choice!=CARD,"declared natural offer decision")
	if slot==0 or state.active_card_id!=CARD:return
	if kind=="battle_start":
		var b := current_scene
		if not _ok(b.scene_file_path==BATTLE and b.registered_battery and not b.battery_campaign_trial and not b.isolated_encounter_review and b.original_art_ready and root.get_node("SceneTransition").last_battery_active(),"actual independent canonical battle"):return
		if not _ok(b.encounter.encounter_id==CARD and b.diversity_hazard._battery_damage_multiplier()==1.35 and state.selected_encounter_path=="res://resources/encounters/last_battery.tres","canonical encounter and factor"):return
		if not _ok(b.encounter.enemy_unit_paths==PackedStringArray(["res://resources/units/battery_operator.tres","res://resources/units/battery_sentry.tres","res://resources/units/battery_sentry.tres"]),"independent roster"):return
		if formation<0:formation=b.enemy_formation_variant
		if not _ok(formation==b.enemy_formation_variant,"formation retained on retry"):return
		var mounted := {}
		for actor in b.units:
			if actor.team==0 and actor.visual_role in state.party_roles:mounted[actor.visual_role]=actor.hp
		if not _ok(mounted.size()==state.party_roles.size(),"complete carried party"):return
		for hero in state.party_roles:
			if not _ok(mounted.has(hero) and is_equal_approx(mounted[hero],state.hero_current_hp[hero]),"actual carried HP "+hero):return
		attempts.append({"before":mounted})
	if kind=="battle_result":
		var b := current_scene
		if not _ok(not attempts.is_empty() and b.combat_elapsed>0 and b.diversity_hazard.resolves==b.diversity_hazard.visual_discharges,"actual battle and discharge ledger"):return
		var archive: RefCounted=load("res://scripts/core/wizard_archive.gd").shared
		if not _ok(archive.enemies.has("battery_operator") and archive.enemies.has("battery_sentry"),"distinct archive entries"):return
		attempts[-1].merge({"won":fields.won,"seconds":fields.seconds,"units":fields.units,"warnings":b.diversity_hazard.warnings,"resolves":b.diversity_hazard.resolves,"hits":b.diversity_hazard.hits,"bolt_damage":b.diversity_hazard.bolt_damage})
		if not fields.won and state.last_deal_pending:
			var disk: Dictionary=save.read_slot(state)
			_ok(not disk.is_empty() and disk.scene==BATTLE and disk.state.active_card_id==CARD and disk.state.last_deal_pending,"actual loss checkpoint")

func _same_carry() -> bool:
	for key in CARRY:
		if state.get(key)!=checkpoint[key]:return false
	return true

func _leave(scene_path: String, phase: String) -> bool:
	var disk: Dictionary=save.read_slot(state)
	if not _ok(not disk.is_empty() and disk.scene==scene_path,"real "+phase+" checkpoint"):return true
	checkpoint=disk.state
	resume_phase=phase
	clicked=false
	root.get_node("SceneTransition").change_to(MAIN)
	return true

func _control_scene_action(scene: Node, path: String) -> bool:
	if failed or completed:return true
	if root.has_node("QAHubSession") or state.act1_random.enabled():
		_ok(false,"no QA Hub or replay RNG")
		return true
	if path=="class_select" and not prepared:
		if not _ok(state.cards_resolved==0 and not state.has_chosen_protagonist() and state.current_offer_ids.is_empty() and state.remaining_card_ids.size()==47 and state.remaining_card_ids==Array(state.ACT1_CARD_IDS) and CARD not in state.ACT1_CARD_IDS,"ordinary new-run deck before first deal"):return true
		state.remaining_card_ids.append(CARD)
		prepared=true
		print("BATTERY_NATURAL_POOL ",JSON.stringify({"count":state.remaining_card_ids.size(),"candidate":state.remaining_card_ids.count(CARD)}))
	if path=="main" and not resume_phase.is_empty():
		if not clicked and _click(scene.get_node_or_null("ContinueButton"),"natural_continue",_snapshot()):clicked=true
		return true
	if path=="reward" and state.active_card_id==CARD:
		if not reward_resumed and resume_phase.is_empty():return _leave(REWARD,"reward")
		if resume_phase=="reward" and clicked:
			if not _ok(_same_carry() and state.last_battle_won and state.cards_resolved==slot-1,"Main Continue preserved actual reward and build"):return true
			reward_resumed=true
			resume_phase=""
	if path=="table":
		if slot==0 and state.cards_resolved>=8:
			# Do not quit while the returning Table is still revealing its cards.
			if scene_frames<180 or scene.deal_in_progress:return true
			_end("no_offer")
			return true
		if slot>0 and state.cards_resolved==slot:
			if resume_phase=="table" and not clicked:return true
			if not _ok(not state.has_active_card() and not state.remaining_card_ids.has(CARD) and state.resolved_card_ids.count(choice)==1 and state.rejected_card_ids.count(opposite)==1 and state.fate_choice_history[slot-1]=={"chosen":choice,"rejected":opposite},"single resolution and Fate choice"):return true
			if not _ok((reward_resumed and not attempts.is_empty() and attempts[-1].won) if mode=="choose" else (attempts.is_empty() and CARD in state.rejected_card_ids),"canonical reward or ordinary alternative"):return true
			if resume_phase.is_empty():return _leave(TABLE,"table")
			if resume_phase=="table" and clicked:
				if not _ok(_same_carry(),"Main Continue preserved resolved table and build"):return true
				table_resumed=true
				_end("resolved")
				return true
	return false

# In fixed-fps headless runs the wall-clock mixer can still own the
# last deal WAV after the terminal Table. Reuse the established QA-only
# drain, after the receipt and without another driver/gameplay action.
func _control_exit_drain_enabled() -> bool:
	return true

func _end(status: String) -> void:
	if completed:return
	completed=true
	print("BATTERY_NATURAL_RESULT ",JSON.stringify({"role":role,"seed":run_seed,"policy":policy,"mode":mode,"status":status,"checks":checks,"slot":slot,"offer":offer,"choice":choice,"selected":selected,"formation":formation,"attempts":attempts,"state":_snapshot(),"reward_resumed":reward_resumed,"table_resumed":table_resumed}))
	_request_control_exit(1 if failed or status in ["timeout","invalid_end","total_timeout"] else 0)

func _finish(status: String) -> void:
	_end("early_end" if status=="ended" else status)
