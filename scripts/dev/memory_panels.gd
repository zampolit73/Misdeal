extends "res://scripts/memory/memory_viewer.gd"
## Optional review only. Keeps the V2 viewer, its left pane and all unlock logic.
## A = 0 (unchanged), B = 1 (folio), C = 2 (landscape), D = 3 (gallery).
enum Style { ORIGINAL, FOLIO, LANDSCAPE, GALLERY }
var variant: int = Style.ORIGINAL
const BOOK := preload("res://assets/pixel/ui/squad_dossier_codex/living.webp")
const LEATHER := preload("res://assets/pixel/ui/squad_dossier_codex/book.webp")
const HEROES := preload("res://assets/pixel/ui/development_a1/glass.webp")
const VEIL := preload("res://assets/pixel/ui/table_navigation_v5/memory_glass_light.png")
const ARCH := preload("res://assets/pixel/ui/chapel_v23/arch.webp")
const MOON := preload("res://assets/pixel/ui/chapel_v23/seal_0.webp")
const INK := Color("2a1713")
const RUBRIC := Color("681b14")
const IVORY := Color("f6e8cb")
const BRASS := Color("d7ac6e")
const LANDSCAPE_FOCUS := [0.44,0.54,0.37,0.36,0.41,0.48,0.42,0.52,0.52,0.54,0.4,0.52,0.58,0.68,0.51,0.43,0.53,0.52,0.48,0.55,0.51,0.56,0.42,0.49]
const BANNER_SHADER := """
shader_type canvas_item;
render_mode unshaded;
uniform vec2 cell;
uniform int look;
uniform float clock;
uniform float elapsed;
uniform float focus = 0.5;
void fragment() {
	vec2 q = UV;
	if (look==2) {
		float w = 0.575+0.044*exp(-elapsed*0.5);
		q.x = clamp(focus-w*0.5,0.0,1.0-w)+w*q.x;
	}
	vec2 inner = mix(vec2(0.012,0.044),vec2(0.988,0.960),q);
	vec3 paint = texture(TEXTURE,(cell+inner)/vec2(2.0,4.0)).rgb;
	float warm = smoothstep(0.40,0.85,paint.r-paint.b*0.6);
	paint *= 0.96+warm*(0.075+0.10*sin(clock*5.3+UV.x*35.0));
	float edge = min(UV.x,1.0-UV.x);
	float y = min(UV.y,1.0-UV.y);
	float alpha = 1.0;
	if (look==1) {
		float f = dot(paint,vec3(0.24,0.61,0.15));
		vec3 umber = mix(vec3(0.101,0.054,0.044),vec3(0.937,0.787,0.525),f);
		paint = mix(umber,paint,0.64)*vec3(1.1,1.0,0.88);
		float grain = fract(52.982 * fract(dot(floor(UV*vec2(640.,160.)),vec2(0.06711,0.00584))));
		float stain = 0.011*sin(32.0*UV.x)+0.012*sin(57.0*UV.y)+grain*0.032;
		alpha = smoothstep(0.024,0.115,edge+stain)*smoothstep(0.014,0.15,y+stain);
		alpha *= 0.91+0.09*grain;
	} else if (look==2) {
		// Hold the sky back under the four tab names, even in SG12 at dawn.
		float sky = 0.24*smoothstep(0.02,0.18,UV.y)+0.76*smoothstep(0.25,0.41,UV.y);
		float luma = sky * (1.0-smoothstep(0.55,0.86,UV.y));
		paint *= 0.73+0.29*smoothstep(0.00,0.28,edge);
		paint += vec3(0.014,0.024,0.04);
		alpha = luma;
	} else {
		paint *= 0.73+0.27*smoothstep(0.0,0.18,edge);
		alpha = 0.97;
	}
	COLOR = vec4(paint,alpha*COLOR.a);
}
"""
var _age := 0.0
var _header: Label
var _blocked: Control
var _signature: Control
var _chapter: Control

