extends "res://scripts/dev/combat_diversity_armory_arena_battle.gd"
## F6-only matched comparison. No campaign dispatch, profile, reward or second engine.
const LINK := preload("res://scripts/dev/armory_link_sweep.gd")
const LIVE := preload("res://resources/encounters/cursed_armory.tres")
const ORDERS := preload("res://scripts/battle/planning/battle_plan_presets.gd")
@export var link_enabled := false
var smith: BattleUnit
var opening_hp := 0.0
var last_display := ""

func _new_armory_hazard() -> Node2D:
	return LINK.new() if link_enabled else super._new_armory_hazard()

func _load_selected_encounter() -> EncounterData:
	var data := LIVE.duplicate() as EncounterData
	data.encounter_id = DEFINITION.encounter_id
	if link_enabled:
		data.planning_hint = "Сорвите замах ударом по Оружейнику."
		data.planning_hint_detail = "Раньте Оружейника во время первого замаха доспехов или убейте его заранее. Удар сорвётся. Доспехи получат на 25% больше урона в течение 3 с. Следующие замахи сорвать нельзя."
		data.wizard_line = "Видишь, кто держит нити? А ты всё бьёшь по железу."
	return data

func _ready() -> void:
	super._ready()
	if not directional_ready or not is_instance_valid(armory_hazard):
		return
	for actor: BattleUnit in units:
		if actor.team == 1 and actor.visual_role == "bone_bailiff":
			smith = actor
		if actor.team == 0 and actor.visual_role != "jack":
			opening_hp += actor.hp
	deal_label.text = "B · СВЯЗЬ С ОРУЖЕЙНИКОМ" if link_enabled else "A · ОБЫЧНЫЙ БОЙ"
	HUD.fit_battle_progress(deal_label)
	_set_status("T — заменить приказы примером. Первая цель — Оружейник.")

func _unhandled_key_input(event: InputEvent) -> void:
	super._unhandled_key_input(event)
	if event is InputEventKey and event.pressed and not event.echo and not event.get_modifiers_mask() \
			and (event.keycode == KEY_T or event.physical_keycode == KEY_T):
		if prepare_example():
			get_viewport().set_input_as_handled()

func prepare_example() -> bool:
	var plan := combat_plan_controller
	if not is_instance_valid(plan) or not plan.editable() or plan.picking_target or plan.ui.detail.visible or not is_instance_valid(smith):
		return false
	ORDERS.apply(plan.plans, "assault")
	var marksman := "ranger" if plan.plans.has("ranger") else ("mage" if plan.plans.has("mage") else "knight")
	var first := ORDERS.step("assault", "nearest", "personal_kill", 6)
	first.target = weakref(smith)
	plan.plans[marksman].orders.assign([first, ORDERS.step("assault")])
	plan.ui.show_overview()
	plan.ui.preserve_deployment_view()
	var hint := "%s сначала атакует Оружейника." % plan.role_name(marksman)
	_set_status(hint + (" Остальные атакуют ближайшего врага." if plan.plans.size() > 1 else ""))
	return true

func _recovery_pose(h: Node2D) -> int:
	if link_enabled and h.warnings == 1 and h.interrupted:
		# Return to rest without ever showing the contact cel.
		return 5 if h.remaining > LINK.STAGGER - 0.36 else -1
	return super._recovery_pose(h)

func _process(delta: float) -> void:
	super._process(delta)
	if not link_enabled or not combat_live or battle_finished or not is_instance_valid(armory_hazard):
		return
	var h := armory_hazard
	if not h.running:
		return
	var line := ""
	if h.phase == SWEEP.WARN and h.warnings == 1:
		line = "СВЯЗЬ · ОРУЖЕЙНИК"
	elif h.phase == SWEEP.RECOVER:
		if h.warnings == 1 and h.interrupted and h.remaining > LINK.STAGGER - 1.0:
			line = "ЗАМАХ СОРВАН"
		else:
			line = "ЛАТЫ · +25% УРОНА"
	if not line.is_empty():
		line += (" · %.1f с" % (ceilf(h.remaining * 10.0) / 10.0)).replace(".", ",")
	if line != last_display:
		last_display = line
		if not line.is_empty():
			_set_enemy_label(line)

func _finish_battle(player_won: bool) -> void:
	if battle_finished:
		return
	super._finish_battle(player_won)
	var hp := 0.0
	for actor: BattleUnit in units:
		if actor.team == 0 and actor.visual_role != "jack":
			hp += actor.hp
	var h := armory_hazard
	var summary := "Замах сорван" if link_enabled and h.interrupted else "Взмахов — %d" % h.resolves
	_set_enemy_label("НЕЖИТЬ")
	result_subtitle.text = ("%s · Потеряно %.1f HP" % [summary, opening_hp - hp]).replace(".", ",")
