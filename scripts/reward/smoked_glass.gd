extends "res://scripts/reward/hero_development.gd"
## A1. Reuse the original option names and signals. All changes to RunState
## and timing of the next scene remain owned by reward.gd.
const GLASS := preload("res://assets/pixel/ui/development_a1/glass.webp")
const LIGHT := preload("res://scripts/reward/smoked_glass.gdshader")
const PATHS := preload("res://assets/pixel/ui/development_a1/paths.webp")
# The base plate contains the three lead portraits. Other upgrades have
# their own panes in a two-row atlas, independent of the order of offers.
const PANES := {
	"knight_executioner": 0, "ranger_longshot": 1, "mage_glass_heart": 2,
	"knight_iron_oath": 3, "ranger_arrowstorm": 4, "mage_wildfire": 5,
	"knight_cleaver": 6, "ranger_beast_trail": 7, "mage_overload": 8,
}
const CENTERS := [295,640,986]
const GOLD := Color("e0b779")
const BONE := Color("f7e4c0")
const DIM := Color("cebb9b")
const ROLES := ["knight","ranger","mage"]
var _ornament := Control.new()
var _surface := ShaderMaterial.new()
var _panes: Array[int] = []
var _titles: Array[String] = []
var _roles := Vector3(-1,-1,-1)
var _art := Vector3(-1,-1,-1)
var _glow := Vector3.ZERO
var _sweep := Vector3.ONE
var _active := -1
var _time := 0.0
var _stamp := 0.0
var _choose: Button
var _caption: Label
var _help: Label
var _target: Label

func build(offers: Array[Dictionary], title: String, stage: String, hint: String, printed_pilot := false) -> void:
	_printed_pilot = printed_pilot
	name = "HeroDevelopment"
	z_index = 100
	size = Vector2(1280,720)
	var glass := UI.picture(self,GLASS,Rect2(Vector2.ZERO,size))
	glass.name = "SmokedGlass"
	glass.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_surface.shader = LIGHT
	glass.material = _surface
	_ornament.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_ornament)
	_ornament.draw.connect(_paint)
	_text(self,"Heading",title,Rect2(450,4,380,44),30,BONE,true)
	_text(self,"Stage",stage,Rect2(552,46,176,30),18,GOLD,true)
	_stats = _text(self,"Run", "",Rect2(117,604,376,63),16,DIM)
	_quote = _text(self,"Quote","",Rect2(90,667,1100,41),19,BONE)
	_target = _text(self,"Preview","",Rect2(840,608,292,27),17,GOLD,true)
	_help = _text(self,"Hint","ПКМ / F — подробности",Rect2(840,635,292,28),17,DIM)
	_help.tooltip_text = hint
	_help.mouse_filter = MOUSE_FILTER_PASS
	_choose = UI.hotspot(self,Rect2(497,609,286,54),"Выбрать улучшение")
	_choose.name = "Confirm"
	_choose.focus_mode = FOCUS_NONE
	_caption = _text(_choose,"Caption","ВЫБРАТЬ",Rect2(0,0,286,54),25,BONE,true)
	_choose.pressed.connect(func() -> void:
		if _active >= 0 and not _locked:
			chosen.emit(_buttons[_active].get_meta("offer_index")))
	_choose.gui_input.connect(func(event: InputEvent) -> void:
		if _active >= 0:
			inspect_input.emit(event,_buttons[_active].get_meta("offer_index")))
	var slots: Array = [[],[1],[0,2],[0,1,2]][offers.size()]
	for pos in offers.size():
		var offer := offers[pos]
		var slot: int = slots[pos]
		_panes.append(slot)
		_titles.append(offer.title)
		_roles[slot] = ROLES.find(offer.role_id)
		_art[slot] = PANES.get(offer.upgrade_id,_roles[slot])
		var center: int = CENTERS[slot]
		var index := int(offer.index)
		var width := 328 if slot == 1 else 288
		var b := UI.hotspot(self,Rect2(center-width*0.5,91,width,507),offer.role+" · "+offer.title)
		b.name = "Option%d" % index
		b.accessibility_description = offer.tooltip
		b.set_meta("offer_index",index)
		b.set_meta("glass_id",int(_art[slot]))
		_buttons.append(b)
		_fill(b,offer,slot,width)
		b.focus_entered.connect(_light.bind(pos))
		b.mouse_entered.connect(_hover.bind(pos))
		b.gui_input.connect(func(event: InputEvent) -> void: inspect_input.emit(event,index))
		b.pressed.connect(func() -> void:
			if not _locked:
				chosen.emit(index))
	_surface.set_shader_parameter("roles",_roles)
	_surface.set_shader_parameter("portraits",_art)
	_surface.set_shader_parameter("paths",PATHS)
	for i in _buttons.size():
		var b := _buttons[i]
		b.focus_neighbor_left = b.get_path_to(_buttons[posmod(i-1,_buttons.size())])
		b.focus_neighbor_right = b.get_path_to(_buttons[(i+1)%_buttons.size()])
	if not _buttons.is_empty():
		_buttons[0].grab_focus()
	else:
		_choose.hide()