func _build_reader() -> void:
	if variant == Style.ORIGINAL:
		super._build_reader()
		return
	var folio := variant == Style.FOLIO
	var panorama := variant == Style.LANDSCAPE
	var gallery := variant == Style.GALLERY
	# Keep the panel independent from the glass. All positions are on the
	# inherited 1280x720 canvas. All hit testing goes to the base handlers.
	_paint_layer(_base_draw)
	var shader := Shader.new()
	shader.code = BANNER_SHADER
	_scene.shader = shader
	_scene.set_shader_parameter("look",variant)
	_illustration = TextureRect.new()
	_illustration.material = _scene
	_illustration.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_place(_illustration,Rect2(621,109,584,142) if folio else (Rect2(576,0,704,330) if panorama else Rect2(626,161,594,136)))
	_illustration.mouse_filter = MOUSE_FILTER_IGNORE
	canvas.add_child(_illustration)
	_blocked = _paint_layer(_missing_draw)
	_inscription = _label("Память не меняет прошлого.\nОна возвращает ему лица.", Rect2(653,172,528,62),22,INK if folio else BONE,true)
	_inscription.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_inscription.position.y = 175 if folio else (149 if panorama else 224)
	if gallery:
		_inscription.text = _inscription.text.replace("\n"," ")
		_inscription.add_theme_font_size_override("font_size",19)
		_place(_inscription,Rect2(631,224,584,34))
	_chapter = _paint_layer(_decoration)
	var header_area := Rect2(636,70,406,32) if folio else (Rect2(609,18,420,35) if panorama else Rect2(622,20,420,40))
	_header = _label("ВИТРАЖ ПАМЯТИ",header_area,22 if folio else (24 if panorama else 28),RUBRIC if folio else BRASS,true)
	var spaced := FontVariation.new()
	spaced.base_font = serif
	spaced.spacing_glyph = 3 if not gallery else 2
	_header.add_theme_font_override("font",spaced)
	_center_y(_header)
	heading = _label("%d / 24"%profile.unlocked.size(),Rect2(1068,header_area.position.y,103,header_area.size.y),20,RUBRIC if folio else BRASS,true)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if gallery:
		heading.position.x -= 33
	_center_y(heading)
	if not profile.error_message.is_empty():
		heading.text = "Сбой записи"
		heading.add_theme_font_size_override("font_size",15)
		heading.tooltip_text = profile.error_message
		heading.mouse_filter = MOUSE_FILTER_STOP
	var exit_button := _button("×",Rect2(1200,8 if folio else 14,48,46),close)
	exit_button.tooltip_text = "Закрыть · Esc"
	_ink(exit_button,29,false)
	if folio:
		exit_button.get_node("Caption").add_theme_color_override("font_color",IVORY)
	for i in GROUPS.size():
		var pair: Array = GROUPS[i]
		var area := Rect2(622+i*143,7,141,46) if folio else (Rect2(613+i*157,57,154,41) if panorama else Rect2(619+i*153,71,150,73))
		var tab := _button(pair[1],area,_group.bind(pair[0]))
		tab.tooltip_text = "%s · %d из %d"%[pair[1],_count(pair[0]),12 if i==0 else 4]
		tab.accessibility_name = tab.tooltip_text
		if not panorama:
			tab.draw.connect(_tab_art.bind(tab,i))
		if gallery:
			var cap := tab.get_node("Caption") as Label
			cap.offset_left = 53
			cap.offset_right = -2
			cap.offset_bottom = -19
			var tally := Label.new()
			tally.text = "%d / %d"%[_count(pair[0]),12 if i==0 else 4]
			_place(tally,Rect2(53,41,95,19))
			tally.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tally.add_theme_font_override("font",serif)
			tally.add_theme_font_size_override("font_size",16)
			tally.add_theme_color_override("font_color",BRASS)
			tally.mouse_filter = MOUSE_FILTER_IGNORE
			tab.add_child(tally)
		tabs[pair[0]] = tab
	section_label = _label("",Rect2(635,250,558,23) if folio else (Rect2(600,236,656,24) if panorama else Rect2(635,268,577,24)),16,RUBRIC if folio else BRASS,true)
	section_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label = _label("",Rect2(637,272,554,49) if folio else (Rect2(595,260,666,60) if panorama else Rect2(627,300,593,50)),40,RUBRIC if folio else IVORY,true)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_center_y(title_label)
	reader = RichTextLabel.new()
	_place(reader,Rect2(647,327,535,147) if folio else (Rect2(628,344,600,141) if panorama else Rect2(632,355,560,127)))
	reader.bbcode_enabled = true
	reader.focus_mode = Control.FOCUS_ALL
	reader.add_theme_font_override("normal_font",serif)
	reader.add_theme_color_override("default_color",INK if folio else Color("f1e5d1"))
	reader.add_theme_constant_override("normal_line_separation",4)
	canvas.add_child(reader)
	_signature = _paint_layer(_quote_draw)
	_line = _label("",Rect2(685,490,446,60) if folio else (Rect2(702,499,514,65) if panorama else Rect2(628,494,570,56)),20,RUBRIC if folio else BRASS,true)
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if gallery else HORIZONTAL_ALIGNMENT_LEFT
	_center_y(_line)
	var italic := serif.duplicate() as SystemFont
	italic.font_italic = true
	_line.add_theme_font_override("font",italic)
	list = HBoxContainer.new()
	var nav_y := 563 if folio else (579 if panorama else 551)
	var nav_height := 71 if gallery else 44
	_place(list,Rect2(650 if folio else 663,nav_y,528,nav_height))
	list.alignment = BoxContainer.ALIGNMENT_CENTER
	list.add_theme_constant_override("separation",0)
	canvas.add_child(list)
	previous = _button("‹",Rect2(606 if folio else 615,nav_y,44,nav_height),_step.bind(-1))
	next = _button("›",Rect2(1178 if folio else 1192,nav_y,44,nav_height),_step.bind(1))
	previous.tooltip_text = "Предыдущий осколок"
	next.tooltip_text = "Следующий осколок"
	for pointer in [previous,next]:
		pointer.accessibility_name = pointer.tooltip_text
		_ink(pointer,34,false,RUBRIC if folio else BRASS)
	var actions_y := 652 if folio else 649
	zoom_button = _button("Увеличить витраж",Rect2(606,actions_y,208,42),_open_zoom)
	closure_button = _button("Целая история",Rect2(828,actions_y,189,42),_closure)
	full_button = _button("Весь витраж",Rect2(1033,actions_y,196,42),_full_closure)
	for action in [zoom_button,closure_button,full_button]:
		_ink(action,18,false,IVORY)
		action.draw.connect(_foot.bind(action))
		action.get_node("Caption").add_theme_color_override("font_shadow_color",Color.BLACK)
		action.get_node("Caption").add_theme_constant_override("shadow_offset_y",1)
		action.get_node("Caption").add_theme_constant_override("shadow_offset_x",1)

