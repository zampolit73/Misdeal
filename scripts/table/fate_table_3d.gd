extends Node3D
## Presentation only. A single set of pieces stays on the actual table through
## inspection, selection and return. No extra Camera3D, offers or save fields.
const PRINT := preload("res://scripts/table/fate_table_print.gd")
const RITUAL := preload("res://scripts/table/fate_table_ritual.gd")
const CHAINS := preload("res://scripts/table/fate_table_chains.gd")
const READER := preload("res://scripts/table/fate_table_reader.gd")
const ART := preload("res://scripts/ui/card_art_catalog.gd")
const OFFER := preload("res://scripts/table/table_offer_skin.gd")
const PAPER := preload("res://scripts/table/fate_table_paper.gd")
var leaves: Array[ShaderMaterial] = []
const TABLE_Y := 1.107
const FLIGHT := 0.76
var cards: Array[Sprite3D] = []
var shade: Array[Sprite3D] = []
var captions: Array[String] = []
var details: Array[String] = []
var count := 0
var road := false
var table: Control
var camera: Camera3D
var chains := CHAINS.new()
var ritual := RITUAL.new()
var glow: Sprite3D
var sheet: Texture2D
var zoom := 0.0
var reading := false
var selected := -1
var age := 5.0
var waiting := false
var _thread: Node
var _touch: Button
var study_profile := OS.get_environment("CARD_PROFILE")
var _first_deal := false
var _dealer: Node3D
var _hint: Control
var _hint_y := 0.0
var _last_pose := Vector3(-1,-1,-1)
var _deal: Array[Button] = []

func _title(id: String) -> String:
	var data := RunState.get_card(id) if not id.is_empty() else null
	return data.title if data != null else "—"

func install(host: Control, deck: Node, offers: Array[Button]) -> void:
	name = "FateCircle"
	table = host
	road = deck != null
	camera = get_parent().camera
	if get_parent().has_method("table_wake"):
		_dealer = get_parent().body_study
	_deal.assign(offers)
	for button in _deal:
		OFFER.set_seated(button,true)
	var history: Array = deck.route.history if road else RunState.resolved_card_ids
	count = mini(history.size(),12)
	_first_deal = count == 0 and not host.has_meta("circle_seen")
	host.set_meta("circle_seen",true)
	if _first_deal:
		age = 0.0
	# The real button owns all gating, navigation and keyboard bindings.
	_hint = host.get_node("CardInspectHint")
	_hint_y = _hint.position.y
	_hint.position.y = 694
	var action := host.get_node("FateSpreadButton") as Button
	_touch = Button.new()
	_touch.name = "ReadFate"
	_touch.position = Vector2(451,346)
	_touch.size = Vector2(378,80)
	_touch.self_modulate.a = 0
	_touch.focus_mode = Control.FOCUS_NONE
	_touch.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_touch.tooltip_text = "Приблизить расклад   ·   R"
	_touch.pressed.connect(func():
		if action.is_visible_in_tree() and not action.disabled:
			action.pressed.emit())
	host.add_child(_touch)
	var art := []
	for i in 12:
		var face: Texture2D
		if i >= count:
			captions.append("Следующая карта" if i == count else "Карта закрыта")
			details.append("До XIII осталось карт: %d" % (12-count))
		elif road:
			var record: Dictionary = history[i]
			captions.append(record.title)
			details.append(record.result)
			for data in deck.RUN.CATALOG.data:
				if data.id == record.id:
					face = deck._offer_art(data)
					break
		else:
			var entry := RunState.get_fate_choice_history_entry(i)
			captions.append(_title(history[i]))
			details.append("Отвергнуто   ·   "+_title(entry.get("rejected","")))
			face = ART.get_run_card_texture(history[i])
		art.append(face)
	art.append(deck._offer_art(deck.RUN.BOSS) if road else ART.get_run_card_texture(RunState.BOSS_CARD_ID))
	captions.append("Гарт" if road else "Надзиратель")
	details.append("Путь открыт" if count == 12 else "Цепи падут после IV, VIII и XII карт")
	sheet = PRINT.build(self,art,count,captions)
	glow = _piece(15)
	for i in 13:
		shade.append(_piece(14))
		cards.append(_piece(i))
		cards[i].name = "Fate"+PRINT.ROMAN[i]
		if i<12:
			leaves.append(PAPER.sheet(cards[i],sheet,PRINT.BACK,i))
	add_child(chains)
	add_child(ritual)
	ritual.mount(get_parent(),road)
	_watch_return()
	_pose(0.0)

