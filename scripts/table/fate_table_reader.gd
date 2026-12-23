extends Control
## Transparent input owner for the physical spread. The table's usual modal
## lock stays in force until the seated camera and GUI have both returned.
const FONT := preload("res://scripts/ui/misdeal_typography.gd")
const PRINT := preload("res://scripts/table/fate_table_print.gd")
var circle: Node3D
var layers := {}
var closing := false
var back: Button
var title: Label
var detail: Label
var status: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	for child in get_parent().get_children():
		if child is CanvasItem and child != self:
			layers[child] = child.modulate.a
	circle.reading = true
	modulate.a = 0.0
	_label(Rect2(34,17,400,42), "Расклад судьбы", 32, true)
	status = _label(Rect2(36,61,336,32),"",21,false)
	var discard: String = circle.table.get_node("DiscardCount").text
	if not circle.road and not RunState.rejected_card_ids.is_empty():
		discard += "   ·   "+circle._title(RunState.rejected_card_ids.back()).capitalize()
	var hold := "Удержание свободно"
	if circle.road:
		hold = "Южная дорога"
	elif RunState.has_held_card():
		hold = "Удержано   ·   " + circle._title(RunState.held_card_id).capitalize()
	elif RunState.fate_hold_used:
		hold = "Удержание использовано"
	_label(Rect2(855,23,390,32),hold,21,false,HORIZONTAL_ALIGNMENT_RIGHT)
	_label(Rect2(855,58,390,30),"Сброс   ·   "+discard,20,false,HORIZONTAL_ALIGNMENT_RIGHT)
	title = _label(Rect2(35,611,490,39),"",25,true)
	detail = _label(Rect2(36,648,500,62),"",19,false)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	back = Button.new()
	back.text = "К столу    [R]"
	back.add_theme_font_override("font",FONT.face(true))
	back.add_theme_font_size_override("font_size",23)
	back.add_theme_color_override("font_color",Color("f8d395"))
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("211310f8")
	bg.border_color = Color("ba834c")
	bg.set_border_width_all(2)
	bg.set_corner_radius_all(6)
	bg.shadow_size = 4
	bg.shadow_color = Color("060402ba")
	for key in ["normal","hover","pressed","focus"]:
		back.add_theme_stylebox_override(key,bg)
	back.position = Vector2(1048,632)
	back.size = Vector2(194,54)
	back.pressed.connect(close)
	add_child(back)
	back.grab_focus()
	_select(12 if circle.count in [0,12] else circle.count-1)

func _label(rect: Rect2, value: String, size_px: int, strong: bool, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = value
	label.position = rect.position
	label.size = rect.size
	label.clip_text = true
	label.horizontal_alignment = align
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font",FONT.face(strong))
	label.add_theme_font_size_override("font_size",size_px)
	label.add_theme_color_override("font_color",Color("ffd892") if strong else Color("ffeece"))
	label.add_theme_color_override("font_outline_color",Color("110908e8"))
	label.add_theme_constant_override("outline_size",6)
	add_child(label)
	return label

func _draw() -> void:
	for i in 42:
		var veil := Color(0.026,0.014,0.010,0.91*(1.0-i/42.0))
		draw_rect(Rect2(0,i*4,size.x,4),veil)
		draw_rect(Rect2(0,size.y-4-i*4,size.x,4),veil)

	# Project the numbers from the real cards, including the current lean.
	# Keep the inscriptions clear while the last card is in the air.
	if circle.zoom < 0.68:
		return
	var cam: Camera3D = circle.camera
	var font := FONT.face(true)
	for i in 13:
		if i == circle.count-1 and circle.age < circle.FLIGHT:
			continue
		var card: Sprite3D = circle.cards[i]
		var p := cam.unproject_position(card.to_global(Vector3(0,0.70,0)))
		var px := 24 if i==12 else 19
		p += Vector2(-35,-7 if i!=12 else -5)
		var ink := Color("ffdf98") if i==circle.selected else Color("ebbf83")
		draw_string_outline(font,p,PRINT.ROMAN[i],HORIZONTAL_ALIGNMENT_CENTER,70,px,5,Color("120907"))
		draw_string(font,p,PRINT.ROMAN[i],HORIZONTAL_ALIGNMENT_CENTER,70,px,ink)

func _select(i: int) -> void:
	queue_redraw()
	circle.selected = i
	title.text = PRINT.ROMAN[i]+"    "+circle.captions[i]
	detail.text = circle.details[i]
	for label in [title,detail]:
		var font: Font = label.get_theme_font("font")
		var fs := 25 if label == title else 19
		var lines := 1 if label == title else 2
		while fs > 15 and font.get_multiline_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,490,fs).y > font.get_height(fs)*lines+2:
			fs -= 1
		label.add_theme_font_size_override("font_size",fs)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_R,KEY_ESCAPE] or event.physical_keycode == KEY_R:
			get_viewport().set_input_as_handled()
			close()
		elif event.keycode in [KEY_LEFT,KEY_UP,KEY_RIGHT,KEY_DOWN]:
			get_viewport().set_input_as_handled()
			_select(posmod(circle.selected+(-1 if event.keycode in [KEY_LEFT,KEY_UP] else 1),13))
	if closing or circle.zoom < 0.95:
		return
	if event is InputEventMouseMotion or event is InputEventMouseButton or event is InputEventScreenTouch:
		var cam: Camera3D = circle.camera
		var p: Vector2 = event.position
		var ray := cam.project_ray_normal(p)
		var origin := cam.project_ray_origin(p)
		for i in 13:
			var piece: Sprite3D = circle.cards[i]
			var hit := origin+ray*((piece.position.y-origin.y)/ray.y)
			var local := piece.to_local(hit)
			if piece.visible and absf(local.x)<0.50 and absf(local.y)<0.73:
				_select(i)
				break

func _process(_delta: float) -> void:
	var amount: float = circle.zoom
	if amount<1.0 or circle.age<1.8:
		queue_redraw()
	modulate.a = smoothstep(0.49,0.98,amount)
	for layer in layers:
		if is_instance_valid(layer):
			layer.modulate.a = layers[layer]*(1.0-smoothstep(0,0.42,amount))
	var broken := floori(circle.count/4.0)
	if circle.count in [4,8,12] and circle.age < circle.FLIGHT:
		broken -= 1
	var lock: String = ["Три цепи", "Две цепи", "Одна цепь", "Цепи разбиты"][broken]
	status.text = "%d / 12     ·     %s" % [circle.count,lock]
	if closing and amount <= 0.0:
		queue_free()

func close() -> void:
	closing = true
	circle.reading = false

func _exit_tree() -> void:
	if is_instance_valid(circle):
		circle.reading = false
		circle.selected = -1
	for layer in layers:
		if is_instance_valid(layer):
			layer.modulate.a = layers[layer]