func _center_y(label: Label) -> void:
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func _place(node: Control, r: Rect2) -> void:
	node.position = r.position
	node.size = r.size

func _paint_layer(method: Callable) -> Control:
	var layer := Control.new()
	layer.size = canvas.size
	layer.mouse_filter = MOUSE_FILTER_IGNORE
	canvas.add_child(layer)
	layer.draw.connect(method.bind(layer))
	return layer

func _process(delta: float) -> void:
	super._process(delta)
	if variant != Style.ORIGINAL:
		_age += delta
		_scene.set_shader_parameter("elapsed",_age)
		if variant == Style.LANDSCAPE:
			_chapter.queue_redraw()

func _switch(value: String) -> void:
	super._switch(value)
	if variant == Style.ORIGINAL:
		return
	_blocked.queue_redraw()
	for key in tabs:
		var tab := tabs[key] as Button
		var chosen: bool = key==group
		_ink(tab,18 if variant==Style.GALLERY else 21,chosen,Color("d5c4ab"))
		if variant != Style.LANDSCAPE:
			(tab.get_node("Caption") as Label).add_theme_color_override("font_color",IVORY if chosen else Color("d5c4ab"))
		tab.queue_redraw()
	for button in fragments.values():
		var dims := Vector2(44,44)
		if variant==Style.GALLERY:
			dims = Vector2(44 if _sequence.size()>4 else 115,71)
		button.custom_minimum_size = dims
		if variant==Style.FOLIO:
			(button.get_node("Caption") as Label).text = NUMBERS[_sequence.find_custom(func(entry): return entry.id == button.get_meta("fragment_id"))]
			(button.get_node("Caption") as Label).offset_left = 0
			(button.get_node("Caption") as Label).offset_right = 0

