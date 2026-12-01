extends Control
## Standalone F6. No live campaign routing. Missing layers never trigger resolve.
const FILM := preload("res://scripts/travel/act2_batch2_motion.gd")
const STORY := preload("res://resources/travel/act2/batch2_storyboard.json")
const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const PARTIES := [["knight"],["ranger"],["mage"],["knight","ranger"],["knight","mage"],["ranger","mage"],["knight","ranger","mage"]]
var scene_index := 0
var branch_index := 0
var party_index := 6
var state: Node
var model := RUN.new()
var stage: Node2D
var caption: Label
var controls: Label
var safe := false
var paused := false
var elapsed := 0.0

func _ready() -> void:
	state=get_node_or_null("/root/RunState")
	safe=state!=null and SAVE.instance().path.is_empty() and MEMORY.instance().path.is_empty() and ARCHIVE.instance().path.is_empty()
	caption=_label(Rect2(22,682,1236,34),19)
	controls=_label(Rect2(22,12,1236,80),18)
	replay()

func _label(rect: Rect2,size_px: int) -> Label:
	var l:=Label.new()
	l.position=rect.position
	l.size=rect.size
	l.z_index=900
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",size_px)
	l.add_theme_color_override("font_color",Color("ead9b7"))
	l.add_theme_color_override("font_shadow_color",Color.BLACK)
	l.add_theme_constant_override("shadow_offset_y",2)
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l

func _card(id: String) -> Dictionary:
	for card in RUN.CATALOG.data:
		if card.id==id:
			return card
	return {}

func _story() -> Array:
	return STORY.data

func _create_stage() -> Node2D:
	return FILM.new()

func replay() -> bool:
	if not safe:
		controls.text="Запустите отдельно через F6. Сохранения не затрагиваются."
		return false
	if is_instance_valid(stage):
		stage.free()
		stage=null
	elapsed=0.0
	paused=false
	caption.text="Z/X сцена · ←/→ исход · 1/2/3 размер · Q/E состав · P пауза · R повтор · H интерфейс"
	var p: Dictionary=_story()[scene_index]
	var branch: Dictionary=p.branches[branch_index]
	var party: Array=PARTIES[party_index]
	stage=_create_stage()
	add_child(stage)
	if not stage.configure_event(p.id,party,branch.id):
		var missing: Array[String]=stage.missing_assets
		var note: String="Не загружены обязательные слои (%d):\n%s" % [missing.size(),"\n".join(missing)] if not missing.is_empty() else "Слои или атласы не прошли проверку формата."
		controls.text="TRAVEL II · КАНДИДАТ · №%d %s\n%s\n\n%s" % [int(p.number),p.title,branch.label,note]
		stage.free()
		stage=null
		return false
	state.reset_run()
	if not state.choose_protagonist(party[0]):
		stage.free()
		stage=null
		return false
	for i in range(1,party.size()):
		if not state.recruit_companion(party[i],"Travel II motion"):
			stage.free()
			stage=null
			return false
	for role in party:
		state.change_hero_hp(role,-30)
	state.gold=40
	model.setup(713)
	if "repair_iron" in branch.get("requires",[]) or branch.id=="restore_iron":
		model.active=_card("act2_horseshoe_on_door")
		if model.resolve_event(state,"iron").is_empty():
			stage.free()
			stage=null
			return false
	model.active=_card(p.id)
	var result:=model.resolve_event(state,branch.id)
	if result.is_empty():
		stage.free()
		stage=null
		return false
	controls.text="№%d %s · %s\n%s" % [int(p.number),p.title,result," / ".join(party)]
	return true

func _process(delta: float) -> void:
	if is_instance_valid(stage) and not paused:
		elapsed=minf(elapsed+delta,FILM.FILM_END)
		stage.seek(elapsed)

func _unhandled_key_input(event: InputEvent) -> void:
	if not safe or not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_Z,KEY_X:
			scene_index=posmod(scene_index+(-1 if event.keycode==KEY_Z else 1),_story().size())
			branch_index=0
			replay()
		KEY_LEFT,KEY_RIGHT:
			branch_index=posmod(branch_index+(-1 if event.keycode==KEY_LEFT else 1),_story()[scene_index].branches.size())
			replay()
		KEY_Q,KEY_E:
			party_index=posmod(party_index+(-1 if event.keycode==KEY_Q else 1),PARTIES.size())
			replay()
		KEY_1:
			party_index=posmod(party_index+1,3) if party_index<3 else 0
			replay()
		KEY_2:
			party_index=3+posmod(party_index-3+1,3) if party_index in [3,4,5] else 3
			replay()
		KEY_3:
			party_index=6
			replay()
		KEY_H:
			controls.visible=not controls.visible
			caption.visible=controls.visible
		KEY_P: paused=not paused
		KEY_R: replay()