func _piece(index: int) -> Sprite3D:
	var card := Sprite3D.new()
	card.texture = sheet
	card.region_enabled = true
	card.region_rect = PRINT.region(index)
	card.pixel_size = 1.0 / PRINT.CELL.x
	card.rotation.x = -PI*0.5
	card.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	card.render_priority = -2 if index >= 14 else 0
	add_child(card)
	return card

func _watch_return() -> void:
	var node := table.get_node_or_null("FateSpreadButton/JourneyThread")
	if node == null or node == _thread:
		return
	_thread = node
	node.set_meta("on_table",true)
	node.queue_redraw()
	if node.returning and count > 0 and not node.has_meta("dealt"):
		node.set_meta("dealt",true)
		age = -0.06
		waiting = not road and RunState.get_fate_milestone_due() == count

func _exit_tree() -> void:
	if is_instance_valid(_hint):
		_hint.position.y = _hint_y
	if is_instance_valid(_touch):
		_touch.hide()
		_touch.queue_free()
	for button in _deal:
		if is_instance_valid(button):
			OFFER.set_seated(button,false)
	if is_instance_valid(_thread) and _thread.has_meta("on_table"):
		_thread.remove_meta("on_table")
		_thread.queue_redraw()

func reader() -> Control:
	var view := READER.new()
	view.circle = self
	return view

func _process(delta: float) -> void:
	if not is_instance_valid(table):
		return
	_touch.visible = table.get_node("FateSpreadButton").is_visible_in_tree() and not reading
	if not is_instance_valid(_thread):
		_watch_return()
	zoom = move_toward(zoom,1.0 if reading else 0.0,delta/(0.84 if reading else 0.60))
	var t := smoothstep(0,1,zoom)
	if t > 0:
		# Parent resets the seated camera before this child runs each frame.
		var center := Vector3(0,TABLE_Y,0.20)
		var rel := camera.position-center
		var pitch := lerpf(atan2(rel.y,rel.z),deg_to_rad(72.0),t)
		var radius := lerpf(Vector2(rel.y,rel.z).length(),6.53,t)
		camera.position = center+Vector3(rel.x*(1.0-t),sin(pitch)*radius,cos(pitch)*radius)
		camera.look_at(Vector3(0,1.45,-0.55).lerp(center,t))
	if waiting and (reading or RunState.get_fate_milestone_due() == 0):
		waiting = false
		age = -0.39
	if not waiting:
		age = minf(age+delta,5.0)
	var stamp := Vector3(t,minf(age,1.65),selected)
	if stamp != _last_pose:
		_pose(t)
		_last_pose = stamp
	ritual.advance(delta,count,age-FLIGHT,cards[12].position,chains.scale.x,chains)