func _text(parent: Control, key: String, value: String, area: Rect2, pt: int, ink: Color, bold := false) -> Label:
	var line := Label.new()
	line.name = key
	parent.add_child(line)
	UNIFIED.style_label(line,area,pt,ink,bold,false)
	_fit(line,value,pt)
	return line

func _fit(line: Label, value: String, pt: int) -> void:
	var font := line.get_theme_font("font")
	for row in value.split("\n"):
		while pt > 11 and font.get_string_size(row,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x > line.size.x:
			pt -= 1
	line.text = value
	line.add_theme_font_size_override("font_size",pt)

func _fill(b: Button, offer: Dictionary, slot: int, width: int) -> void:
	var offset := 0 if slot != 1 else -14
	_text(b,"Role",offer.role,Rect2(26,323+offset,width-52,26),17,GOLD,true)
	_text(b,"Title",offer.title,Rect2(16,345+offset,width-32,34),23,BONE,true)
	var projection: String = offer.projection
	var rows := projection.split("\n",false)
	if rows.is_empty():
		rows = str(offer.effect).split("  •  ",false)
	var stride := minf(36.0,(104.0-offset)/maxi(rows.size(),1))
	var y := 390.0+offset+(104.0-offset-rows.size()*stride)*0.5
	for j in rows.size():
		var row := rows[j]
		if row.contains(": ") and row.contains(" → "):
			var stat := row.get_slice(": ",0)
			var pair := row.get_slice(": ",1).split(" → ")
			var good := pair[1].to_float() > pair[0].to_float()
			if stat == "Мин. дистанция":
				good = not good
			if stat == "Доля сплэша":
				stat = "Урон рядом"
				for k in 2:
					pair[k] = "%d%%" % roundi(pair[k].to_float()*100.)
			var pt := mini(20,int(stride*.78))
			var edge := 20
			var x := width-155
			_text(b,"Stat%d" % j,stat,Rect2(edge,y,x-edge,stride),pt,DIM).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			_text(b,"From%d" % j,pair[0].trim_suffix(".0").replace(".",","),Rect2(x,y,49,stride),pt,BONE).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			_text(b,"Arrow%d" % j,"→",Rect2(x+49,y,29,stride),pt,GOLD)
			_text(b,"To%d" % j,pair[1].trim_suffix(".0").replace(".",","),Rect2(x+78,y,57,stride),pt,Color("c3dc8d") if good else Color("ff937c"),true).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		else:
			_text(b,"Effect%d" % j,row,Rect2(18,y,width-36,stride),18,BONE)
		y += stride

func _hover(pos: int) -> void:
	if not _locked:
		_buttons[pos].grab_focus()
		_light(pos)

func _light(pos: int) -> void:
	if _active == pos or _locked:
		return
	_active = pos
	_sweep[_panes[pos]] = 0.
	_choose.accessibility_name = "Выбрать " + _titles[pos]
	_fit(_target,_titles[pos],17)

func set_locked(locked: bool, index: int = -1) -> void:
	if locked:
		for i in _buttons.size():
			if _buttons[i].get_meta("offer_index") == index:
				_light(i)
	_locked = locked
	_picked = index
	_stamp = 0.
	_choose.disabled = locked
	_caption.text = "ВЫБРАНО" if locked else "ВЫБРАТЬ"
	for b in _buttons:
		b.disabled = locked
	if not locked and _active >= 0:
		_buttons[_active].grab_focus()

func update_text(quote: String, stats: String) -> void:
	var parts := stats.split("   |   ")
	if parts.size() == 5:
		stats = "%s   ·   %s   ·   %s\n%s   ·   %s" % [parts[0],parts[1],parts[2],parts[3],parts[4]]
	_fit(_stats,stats,16)
	_fit(_quote,quote,19)

func _process(delta: float) -> void:
	if _active < 0:
		return
	_time += delta
	if _locked:
		_stamp = minf(1.,_stamp+delta*3.4)
	var slot := _panes[_active]
	for i in 3:
		_glow[i] = move_toward(_glow[i],1. if i == slot else 0.,delta*4.9)
		_sweep[i] = minf(1.,_sweep[i]+delta*1.44)
	for i in _buttons.size():
		_buttons[i].modulate = Color.WHITE.darkened(.54*_stamp if i != _active else 0.)
	_surface.set_shader_parameter("focus",_glow)
	_surface.set_shader_parameter("sweep",_sweep)
	_surface.set_shader_parameter("elapsed",_time)
	_surface.set_shader_parameter("pledge",_stamp)
	_ornament.queue_redraw()

func _paint() -> void:
	var pen := _ornament
	pen.draw_rect(Rect2(0,600,1280,120),Color(.025,.017,.015,.6))
	pen.draw_rect(Rect2(0,669,1280,51),Color(.025,.017,.015,.52))
	for i in _panes:
		var center := Vector2(CENTERS[i],462 if i==1 else 477)
		var a := _glow[i]
		var brass := Color("855f33").lerp(Color("ffda86"),a)
		pen.draw_line(center-Vector2(103,0),center+Vector2(103,0),brass,1.)
		_gem(center,5.+a*2.,brass)
		if a > 0.:
			# The keystone points to the active offer, independent of hue.
			var apex := Vector2(center.x,102 if i==1 else 112)
			var mark := Color(1.,.79,.42,a)
			_gem(apex,12.+sin(3.*_time),mark)
			pen.draw_line(apex+Vector2(0,9),apex+Vector2(0,22),mark,1.5)
			for n in 32:
				var f := float(n)+i*157.
				var progress := fposmod(_time*(.12+.08*sin(f*71.))+f*.326,1.)
				var spot := Vector2(center.x+sin(f*132.)*96.+8.*sin(f+_time*1.6),375.-progress*222.)
				var opacity := sin(progress*PI)*a*(.48+.38*sin(f+_time*4.))
				pen.draw_circle(spot,1.+.6*cos(f),Color(1.,.8,.45,opacity))
			if _art[i] < 3.0:
				_relic_light(i,a)
			if _stamp > 0. and i == _panes[_active]:
				_seal(Vector2(center.x,327 if i==1 else 347))
	var o := Vector2(640,636)
	var hover := _choose.is_hovered() and not _locked
	var shape := PackedVector2Array()
	for d in [Vector2(-146,0),Vector2(-124,-25),Vector2(-38,-25),Vector2(0,-29),Vector2(38,-25),Vector2(124,-25),Vector2(146,0),Vector2(124,25),Vector2(38,25),Vector2(0,29),Vector2(-38,25),Vector2(-124,25),Vector2(-146,0)]:
		shape.append(d+o)
	pen.draw_colored_polygon(shape,Color("350f0d") if _locked else Color("852619") if hover else Color("5e1814"))
	pen.draw_polyline(shape,Color("301707"),6.,true)
	pen.draw_polyline(shape,GOLD,1.6,true)
	for n in shape.size():
		shape[n] = o+(shape[n]-o)*Vector2(.95,.84)
	pen.draw_polyline(shape,Color("b7763f"),1.,true)
	for signum in [-1.,1.]:
		_gem(o+Vector2(115.*signum,0),8.,GOLD)
		pen.draw_line(o+Vector2(signum*85.,0),o+Vector2(signum*145.,0),GOLD,1.)

func _gem(p: Vector2, r: float, ink: Color) -> void:
	var cut := PackedVector2Array([p-Vector2(0,r),p+Vector2(.68*r,0),p+Vector2(0,r),p-Vector2(.68*r,0),p-Vector2(0,r)])
	_ornament.draw_colored_polygon(cut,Color(.24,.061,.022,ink.a))
	_ornament.draw_polyline(cut,ink,1.6,true)

func _seal(o: Vector2) -> void:
	var pen := _ornament
	var u := _stamp
	var flash := sin(PI*u)
	for k in 32:
		var dir := Vector2.from_angle(TAU*k/32.)
		var start := 40.+u*42.
		pen.draw_line(o+start*dir,o+(start+flash*(16.+float(k%3)*11.))*dir,Color(1.,.75,.3,.88*flash),1.5)
	pen.draw_set_transform(o,-.28*(1.-u),Vector2.ONE*(1.+.42*(1.-u)-.115*sin(PI*u)))
	var wax := PackedVector2Array()
	for i in 97:
		var ang := TAU*i/96.
		wax.append(Vector2.from_angle(ang)*(45.+sin(ang*9.)*1.7+cos(ang*15.)))
	pen.draw_colored_polygon(wax,Color("6d1613"))
	pen.draw_polyline(wax,Color("de9251"),2.,true)
	pen.draw_circle(Vector2.ZERO,39.,Color("360e0e"))
	for r in [33.,38.,41.]:
		pen.draw_arc(Vector2.ZERO,r,0.,TAU,90,GOLD,1.3,true)
	for k in 32:
		var dir := Vector2.from_angle(k*TAU/32.)
		pen.draw_line(dir*34.,dir*37.,GOLD,1.25)
	for signum in [-1.,1.]:
		_gem(Vector2(0.,signum*21.),5.,GOLD)
	pen.draw_string(UNIFIED.serif(true),Vector2(-32,9),"XIII",HORIZONTAL_ALIGNMENT_CENTER,64,26,BONE)
	pen.draw_set_transform(Vector2.ZERO)

# Small, separate light paths track the actual glass artwork for each class.
func _relic_light(slot: int, a: float) -> void:
	var role := int(_roles[slot])
	var start := 94. if slot == 1 else 97.
	var span := 375. if slot == 1 else 398.
	var width := 160. if slot == 1 else 140.
	var src_width := 160. if role == 1 else 140.
	var src_span := 375. if role == 1 else 398.
	var t := fposmod(_time*0.49+slot*.23,1.)
	var point := Vector2.ZERO
	var color := Color("ffda83")
	var pulse := sin(t*PI)
	match role:
		0:
			point = Vector2(303,399.-92.*t)
		1:
			point = Vector2(603.+179.*t,214.)
		2:
			point = Vector2(1032.+44.*t,283.-90.*t)
			color = Color("efbeff")
		_:
			return
	if slot != role:
		point = Vector2(CENTERS[slot]+(point.x-CENTERS[role])*width/(src_width-3.),start+(point.y-97.)*(span-start)/(src_span-97.))
	var ray := 11.*pulse
	color.a = a*pulse
	var pen := _ornament
	pen.draw_line(point-Vector2(ray,0),point+Vector2(ray,0),color,1.2,true)
	pen.draw_line(point-Vector2(0,ray*.67),point+Vector2(0,ray*.67),color,1.,true)
	pen.draw_circle(point,2.*pulse,color)
