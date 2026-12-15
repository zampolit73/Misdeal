extends Node2D
const FORGE := preload("res://scripts/travel/cinematic_v5/road_v5.gd")
const SCENES := ["Гремящий мост","Шепчущий колодец","Кошель мертвеца"]
var scene_index := 0
const PARTIES := [["knight"],["ranger"],["mage"],["knight","ranger"],["knight","mage"],["ranger","mage"],["knight","ranger","mage"]]
const TITLES := {
	"rush_success":"Перебежать — успех","rush_failure":"Перебежать — срыв",
	"scavenge":"Собрать монеты","careful":"Идти медленно",
	"recruit":"Спасти следопыта","loot_recruitment":"Забрать сумку","abandon":"Оставить следопыта",
	"rescue_blood":"Спасти мага — кровь","rescue_gold":"Спасти мага — золото",
	"gift_upgrade":"Принять дар","pay_relic":"Реликвия","pay_upgrade":"Улучшение",
	"pay_refund":"Возврат монеты","leave_lost":"Оставить мага","leave":"Уйти",
	"safe":"Взять немного","greedy":"Взять больше","all_in":"Забрать кошель","untouched":"Не трогать"
}
var stage: Node2D
var party_index := 6
var action := "rush_success"
var companion := false
var paused := false
var muted := false
var clock := 0.0
var readout: Label
var controls: CanvasLayer
var fade: ColorRect
var metal: AudioStreamPlayer
var coins: AudioStreamPlayer
var step: AudioStreamPlayer
var last_step := -1
var finished := false

func _ready() -> void:
	var session := get_node_or_null("/root/QAHubSession")
	if session != null:
		var saved: Array = session.last_options.get("roles",PARTIES[6])
		var index := PARTIES.find(saved)
		if index >= 0: party_index = index
	controls = CanvasLayer.new()
	controls.layer = 210
	add_child(controls)
	var panel := ColorRect.new()
	panel.color = Color(0.025,0.019,0.015,0.88)
	panel.position = Vector2(12,12)
	panel.size = Vector2(1256,64)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	controls.add_child(panel)
	readout = Label.new()
	readout.position = Vector2(24,18)
	readout.add_theme_color_override("font_color",Color("#ead5b5"))
	readout.add_theme_font_size_override("font_size",14)
	controls.add_child(readout)
	var movie_overlay := CanvasLayer.new()
	movie_overlay.layer = 100
	add_child(movie_overlay)
	fade = ColorRect.new()
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.color = Color.BLACK
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	movie_overlay.add_child(fade)
	metal = _audio("creak.ogg",-15.0)
	coins = _audio("coins.ogg",-12.0)
	step = AudioStreamPlayer.new()
	step.volume_db = -19.0
	add_child(step)
	_replay()

func _audio(file: String, volume: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = AudioStreamOggVorbis.load_from_file("res://assets/audio/act1/"+file)
	player.volume_db = volume
	add_child(player)
	return player

func _replay() -> void:
	if is_instance_valid(stage):
		remove_child(stage)
		stage.free()
	stage = FORGE.new()
	add_child(stage)
	var valid := FORGE.scene_actions(FORGE.IDS[scene_index],PARTIES[party_index])
	if action not in valid: action = valid[0]
	paused = false
	finished = false
	clock = 0.0
	last_step = -1
	for p in [metal,coins,step]:
		p.stop()
		p.stream_paused = false
	step.stream = get_node("/root/SoundDirector").act1_sample("wood-step" if FORGE.IDS[scene_index]=="rattling_bridge" else "stone-step")
	if not stage.configure_scene(FORGE.IDS[scene_index],PARTIES[party_index],action,companion,true):
		readout.text = "Не удалось загрузить пилот. Проверьте импорт ресурсов."
		finished = true
		fade.color.a = 0.0
		return
	_sample(0.0)
	_update_label()

func _update_label() -> void:
	readout.text = "TRAVEL V5 · %s · %s · %s · %.1f/%.1f%s\nZ/X сцена  ·  ←/→ исход  ·  1/2/3 отряд  ·  Q/E состав  ·  P пауза  ·  R повтор  ·  J Джек  ·  H интерфейс  ·  M звук" % [SCENES[scene_index],TITLES[action]," / ".join(PARTIES[party_index]),clock,FORGE.DURATION," · ПАУЗА" if paused else ""]

func _sample(t: float) -> void:
	clock = clampf(t,0.0,FORGE.DURATION)
	stage.seek(clock)
	fade.color.a = 1.0-smoothstep(0.0,0.32,clock)

func _process(delta: float) -> void:
	if not is_instance_valid(stage) or not stage.available or paused or finished: return
	var before := clock
	_sample(clock+delta)
	if not muted:
		if before<FORGE.HANDOFF and clock>=FORGE.HANDOFF:
			var cue := metal if scene_index==0 and action in ["rush_failure","recruit"] else coins
			if action in ["rush_failure","rush_success","scavenge","recruit","loot_recruitment","rescue_gold","pay_refund","pay_upgrade","pay_relic","safe","greedy","all_in"] and cue.stream!=null: cue.play()
		var lead: Dictionary = stage.current_frame[stage.order[0]]
		var contact := int(float(lead.phase)/3.0)
		if stage.shot!="detail" and lead.clip=="walk" and contact!=last_step:
			last_step=contact
			if step.stream!=null: step.play()
	if clock >= FORGE.DURATION:
		# Hold the final state for inspection instead of forcing a loop.
		finished = true
		fade.color.a = 0.0
	_update_label()

func _cycle_action(delta: int) -> void:
	var valid := FORGE.scene_actions(FORGE.IDS[scene_index],PARTIES[party_index])
	action = valid[posmod(valid.find(action)+delta,valid.size())]
	_replay()

func _select_count(count: int) -> void:
	var indices: Array[int] = []
	for i in PARTIES.size():
		if PARTIES[i].size()==count: indices.append(i)
	var old := indices.find(party_index)
	party_index = indices[posmod(old+1,indices.size())]
	_replay()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_Z: scene_index=posmod(scene_index-1,FORGE.IDS.size()); _replay()
		KEY_X: scene_index=posmod(scene_index+1,FORGE.IDS.size()); _replay()
		KEY_LEFT: _cycle_action(-1)
		KEY_RIGHT: _cycle_action(1)
		KEY_1: _select_count(1)
		KEY_2: _select_count(2)
		KEY_3: _select_count(3)
		KEY_Q: party_index=posmod(party_index-1,PARTIES.size()); _replay()
		KEY_E: party_index=posmod(party_index+1,PARTIES.size()); _replay()
		KEY_R: _replay()
		KEY_P:
			paused=not paused
			for player in [metal,coins,step]: player.stream_paused=paused
			_update_label()
		KEY_J: companion=not companion; _replay()
		KEY_H: controls.visible=not controls.visible
		KEY_M:
			muted=not muted
			if muted:
				for player in [metal,coins,step]: player.stop()
		KEY_SPACE: _replay()

func qa_toolbar_visible() -> bool:
	return controls.visible

func _exit_tree() -> void:
	for player in [metal,coins,step]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null
