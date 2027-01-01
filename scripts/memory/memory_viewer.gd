extends Control
const PROFILE := preload("res://scripts/memory/memory_profile.gd")
const IVORY := Color("f6e8cb")
const BRASS := Color("dfb575")
const MOON := preload("res://assets/pixel/ui/chapel_v23/seal_0.webp")
const PORTRAITS := [Rect2(446,71,219,219),Rect2(121,494,158,158),Rect2(818,520,164,164),Rect2(447,977,171,171)]
# Normalised horizontal focus for each story illustration, in art_region_id order.
const FOCUS := [0.44,0.54,0.37,0.36,0.41,0.48,0.42,0.52,0.52,0.54,0.4,0.52,
	0.58,0.68,0.51,0.43,0.53,0.52,0.48,0.55,0.51,0.56,0.42,0.49]
const FRAME := preload("res://assets/pixel/ui/squad_dossier_d413/panel.webp")
const GROUPS := [["chronicle","Хроника"],["knight","Рыцарь"],["ranger","Следопыт"],["mage","Маг"]]
const GOLD := Color("c79958")
const BONE := Color("ead9b9")
const MUTED := Color("a69a87")
var profile: RefCounted
var reader: RichTextLabel
var art: Control
var group := "chronicle"
var list: HBoxContainer
var heading: Label
var title_label: Label
var section_label: Label
var canvas: Control
var page := 0
var selected_id := ""
var tabs: Dictionary = {}
var fragments: Dictionary = {}
var previous: Button
var next: Button
var closure_button: Button
var full_button: Button
var serif: SystemFont
var body: SystemFont
var zoom_button: Button
var zoom_layer: Control
var zoom_clip: Control
var zoom_image: Control
var zoom_percent: Label
var zoom_factor := 1.0
var zoom_pan := Vector2.ZERO
var zoom_dragging := false

const GLASS := preload("res://assets/story/a1v2/approved_vitrazh_memory.png")
const MAP := preload("res://assets/story/a1v2/regions.png")
const LIGHT := preload("res://scripts/memory/memory_light.gdshader")
const VIGNETTE := preload("res://scripts/memory/memory_story.gdshader")
const PANELS := [
	preload("res://assets/story/memory_v2/stories_1.webp"),
	preload("res://assets/story/memory_v2/stories_2.webp"),
	preload("res://assets/story/memory_v2/stories_3.webp"),
]
const NUMBERS := ["I","II","III","IV","V","VI","VII","VIII","IX","X","XI","XII"]
var discoveries: Array[String] = []
var initial_fragment_id := ""
var _catalog := PROFILE.catalog()
var _regions := MAP.get_image()
var _light := ShaderMaterial.new()
var _scene := ShaderMaterial.new()
var _illustration: TextureRect
var _line: Label
var _inscription: Label
var _tick := 0.0
var _age := 0.0
var _trim: Control
var _fade: Tween
var _current_group := ""
var _sequence: Array = []
var _mask := 0


func _ready() -> void:
	if profile == null:
		profile = PROFILE.instance()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 4095
	serif = SystemFont.new()
	serif.font_names = PackedStringArray(["Georgia", "Times New Roman", "Liberation Serif", "DejaVu Serif"])
	body = SystemFont.new()
	body.font_names = PackedStringArray(["Segoe UI", "Arial", "Liberation Sans", "DejaVu Sans"])
	var shade := ColorRect.new()
	shade.color = Color("080808")
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	canvas = Control.new()
	canvas.size = Vector2(1280,720)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(canvas)
	_frame(Rect2(557,-10,729,740))
	art = Control.new()
	art.size = Vector2(576,720)
	canvas.add_child(art)
	art.gui_input.connect(_art_input)
	art.mouse_exited.connect(_hover.bind(0))
	var mask := 0
	for item in _catalog:
		if profile.unlocked.has(item.id):
			mask |= 1 << (int(item.art_region_id)-1)
	_mask = mask
	_light.shader = LIGHT
	_light.set_shader_parameter("regions", ImageTexture.create_from_image(_regions))
	_light.set_shader_parameter("unlocked_mask", mask)
	_populate_art(art)
	_build_reader()
	resized.connect(_layout_canvas)
	_layout_canvas()
	var entry := initial_fragment_id
	if not profile.unlocked.has(entry):
		entry = "" if profile.unlocked.is_empty() else profile.unlocked.back()
	if entry.is_empty():
		_group("chronicle")
	else:
		_select(_catalog[int(entry.trim_prefix("SG"))-1])
	if not initial_fragment_id.is_empty() and initial_fragment_id == entry:
		if discoveries.is_empty():
			discoveries.append(entry)
		_restore()
	if not has_meta("from_table"):
		modulate.a = 0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.18)


