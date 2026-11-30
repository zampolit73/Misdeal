extends Control
## Isolated camera/storyboard review only. Never mounted by the live deck.
const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
const DATA := preload("res://resources/travel/act2/batch2_storyboard.json")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const PARTIES := [["knight"],["ranger"],["mage"],["knight","ranger"],["knight","mage"],["ranger","mage"],["knight","ranger","mage"]]
const SHOT_TIME := 2.7
const FRAME := Rect2(28,84,824,412)
var scene_index := 0
var branch_index := 0
var party_index := 6
var model := RUN.new()
var state: Node
var safe := false
var paused := false
var elapsed := 0.0
var texture: Texture2D
var summary := ""
var header: Label
var copy: Label
var details: Label
var footer: Label

func _ready() -> void:
	state = get_node_or_null("/root/RunState")
	safe = state != null and SAVE.instance().path.is_empty() and MEMORY.instance().path.is_empty() and ARCHIVE.instance().path.is_empty()
	header = _label(Rect2(28,12,1224,62),22)
	copy = _label(Rect2(875,86,377,412),19)
	details = _label(Rect2(28,505,1224,126),18)
	footer = _label(Rect2(28,642,1224,65),16)
	if not safe:
		header.text = "Запустите отдельно через F6. Сохранения не затрагиваются."
		set_process(false)
		return
	replay()

func _label(rect: Rect2, points: int) -> Label:
	var label := Label.new()
	label.position = rect.position
	label.size = rect.size
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",points)
	label.add_theme_color_override("font_color",Color("ead9b7"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label

func profile() -> Dictionary:
	return DATA.data[scene_index]

func branch() -> Dictionary:
	return profile().branches[branch_index]

func _card(id: String) -> Dictionary:
	for card in RUN.CATALOG.data:
		if card.id == id:
			return card
	return {}

func replay() -> bool:
	if not safe:
		return false
	texture = null
	elapsed = 0.0
	paused = false
	summary = ""
	var p := profile()
	var b := branch()
	var party: Array = PARTIES[party_index]
	state.reset_run()
	if not state.choose_protagonist(party[0]):
		return false
	for i in range(1,party.size()):
		if not state.recruit_companion(party[i],"Раскадровка Travel II"):
			return false
	for role in party:
		state.change_hero_hp(role,-30)
	state.gold = 40
	model.setup(713)
	# Use the real preceding choice, not an invented flag, for the conditional branch.
	if b.id == "restore_iron":
		model.active = _card("act2_horseshoe_on_door")
		if model.resolve_event(state,"iron").is_empty():
			return false
	model.active = _card(p.id)
	summary = model.resolve_event(state,b.id)
	if summary.is_empty():
		header.text = "Исход не разрешён."
		return false
	var img := Image.new()
	if img.load_webp_from_buffer(FileAccess.get_file_as_bytes(p.art_path)) != OK:
		header.text = "Не загружен утверждённый арт: " + p.id
		return false
	texture = ImageTexture.create_from_image(img)
	_update_copy()
	queue_redraw()
	return true

func seek(time: float) -> void:
	elapsed = clampf(time,0.0,SHOT_TIME*3.0)
	_update_copy()
	queue_redraw()

func _process(delta: float) -> void:
	if safe and not paused and texture != null:
		seek(elapsed+delta)

func _shot_index() -> int:
	return mini(2,int(elapsed/SHOT_TIME))

func _update_copy() -> void:
	if texture == null:
		return
	var p := profile()
	var b := branch()
	var i := _shot_index()
	header.text = "TRAVEL II · РАСКАДРОВКА · №%d %s" % [int(p.number),p.title]
	copy.text = "%s\n\nКадр %d / 3\n%s\n\n%s" % [b.label,i+1,b.shots[i][0],summary]
	details.text = "Постановка: %s\nСостав: %s" % [p.stage," / ".join(PARTIES[party_index])]
	footer.text = "Z/X — сцена · ←/→ — исход · Q/E — состав · P — пауза · R — повтор\nУтверждённая иллюстрация и план камеры; NPC и предметы ещё не анимированы."

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("171311"))
	draw_rect(Rect2(866,82,390,420),Color("29221b"))
	if texture == null:
		return
	var shots: Array = branch().shots
	var i := _shot_index()
	var shot: Array = shots[i]
	var from: Array = shots[maxi(0,i-1)]
	var u := smoothstep(0.0,1.0,clampf((elapsed-i*SHOT_TIME)/0.85,0.0,1.0))
	var focus := Vector2(float(from[1]),float(from[2])).lerp(Vector2(float(shot[1]),float(shot[2])),u)
	var zoom := lerpf(float(from[3]),float(shot[3]),u)
	var source := texture.get_size()
	var ratio := FRAME.size.x/FRAME.size.y
	var span := Vector2(minf(source.x,source.y*ratio),minf(source.y,source.x/ratio))/zoom
	var pos := (source*focus-span*0.5).clamp(Vector2.ZERO,source-span)
	draw_texture_rect_region(texture,FRAME,Rect2(pos,span))
	draw_rect(FRAME,Color("ad8c56"),false,2.0)
	draw_rect(Rect2(28,498,824,3),Color("44382a"))
	draw_rect(Rect2(28,498,824*elapsed/(SHOT_TIME*3.0),3),Color("ad8c56"))

func _unhandled_key_input(event: InputEvent) -> void:
	if not safe or not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_Z,KEY_X:
			scene_index = posmod(scene_index+(-1 if event.keycode==KEY_Z else 1),DATA.data.size())
			branch_index = 0
			replay()
		KEY_LEFT,KEY_RIGHT:
			branch_index = posmod(branch_index+(-1 if event.keycode==KEY_LEFT else 1),profile().branches.size())
			replay()
		KEY_Q,KEY_E:
			party_index = posmod(party_index+(-1 if event.keycode==KEY_Q else 1),PARTIES.size())
			replay()
		KEY_R: replay()
		KEY_P: paused = not paused
