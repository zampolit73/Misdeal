extends Control
## Preview layer for the well only. Input, outcomes and all copy belong to the event.
const FONT := preload("res://scripts/ui/misdeal_typography.gd")
const PARCHMENT := "res://assets/pixel/ui/wizard_archive/parchment.webp"
const LETTER := "res://assets/pixel/travel/act2_batch4/debt/parchment.webp"
var encounter: Node
var style := ""
var story: Label
var quote: Label
var title: Label
var paper: Texture2D
var seal: Texture2D
var open := 0.0
var ink := 0.0
var glare := 0.0
var dim := 0.0
var tome: Node
var portrait: Texture2D
var shade_tex: GradientTexture2D
var entries: Array[Label] = []

func _texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	var img := Image.load_from_file(path)
	assert(img!=null)
	return ImageTexture.create_from_image(img)

func present(ritual: Node, layout: String, heading: Label, spoken: Label, text: Label) -> void:
	encounter = ritual
	style = layout
	mouse_filter = MOUSE_FILTER_IGNORE
	process_priority = 3
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for original in [heading, spoken, text]: original.hide()
	var h := heading.text
	var q := spoken.text.replace("голос? В","голос?\nВ")
	var b := text.text.replace("маг. Это","маг.\nЭто").replace("момент, который","момент,\nкоторый")
	match style:
		"A":
			title = _line(h,Rect2(61,99,351,38),25,"f6d394",true)
			quote = _line(q,Rect2(62,155,345,64),21,"ffdfae",false,true)
			story = _line(b,Rect2(62,224,344,90),18,"f4e5cd")
		"BD":
			# EventStats has its own raised frame. Paint with its existing gold label.
			z_index = heading.get_parent().get_node("EventStats").z_index+1
			assert(z_index > heading.get_parent().get_node("EventStats").z_index)
			title = _line(h,Rect2(775,5,350,29),19,"f9d497",true,false,true)
			quote = _line(q,Rect2(73,124,338,71),22,"f6daac",false,true)
			story = _line(b,Rect2(73,209,340,93),18,"eee0ca")
		"C":
			paper = _texture(PARCHMENT)
			seal = _texture(LETTER)
			title = _line(h,Rect2(61,100,336,34),23,"4c170f",true,false,true)
			quote = _line(q,Rect2(75,148,308,61),20,"5a2016",false,true,true)
			story = _line(b,Rect2(73,218,312,93),18,"29150e",false,false,true)
		"E":
			_book(ritual,h,q,text.text)
	_tick()

func _line(value: String, rect: Rect2, size_pt: int, color: String, heavy := false, italics := false, center := false) -> Label:
	var label := Label.new()
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.text = value
	label.add_theme_font_override("font",FONT.face(heavy,italics))
	label.add_theme_color_override("font_color",Color(color))
	label.add_theme_constant_override("line_spacing",2)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.clip_text = true
	if style!="C" and not (style=="E" and entries.size()==2):
		label.add_theme_color_override("font_shadow_color",Color("0e0604dc"))
		label.add_theme_constant_override("shadow_outline_size",3)
		label.add_theme_constant_override("shadow_offset_y",1)
	add_child(label)
	label.position = rect.position
	label.size = rect.size
	for pt in range(size_pt,13,-1):
		label.add_theme_font_size_override("font_size",pt)
		if label.get_line_count()<=value.count("\n")+1 and label.get_line_count()*(label.get_line_height()+2)-2<=rect.size.y: break
		if style=="E" and entries.size()==2 and label.get_line_count()*(label.get_line_height()+2)-2<=rect.size.y: break
	label.set_meta("bounds",rect)
	entries.append(label)
	return label

func report() -> void:
	for label in entries:
		var lines := label.get_line_count()
		var used := lines*(label.get_line_height()+2)-2
		print("STORY_LABEL ",style," pt=",label.get_theme_font_size("font_size")," lines=",lines," y=",used," ",label.get_rect()," alpha=",label.modulate.a)
		assert(used <= label.size.y + 1.0)
		assert(label.modulate.a > 0.49)
		assert(label.get_rect().end.x<=417.0 or label.get_rect().end.y<=35.0)
		assert(label.get_rect().end.y < 368.0)
		assert(label.visible_ratio==1.0)
	print("STORY_DIM ",style," ",dim)

func _fade(label: Label, value: float, shift := 0.0) -> void:
	var rect: Rect2 = label.get_meta("bounds")
	label.modulate.a = value
	label.position.y = rect.position.y+roundf(shift)

func _process(delta: float) -> void:
	var hovered := false
	for card in encounter.cards:
		if card.is_hovered(): hovered = true
	dim = move_toward(dim,float(hovered),delta*4.0)
	_tick()

