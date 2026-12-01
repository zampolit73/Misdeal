extends "res://scripts/dev/act2_travel_batch2_motion_preview.gd"
## Exact early road outcomes; the authoritative resolver owns all effects.
const EARLY_FILM := preload("res://scripts/travel/act2_batch8_motion.gd")
const EVENT_IDS := ["act2_wheel_wager", "act2_bread_with_crown"]
var early_story: Array = []

func _story() -> Array:
	if early_story.is_empty():
		for id in EVENT_IDS:
			var data := _card(id)
			early_story.append({"id":id,"number":data.number,"title":data.title,"branches":data.options})
	return early_story

func _create_stage() -> Node2D:
	return EARLY_FILM.new()

func _discard_stage() -> bool:
	if is_instance_valid(stage):
		stage.free()
	stage=null
	return false

func replay() -> bool:
	if not safe:
		controls.text="Запустите отдельно через F6. Сохранения не затрагиваются."
		return false
	_discard_stage()
	elapsed=0.0
	paused=false
	caption.text="Z/X сцена · ←/→ исход · 1/2/3 размер · Q/E состав · P пауза · R повтор · H интерфейс"
	var p: Dictionary=_story()[scene_index]
	var choice: Dictionary=p.branches[branch_index]
	var party: Array=PARTIES[party_index]
	stage=_create_stage()
	add_child(stage)
	if not stage.configure_event(p.id,party,choice.id):
		controls.text="TRAVEL II · КАНДИДАТ · №%d %s\nНе готовы слои: %s" % [int(p.number),p.title,"\n".join(stage.missing_assets)]
		return _discard_stage()
	state.reset_run()
	if not state.choose_protagonist(party[0]):
		return _discard_stage()
	for i in range(1,party.size()):
		if not state.recruit_companion(party[i],"Travel II motion"):
			return _discard_stage()
	for role in party:
		state.change_hero_hp(role,-10 if role==party[0] else -30)
	state.gold=40
	model.setup(713)
	model.active=_card(p.id)
	var result:=model.resolve_event(state,choice.id)
	if result.is_empty() or state.get_event_outcome(p.id)!=choice.id:
		controls.text="Исход не подтверждён resolver."
		return _discard_stage()
	controls.text="№%d %s · %s\n%s" % [int(p.number),p.title,result," / ".join(party)]
	return true