func _build_reader() -> void:
	# The whole page stays in the original 704 px right pane.
	var ground := ColorRect.new()
	ground.position = Vector2(576,0)
	ground.size = Vector2(704,720)
	ground.color = Color(0.027,0.039,0.057,0.88)
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(ground)
	_scene.shader = VIGNETTE
	_illustration = TextureRect.new()
	_illustration.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_illustration.position = Vector2(576,0)
	_illustration.size = Vector2(704,335)
	_illustration.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_illustration.material = _scene
	canvas.add_child(_illustration)
	_trim = Control.new()
	_trim.size = canvas.size
	_trim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(_trim)
	_trim.draw.connect(_draw_trim)
	var header := _label("ВИТРАЖ ПАМЯТИ",Rect2(609,11,448,38),25,BRASS,true)
	header.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var tracking := FontVariation.new()
	tracking.base_font = serif
	tracking.spacing_glyph = 3
	header.add_theme_font_override("font",tracking)
	heading = _label("%d / 24"%profile.unlocked.size(),Rect2(1062,11,110,38),21,BRASS,true)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if not profile.error_message.is_empty():
		heading.text = "Сбой записи"
		heading.add_theme_font_size_override("font_size",15)
		heading.tooltip_text = profile.error_message
		heading.mouse_filter = Control.MOUSE_FILTER_STOP
	var exit_button := _button("×",Rect2(1202,6,48,46),close)
	exit_button.tooltip_text = "Закрыть · Esc"
	_ink(exit_button,30,false)
	for i in GROUPS.size():
		_add_tab(i)
	_inscription = _center("Память не меняет прошлого.\nОна возвращает ему лица.",Rect2(628,174,600,55),21,BONE)
	section_label = _center("",Rect2(614,235,628,24),16,BRASS)
	title_label = _center("",Rect2(594,258,668,58),44,IVORY)
	title_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	reader = RichTextLabel.new()
	reader.position = Vector2(628,340)
	reader.size = Vector2(600,141)
	reader.bbcode_enabled = true
	reader.focus_mode = Control.FOCUS_ALL
	reader.add_theme_font_override("normal_font",serif)
	reader.add_theme_color_override("default_color",Color("f1e5d1"))
	reader.add_theme_constant_override("normal_line_separation",4)
	canvas.add_child(reader)
	_line = _center("",Rect2(618,493,620,56),20,BRASS)
	var italic := serif.duplicate() as SystemFont
	italic.font_italic = true
	_line.add_theme_font_override("font",italic)
	list = HBoxContainer.new()
	list.position = Vector2(664,556)
	list.size = Vector2(528,75)
	list.alignment = BoxContainer.ALIGNMENT_CENTER
	list.add_theme_constant_override("separation",0)
	canvas.add_child(list)
	previous = _button("‹",Rect2(611,556,46,75),_step.bind(-1))
	next = _button("›",Rect2(1199,556,46,75),_step.bind(1))
	previous.tooltip_text = "Предыдущий осколок"
	next.tooltip_text = "Следующий осколок"
	for pointer in [previous,next]:
		pointer.accessibility_name = pointer.tooltip_text
		_ink(pointer,34,false,BRASS)
	zoom_button = _button("Увеличить витраж",Rect2(611,650,209,46),_open_zoom)
	closure_button = _button("Целая история",Rect2(828,650,200,46),_closure)
	full_button = _button("Весь витраж",Rect2(1036,650,209,46),_full_closure)
	for action in [zoom_button,closure_button,full_button]:
		_ink(action,19,false,IVORY)


