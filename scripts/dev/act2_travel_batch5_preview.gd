extends "res://scripts/dev/act2_travel_batch2_motion_preview.gd"
## Choice labels are catalog IDs; the presentation uses the actual committed outcomes.
const RIVER_FILM := preload("res://scripts/travel/act2_batch5_motion.gd")
const RIVER_RULES := preload("res://scripts/event/act2_red_sails_rules.gd")
const EVENT_IDS := ["act2_grain_ledger", "act2_river_healer", "act2_carters_in_ditch"]
const OUTCOMES := {"check": RIVER_RULES.PROOF, "wagons": RIVER_RULES.WAGONS, "fund": "infirmary_supplied"}
var river_story: Array = []
var witness_discount := false

func _story() -> Array:
	if river_story.is_empty():
		for id in EVENT_IDS:
			var data := _card(id)
			river_story.append({"id": id, "number": data.number, "title": data.title, "branches": data.options})
	return river_story

func _create_stage() -> Node2D:
	return RIVER_FILM.new()

func _discard_stage() -> bool:
	if is_instance_valid(stage):
		stage.free()
	stage = null
	return false

func replay() -> bool:
	if not safe:
		controls.text = "Запустите отдельно через F6. Сохранения не затрагиваются."
		return false
	_discard_stage()
	elapsed = 0.0
	paused = false
	caption.text = "Z/X сцена · ←/→ исход · 1/2/3 размер · Q/E состав · C свидетель · P/R/H"
	var p: Dictionary = _story()[scene_index]
	var choice: Dictionary = p.branches[branch_index]
	var party: Array = PARTIES[party_index]
	var outcome: String = OUTCOMES.get(choice.id, choice.id)
	stage = _create_stage()
	add_child(stage)
	# Preflight renderable layers before touching the isolated state.
	if not stage.configure_event(p.id, party, outcome):
		controls.text = "TRAVEL II · КАНДИДАТ · №%d %s\nНе готовы слои: %s" % [int(p.number), p.title, "\n".join(stage.missing_assets)]
		return _discard_stage()
	state.reset_run()
	if not state.choose_protagonist(party[0]):
		return _discard_stage()
	for i in range(1, party.size()):
		if not state.recruit_companion(party[i], "Travel II motion"):
			return _discard_stage()
	for role in party:
		state.change_hero_hp(role, -30)
	state.gold = 40
	model.setup(713)
	if p.id == RIVER_RULES.LEDGER and choice.id == "check" and witness_discount:
		model.active = _card("act2_bread_with_crown")
		if model.resolve_event(state, "pay_for_family").is_empty():
			return _discard_stage()
	if p.id == "act2_carters_in_ditch" and choice.id == "fix":
		model.active = _card("act2_southern_ruts")
		if model.resolve_event(state, "wheel").is_empty():
			return _discard_stage()
	model.active = _card(p.id)
	var result := model.resolve_event(state, choice.id)
	if result.is_empty() or state.get_event_outcome(p.id) != outcome:
		controls.text = "Исход не подтверждён resolver."
		return _discard_stage()
	controls.text = "№%d %s · %s\n%s%s" % [int(p.number), p.title, result, " / ".join(party), " · свидетель мельника" if witness_discount and choice.id == "check" else ""]
	return true

func _unhandled_key_input(event: InputEvent) -> void:
	if safe and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_C:
		witness_discount = not witness_discount
		replay()
		return
	super._unhandled_key_input(event)
