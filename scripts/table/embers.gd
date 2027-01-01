extends Control
## Camp art direction lab. Actual costs and upgrades come from embers_data.gd.
signal action_requested(action: String)
const PLATES := [preload("res://assets/pixel/ui/camp_abc/a.webp"),preload("res://assets/pixel/ui/camp_abc/b.webp"),preload("res://assets/pixel/ui/camp_abc/c.webp")]
const EMPTY := preload("res://assets/pixel/ui/camp_abc/d.webp")
const LIGHT := preload("res://scripts/table/embers.gdshader")
const CENTERS := [222.,640.,1058.]
const FIRE := [Vector2(343,453),Vector2(294,375),Vector2(336,477)]
const GRAIL := [Vector2(1164,244),Vector2(1040,277),Vector2(1125,244)]
const TITLES := ["ПЕРЕДОХНУТЬ","ТРЕНИРОВКА","ТЁМНЫЙ ОБРЯД"]
const CAPTIONS := ["ОТДОХНУТЬ","ТРЕНИРОВАТЬ","ПРОВЕСТИ ОБРЯД"]
const BRASS := Color("bb9058")
const HONEY := Color("ffda8a")
const BONE := Color("f7e7cc")
const FAWN := Color("d7c7b3")
const BLOOD := Color("ff9077")
const LEAF := Color("c2e19d")
var action_buttons: Array[Button]=[]
var message: Label
var scene: int
var current := -1
var pupil := 0
var model: Dictionary
var normal: Font
var bold: Font
var film := ShaderMaterial.new()
var image := TextureRect.new()
var ink := Control.new()
var stamp := Button.new()
var scene_title: String
var clock := 0.
var heat := Vector3(1,0,0)
var switched := 0.
var changed := -3.
var sealed := -1.
var receipt := ""
var controls: Array[Button]=[]
var description := Label.new()

func build(title: String, data: Dictionary, face: Font, strong: Font, style: int) -> void:
	name="CampRest"
	size=Vector2(1280,720)
	normal=face
	bold=strong
	scene_title=title
	model=data
	scene=style
	pupil=model.trainee
	image.texture=PLATES[scene]
	image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	image.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	image.size=size
	image.mouse_filter=MOUSE_FILTER_IGNORE
	add_child(image)
	film.shader=LIGHT
	film.set_shader_parameter("velvet",EMPTY)
	film.set_shader_parameter("scene",scene)
	film.set_shader_parameter("night",1. if model.night else 0.)
	image.material=film
	ink.size=size
	ink.mouse_filter=MOUSE_FILTER_IGNORE
	add_child(ink)
	ink.draw.connect(_paint)
	for i in 3:
		var b := _target("Action"+str(i),Rect2(CENTERS[i]-208.,57.,416.,588.),TITLES[i])
		action_buttons.append(b)
		b.disabled=(i==1 and model.training.is_empty()) or (i==2 and not model.rite.is_empty())
		b.focus_mode=FOCUS_NONE if b.disabled else FOCUS_ALL
		b.mouse_entered.connect(_hover.bind(i))
		b.focus_entered.connect(_focus.bind(i))
		b.pressed.connect(_claim.bind(i))
		b.gui_input.connect(_key.bind(i))
	controls.append(_switcher(-1,Rect2(452,499,47,43)))
	controls.append(_switcher(1,Rect2(781,499,47,43)))
	stamp.name="Confirm"
	add_child(stamp)
	_clear_button(stamp,Rect2(488,656,304,52))
	stamp.pressed.connect(func(): _claim(current))
	description.mouse_filter=MOUSE_FILTER_IGNORE
	description.position=Vector2(869,563)
	description.size=Vector2(378,81)
	description.add_theme_font_override("font",normal)
	description.add_theme_color_override("font_color",BONE)
	description.add_theme_constant_override("line_spacing",0)
	description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	description.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	description.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	description.text=model.effect
	add_child(description)
	var pt := 19
	while pt>14 and normal.get_multiline_string_size(description.text,HORIZONTAL_ALIGNMENT_CENTER,372.,pt).y>80.:
		pt-=1
	description.add_theme_font_size_override("font_size",pt)
	message=Label.new()
	message.position=Vector2(15,660)
	message.size=Vector2(450,47)
	message.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	message.mouse_filter=MOUSE_FILTER_IGNORE
	message.add_theme_font_size_override("font_size",16)
	message.add_theme_font_override("font",normal)
	message.add_theme_color_override("font_color",BLOOD)
	add_child(message)
	action_buttons[0].accessibility_description=_health_text()
	action_buttons[2].accessibility_description=model.relic+" "+model.cost+" "+model.effect+" "+model.rite
	_refresh_pupil()
	for i in 3:
		var b:=action_buttons[i]
		for direction in [-1,1]:
			var other: int=posmod(i+direction,3)
			while action_buttons[other].disabled:
				other=posmod(other+direction,3)
			if direction==1:
				b.focus_neighbor_right=b.get_path_to(action_buttons[other])
			else:
				b.focus_neighbor_left=b.get_path_to(action_buttons[other])
	action_buttons[0].grab_focus()
	_focus(0)