func _show_panel(id: int) -> void:
	super._show_panel(id)
	if variant == Style.ORIGINAL:
		return
	_age = 0.0
	_blocked.visible = id==0
	_blocked.queue_redraw()
	_chapter.queue_redraw()
	_signature.queue_redraw()
	if id>0:
		_scene.set_shader_parameter("focus",LANDSCAPE_FOCUS[id-1])

func _resize_text() -> void:
	if variant==Style.ORIGINAL:
		super._resize_text()
		return
	var folio := variant==Style.FOLIO
	var panorama := variant==Style.LANDSCAPE
	var gallery := variant==Style.GALLERY
	var max_pt := 38 if folio else (46 if panorama else 36)
	var width := serif.get_string_size(title_label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,max_pt).x
	title_label.add_theme_font_size_override("font_size",mini(max_pt,floori((title_label.size.x-8.0)*max_pt/maxf(1,width))))
	var sz := (21 if panorama else 19) if reader.text.length()>190 else (25 if panorama else 23)
	reader.add_theme_font_size_override("normal_font_size",sz)
	if panorama:
		reader.text = "[center]" + reader.text + "[/center]"
	if folio and not reader.text.is_empty():
		reader.text = "[color=#77190f][font_size=" + str(sz+9) + "]" + reader.text.left(1)+"[/font_size][/color]"+reader.text.substr(1)
	reader.scroll_to_line(0)
	if not selected_id.is_empty() and section_label.text.begins_with("ОСКОЛОК"):
		var index := _sequence.find_custom(func(item): return item.id==selected_id)
		if index >= 0:
			var name_ru: String = tabs[group].get_node("Caption").text
			var roman := "%s / %s"%[NUMBERS[index],NUMBERS[_sequence.size()-1]]
			section_label.text = "%s   ·   %s"%[name_ru.to_upper(),roman] if not gallery else "ОСКОЛОК   " + roman
	for key in fragments:
		var button := fragments[key] as Button
		if folio:
			var active: bool = key==selected_id
			var ink := INK if profile.unlocked.has(key) else Color("866e54")
			_ink(button,18,false,IVORY if active else ink)
		button.queue_redraw()

func _base_draw(layer: Control) -> void:
	var panel_rect := Rect2(576,0,704,720)
	layer.draw_rect(panel_rect,Color("09090a"))
	if variant==Style.FOLIO:
		layer.draw_texture_rect_region(BOOK,panel_rect,Rect2(775,0,761,864),Color(0.88,0.86,0.82))
		# Let the page engraving fade into clean paper under the folio numbers.
		_paper(layer,Rect2(844,427,368,188),60,0.95)
		_paper(layer,Rect2(1034,65,175,42),17,0.86)
		layer.draw_rect(Rect2(576,0,704,57),Color(0.03,0.01,0.01,0.97))
		layer.draw_rect(Rect2(576,639,704,81),Color(0.048,0.013,0.013,0.82))
	elif variant==Style.GALLERY:
		layer.draw_texture_rect_region(LEATHER,panel_rect,Rect2(640,0,640,720),Color(0.88,0.92,1))
		for i in 100:
			layer.draw_rect(Rect2(1080+i*1.5,305,1.5,248),Color(0.06,0.045,0.045,0.8*sin(i*PI/100)))
		layer.draw_rect(Rect2(576,643,704,77),Color(0.02,0.014,0.01,0.64))
	else:
		for i in 72:
			var depth := float(i)/72.0
			layer.draw_rect(Rect2(576,i*10,704,10),Color("141b22").lerp(Color("080a0f"),depth))
		layer.draw_texture_rect_region(LEATHER,Rect2(576,0,704,720),Rect2(695,90,420,500),Color(0.43,0.59,0.75,0.24))