func _tick() -> void:
	var t: float = encounter.age
	var end: float = encounter.after
	var fade := 1.0-smoothstep(0.0,0.28,end)
	glare = t
	if style=="E":
		open = smoothstep(0.0,0.98,t)*(1.0-smoothstep(0.06,0.86,end))
		tome.animate(open)
		ink = smoothstep(0.95,1.22,t)*(1.0-smoothstep(0.0,0.15,end))
		_fade(title,ink)
		_fade(quote,fade*smoothstep(0.18,0.59,t))
		_fade(story,ink*smoothstep(1.0,1.38,t))
	elif style=="C":
		open = smoothstep(0.0,0.78,t)*(1.0-smoothstep(0.0,0.55,end))
		ink = smoothstep(0.68,0.97,t)*fade
		_fade(title,smoothstep(0.57,0.79,t)*smoothstep(0.893,0.99,open)*fade)
		_fade(quote,smoothstep(0.68,0.96,t)*smoothstep(0.79,0.89,open)*fade)
		_fade(story,smoothstep(0.78,1.13,t)*smoothstep(0.65,0.78,open)*fade)
		story.visible_ratio = smoothstep(0.79,1.61,t)
	else:
		var split := style=="BD"
		var pulse := 1.0-0.39*dim if split else 1.0
		var enter := smoothstep(0.0,0.35,t)
		var voice := smoothstep(0.23,0.73,t) if split else enter
		var body := smoothstep(0.71,1.23,t) if split else enter
		open = enter*fade
		ink = voice*fade*pulse
		_fade(title,open)
		_fade(quote,ink,(1.0-voice)*8.0)
		_fade(story,body*fade*pulse,(1.0-body)*9.0)
	queue_redraw()
	if end>0.91:
		if tome!=null: tome.reset()
		hide()
		set_process(false)

func _diamond(at: Vector2, s: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([at+Vector2.UP*s,at+Vector2.RIGHT*s*0.71,at+Vector2.DOWN*s,at+Vector2.LEFT*s*0.71]),color)

func _rule(center: Vector2, half: float, alpha: float, c := Color("dab06a")) -> void:
	c.a = alpha
	for side in [-1,1]:
		for i in 24:
			var k := i/24.0
			var a := center+Vector2(side*(7.0+half*k),0.0)
			draw_line(a,a+Vector2(side*half/24.0,0),Color(c,c.a*(1.0-k)),1.05,true)
		_diamond(center+Vector2(side*10,0),1.9,c)
	_diamond(center,5.0,c)

func _pool(center: Vector2, spread: Vector2, alpha: float) -> void:
	if shade_tex==null:
		shade_tex = GradientTexture2D.new()
		shade_tex.fill = GradientTexture2D.FILL_RADIAL
		shade_tex.fill_from = Vector2(0.5,0.5)
		shade_tex.fill_to = Vector2(1.0,0.5)
		shade_tex.width = 512
		shade_tex.height = 384
		var stops := Gradient.new()
		stops.offsets = PackedFloat32Array([0.0,0.52,0.71,0.86,1.0])
		stops.colors = PackedColorArray([Color("0e0805ed"),Color("0e0808e2"),Color("0b0505a9"),Color("09030444"),Color("09030400")])
		shade_tex.gradient = stops
	draw_texture_rect(shade_tex,Rect2(center-spread,spread*2),false,Color(1,1,1,alpha))

func _draw() -> void:
	if style=="A":
		_pool(Vector2(209,205),Vector2(318,219),open)
		_rule(Vector2(214,145),158,open*0.9)
	elif style=="BD":
		_pool(Vector2(211,208),Vector2(318,189),open*(1.0-dim*0.19))
		_rule(Vector2(206,199),141,ink)
		for x in [797,1103]:
			_diamond(Vector2(x,19),5,Color(0.81,0.59,0.31,open))
	elif style=="C":
		_scroll()
	elif style=="E":
		_illuminate()

func _roll(y: float, extend: float, a: float) -> void:
	var w := 364.0
	var h := 4.0+extend*13.0
	var start := Vector2(47,y-h*0.5)
	var shade := Color(0.11,0.037,0.018,0.67*a)
	draw_rect(Rect2(start+Vector2(0,4),Vector2(w,h)),shade)
	for i in 20:
		var t := i/20.0
		var tone := 0.46+0.47*sin(t*PI)+0.20*sin(t*2.0*PI)
		draw_rect(Rect2(start+Vector2(0,t*h),Vector2(w,h/20.0+0.3)),Color(tone,tone*0.78,tone*0.49,a))
	for x in [43,415]:
		draw_circle(Vector2(x,y),h*0.52+2,Color("36180d",a))
		draw_circle(Vector2(x,y),h*0.43+1,Color("b68343",a))
		draw_circle(Vector2(x,y),h*0.29,Color("492413",a))
		draw_arc(Vector2(x,y),h*0.43,-2.7,-0.65,10,Color("ffd58a",a),1.4,true)

