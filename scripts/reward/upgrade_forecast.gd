extends Control
## Preview only. Use the same hypothetical upgrade as the detailed reader.
const DOSSIER := preload("res://scripts/ui/squad_dossier_v3.gd")
const PANEL := preload("res://scripts/ui/squad_dossier_d413.gd")
const SYMBOLS := preload("res://scripts/ui/squad_dossier_d414.gd")
const TYPE := preload("res://scripts/ui/misdeal_typography.gd")
const FIELDS := [
	["hp","Макс. HP","heart",1],
	["damage","Урон","swords",2],
	["attack_rate","Атак / сек","cadence",2],
	["attack_range","Дальность","range",1],
	["minimum_range","Мин. дист.","range",1],
	["move_speed","Скорость","speed",1],
	["splash_radius","Радиус","range",1],
	["splash_damage","Побочный","burst",1]
]
const GOLD := Color("f2c886")
const PALE := Color("f0dfc5")
const GAIN := Color("b9de91")
const LOSS := Color("fe9482")
var _slip: Panel
var _shown := -1
var _panels: Dictionary = {}
var _time := 0.0
var _light: GradientTexture2D
var _buttons: Array[Button] = []
var _wax: Dictionary = {}
var _pivot := 0.0
var _locked := false
var _reveal: Tween

func arrange(offers: Array[Dictionary], buttons: Array[Button]) -> void:
	name = "Forecast"
	mouse_filter = MOUSE_FILTER_IGNORE
	size = Vector2(1280,720)
	_buttons = buttons.duplicate()
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0,0.16,0.48,1.0])
	gradient.colors = PackedColorArray([Color("ffe89bc6"),Color("ffac547d"),Color("ec681425"),Color("ad3d0400")])
	_light = GradientTexture2D.new()
	_light.gradient = gradient
	_light.fill = GradientTexture2D.FILL_RADIAL
	_light.fill_from = Vector2(0.5,0.5)
	_light.fill_to = Vector2(1.0,0.5)
	_light.width = 112
	_light.height = 112
	for i in buttons.size():
		var button := buttons[i]
		var offer := offers[i]
		var id := str(offer.get("upgrade_id",""))
		if id.is_empty(): continue
		var upgrade := RunState.get_hero_upgrade(id)
		if upgrade == null or not RunState.is_role_in_party(upgrade.target_role) or RunState.has_hero_upgrade(id):
			continue
		var before := RunState.get_effective_hero_stats(upgrade.target_role)
		var after := RunState.get_effective_hero_stats(upgrade.target_role,0.0,null,upgrade)
		if before.is_empty() or after.is_empty(): continue
		_panels[i] = _make_slip(upgrade, before, after)
		var action := button.get_node("UnifiedAction") as TextureRect
		var backing := Panel.new()
		backing.mouse_filter = MOUSE_FILTER_IGNORE
		backing.name = "Vermilion"
		var style := StyleBoxFlat.new()
		style.bg_color = Color("591914")
		style.border_color = Color("9d5931")
		style.set_border_width_all(2)
		style.set_corner_radius_all(4)
		style.corner_detail = 2
		backing.add_theme_stylebox_override("panel",style)
		backing.position = Vector2(6,3)
		backing.size = action.size-Vector2(12,6)
		action.add_child(backing)
		action.move_child(backing,0)
		backing.hide()
		_wax[i] = backing
		button.focus_entered.connect(_select.bind(i))
		button.mouse_entered.connect(_point.bind(i))
	if _panels.has(0): _select(0)

func _point(index: int) -> void:
	var button := _buttons[index]
	if _locked or button.disabled: return
	if not button.has_focus(): button.grab_focus()
	_select(index)

func _select(index: int) -> void:
	if _locked or not _panels.has(index): return
	for i in _wax:
		_wax[i].visible = i == index
		var caption := _buttons[i].get_node("UnifiedAction/Caption") as Label
		caption.add_theme_color_override("font_color",Color("fff0c6") if i == index else Color("32180d"))
	if index == _shown: return
	if is_instance_valid(_slip): _slip.hide()
	_shown = index
	_pivot = _buttons[index].get_rect().get_center().x
	_slip = _panels[index]
	_slip.show()
	if _reveal: _reveal.kill()
	_reveal = create_tween().set_parallel(true)
	_slip.position.y = 510.0
	_slip.modulate.a = 0.6
	_reveal.tween_property(_slip,"position:y",494.0,0.19).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_reveal.tween_property(_slip,"modulate:a",1.0,0.12)

