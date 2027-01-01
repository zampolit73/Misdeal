extends CanvasLayer
## Nonblocking reading slips in the two free margins of the 1280x720 table.
## Only attached by the dev viewer, once per deal. A slip never takes focus.
const FACE := preload("res://scripts/dev/cards94_tarot.gd")
const UI := FACE.UI
const WIDTH := 368
const HEIGHT := 204
const PAPER := Color("ffedcd")
const GOLD := Color("ffcf82")
var host: Node
var buttons: Array
var slips: Array[Control] = []
var active := -1
var compare := false
var hovered := -1
var pointer_last := false
var shown: Array[bool] = []
var moves: Array[Tween] = []
static var _paper: Texture2D

static func _stock() -> Texture2D:
	if _paper != null:
		return _paper
	var vector := '<path fill="#150f12" d="M2 17L17 2H351L366 17V187L351 202H17L2 187Z"/>'
	vector += '<path fill="#191922" stroke="#c59350" stroke-width="2" d="M5 18L18 5H350L363 18V186L350 199H18L5 186Z"/>'
	vector += '<path fill="none" stroke="#9c713e" d="M10 22L22 10H346L358 22V182L346 194H22L10 182Z M23 51H345 M38 143H330"/>'
	vector += '<path stroke="#f4c374" fill="none" d="M24 48H73M295 48H344M98 146H270"/>'
	for t in ["","translate(368 0) scale(-1 1)"]:
		vector += '<g transform="%s"><path fill="#dbad68" d="M12 11H27L12 26ZM13 193V179L27 193Z M22 143L28 139L34 143L28 147Z M51 31L57 28L63 31L57 34Z M62 31L90 30V32Z"/><path d="M15 50V29L29 15H49 M15 154V175L29 189H57" fill="none" stroke="#9e7142"/></g>' % t
	var img := FACE.PROOF._plate(vector,WIDTH,HEIGHT)
	var velvet := preload("res://assets/pixel/table/fate_seal/velvet.webp").get_image()
	velvet.resize(img.get_width(),img.get_height(),Image.INTERPOLATE_BILINEAR)
	for y in img.get_height():
		for x in img.get_width():
			var pixel := img.get_pixel(x,y)
			if pixel.a < .5:
				continue
			var shade := clampf(velvet.get_pixel(x,y).r*.25-.026,-.035,.055)
			img.set_pixel(x,y,Color(pixel.r+shade,pixel.g+shade*.72,pixel.b+shade*.4,pixel.a))
	_paper = ImageTexture.create_from_image(img)
	return _paper

static var _inserts := {}

static func _insert(b: Button) -> Texture2D:
	if not b.has_meta("reading_stock"):
		return _paper_slip()
	var stock: Texture2D = b.get_meta("reading_stock")
	if not _inserts.has(stock):
		var sheet := stock.get_image()
		sheet.rotate_90(CLOCKWISE)
		_inserts[stock] = ImageTexture.create_from_image(sheet)
	return _inserts[stock]

static var _vellum: Texture2D
static func _paper_slip() -> Texture2D:
	if _vellum==null:
		var image := FACE.SKIN.PRINTED.unruled_face().get_image().duplicate() as Image
		image.rotate_90(CLOCKWISE)
		_vellum = ImageTexture.create_from_image(image)
	return _vellum