func _center(text: String, area: Rect2, pt: int, ink: Color) -> Label:
	var label := _label(text,area,pt,ink,true)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _add_tab(i: int) -> void:
	var pair: Array = GROUPS[i]
	var count := _count(pair[0])
	var total := 12 if i == 0 else 4
	var tab := _button(pair[1],Rect2(609+161*i,55,155,59),_group.bind(pair[0]))
	tab.tooltip_text = "%s · %d из %d"%[pair[1],count,total]
	tab.accessibility_name = tab.tooltip_text
	var nameplate := tab.get_node("Caption") as Label
	nameplate.offset_left = 49
	nameplate.offset_right = -2
	nameplate.offset_bottom = -19
	var tally := _center("%d / %d"%[count,total],Rect2(49,29,104,21),16,BRASS)
	tally.reparent(tab,false)
	tab.draw.connect(_draw_tab.bind(tab,i))
	tabs[pair[0]] = tab


func _draw_tab(tab: Button,i: int) -> void:
	var chosen: bool = GROUPS[i][0] == group
	var lit := chosen or tab.is_hovered() or tab.has_focus()
	var c := Vector2(27,28)
	var r := 20.0
	var outline := PackedVector2Array()
	var coords := PackedVector2Array()
	# Take the four medallions from the same glass as the left pane.
	var crop: Rect2 = PORTRAITS[i]
	for j in 48:
		var axis := Vector2.from_angle(TAU*j/48)
		outline.append(c+axis*r)
		coords.append((crop.get_center()+axis*crop.size*0.5)/GLASS.get_size())
	tab.draw_circle(c,r+3.0,Color("08080b"))
	tab.draw_polygon(outline,PackedColorArray([Color.WHITE if lit else Color("b1aaa0")]),coords,GLASS)
	tab.draw_arc(c,r+0.5,0,TAU,56,Color("fed388") if lit else Color("8d6848"),1.5,true)
	tab.draw_arc(c,r+3,0,TAU,56,Color("947040") if lit else Color("59442f"),0.9,true)


func _draw_trim() -> void:
	_trim.draw_line(Vector2(604,51),Vector2(1252,51),Color("715536"),1,true)
	_line_wings(322,222,Color("af874c"),5)
	_line_wings(487,232,Color("674d32"),3)
	_line_wings(641,283,Color("775534"),3)
	if not _illustration.visible:
		_lock(_trim,Vector2(928,145),1.0,BRASS)
		return
	_trim.draw_texture_rect_region(MOON,Rect2(912,195,32,32),Rect2(168,0,69,66),Color(1,0.86,0.64,0.95))
	# Motion is confined to the illustrated band.
	for i in 23:
		var rise := fmod(_tick*(0.13+0.03*(i%4))+i*0.35,1.0)
		var x := 613.0+fposmod(i*79.39,625.0)+8*sin(i+rise*3)
		_trim.draw_circle(Vector2(x,231-110*rise),1.1 if i%4==0 else 0.72,Color(1,0.74,0.35,0.66*sin(rise*PI)),true,-1,true)


func _line_wings(y: float,w: float,color: Color,r: float) -> void:
	var center := Vector2(928,y)
	for side in [-1,1]:
		var direction := Vector2(side,0)
		_trim.draw_line(center+direction*(r+6),center+direction*w,color,1.0,true)
		_trim.draw_line(center+direction*12+Vector2(0,3),center+direction*w*0.57+Vector2(0,3),Color(color,0.35),0.8,true)
		_trim.draw_circle(center+direction*w,1.6,color)
		_trim.draw_circle(center+direction*(r+6),1.7,color)
	var pts := PackedVector2Array([Vector2(928-r,y),Vector2(928,y-r*1.5),Vector2(928+r,y),Vector2(928,y+r*1.5)])
	_trim.draw_colored_polygon(pts,color)
	_trim.draw_line(pts[1],pts[3],color.lightened(0.3),1,true)


func _lock(layer: Control,c: Vector2,s: float,ink: Color) -> void:
	layer.draw_arc(c,21*s,0,TAU,56,Color(ink,0.68),1,true)
	layer.draw_arc(c+Vector2(0,-3*s),6*s,PI,TAU,24,ink,2*s,true)
	layer.draw_rect(Rect2(c-Vector2(8,3)*s,Vector2(16,12)*s),ink)
	layer.draw_circle(c+Vector2(0,s),2*s,Color("171314"))