func _paper(layer: Control,rect: Rect2,edge: float,opacity: float) -> void:
	var xs := [0.0,edge,rect.size.x-edge*0.6,rect.size.x]
	var ys := [0.0,edge,rect.size.y-edge*0.3,rect.size.y]
	for row in 3:
		for col in 3:
			var points := PackedVector2Array()
			var colors := PackedColorArray()
			var uv := PackedVector2Array()
			for offset in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.ONE,Vector2i.DOWN]:
				var x: int = col+offset.x
				var y: int = row+offset.y
				var p := Vector2(xs[x],ys[y])
				points.append(rect.position+p)
				colors.append(Color(0.88,0.86,0.82,opacity if x in [1,2] and y in [1,2] else 0.0))
				uv.append((Vector2(890,269)+p)/BOOK.get_size())
			layer.draw_polygon(points,colors,uv,BOOK)

func _decoration(layer: Control) -> void:
	if variant==Style.FOLIO:
		_line_wings(layer,915,107,273,Color("855332"),3)
		_line_wings(layer,915,478,264,Color("7a4525"),4)
		layer.draw_line(Vector2(642,613),Vector2(1185,613),Color("774e30"),1,true)
	elif variant==Style.LANDSCAPE:
		var gold := Color("aa854e")
		layer.draw_line(Vector2(601,54), Vector2(1254,54),Color(0.71,0.56,0.32,0.44),1,true)
		_line_wings(layer,928,323,224,gold,6)
		# Candle motes are restricted to the strip above the story text.
		if _illustration.visible:
			layer.draw_texture_rect_region(MOON,Rect2(911,193,34,37),Rect2(168,0,69,66),Color(1,0.86,0.64,0.92))
			for i in 28:
				var rise := fmod(_tick*(0.13+0.03*(i%4))+i*0.35,1.0)
				var x := 613.0+fposmod(i*79.39,625.0)+8*sin(i+rise*3)
				layer.draw_circle(Vector2(x,234-125*rise),1.1 if i%4==0 else 0.72,Color(1,0.74,0.35,0.62*sin(rise*PI)),true,-1,true)
		_line_wings(layer,928,640,276,Color("6c553a"),3)
	else:
		_line_wings(layer,924,61,292,Color("8d683a"),4)
		if _illustration.visible:
			for y in range(50):
				layer.draw_rect(Rect2(626,247+y,594,1),Color(0.02,0.014,0.02,0.92*y/50.0))
		_fillets(layer,Rect2(626,161,594,136),Color("977442"),9)
		_line_wings(layer,923,487,283,Color("80613a"),4)

func _line_wings(layer: Control,x: float,y: float,w: float,color: Color,r: float) -> void:
	for side in [-1,1]:
		var direction := Vector2(side,0)
		var center := Vector2(x,y)
		layer.draw_line(center+direction*(r+6.0),center+direction*w,color,1.0,true)
		layer.draw_line(center+direction*12+Vector2(0,3),center+direction*w*0.57+Vector2(0,3),Color(color,0.36),0.8,true)
		layer.draw_circle(center+direction*w,1.8,color)
		layer.draw_circle(center+direction*(r+6.0),1.8,color)
	var pts := PackedVector2Array([Vector2(x-r,y),Vector2(x,y-r*1.4),Vector2(x+r,y),Vector2(x,y+r*1.4)])
	layer.draw_colored_polygon(pts,color)
	layer.draw_line(pts[1],pts[3],Color(color.lightened(0.41),0.87),1,true)