func _target(key:String,area:Rect2,caption:String) -> Button:
	var b:=Button.new()
	b.name=key
	add_child(b)
	_clear_button(b,area)
	b.accessibility_name=caption
	return b

func _clear_button(b:Button,area:Rect2) -> void:
	b.flat=true
	b.position=area.position
	b.size=area.size
	b.focus_mode=FOCUS_NONE
	b.mouse_default_cursor_shape=CURSOR_POINTING_HAND
	for state in ["normal","hover","focus","pressed","disabled","hover_pressed"]:
		b.add_theme_stylebox_override(state,StyleBoxEmpty.new())

func _health_text() -> String:
	var rows:=PackedStringArray()
	for r: Array in model.rest:
		rows.append("%s  %s → %s / %s HP" % r)
	return "\n".join(rows)

func _switcher(step:int,area:Rect2) -> Button:
	var b:=_target("Next" if step==1 else "Previous",area,"Следующий герой" if step==1 else "Предыдущий герой")
	b.visible=model.training.size()>1
	b.pressed.connect(_cycle.bind(step))
	b.mouse_entered.connect(_hover.bind(1))
	return b

func _key(event:InputEvent,i:int) -> void:
	if i==1 and event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_UP,KEY_DOWN]:
		_cycle(1 if event.keycode==KEY_DOWN else -1)
		accept_event()

func _cycle(step:int) -> void:
	if sealed>=0. or model.training.is_empty(): return
	pupil=posmod(pupil+step,model.training.size())
	_hover(1)
	_refresh_pupil()
	changed=clock

func _refresh_pupil() -> void:
	if model.training.is_empty():
		action_buttons[1].accessibility_description="Развитие исчерпано"
		return
	var skill:Dictionary=model.training[pupil]
	action_buttons[1].accessibility_description=skill.hero+" · "+skill.title+" · "+skill.details

func _hover(i:int) -> void:
	if sealed<0. and not action_buttons[i].disabled:
		action_buttons[i].grab_focus()
		_focus(i)

func _focus(i:int) -> void:
	if sealed>=0. or current==i: return
	current=i
	switched=clock
	stamp.accessibility_name=CAPTIONS[i]

func _claim(i:int) -> void:
	if sealed>=0. or i<0 or action_buttons[i].disabled: return
	_focus(i)
	sealed=clock
	var event := "rest" if i==0 else "rite"
	if i==1: event="upgrade/"+str(model.training[pupil].role)
	action_requested.emit(event)
	if not message.text.is_empty():
		sealed=-1.

func _process(delta:float) -> void:
	clock+=delta
	for i in 3:
		heat[i]=move_toward(heat[i],1. if i==current else 0.,delta*4.6)
	film.set_shader_parameter("elapsed",clock)
	film.set_shader_parameter("choice",heat)
	film.set_shader_parameter("cue",clampf((clock-switched)*1.35,0.,1.))
	film.set_shader_parameter("confirm",clampf((clock-sealed)*3.,0.,1.) if sealed>=0. else 0.)
	ink.queue_redraw()

func _line(a:Vector2,b:Vector2,c:Color,w:=1.) -> void:
	ink.draw_line(a,b,c,w,true)

func _rule(x:float,x2:float,y:float,clr:Color,w:=1.) -> void:
	_line(Vector2(x,y),Vector2(x2,y),clr,w)

func _rhombus(at:Vector2,r:float,c:Color) -> void:
	ink.draw_colored_polygon(PackedVector2Array([at+Vector2(0,-r),at+Vector2(.8*r,0),at+Vector2(0,r),at-Vector2(.8*r,0)]),c)

func _plate(cx:float,y:float,w:float,h:float,cut:float,fill:Color,outline:Color) -> void:
	var a:=cx-w*.5
	var b:=cx+w*.5
	var pts:=PackedVector2Array([Vector2(a+cut,y),Vector2(b-cut,y),Vector2(b,y+cut),Vector2(b,y+h-cut),Vector2(b-cut,y+h),Vector2(a+cut,y+h),Vector2(a,y+h-cut),Vector2(a,y+cut)])
	ink.draw_colored_polygon(pts,fill)
	pts.append(pts[0])
	ink.draw_polyline(pts,outline,1.3,true)