func _process(delta: float) -> void:
	_tick = fmod(_tick + delta, 3600.0)
	_light.set_shader_parameter("clock",_tick)
	_scene.set_shader_parameter("clock",_tick)
	if _age < 0.24 and fragments.has(selected_id):
		fragments[selected_id].queue_redraw()
	_age += delta
	if _illustration.visible:
		_scene.set_shader_parameter("elapsed",_age)
		_trim.queue_redraw()


func _restore() -> void:
	var shown := _mask
	for id in discoveries:
		shown &= ~(1 << (int(id.trim_prefix("SG"))-1))
	_light.set_shader_parameter("unlocked_mask",shown)
	var tween := create_tween()
	if has_meta("from_table"):
		tween.tween_interval(0.28)
	for id in discoveries:
		var number := int(id.trim_prefix("SG"))
		shown |= 1 << (number-1)
		tween.tween_callback(_start_reveal.bind(number,shown))
		var last: bool = id == discoveries.back()
		var duration := (1.7 if shown == 0xffffff else 1.15) if last else 0.55
		tween.tween_method(_reveal,0.0,1.0,duration)
	tween.tween_callback(_light.set_shader_parameter.bind("reveal_id",0))


func _start_reveal(number: int, mask: int) -> void:
	_light.set_shader_parameter("unlocked_mask",mask)
	_light.set_shader_parameter("reveal_id",number)
	_reveal(0.0)
	if mask == _mask:
		var sound := get_node_or_null("/root/SoundDirector")
		if sound != null:
			var chime := create_tween()
			chime.tween_interval(0.60 if mask == 0xffffff else 0.48)
			chime.tween_callback(sound.play_feedback.bind("warden-bell",1.78))


func _reveal(amount: float) -> void:
	_light.set_shader_parameter("reveal",amount)


func _layout_canvas() -> void:
	var factor:=minf(size.x/1280.0,size.y/720.0)
	canvas.scale=Vector2.ONE*factor
	canvas.position=(size-Vector2(1280,720)*factor)*0.5

func _frame(rect: Rect2) -> NinePatchRect:
	var node:=NinePatchRect.new()
	node.texture=FRAME
	node.position=rect.position
	node.size=rect.size
	node.patch_margin_left=38
	node.patch_margin_right=38
	node.patch_margin_top=36
	node.patch_margin_bottom=36
	node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	canvas.add_child(node)
	return node

func _label(text: String, rect: Rect2, point: int, color: Color, title: bool=false) -> Label:
	var node:=Label.new()
	node.position=rect.position
	node.size=rect.size
	node.text=text
	node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	node.add_theme_font_override("font",serif if title else body)
	node.add_theme_font_size_override("font_size",point)
	node.add_theme_color_override("font_color",color)
	canvas.add_child(node)
	return node

func _button(text: String, rect: Rect2, action: Callable) -> Button:
	var button:=Button.new()
	button.position=rect.position
	button.size=rect.size
	button.custom_minimum_size=rect.size
	button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	button.pressed.connect(action)
	var caption:=Label.new()
	caption.name="Caption"
	caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caption.offset_left=8
	caption.offset_right=-8
	caption.text=text
	caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
	caption.add_theme_font_override("font",body)
	caption.add_theme_font_size_override("font_size",14 if rect.size.y>40 else 13)
	caption.add_theme_color_override("font_color",BONE)
	button.add_child(caption)
	_skin_button(button,false)
	canvas.add_child(button)
	return button

func _skin_button(button: Button, selected: bool) -> void:
	for state in ["normal","hover","pressed","focus","disabled"]:
		var box:=StyleBoxFlat.new()
		box.bg_color=Color("34191a") if selected or state=="pressed" else Color("121011")
		box.border_color=GOLD if selected or state in ["hover","focus"] else Color("58412a")
		box.set_border_width_all(1)
		button.add_theme_stylebox_override(state,box)