func _make_slip(b: Button, index: int) -> Control:
	var slip := TextureRect.new()
	slip.name = "Reading"+str(index)
	var printed := b.has_meta("paper_study")
	slip.texture = _insert(b) if printed else _stock()
	slip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	slip.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(slip)
	var y := clampf(b.get_global_rect().get_center().y-168,320,425)
	var at := Vector2(38,y) if index==0 and buttons.size()==2 else Vector2(874,y)
	if buttons.size()==1:
		at.x = 778
	UI.place(slip,Rect2(at,Vector2(WIDTH,HEIGHT)))
	slip.set_meta("home",at)
	var kind: String = b.get_node("Type").text
	var number: String = b.get_node("DS3Roman").text
	var body: String = b.get_node("Description").text
	var payoff: String = b.get_node("Hint").text
	var hdr := UI.label(slip,"Rank",number+"  ·  "+kind,Rect2(79,14,210,33),22,GOLD,true)
	var text := UI.label(slip,"Copy",body,Rect2(17,54,334,86),24,PAPER,true)
	text.add_theme_constant_override("line_spacing",-1)
	var prize := UI.label(slip,"Prize",payoff,Rect2(16,148,336,40),22,GOLD,true)
	if payoff in ["ВЫБРАТЬ","ПРИНЯТЬ ВЫЗОВ",""]:
		prize.hide()
		var seal := TextureRect.new()
		slip.add_child(seal)
		seal.texture = FACE.SKIN.PRINTED.seal()
		seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		seal.self_modulate = Color.WHITE if printed else Color(4.0,4.7,5.1)
		UI.place(seal,Rect2(103,155,162,24))
	if printed:
		hdr.add_theme_color_override("font_color", Color("642c1e"))
		text.add_theme_color_override("font_color", FACE.SKIN.PRINTED.INK)
		text.add_theme_font_override("font",FACE.SKIN.PRINTED.body_font())
		prize.add_theme_color_override("font_color",FACE.SKIN.PRINTED.INK)
		for y_line in [47,138]:
			var rule := FACE.SKIN._new_art(slip,"Rule"+str(y_line),FACE.SKIN.PRINTED.offer_rule(),Vector2(193,10))
			rule.position = Vector2(87,y_line)
	for line: Label in [hdr,text,prize]:
		assert(line.get_visible_line_count()==line.get_line_count())
	slip.modulate.a = 0.0
	slip.hide()
	return slip

func setup(table: Node, offers: Array) -> void:
	host = table
	buttons = offers.duplicate()
	layer = 3
	for i in buttons.size():
		var b: Button = buttons[i]
		slips.append(_make_slip(b,i))
		moves.append(null)
		shown.append(false)
		b.mouse_entered.connect(_enter.bind(i))
		b.mouse_exited.connect(_leave.bind(i))
		b.focus_entered.connect(_focus.bind(i))
		b.focus_exited.connect(_blur.bind(i))
		# A review click or emulated touch only reads. Never commit an offer here.
		for link in b.pressed.get_connections():
			if link.callable.get_method() in [&"_press_offer",&"_on_offer_button_pressed"]:
				b.pressed.disconnect(link.callable)
		b.pressed.connect(_read.bind(i))
		# A new offer can arrive under a stationary pointer before setup.
		if b.is_hovered():
			_enter(i)

func _read(i: int) -> void:
	if not host.has_table_modal():
		buttons[i].grab_focus()
		_focus(i)

func _enter(i: int) -> void:
	if host.has_table_modal():
		return
	for other in buttons:
		if other!=buttons[i] and other.has_focus():
			other.release_focus()
	hovered = i
	pointer_last = true
	active = i

func _leave(i: int) -> void:
	if i==hovered:
		hovered = -1
		if pointer_last:
			active = -1

func _focus(i: int) -> void:
	pointer_last = false
	active = i

func _blur(i: int) -> void:
	if active==i:
		active = hovered
		pointer_last = true

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode==KEY_SHIFT:
		compare = event.pressed and not host.has_table_modal()
	if host.has_table_modal() or buttons.is_empty():
		return
	if event is InputEventKey and event.pressed and event.keycode in [KEY_RIGHT,KEY_LEFT]:
		_read(buttons.size()-1 if event.keycode==KEY_RIGHT else 0)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and hovered>=0 and not pointer_last:
		_enter(hovered)
	elif event is InputEventScreenTouch and event.pressed:
		for i in buttons.size():
			if buttons[i].get_global_rect().has_point(event.position):
				_read(i)
				get_viewport().set_input_as_handled()
				return

func _process(_dt: float) -> void:
	var modal: bool = host.has_table_modal()
	if modal:
		compare = false
	for i in buttons.size():
		var b: Button = buttons[i]
		var blocked := modal or not b.is_visible_in_tree() or b.disabled
		_show(i,not blocked and (compare or active==i),blocked)

func _show(i: int, value: bool, immediate: bool) -> void:
	var panel := slips[i]
	if shown[i]==value and (not immediate or not panel.visible):
		return
	shown[i] = value
	if moves[i] != null:
		moves[i].kill()
	if immediate:
		panel.hide()
		panel.modulate.a = 0
		return
	var home: Vector2 = panel.get_meta("home")
	var near := home+Vector2(12 if home.x<640 else -12,0)
	if not panel.visible:
		panel.position = near
		panel.show()
	var move := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	moves[i] = move
	var seconds := .14 if value else .10
	move.tween_property(panel,"modulate:a",1.0 if value else 0.0,seconds)
	move.tween_property(panel,"position",home if value else near,seconds)
	if not value:
		move.chain().tween_callback(panel.hide)

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		compare = false
		active = -1
		hovered = -1
