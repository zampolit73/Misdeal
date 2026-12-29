extends Control
## Source art is authored at 1600x900. Its 0.8 scale is shared by art and hit tests.
const STYLE := preload("res://scripts/ui/archive_style.gd")
const ROOT := "res://assets/pixel/ui/archive_40/"
const WOOD := preload(ROOT + "cabinet.webp")
const HARDWARE := preload(ROOT + "hardware.webp")
const GLOW := preload(ROOT + "glow.webp")
const STAR := preload(ROOT + "star.webp")
const ARCH := preload(ROOT + "gold_arch.webp")
const CANDLES := [Vector2(155,332),Vector2(172,358),Vector2(1002,337),Vector2(1018,363),
	Vector2(155,712),Vector2(1002,704),Vector2(1585,543),Vector2(16,594)]
const GOLD := Color("f6ce8c")
const SEAL := Rect2(490,0,180,180)
const SHUTTER := Rect2(0,184,957,185)
const PORTRAIT := Vector2(1303,474)
const RACK_X := [306,494,681,869,213,400,587,775,963,306,494,681,869]
const SHELVES := [394,582,766]
const SCALE := 0.8

var elapsed := 0.0
var age := 0.0
var choice := -1
var hovered := -1
var dwell := 0.0
var found := 0
var total := 0
var start := 0
var points: Array[Vector2] = []
var items: Array[Texture2D] = []
var _flight: Array[float] = []
var _page_time := 1.0
var _tick := 0.0
var _crest: AtlasTexture
var _font: Font
var _previous_shelf: Array = []


func _ready() -> void:
	size = Vector2(1600,900)
	scale = Vector2.ONE * SCALE
	mouse_filter = MOUSE_FILTER_IGNORE
	_font = STYLE.TYPE.face(true)
	visibility_changed.connect(_visibility)
	_visibility()


func _visibility() -> void:
	set_process(is_visible_in_tree())
	set_hover(-1)
	if not is_visible_in_tree():
		_previous_shelf.clear()
		_page_time = 1.0


func layout(offset: int, count: int, bestiary: bool) -> void:
	if not points.is_empty() and offset != start and is_visible_in_tree():
		_previous_shelf = [points.duplicate(), items.duplicate(), start]
		_page_time = 0
		SoundDirector.play_feedback("creak", 1.18)
	start = offset
	_crest = STYLE.symbol(1 if bestiary else 0)
	set_hover(-1)
	points.clear()
	items.clear()
	_flight.clear()
	choice = -1
	for i in count:
		var row := (0 if i < 4 else (1 if i < 9 else 2))
		var x := float(RACK_X[i])
		if bestiary:
			var columns := 2 if count <= 6 else 4
			row = floori(float(i) / columns)
			var length := mini(count-row*columns, columns)
			x = 587.5 + (i%columns-(length-1)*0.5) * (300 if columns == 2 else 188)
		elif offset > 0 and i >= 9:
			x = 368 + 219*(i-9)
		points.append(Vector2(x,SHELVES[row]))
		_flight.append(0.0)


func hit(slot: int) -> Rect2:
	return Rect2((points[slot] - Vector2(85,145))*SCALE,Vector2(170,177)*SCALE)


func select(slot: int) -> void:
	if choice >= 0 and is_visible_in_tree():
		SoundDirector.play_feedback("cloth-hit" if items[slot] == null else "metal", 1.14)
	choice = slot
	age = 0
	queue_redraw()


func set_hover(slot: int) -> void:
	if slot != hovered:
		hovered = slot
		dwell = 0


func _process(delta: float) -> void:
	_tick += delta
	if _tick < 1.0/60.0:
		return
	elapsed += _tick
	age += _tick
	dwell += _tick
	_page_time += _tick
	if _page_time >= 0.26:
		_previous_shelf.clear()
	for i in _flight.size():
		var selected := choice == i
		_flight[i] = move_toward(_flight[i], 1.0 if selected else 0.0, _tick / (0.77 if selected else 0.55))
	_advance(_tick)
	_tick = 0
	queue_redraw()


func _advance(_delta: float) -> void:
	pass


static func roman(value: int) -> String:
	var label := ""
	for pair in [[40,"XL"],[10,"X"],[9,"IX"],[5,"V"],[4,"IV"],[1,"I"]]:
		while value >= pair[0]:
			label += pair[1]
			value -= pair[0]
	return label


func _sprite(tex: Texture2D, center: Vector2, sz: Vector2, clr: Color, opacity: float) -> void:
	draw_texture_rect(tex,Rect2(center-sz*0.5,sz),false,Color(clr,clampf(opacity,0,1)))


func _glow(at: Vector2, radius: Vector2, tint: Color, energy: float) -> void:
	_sprite(GLOW,at,radius*2,tint,energy)


func _number(at: Vector2, number: int, active: bool, zoom := 1.0) -> void:
	var sz := Vector2(77,24)*zoom
	draw_texture_rect_region(HARDWARE,Rect2(at-sz*0.5,sz),Rect2(201.5,111,77,24))
	if active:
		_glow(at,Vector2(49,16)*zoom,Color("ec8a33"),0.29)
	draw_string(_font,at+Vector2(-37,6)*zoom,roman(number),HORIZONTAL_ALIGNMENT_CENTER,74*zoom,int(18*zoom),STYLE.IVORY if active else Color("e8cb95"))