func _scroll() -> void:
	var a := smoothstep(0.0,0.17,open)
	if a<=0: return
	var unroll := 1.0-pow(1.0-open,1.34)
	var base := lerpf(356.0,339.0,unroll)
	var top := base-267.0*unroll
	var area := Rect2(50,top,358,base-top)
	for n in 8: draw_rect(Rect2(area.position+Vector2(1,6),area.size).grow(n*1.4),Color(0.018,0.009,0.006,a*0.14))
	# Feed the paper out from under the lower roller. Keep a few softened
	# ridges from the last turn, and let the uneven deckle catch the light.
	for j in 96:
		var v0 := j/96.0
		var v1 := (j+1)/96.0
		var u := v0*unroll
		var l := sin(26.4*u)+0.42*sin(181.0*u)+0.42*sin(365.0*u)
		var r := sin(22.7*u)-0.58*sin(197.0*u)+0.56*cos(309.0*u)
		var y0 := floorf(top+v0*area.size.y)
		var y1 := floorf(top+v1*area.size.y)
		if y0==y1: continue
		var band := Rect2(50+l,y0,358+r-l,y1-y0)
		var uv := Rect2(0,u*paper.get_height(),paper.get_width(),paper.get_height()*unroll/96.0)
		var light := 0.977+0.022*sin(39.0*u)+0.011*cos(17.0*u-0.9*glare)
		draw_texture_rect_region(paper,band,uv,Color(0.91*light,0.83*light,0.72*light,a))
	for n in 12:
		draw_rect(Rect2(58,base-n*1.5,342,1.6),Color(0.23,0.101,0.039,(12-n)*0.032*a))
	if open>0.87:
		_rule(Vector2(229,142),121,smoothstep(0.87,1.0,open)*0.78,Color("743a21"))
		_rule(Vector2(229,215),83,smoothstep(0.87,1.0,open)*0.64,Color("894a30"))
	_roll(top,0.35,a)
	_roll(base,1.0-open+0.25,a)
	var drop := smoothstep(0.77,1.0,open)
	var stamp := Vector2(229,base+3)
	for side in [-1,1]:
		var x: float = 229.0+side*7.0
		draw_line(Vector2(x,base+3),Vector2(x+side*4,base+drop*22),Color("6b1312",a),7)
		draw_line(Vector2(x,base+3),Vector2(x+side*4,base+drop*22),Color("d7894e",a),1)
	var edge := PackedVector2Array()
	var uvs := PackedVector2Array()
	var radius := 17.0+drop*3.8+1.6*sin(open*PI*5)
	draw_circle(stamp+Vector2(0,2),radius+1,Color(0.13,0.02,0.01,0.62*a))
	for j in 50:
		var v := Vector2.from_angle(TAU*j/50.0)
		edge.append(stamp+v*radius)
		uvs.append((Vector2(171,111)+v*32.9)/seal.get_size())
	draw_colored_polygon(edge,Color(1.2,0.87,0.76,a),uvs,seal)

func _book(ritual: Node, h: String, q: String, b: String) -> void:
	var desk := ritual.stage.get_node("FateCircle").ritual.get_node("DeskFittings") as MeshInstance3D
	tome = preload("res://scripts/event/well_story_volume.gd").new()
	tome.name = "ReadingVolume"
	ritual.stage.add_child(tome)
	tome.fit(desk,ritual.stage.camera)
	portrait = ritual.cards[0].get_node("ChoiceArt").texture
	title = _line(h.replace(" ","\n"),Rect2(56,252,152,66),18,"f4d499",true,false,true)
	quote = _line(q,Rect2(37,51,360,61),21,"ffdfad",false,true,true)
	story = _line(b,Rect2(251,153,119,168),16,"30180d",false,false,true)

func _illuminate() -> void:
	_pool(Vector2(220,85),Vector2(264,78),quote.modulate.a)
	if ink<=0.0: return
	_rule(Vector2(132,327),53,ink*0.84)
	_rule(Vector2(310,149),51,ink*0.88,Color("7d3718"))
	_rule(Vector2(310,326),51,ink*0.88,Color("7d3718"))
	if portrait==null: return
	var center := Vector2(132,198)
	var outline := PackedVector2Array()
	var uvs := PackedVector2Array()
	var shape := Vector2(53,51)
	var tex_size := portrait.get_size()
	var radius := minf(tex_size.x,tex_size.y)*0.485
	for i in 60:
		var v := Vector2.from_angle(i*TAU/60.0)
		outline.append(center+v*shape)
		uvs.append(Vector2(0.5,0.5)+v*radius/tex_size)
	draw_colored_polygon(outline,Color(0.92,0.91,0.83,ink),uvs,portrait)
	outline.append(outline[0])
	draw_polyline(outline,Color("5c341a",ink),5.0,true)
	draw_polyline(outline,Color("d2a567",ink),1.65,true)
	for i in 4:
		_diamond(center+Vector2.from_angle(i*PI/2)*shape,5,Color("e4b768",ink))

func _exit_tree() -> void:
	if is_instance_valid(tome):
		tome.reset()
		tome.queue_free()
