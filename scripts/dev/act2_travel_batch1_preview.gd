extends Control
## Standalone F6: real event resolver, in-memory fixture only.
const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
const PLAYER := preload("res://scripts/dev/act2_travel_batch1_player.gd")
const FILM := preload("res://scripts/travel/act2_batch1.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const PARTIES := [["knight"],["ranger"],["mage"],["knight","ranger"],["knight","mage"],["ranger","mage"],["knight","ranger","mage"]]

var scene_index := 0
var branch := 0
var party_index := 6
var movie: Control
var toolbar: Label
var model := RUN.new()
var state: Node
var safe := false
var paused := false

func _ready() -> void:
	state = get_node_or_null("/root/RunState")
	safe = state!=null and SAVE.instance().path.is_empty() and MEMORY.instance().path.is_empty() and ARCHIVE.instance().path.is_empty()
	toolbar = Label.new()
	toolbar.position = Vector2(18,12)
	toolbar.size = Vector2(1244,66)
	toolbar.add_theme_font_size_override("font_size",16)
	toolbar.add_theme_color_override("font_color",Color("f5dfbf"))
	toolbar.add_theme_color_override("font_shadow_color",Color.BLACK)
	toolbar.add_theme_constant_override("shadow_offset_y",2)
	toolbar.z_index = 1000
	add_child(toolbar)
	if not safe:
		toolbar.text = "Запустите отдельно через F6. Сохранения не затрагиваются."
		return
	replay()

func replay() -> bool:
	if not safe:
		return false
	if is_instance_valid(movie):
		movie.free()
	state.reset_run()
	var party: Array = PARTIES[party_index]
	if not state.choose_protagonist(party[0]):
		return false
	for i in range(1,party.size()):
		if not state.recruit_companion(party[i],"Просмотр Travel II"):
			return false
	# Hurt heroes so that healing choices show the real change.
	for role in party:
		state.change_hero_hp(role,-30)
	state.gold = 40
	model.setup(713)
	var id: String = FILM.EVENT_IDS[scene_index]
	for data in RUN.CATALOG.data:
		if data.id == id:
			model.active = data
			break
	var choice: String = FILM.PROFILES.data[id].actions[branch]
	var message := model.resolve_event(state,choice)
	if message.is_empty():
		toolbar.text = "Событие не разрешено."
		return false
	movie = PLAYER.new()
	movie.hold_at_end = true
	if not movie.prepare(id,state.party_roles,state.get_event_outcome(id),message):
		movie.free()
		toolbar.text = "Не удалось загрузить сцену."
		return false
	movie.finished.connect(replay,CONNECT_DEFERRED)
	add_child(movie)
	move_child(toolbar,-1)
	paused = false
	toolbar.text = "%s · %s · %s\nZ/X сцена · ←/→ исход · 1/2/3 размер · Q/E состав · P пауза · R повтор · H интерфейс" % [id,message," / ".join(party)]
	return true

func _unhandled_key_input(event: InputEvent) -> void:
	if not safe or not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_Z: scene_index=posmod(scene_index-1,FILM.EVENT_IDS.size()); branch=0; replay()
		KEY_X: scene_index=posmod(scene_index+1,FILM.EVENT_IDS.size()); branch=0; replay()
		KEY_LEFT,KEY_RIGHT: branch=1-branch; replay()
		KEY_Q: party_index=posmod(party_index-1,PARTIES.size()); replay()
		KEY_E: party_index=posmod(party_index+1,PARTIES.size()); replay()
		KEY_1: party_index=posmod(party_index+1,3) if party_index<3 else 0; replay()
		KEY_2: party_index=3+posmod(party_index-3+1,3) if party_index in [3,4,5] else 3; replay()
		KEY_3: party_index=6; replay()
		KEY_R: replay()
		KEY_P:
			if is_instance_valid(movie):
				paused=not paused
				movie.set_paused(paused)
		KEY_H:
			toolbar.visible=not toolbar.visible
			if is_instance_valid(movie):
				movie.controls.visible=toolbar.visible