func _pose(t: float) -> void:
	var center := Vector3(0,TABLE_Y,lerpf(-0.79,0.20,t))
	var unit := lerpf(0.545,0.65 if road else 0.778,t)
	var elapsed := age-FLIGHT
	var snap := count > 0 and count%4 == 0 and elapsed < 0.70
	var sealed := count < 12 or elapsed < 0.19
	var pulse := 1.0-smoothstep(0.0,0.56,absf(elapsed)) if snap else 0.0
	for i in 13:
		var a := TAU*i/12.0
		# Widen the side stations so the corners do not hide their neighbours.
		var station: float = [0.0,0.92,1.765,2.61,1.765,0.92][i%6]
		# The two physical books on the road occupy the outer edges.
		var depth := -cos(a)*1.60
		if road:
			station = [0.0,0.72,1.43,1.93,1.43,0.72][i%6]
			if i in [2,4,8,10]:
				depth *= 1.22
		var target := center
		if i < 12:
			target.x += lerpf(sin(a)*1.82,station*(1.0 if i<6 else -1.0),t)
			target.z += lerpf(-cos(a)*1.03,depth,t)
		var piece := cards[i]
		var width := lerpf(0.72,1.09,t) if i==12 else unit
		var roll := -sin(a*2)*0.095 + (0.036*sin(i*4.7) if i<12 else 0.0)
		var p := target
		var flip := 0.0
		var pitch := 0.0
		var twist := 0.0
		var curve := 0.0
		if _first_deal and i < 12 and age < 1.2:
			var u := clampf((age-i*0.052)/0.52,0.0,1.0)
			p = Vector3(-2.415,1.58,2.28).lerp(target,smoothstep(0.0,1.0,u))
			p.y += 0.22*sin(PI*u)+0.34*width*sin(PI*smoothstep(0.0,1.0,u))
			curve = 0.073*sin(PI*u)
			roll -= (1.0-u)*0.62
			piece.visible = u > 0
		elif i == count-1 and age < FLIGHT+0.21:
			var u := clampf(age/FLIGHT,0.0,1.0)
			var start := center+Vector3(-0.55,0.20,1.19)
			var yaw := roll-0.38
			var clear := 1.0
			if is_instance_valid(_dealer):
				# Face down. The .91 x 1.37 sheet has a .014 thick rim.
				# Seat its short edge across the thumb nail and index pad.
				var edge := Vector3(0.455,0.0,0.685).rotated(Vector3.UP,PI/4.0)
				start = _dealer.deal_corner(age)+edge*0.545
				# Slide the edge out before rolling it over. Same landing tick.
				var slide := smoothstep(0.182,0.321,age)
				start += Vector3(0.178,0.0,0.176)*slide
				clear = smoothstep(0.254,0.36,age)
				u = clampf((age-0.254)/(FLIGHT-0.254),0.0,1.0)
				yaw = PI/4.0
			p = start.lerp(target,smoothstep(0.0,1.0,u))
			# Approach tangent to the felt, slide a few centimetres and
			# settle without changing when the breaking link is released.
			var land := clampf(elapsed/0.21,0.0,1.0)
			var glide := smoothstep(0.61,1.0,u)*(1.0-land)*(1.0-land)
			p.z += 0.10*glide
			p.y += 0.64*clear*sin(PI*u)+0.027*sin(PI*land)*(1.0-land)
			curve = 0.097*sin(PI*u)+0.025*sin(PI*land)*(1.0-land)
			width *= 1.0+0.46*sin(PI*u)
			roll = lerpf(yaw,roll,smoothstep(0.0,1.0,u))
			flip = PI*(1.0-smoothstep(0.10,0.78,u))
			if i==11 and study_profile in ["A","B","C"] and is_instance_valid(_dealer):
				# Same release and contact ticks. Keep real width throughout.
				width = unit
				var arc := 4.0*u*(1.0-u)
				var settle := 1.0-land
				var mode_b := study_profile=="B"
				var mode_c := study_profile=="C"
				var travel := 1.0-pow(1.0-u,2.1)
				var turn := smoothstep(0.035,0.715,u)
				var rise := 0.23*arc
				var drift := 0.045*arc
				var slip := 0.146
				var bank := 0.11
				var bow := 0.055
				var rebound := 0.022
				if mode_b:
					travel = smoothstep(0.0,1.0,u)
					turn = smoothstep(0.12,0.82,u)
					rise = 0.69*arc
					drift = -0.25*arc
					slip = 0.078
					bank = 0.42
					bow = 0.17
					rebound = 0.048
				elif mode_c:
					# Hold against gravity before snapping down to the same spot.
					travel = 0.48*smoothstep(0.0,0.38,u)+0.52*smoothstep(0.59,1.0,u)
					turn = 0.22*smoothstep(0.03,0.34,u)+0.78*smoothstep(0.57,0.926,u)
					rise = 0.49*smoothstep(0.0,0.32,u)*(1.0-smoothstep(0.66,1.0,u))
					drift = 0.14*sin(TAU*u)*arc
					slip = 0.018
					bank = -0.29
					bow = 0.12
					rebound = 0.069
				flip = PI*(1.0-turn)
				p = start.lerp(target,travel)
				p.z += drift+slip*smoothstep(0.53,1.0,u)*settle*settle
				roll = lerpf(yaw,roll,travel)+bank*arc
				if mode_c:
					roll -= 0.96*arc*sin(TAU*u)
				var release := smoothstep(0.165,0.254,age)
				var ring_down := sin(land*2.5*PI)*settle*settle
				pitch = bank*arc*cos(PI*u)+rebound*2.0*ring_down
				twist = bow*0.61*arc*sin(TAU*u)
				curve = bow*(arc*(0.54+0.66*sin(PI*turn))+ring_down)
				curve -= 0.035*release*(1.0-smoothstep(0.0,0.17,u))
				# Project the rotating half extents onto the table normal.
				# Keep the low edge clear, then dissipate the landing impulse.
				var low := width*(0.455*absf(sin(flip))+0.685*absf(sin(pitch)*cos(flip)))
				p.y += rise+maxf(0.0,low-rise*0.31)+0.022*absf(ring_down)
			piece.visible = age >= 0
		else:
			piece.visible = true
		if i==12:
			piece.region_rect = PRINT.region(13 if sealed else 12)
			p.y += 0.055*pulse
			if count == 12:
				flip = PI*(1.0-smoothstep(0.02,0.36,elapsed))
				# Keep the turning edge above the wood through the half-turn.
				p.y += 0.48*width*sin(flip)
			chains.position = p
			chains.scale = Vector3.ONE*width
			glow.position = center+Vector3.UP*0.002
			glow.scale = Vector3.ONE*width*(2.2+1.2*pulse)
			glow.modulate.a = (0.07 if sealed else 0.02)+pulse*0.29
		if selected == i and i < 12 and (age >= FLIGHT or i != count-1):
			p.y += 0.085*t
			width *= 1.0+0.06*t
		if i<12:
			var raised := t if selected==i else 0.0
			leaves[i].set_shader_parameter("motion",Vector2(curve+0.034*raised,raised))
		if i==11 and not study_profile.is_empty():
			leaves[i].set_shader_parameter("torsion",twist)
		piece.position = p
		piece.basis = Basis(Vector3.UP,roll)*Basis(Vector3.BACK,flip)*Basis(Vector3.RIGHT,pitch-PI*0.5)
		piece.scale = Vector3.ONE*width
		piece.modulate = Color("ffdfaa") if selected == i else Color.WHITE
		shade[i].visible = piece.visible
		var lift := maxf(0.0,p.y-TABLE_Y)
		var cast := Vector2(p.x-3.59,p.z+0.41).normalized() if p.x>1.7 else Vector2(0.39,0.92)
		shade[i].position = Vector3(p.x+cast.x*(0.026+0.41*lift),TABLE_Y-0.009,p.z+cast.y*(0.034+0.43*lift))
		shade[i].rotation.y = roll
		shade[i].scale = Vector3.ONE*width*(1.44+0.51*lift)
		shade[i].modulate.a = clampf(1.0-1.21*lift,0.1,1.0)
	chains.pose(floori(count/4.0),snap,elapsed)