func _fillets(layer: Control,area: Rect2,ink: Color,extent: float) -> void:
	layer.draw_rect(area,ink,false,1.0)
	for direction in [Vector2(1,1),Vector2(-1,1),Vector2(-1,-1),Vector2(1,-1)]:
		var p: Vector2 = area.get_center() - direction * area.size*0.5
		var a := p+Vector2(extent*direction.x,0)
		var b := p+Vector2(0,extent*direction.y)
		layer.draw_colored_polygon(PackedVector2Array([p,a,b]),ink.darkened(0.24))
		layer.draw_line(a,b,ink.lightened(0.28),1.2,true)
		layer.draw_circle(p+direction*2.5,1.2,ink.lightened(0.39))

func _portrait(layer: Control,center: Vector2,r: float,index: int,active: bool) -> void:
	var box: Rect2 = [Rect2(111,38,116,116),Rect2(312,149,164,164),Rect2(702,153,186,186),Rect2(1175,147,214,214)][index]
	var tex: Texture2D = VEIL if index==0 else HEROES
	var outline := PackedVector2Array()
	var texcoords := PackedVector2Array()
	for n in 48:
		var u := Vector2.from_angle(TAU*n/48)
		outline.append(center + u*r)
		texcoords.append((box.get_center()+u*box.size*0.5)/tex.get_size())
	layer.draw_circle(center,r+3.5,Color("090809"))
	layer.draw_polygon(outline,PackedColorArray([Color.WHITE if active else Color(0.72,0.72,0.75)]),texcoords,tex)
	layer.draw_arc(center,r+1,0,TAU,56,Color("f4bc71") if active else Color("88643e"),1.5,true)
	layer.draw_arc(center,r+3.0,0,TAU,56,Color("7a562f"),0.8,true)

func _tab_art(button: Button,i: int) -> void:
	var active: bool = GROUPS[i][0]==group
	var over := active or button.is_hovered()
	if variant==Style.FOLIO:
		var source: Rect2 = [Rect2(282,7,313,74),Rect2(282,7,313,74),Rect2(627,8,312,73),Rect2(972,7,316,74)][i]
		var tint := Color.WHITE if over else Color("92877c")
		if i==0: tint = Color("cfb9a4") if over else Color("8f857c")
		button.draw_texture_rect_region(BOOK,Rect2(1,4 if over else 8,139,42 if over else 37),source,tint)
		if i==0: button.draw_rect(Rect2(4,8,132,30),Color(0.08,0.035,0.022,0.53))
		if active: button.draw_line(Vector2(13,45),Vector2(129,45),Color("ffda8b"),2,true)
	else:
		var fill := Color("352114") if over else Color("121014")
		button.draw_rect(Rect2(1,3,147,67),fill)
		_fillets(button,Rect2(2,4,145,65),Color("c69a59") if over else Color("66482f"),5)
		_portrait(button,Vector2(30,36),21,i,over)

func _missing_draw(layer: Control) -> void:
	var c := Vector2(915,142) if variant==Style.FOLIO else (Vector2(928,120) if variant==Style.LANDSCAPE else Vector2(924,192))
	var ink := RUBRIC if variant==Style.FOLIO else BRASS
	var gold := Color(ink,0.61)
	for radius in [20.0,24.0]:
		layer.draw_arc(c,radius,0,TAU,80,gold,1.0,true)
	for side in [-1,1]:
		layer.draw_line(c+Vector2(30*side,0),c+Vector2(105*side,0),gold,1,true)
	layer.draw_arc(c+Vector2(0,-3),6,PI,TAU,24,ink,2.0,true)
	layer.draw_rect(Rect2(c-Vector2(8,3),Vector2(16,12)),ink)
	layer.draw_circle(c+Vector2(0,1),2.0,Color("d3ab69") if variant==Style.FOLIO else Color("161112"))

func _seal(layer: Control,center: Vector2,radius: float) -> void:
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for n in 48:
		var u := Vector2.from_angle(TAU*n/48)
		points.append(center+radius*u)
		uv.append((Vector2(640,671)+u*27.0)/LEATHER.get_size())
	layer.draw_circle(center+Vector2(0,1),radius+1,Color(0.17,0.04,0.01,0.61),true,-1,true)
	layer.draw_polygon(points,PackedColorArray([Color.WHITE]),uv,LEATHER)
	layer.draw_arc(center,radius-1,0,TAU,48,Color("6f291f"),1.3,true)