func sync_lock(locked: bool, picked: int) -> void:
	_locked = false
	for i in _panels:
		if _buttons[i].name == "Option%d" % picked:
			_select(i)
	_locked = locked

func _number(value: float, digits: int, percent: bool) -> String:
	var n := String.num(value * (100.0 if percent else 1.0), digits).replace(".",",")
	return n+"%" if percent else n

func _make_slip(upgrade: HeroUpgradeData, before: Dictionary, after: Dictionary) -> Panel:
	var p := Panel.new()
	p.mouse_filter = MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel",PANEL._material(true))
	p.position = Vector2(14,494)
	p.size = Vector2(324,205)
	add_child(p)
	p.hide()
	var role := upgrade.target_role
	var thumb := TextureRect.new()
	thumb.set_script(DOSSIER.WEBP_TEXTURE)
	thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	thumb.mouse_filter = MOUSE_FILTER_IGNORE
	thumb.position = Vector2(18,17)
	thumb.size = Vector2(68,51)
	p.add_child(thumb)
	thumb.call("load_webp_path", str(DOSSIER.PORTRAITS[role]).replace(".webp","_thumb.webp"),Vector2i(640,480))
	_label(p,str(DOSSIER.NAMES[role]),98,16,212,15,GOLD)
	_label(p,upgrade.title,98,40,212,20,PALE,true)
	var rule := ColorRect.new()
	rule.mouse_filter = MOUSE_FILTER_IGNORE
	rule.position = Vector2(19,76)
	rule.size = Vector2(286,1)
	rule.color = Color("936238")
	p.add_child(rule)
	var rows := []
	for spec in FIELDS:
		var field: String = spec[0]
		if before.has(field) and after.has(field) and not is_equal_approx(before[field],after[field]):
			rows.append(spec)
	var spacing := minf(32.0,106.0/maxi(1,rows.size()))
	var y := 81.0+(108.0-spacing*rows.size())*0.5
	for row in rows:
		var field: String = row[0]
		var high: bool = float(after[field]) > float(before[field])
		var good := not high if field == "minimum_range" else high
		var color := GAIN if good else LOSS
		var icon := TextureRect.new()
		icon.texture = SYMBOLS._icon(row[2])
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.mouse_filter = MOUSE_FILTER_IGNORE
		icon.position = Vector2(20,y+5)
		icon.size = Vector2(16,16)
		p.add_child(icon)
		_label(p,row[1],41,y,94,17,PALE)
		_label(p,_number(before[field],row[3],field=="splash_damage"),135,y,59,17,PALE,false,true)
		_label(p,"→",203,y,22,19,GOLD)
		_label(p,_number(after[field],row[3],field=="splash_damage"),227,y,74,19,color,true,true)
		y += spacing
	return p

func _label(parent: Control, value: String, x: float, y: float, w: float, point: int, color: Color, bold := false, right := false) -> void:
	var label := Label.new()
	label.mouse_filter = MOUSE_FILTER_IGNORE
	var font := TYPE.face(bold)
	label.add_theme_font_override("font",font)
	while point > 13 and font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,point).x > w: point -= 1
	label.add_theme_font_size_override("font_size",point)
	label.add_theme_color_override("font_color",color)
	label.position = Vector2(x,y)
	label.size = Vector2(w,26)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if right: label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.text = value
	parent.add_child(label)

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	if _light == null: return
	for pos in [Vector2(41,308),Vector2(96,387)]:
		var phase: float = _time*6.7+pos.x
		var size_px := 128.0+11.0*sin(phase)+8.0*cos(phase*1.42)
		var span := Vector2(size_px,size_px*1.22)
		draw_texture_rect(_light,Rect2(pos-span*0.5,span),false,Color(1,1,1,0.47))
	var glint := 0.65+0.26*cos(_time*2.9)
	draw_texture_rect(_light,Rect2(290,369,42,42),false,Color(1.0,0.44,0.25,glint))
	if _shown<0: return
	var pin := Vector2(_pivot,178)
	draw_texture_rect(_light,Rect2(pin-Vector2(43,20),Vector2(86,40)),false,Color(1,0.93,0.62,glint))
	draw_colored_polygon(PackedVector2Array([pin+Vector2(-9,-6),pin+Vector2(9,-6),pin+Vector2(0,5)]), Color("4b2115"))
	draw_colored_polygon(PackedVector2Array([pin+Vector2(-6,-5),pin+Vector2(6,-5),pin+Vector2(0,2)]), Color("fbd696"))