func _type(value:String,cx:float,baseline:float,pt:int,c:Color,w:float,strong:=false) -> void:
	var f:=bold if strong else normal
	while pt>13 and f.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x>w:
		pt-=1
	var at:=Vector2(roundf(cx-w*.5),roundf(baseline))
	ink.draw_string(f,at+Vector2(1,2),value,HORIZONTAL_ALIGNMENT_CENTER,w,pt,Color(0,0,0,.94))
	ink.draw_string(f,at,value,HORIZONTAL_ALIGNMENT_CENTER,w,pt,c)

func _paint() -> void:
	_atmosphere()
	ink.draw_rect(Rect2(0,0,1280,46),Color(.035,.023,.02,.79))
	_rule(0,1280,46,Color(BRASS,.76))
	_plate(640,0,404,55,14,Color("150f0e"),Color("966837"))
	_plate(640,3,394,48,12,Color("221411"),Color("67412a"))
	for side in [-1,1]:
		_rhombus(Vector2(640+side*176,27),6.,BRASS)
		_rhombus(Vector2(640+side*176,27),2.5,HONEY)
	_type(scene_title,640,36,27,BONE,330,true)
	_type("XII   ·   "+model.status if model.night else "IV   ·   "+model.status,217,30,19,FAWN,400)
	_type(model.build,1064,30,18,FAWN,405)
	for i in 3:
		var cx:float=CENTERS[i]
		var active:=heat[i]
		var accent:=BRASS.lerp(HONEY,active)
		var shade:Color=[Color("452611"),Color("273326"),Color("45181d")][i]
		if scene==1:
			_plate(cx,458,401,188,13,Color(shade.darkened(.59),.91),Color(accent,.42+.55*active))
			_plate(cx,462,393,180,11,Color.TRANSPARENT,Color(accent,.18+.30*active))
		elif scene==2:
			_plate(cx,457,390,187,22,Color(.04,.026,.021,.73),Color(accent,.34+.5*active))
			for side in [-1,1]:
				_rhombus(Vector2(cx+side*153,457),4.5,accent)
				_rhombus(Vector2(cx+side*166,457),2.6,accent)
		else:
			_rule(cx-190,cx+190,463,Color(accent,.52+.48*active),1.3)
			if i<2: _line(Vector2(cx+209,485),Vector2(cx+209,630),Color(BRASS,.38))
		if active>0.:
			for j in 22:
				_rule(cx-164+j*2,cx+164-j*2,465+j,Color(accent,.14*active*(1.-j/22.)))
		_type(TITLES[i],cx,492,25,HONEY if current==i else BONE,333,true)
		var tab:=Vector2(cx,460.-active*3.)
		_rhombus(tab,11.+3.*active,accent)
		_rhombus(tab,9.+2.*active,Color("35180e"))
		_rhombus(tab,4.+2.*active,HONEY if current==i else BRASS)
		if current==i:
			var rr:=12.+3.*sin(clock*4.)
			ink.draw_arc(tab,rr,0.,TAU,30,Color(HONEY,.45),1.,true)
	_body()
	_rule(24,1256,651,Color(BRASS,.52))
	var stamp_color:=Color("a64327") if stamp.is_hovered() else Color("752620")
	_plate(640,657,308,49,16,stamp_color.darkened(.28),BRASS)
	_plate(640,661,298,41,13,stamp_color,HONEY)
	for side in [-1,1]:
		_rhombus(Vector2(640+side*125,681),6.,HONEY)
		_rhombus(Vector2(640+side*125,681),3.5,Color("531910"))
	_type("ВЫБРАНО" if sealed>=0. else CAPTIONS[maxi(current,0)],640,689,22,BONE,230,true)
	if message.text.is_empty():
		_type("До возвращения за стол — одно действие",243,688,18,FAWN,462)
	_type("← →   Выбор      ↑ ↓   Герой      Enter   Подтвердить",1035,688,17,FAWN,451)
	if not receipt.is_empty():
		var rise:=1.-pow(1.-clampf((clock-sealed)*4.2,0.,1.),3.)
		var y:=373.+24.*(1.-rise)
		_plate(640,y,666,67,17,Color(.065,.039,.032,.97),BRASS)
		_plate(640,y+4,656,59,14,Color.TRANSPARENT,Color(BRASS,.58))
		for side in [-1,1]:
			_rhombus(Vector2(640+side*298,y+34),7.,HONEY)
		_type(receipt,640,y+42,26,HONEY,568,true)