func _quote_draw(layer: Control) -> void:
	if _line.text.is_empty():
		return
	if variant==Style.FOLIO:
		_seal(layer,Vector2(654,519),21)
		layer.draw_texture_rect_region(MOON,Rect2(643,507,23,23),Rect2(168,0,69,66),Color("e7b56d"))
	elif variant==Style.LANDSCAPE:
		_portrait(layer,Vector2(669,528),24,0,true)
		layer.draw_line(Vector2(704,490),Vector2(1212,490),Color("675039"),1,true)

func _foot(button: Button) -> void:
	if variant==Style.LANDSCAPE:
		return
	var c := Color("bc915b") if button.is_hovered() else Color("84613f")
	var inset := Rect2(Vector2(2,3),button.size-Vector2(4,6))
	var fill := Color("2b1010") if variant==Style.FOLIO else Color("181215")
	button.draw_rect(inset,fill)
	_fillets(button,inset,c,6)

func _diamond(button: Button,index: int,opened: bool) -> void:
	if variant==Style.ORIGINAL:
		super._diamond(button,index,opened)
		return
	var active: bool = button.get_meta("fragment_id")==selected_id
	var over := button.is_hovered() or active
	var c := button.size*0.5
	if variant==Style.FOLIO:
		if active:
			_seal(button,c,20)
		elif over:
			button.draw_circle(c,16.0,Color(0.41,0.18,0.05,0.22))
		if not opened: button.draw_line(c+Vector2(-10,8),c+Vector2(10,-8),Color("705336"),1.2,true)
		return
	if variant==Style.LANDSCAPE:
		var ink := BRASS if opened else Color("766e62")
		if index%4!=1: button.draw_line(c-Vector2(22,0),c-Vector2(13,0),Color("87673e"),1,true)
		if index%4!=0: button.draw_line(c+Vector2(13,0),c+Vector2(22,0),Color("87673e"),1,true)
		if over:
			for r in range(20,9,-2):
				button.draw_circle(c,r,Color(0.97,0.51,0.10,0.063))
			button.draw_arc(c,14,0,TAU,40,BRASS,1.35,true)
		var pts := PackedVector2Array()
		for j in 8:
			pts.append(c+Vector2.from_angle(TAU*j/8)*(10.0 if j%2==0 else 3.8))
		button.draw_colored_polygon(pts,Color("ffe2a3") if active else ink.darkened(0.2 if opened else 0.74))
		pts.append(pts[0])
		button.draw_polyline(pts,ink,1,true)
		return
	var icon_rect := Rect2(3,5 if over else 10,button.size.x-6,58)
	button.draw_rect(icon_rect,Color("0c0b10"))
	if opened:
		var tex: Texture2D = PANELS[floori((index-1)/8.0)]
		var tile := (index-1)%8
		var w := icon_rect.size.x*3.68
		var x := clampf(LANDSCAPE_FOCUS[index-1]*836-w*0.5,12,824-w)
		var focus_rect := Rect2((tile%2)*836+x, floori(tile/2.0)*235.25+11,w,211)
		button.draw_texture_rect_region(tex,icon_rect,focus_rect,Color.WHITE if over else Color("a29990"))
	else:
		button.draw_texture_rect_region(MOON,Rect2(c-Vector2(10,10),Vector2(20,20)),Rect2(168,0,69,66),Color("9d794c"))
	button.draw_texture_rect_region(ARCH,Rect2(icon_rect.position,Vector2(icon_rect.size.x,23)),Rect2(45,42,465,320),Color(1,1,1,0.88))
	_fillets(button,icon_rect,Color("efc68a") if over else Color("825e33"),4)
	if active:
		button.draw_line(Vector2(6,66),Vector2(button.size.x-6,66),Color("efa650"),2.0,true)