func _ambient() -> void:
	for at: Vector2 in CANDLES:
		var t := 7*elapsed + at.x*0.73 + at.y
		var pulse := 0.71+0.17*sin(t)+0.11*cos(1.87*t)
		_glow(at,Vector2(145,139),Color("ff8a2b"),pulse*0.25)
		var tip := at+Vector2(2*sin(1.21*t),-9)
		_glow(tip,Vector2(14,26),Color("ffba43"),pulse)
		_sprite(STAR,tip,Vector2(10,21+10*pulse),Color("fff6af"),pulse)
	for i in 56:
		var p := Vector2(104+(i*523)%1340+7*sin(elapsed+i),754-fposmod(i*86.7+elapsed*(10+i%6),509))
		_sprite(STAR,p,Vector2.ONE*5,GOLD,0.19+0.18*cos(i+elapsed*1.8))
	# The wood underneath has a line-art chest baked into the counter.
	# Fit a new recessed badge over it without replacing the carved plate.
	if _crest != null:
		var center := Vector2(161, 853)
		draw_circle(center, 28, Color("27160f"))
		draw_circle(center, 26, Color("9c663c"))
		draw_circle(center, 24, STYLE.INK)
		draw_texture_rect(_crest, Rect2(center - Vector2(23, 23), Vector2(46, 46)), false)
	STYLE.track(self, Vector2(219, 866), 330, found, total)


func _display_item(i: int) -> void:
	var p := points[i]
	var k := _flight[i]
	var u := smoothstep(0.10,1.0,k)
	var lift := smoothstep(0.0,0.24,k)
	var air := sin(PI*u)
	var pre := smoothstep(0,0.17,dwell) if i == hovered else 0.0
	var tex := items[i]
	if tex == null:
		var rect := Rect2(p-Vector2(48,94+pre*3),Vector2(96,96))
		draw_texture_rect_region(HARDWARE,rect,SEAL,Color(0.85,0.84,0.91))
		if i == choice:
			draw_texture_rect_region(HARDWARE,Rect2(1217,302,172,172),SEAL)
		return
	var aspect := tex.get_size()/maxf(tex.get_width(),tex.get_height())
	var width := 128.0 if aspect.y < 0.79 else 111.0
	var extent := aspect*lerpf(width,216.0 if aspect.y < 0.79 else 192.0,u)*(1.0+air*0.19)
	var rest := p.lerp(PORTRAIT,u)-Vector2(0,extent.y*0.5+(22*lift+4*pre)*(1-u)+63*air)
	var light := 0.08*sin(elapsed*7+i)+0.04*cos(elapsed*11+i)
	_glow(p,Vector2(63,10),Color.BLACK,0.97-lift*0.61)
	if lift > 0:
		var jewel := p-Vector2(0,55)
		draw_line(jewel-Vector2(38,0),jewel+Vector2(38,0),Color(GOLD,lift*0.68),1.4)
		_sprite(STAR,jewel,Vector2.ONE*32,GOLD,lift)
	if air > 0:
		_glow(rest,extent*0.82,Color("e4852a"),air*0.38)
	draw_set_transform(rest,-0.13*air)
	_sprite(tex,Vector2((587-p.x)*0.04,5)*(1-u)+Vector2(-8,12)*air,extent,Color.BLACK,0.54)
	_sprite(tex,Vector2.ZERO,extent,Color(1.07+light,1.04+light*0.6,1.0+light*0.3),1)
	draw_set_transform(Vector2.ZERO)
	if k > 0.92 and choice == i:
		_sprite(STAR,rest-extent*0.24,Vector2.ONE*48,GOLD,0.72*pow(maxf(0,cos(age*3.6-3.1)),10))


func _draw_collection() -> void:
	for i in points.size():
		if i != choice:
			_display_item(i)
	_display_item(choice)


func _shutters() -> void:
	if _page_time >= 0.65:
		return
	for row in 3:
		var t := _page_time-row*0.035
		var k := smoothstep(0,0.18,t)*(1-smoothstep(0.27,0.57,t))
		if k <= 0: continue
		var width := 957 if row==1 else 772
		draw_texture_rect_region(HARDWARE,Rect2(587-width*0.5,[245,433,620][row],width,185*k),
			Rect2(0,SHUTTER.end.y-185*k,957,185*k))


func _draw() -> void:
	_ambient()
	if choice < 0: return
	var old := not _previous_shelf.is_empty()
	var anchors: Array = _previous_shelf[0] if old else points
	var contents: Array = _previous_shelf[1] if old else items
	var offset: int = _previous_shelf[2] if old else start
	for i in anchors.size():
		var p: Vector2 = anchors[i]
		if not old: _backdrop(i,p)
		draw_texture_rect_region(HARDWARE,Rect2(p-Vector2(90,146),Vector2(180,176)),Rect2(0,0,180,176))
		if old and contents[i]!=null:
			var tex: Texture2D = contents[i]
			var d := tex.get_size()*100.0/maxf(tex.get_width(),tex.get_height())
			_sprite(tex,p-Vector2(0,d.y*0.5),d,Color.WHITE,1)
		elif old:
			draw_texture_rect_region(HARDWARE,Rect2(p-Vector2(48,94),Vector2(96,96)),SEAL)
		elif i==choice or i==hovered:
			var glow := 1.0 if i==choice else smoothstep(0,0.12,dwell)*0.65
			_glow(p-Vector2(0,55),Vector2(105,98),Color("ee8e3b"),0.29*glow)
			_sprite(ARCH,p-Vector2(0,61),Vector2(190,186),Color.WHITE,glow)
		_number(p+Vector2(0,20),offset+i+1,i==choice)
	if not old:
		_draw_collection()
		_number(Vector2(1303,483),start+choice+1,true,1.24)
	_shutters()


func _backdrop(_slot: int, _at: Vector2) -> void:
	pass