func _body() -> void:
	_type("До %d%% макс. HP каждому герою" % model.fraction,222,527,19,FAWN,364)
	var y:=560.
	for row:Array in model.rest:
		_type(row[0],120,y,19,BONE,116)
		_type(row[1],214,y,19,BONE,66)
		_type("→",258,y,20,BRASS,30)
		_type(row[2],304,y,20,LEAF if row[1]!=row[2] else FAWN,64,true)
		_type("/ "+row[3],365,y,17,FAWN,65)
		y+=31.
	if not model.training.is_empty():
		var s:Dictionary=model.training[pupil]
		for i in 2:
			if not controls[i].visible: continue
			var sign_x:=1. if i==1 else -1.
			var start:=Vector2(640+sign_x*164,519)
			var tint:=HONEY if controls[i].is_hovered() else BRASS
			_line(start-Vector2(8*sign_x,8),start,tint,2.)
			_line(start-Vector2(8*sign_x,-8),start,tint,2.)
		_type(s.hero+"  ·  "+s.title,640,526,18,HONEY.lerp(Color.WHITE,maxf(0.,1.-(clock-changed)*3.)),272,true)
		var step:=minf(31.,99./s.rows.size()) if s.rows.size()>0 else 31.
		y=592.-(s.rows.size()-1)*step*.5
		for row:Array in s.rows:
			_type(row[0],538,y,19,BONE,144)
			_type(row[1],654,y,19,BONE,80)
			_type("→",706,y,20,BRASS,29)
			_type(row[2],766,y,20,LEAF if row[3] else BLOOD,90,true)
			y+=step
	else:
		_type("Развитие исчерпано",640,561,19,FAWN,350)
	_type(model.relic,1058,526,19,HONEY,350,true)
	_type(model.cost if model.rite.is_empty() else model.rite,1058,554,19,BLOOD,358,true)

func _atmosphere() -> void:
	var t:=clock
	var open_at:float=[.0,1.08,.94][scene]
	var fade:=smoothstep(open_at,open_at+.28,t)
	if fade<=0.: return
	var fire:Vector2=FIRE[scene]
	var grail:Vector2=GRAIL[scene]
	for i in 65:
		var hot:=i<35
		var power:float=(.38+.62*heat[0]) if hot else (.28+.72*heat[2])
		var origin:=fire if hot else grail
		var n:=float(i)
		var u:=fposmod(t*(.32+.15*sin(9.*n))+n*.618,1.)
		var place:=origin+Vector2((22.+u*28.)*sin(29.*n+1.5*u)+sin(t*2.+n)*7.,-u*(115.+sin(55.*n)*39.))
		var color:=Color("ffc64d") if hot else Color("ff5341")
		var alpha:=sin(PI*u)*power*fade*(.75+.23*sin(7.*t+n))
		var length_px:=1.+fposmod(n*1.4,3.)
		ink.draw_circle(place,3.,Color(color,alpha*.21))
		_line(place,place+Vector2(.6,length_px),Color(color,alpha),1.35)
	if scene==0:
		for i in 6:
			var at:=Vector2(826.+i*22.+fposmod(t*12.,240.),91.+9.*sin(i*25.+t*.97)+i*5.)
			if at.x>1058.: continue
			var wing:=-3.+4.*sin(t*5.75+i*.94)
			for side in [-1,1]:
				_line(at,at+Vector2(side*5.,wing),Color(.08,.056,.05,.79),1.6)
	var target:Vector2=[Vector2(769,287),Vector2(743,301),Vector2(785,261)][scene]
	for kind in [1,2]:
		var a:=heat[kind]*fade
		if a<=0.: continue
		var pivot:=target if kind==1 else grail
		var col:=HONEY if kind==1 else Color("ffb28a")
		var pulse:=clampf((t-switched)*1.32,0.,1.)
		var r:float=([53.,32.,41.][scene] if kind==1 else 54.)+10.*(1.-pulse)
		for j in 8:
			var angle:float=j*TAU/8.+(.14*t if kind==2 else 0.)
			ink.draw_arc(pivot,r,angle+.10,angle+.65,16,Color(col,a*.44),1.,true)
			_rhombus(pivot+Vector2.RIGHT.rotated(angle)*r,2.3 if j%2 else 4.,Color(col,a*.9))
		if pulse<1.:
			ink.draw_arc(pivot,r+29.*pulse,0.,TAU,64,Color(col,a*(1.-pulse)),1.7,true)
	if sealed>=0.:
		var pulse:=clampf((t-sealed)*1.45,0.,1.)
		var at:Vector2=[fire,target,grail][current]
		for i in 22:
			var angle:=i*TAU/22.+t*.2
			var ray:=Vector2.RIGHT.rotated(angle)
			var p:=at+ray*(23.+(100.+sin(13.*i)*26.)*(1.-pow(1.-pulse,2.)))
			_line(p,p+ray*11.,Color(HONEY,1.-pulse),1.7)