func _ink(button: Button, point: int, chosen: bool, ink := BONE) -> void:
	var label := button.get_node("Caption") as Label
	label.add_theme_font_override("font",serif)
	label.add_theme_font_size_override("font_size",point)
	label.add_theme_color_override("font_color",Color("ffda91") if chosen else ink)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	for state in ["normal","hover","pressed","focus","disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.6,0.37,0.15,0.14) if state in ["pressed","hover"] else Color.TRANSPARENT
		style.border_color = Color("b68b58") if state=="focus" else GOLD
		style.border_width_bottom = 2 if chosen or state=="focus" else (1 if state=="hover" else 0)
		button.add_theme_stylebox_override(state,style)


func _count(value: String) -> int:
	var count := 0
	for item in _catalog:
		if item.group==value and profile.unlocked.has(item.id):
			count += 1
	return count


func _group(value: String) -> void:
	var entries := _catalog.filter(func(item): return item.group==value)
	for item in entries:
		if profile.unlocked.has(item.id):
			_select(item)
			return
	_select(entries[0])


func _switch(value: String) -> void:
	group = value
	if _current_group == group:
		return
	_current_group = group
	_sequence = _catalog.filter(func(item): return item.group==group)
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	fragments.clear()
	for item in _sequence:
		var opened: bool = profile.unlocked.has(item.id)
		var button := _button("",Rect2(0,0,44 if _sequence.size()>4 else 120,75),_select.bind(item))
		button.reparent(list,false)
		button.set_meta("fragment_id",item.id)
		button.tooltip_text = item.title_ru if opened else "Нераскрытая память"
		button.accessibility_name = "%s · %d"%[button.tooltip_text,fragments.size()+1]
		button.mouse_entered.connect(_hover.bind(int(item.art_region_id)))
		button.mouse_exited.connect(_hover.bind(0))
		button.draw.connect(_thumbnail.bind(button,int(item.art_region_id),opened))
		_ink(button,16,false)
		fragments[item.id] = button
	for key in tabs:
		_ink(tabs[key],19,key==group,Color("dcccb1"))
		tabs[key].queue_redraw()
	closure_button.visible = _count(group)==_sequence.size()
	full_button.visible = profile.unlocked.size()==24


func _thumbnail(button: Button,index: int,opened: bool) -> void:
	var active: bool = button.get_meta("fragment_id")==selected_id and _illustration.visible==opened
	var lit := button.is_hovered() or active or button.has_focus()
	var lift := 5.0 if lit else 0.0
	if active and _age < 0.22:
		lift *= smoothstep(0.0,0.19,_age)
	var box := Rect2(3,10-lift,button.size.x-6,58)
	var line := Color("efc784") if lit else (Color("917046") if opened else Color("594632"))
	var c := box.get_center()
	# Shallow arches for hero scenes, lancet arches for the 12 small windows.
	var cap := 12.0 if box.size.x < 60.0 else 8.0
	var points := PackedVector2Array([Vector2(box.position.x,box.end.y)])
	for j in 17:
		var x := float(j)/16
		var y := cap*(1.0-sqrt(maxf(0,1.0-pow(absf(2.0*x-1.0),1.35))))
		points.append(box.position+Vector2(box.size.x*x,y))
	points.append(box.end)
	if opened:
		var atlas: Texture2D = PANELS[floori((index-1)/8.0)]
		var cell := atlas.get_size()/Vector2(2,4)
		var tile := (index-1)%8
		var origin := Vector2(tile%2,floori(tile/2.0))*cell
		var pane := box.size*cell.y*0.90/box.size.y
		var left := clampf(FOCUS[index-1]*cell.x-pane.x*0.5,12,cell.x-pane.x-12)
		origin += Vector2(left,cell.y*0.05)
		var uv := PackedVector2Array()
		for p in points:
			uv.append((origin+(p-box.position)/box.size*pane)/atlas.get_size())
		button.draw_polygon(points,PackedColorArray([Color.WHITE if lit else Color("aea7a0")]),uv,atlas)
	else:
		button.draw_colored_polygon(points,Color("1a1717") if lit else Color("111114"))
		_lock(button,c+Vector2(0,2),0.57,line)
	points.append(points[0])
	button.draw_polyline(points,line,1.6 if lit else 1.0,true)
	if active:
		button.draw_line(Vector2(5,67),Vector2(button.size.x-5,67),Color("ffc479"),2,true)


func _step(direction: int) -> void:
	var i := _sequence.find_custom(func(item): return item.id == selected_id)
	_select(_sequence[clampi(i+direction,0,_sequence.size()-1)])


func _turn_page(direction: int) -> void:
	var i := clampi((page+direction)*4,0,_sequence.size()-1)
	_select(_sequence[i])


func _select(item: Dictionary) -> void:
	_switch(item.group)
	var idx := _sequence.find_custom(func(entry): return entry.id==item.id)
	page = floori(idx/4.0)
	selected_id = item.id
	previous.disabled = idx==0
	next.disabled = idx==_sequence.size()-1
	previous.modulate.a = 0.34 if previous.disabled else 1.0
	next.modulate.a = 0.34 if next.disabled else 1.0
	for button in fragments.values():
		button.queue_redraw()
	_light.set_shader_parameter("selected_id",int(item.art_region_id))
	section_label.text = "%s    ·    %s / %s"%[str(tabs[group].get_node("Caption").text).to_upper(),NUMBERS[idx],NUMBERS[_sequence.size()-1]]
	var opened: bool = profile.unlocked.has(item.id)
	if opened:
		_show_panel(int(item.art_region_id))
		title_label.text = item.title_ru
		reader.text = item.memory_ru
		_line.text = "«%s»"%item.wizard_comment_ru
		_line.accessibility_name = "Волшебник"
	else:
		_show_panel(0)
		title_label.text = "Нераскрытая память"
		reader.text = "Этот осколок ещё не найден. Новые воспоминания открываются по мере ваших поступков в пути."
		_line.accessibility_name = "Подсказка"
		_line.text = "Выберите осколок на витраже или в ряду внизу."
	_resize_text()
	_update_focus_chain()
	fragments[selected_id].grab_focus()


func _resize_text() -> void:
	var width := serif.get_string_size(title_label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,45).x
	title_label.add_theme_font_size_override("font_size",mini(45,floori(45.0*654/maxf(1.0,width))))
	reader.add_theme_font_size_override("normal_font_size",21 if reader.text.length()>190 else 25)
	reader.text = "[center]" + reader.text + "[/center]"
	reader.scroll_to_line(0)


func _show_panel(id: int) -> void:
	_age = 0.0
	_trim.queue_redraw()
	if _fade != null:
		_fade.kill()
	_inscription.visible = id==0
	_illustration.visible = id!=0
	if id==0:
		_illustration.texture = null
		return
	var tile := (id-1)%8
	_scene.set_shader_parameter("cell",Vector2(tile%2,floori(tile/2.0)))
	_illustration.texture = PANELS[floori((id-1)/8.0)]
	_scene.set_shader_parameter("focus",FOCUS[id-1])
	_scene.set_shader_parameter("elapsed",0.0)
	_illustration.modulate.a = 0.15
	_fade = create_tween()
	_fade.tween_property(_illustration,"modulate:a",1.0,0.24)


func _populate_art(target: Control) -> void:
	var texture := TextureRect.new()
	texture.texture = GLASS
	texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture.size = target.size
	texture.mouse_filter = MOUSE_FILTER_IGNORE
	texture.material = _light
	target.add_child(texture)


func _hover(id: int) -> void:
	_light.set_shader_parameter("hover_id",id)


func _art_input(event: InputEvent) -> void:
	if not event is InputEventMouse:
		return
	var point: Vector2 = event.position / art.size * GLASS.get_size()
	var dome := (point-Vector2(561,530))/Vector2(525,546)
	dome.y = minf(0,dome.y)
	var id := 0
	if dome.length()<1 and point.y>=0 and point.y<1368:
		id = roundi(_regions.get_pixelv(Vector2i(point)).r*255)
	_hover(id)
	art.mouse_default_cursor_shape = CURSOR_POINTING_HAND if id else CURSOR_ARROW
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and id>0 and id<=_catalog.size():
		_select(_catalog[id-1])


func _closure() -> void:
	if _count(group)!=_sequence.size(): return
	_show_panel(int(_sequence.back().art_region_id))
	_light.set_shader_parameter("selected_id",0)
	section_label.text="ЦЕЛАЯ ПАМЯТЬ · "+str(tabs[group].get_node("Caption").text)
	title_label.text="Целая история"
	reader.scroll_to_line(0)
	var texts := {"chronicle":"Замок был домом. Затем он стал временем, купленным для чужой победы. Обещания удерживали людей на стенах дольше, чем хлеб и страх; правда пришла, когда им уже не оставили выбора.","knight":"Я спас страну и потерял право считать свой приказ чистым. Я не обещал помощи. Но честность приказа не возвращает тех, кого я оставил.","ranger":"Я помню каждую дорогу. Одни вывели армию к победе, другие остались за запертыми воротами. Теперь я смотрю на путь и спрашиваю не только куда он ведёт, но кому позволят по нему пройти.","mage":"Я сумел отличить печать от подделки. Слишком поздно. Ни верная буква, ни раскрытый подлог не отменяют решения, которое я принял сам."}
	reader.text = texts[group]
	_line.text = ""
	_resize_text()


func _full_closure() -> void:
	if profile.unlocked.size()!=24: return
	_show_panel(12)
	_light.set_shader_parameter("selected_id",0)
	section_label.text="ВИТРАЖ ВОССТАНОВЛЕН · 24 ИЗ 24"
	title_label.text="Когда стекло стало целым"
	reader.text="Ты видишь целую картину. Твой честный приказ обрёк замок; Канцлер подменил его обещанием помощи, а Комендант продолжил ложь, узнав правду. Ни один восстановленный осколок не возвращает погибших. Но теперь ты не можешь сказать, что видел лишь свою часть."
	_line.text = "«Вот и всё стекло. Прощения в нём нет — только лица»."
	_resize_text()
	reader.scroll_to_line(0)

func _focusables(node: Node, result: Array[Control]) -> void:
	for child in node.get_children():
		if child is Control and child.is_visible_in_tree() and child.focus_mode==Control.FOCUS_ALL:
			if not child is Button or not child.disabled: result.append(child)
		_focusables(child,result)

func _update_focus_chain() -> void:
	var controls: Array[Control]=[]
	_focusables(zoom_layer if is_instance_valid(zoom_layer) else canvas,controls)
	for index in range(controls.size()):
		var before:=controls[index].get_path_to(controls[(index-1+controls.size())%controls.size()])
		var after:=controls[index].get_path_to(controls[(index+1)%controls.size()])
		controls[index].focus_previous=before
		controls[index].focus_next=after
		controls[index].focus_neighbor_left=before
		controls[index].focus_neighbor_right=after
		controls[index].focus_neighbor_top=before
		controls[index].focus_neighbor_bottom=after

func _input(event: InputEvent) -> void:
	if is_instance_valid(zoom_layer):
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:
			zoom_dragging=false
		if event is InputEventMouseMotion and zoom_dragging:
			zoom_pan+=event.relative/canvas.scale
			_layout_zoom()
			get_viewport().set_input_as_handled()
			return
		if event is InputEventKey and event.pressed:
			if event.keycode==KEY_ESCAPE and not event.echo:
				_close_zoom()
			elif event.keycode in [KEY_PLUS,KEY_EQUAL,KEY_KP_ADD]: _set_zoom(zoom_factor*1.25)
			elif event.keycode in [KEY_MINUS,KEY_KP_SUBTRACT]: _set_zoom(zoom_factor/1.25)
			elif event.keycode==KEY_0: _fit_zoom()
			elif event.keycode==KEY_1: _native_zoom()
			elif event.keycode in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
				zoom_pan+=Vector2(40 if event.keycode==KEY_LEFT else (-40 if event.keycode==KEY_RIGHT else 0),40 if event.keycode==KEY_UP else (-40 if event.keycode==KEY_DOWN else 0))
				_layout_zoom()
			elif event.keycode==KEY_TAB: pass
			else: return
			if event.keycode!=KEY_TAB:
				get_viewport().set_input_as_handled()
				return
	if event is InputEventKey and event.pressed and event.keycode in [KEY_PAGEUP,KEY_PAGEDOWN]:
		_turn_page(-1 if event.keycode==KEY_PAGEUP else 1)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and event.keycode==KEY_TAB:
		var controls: Array[Control]=[]
		_focusables(zoom_layer if is_instance_valid(zoom_layer) else canvas,controls)
		var index:=controls.find(get_viewport().gui_get_focus_owner())
		if not controls.is_empty(): controls[posmod(index+(-1 if event.shift_pressed else 1),controls.size())].grab_focus()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE and not event.echo:
		get_viewport().set_input_as_handled()
		close()

func _unhandled_key_input(_event: InputEvent) -> void:
	get_viewport().set_input_as_handled()

func close() -> void:
	queue_free()

func _open_zoom() -> void:
	if is_instance_valid(zoom_layer): return
	zoom_layer=Control.new()
	zoom_layer.size=Vector2(1280,720)
	zoom_layer.z_index=10
	canvas.add_child(zoom_layer)
	var shade:=ColorRect.new()
	shade.color=Color("080707")
	shade.size=zoom_layer.size
	zoom_layer.add_child(shade)
	_frame(Rect2(20,16,1240,688)).reparent(zoom_layer,false)
	_label("ВИТРАЖ ПАМЯТИ · %d/24"%profile.unlocked.size(),Rect2(60,40,470,40),28,BONE,true).reparent(zoom_layer,false)
	zoom_percent=_label("",Rect2(546,49,82,28),16,GOLD)
	zoom_percent.reparent(zoom_layer,false)
	_button("−",Rect2(636,44,44,36),func():_set_zoom(zoom_factor/1.25)).reparent(zoom_layer,false)
	_button("+",Rect2(688,44,44,36),func():_set_zoom(zoom_factor*1.25)).reparent(zoom_layer,false)
	_button("ЦЕЛИКОМ",Rect2(752,44,114,36),_fit_zoom).reparent(zoom_layer,false)
	_button("100%",Rect2(876,44,114,36),_native_zoom).reparent(zoom_layer,false)
	var back:=_button("НАЗАД · ESC",Rect2(1020,44,198,36),_close_zoom)
	back.reparent(zoom_layer,false)
	_label("Колесо — масштаб · ЛКМ — перемещение · Стрелки — сдвиг · 0 — целиком · 1 — 100%",Rect2(60,84,1158,24),14,MUTED).reparent(zoom_layer,false)
	zoom_clip=Control.new()
	zoom_clip.position=Vector2(44,112)
	zoom_clip.size=Vector2(1192,560)
	zoom_clip.clip_contents=true
	zoom_clip.mouse_default_cursor_shape=Control.CURSOR_DRAG
	zoom_layer.add_child(zoom_clip)
	zoom_clip.gui_input.connect(_zoom_gui_input)
	zoom_image=Control.new()
	zoom_image.size=Vector2(1122,1402)
	zoom_image.mouse_filter=Control.MOUSE_FILTER_IGNORE
	zoom_clip.add_child(zoom_image)
	_populate_art(zoom_image)
	_fit_zoom()
	_update_focus_chain()
	back.grab_focus()

func _zoom_fit_scale() -> float:
	return minf(zoom_clip.size.x/1122.0,zoom_clip.size.y/1402.0)

func _layout_zoom() -> void:
	var factor:=_zoom_fit_scale()*zoom_factor
	var display:=Vector2(1122,1402)*factor
	var bounds:=((display-zoom_clip.size)*0.5).max(Vector2.ZERO)
	zoom_pan=zoom_pan.clamp(-bounds,bounds)
	zoom_image.scale=Vector2.ONE*factor
	zoom_image.position=(zoom_clip.size-display)*0.5+zoom_pan
	zoom_percent.text="%d%%"%roundi(factor*100)

func _set_zoom(value: float, anchor: Vector2=Vector2(-1,-1)) -> void:
	if not is_instance_valid(zoom_layer): return
	if anchor.x<0: anchor=zoom_clip.size*0.5
	var source_point: Vector2=(anchor-zoom_image.position)/zoom_image.scale
	zoom_factor=clampf(value,1.0,4.0)
	var factor:=_zoom_fit_scale()*zoom_factor
	zoom_pan=anchor-source_point*factor-(zoom_clip.size-Vector2(1122,1402)*factor)*0.5
	_layout_zoom()

func _fit_zoom() -> void:
	zoom_factor=1.0
	zoom_pan=Vector2.ZERO
	_layout_zoom()

func _native_zoom() -> void:
	_set_zoom(1.0/_zoom_fit_scale())

func _zoom_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_LEFT: zoom_dragging=event.pressed
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			_set_zoom(zoom_factor*(1.15 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1.0/1.15),event.position)
		zoom_clip.accept_event()

func _close_zoom() -> void:
	if not is_instance_valid(zoom_layer): return
	zoom_layer.hide()
	zoom_layer.queue_free()
	zoom_layer=null
	zoom_dragging=false
	_update_focus_chain()
	zoom_button.grab_focus()
