extends Control
## A visual extension of the live table. The original event scene owns all
## prices, input, recruitment, persistence, the receipt and travel.
const STOCK := preload("res://scripts/ui/tarot_printed_face.gd")
const SKIN := preload("res://scripts/ui/event_choice_skin.gd")
const ART := preload("res://scripts/ui/card_art_catalog.gd")
const WATER := preload("res://shaders/whispering_pool.gdshader")
const PROPS := preload("res://scripts/event/ritual_props.gd")
const EVENTS := ["whispering_well", "lost_purse", "black_altar", "chained_prisoner", "last_camp"]
var prop: PROPS
const CARD_H := 247.0
const TOP := 412.0

var id: String
var age := 0.0
var after := -1.0
var selected := -1
var faces: Array[Control] = []
var cards: Array[Button] = []
var lifts: Array[float] = []
var pool: TextureRect
var water: ShaderMaterial
var stage: Node
var can_rescue := false
var coin: Label
var reaction := 0
var origin := Vector2.ZERO


static func present(table: Control, card_id: String, path: String) -> bool:
	var hall := table.get_node_or_null("DealerHall")
	if card_id not in EVENTS or hall == null or not hall.get("player_view"):
		return false
	var packed := load(path) as PackedScene
	if packed == null:
		return false
	var event := packed.instantiate() as Control
	if event == null:
		return false
	# Keep the real scene alive until its normal travel/return swap. This is
	# a committed choice, never an Esc-dismissable inspection modal.
	table.get_viewport().gui_release_focus()
	for item in hall.get_children():
		if item is Node2D and item.get_script() == preload("res://scripts/table/ritual_marks.gd"):
			item.hide()
	for node in table.get_children():
		if node is CanvasItem:
			node.hide()
	hall.set("inspected", -1)
	hall.set("selected", -1)
	hall.set("hovered", -1)
	hall.set("lean", 0.0)
	event.name = "TableEncounter"
	table.add_child(event)
	SoundDirector.set_location("castle")
	var ritual = new()
	ritual.name = "TableRitual"
	ritual.id = card_id
	ritual.stage = hall
	ritual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	event.add_child(ritual)
	ritual._mount(event)
	return true


func _mount(event: Control) -> void:
	var surface: Control = event.get_node("Panel") if event.has_node("Panel") else event
	for key in ["Background","BackdropArt","BackdropShade","Visual","WizardBackdrop","FeatureSceneArt","EventDecor","FeatureHeader"]:
		var old := event.get_node_or_null(key) as CanvasItem
		if old != null:
			old.hide()
	if surface != event:
		for key in ["Type","EventArtFrame","EventHeroArt","GoldChip","StateChip"]:
			surface.get_node(key).hide()
	var view: Node = event.get("choice_view")
	cards.assign(view.get("_cards"))
	var row := surface.get_node("Choices") as HBoxContainer
	row.position = Vector2(70, TOP)
	row.size = Vector2(1140, CARD_H)
	var header := surface.get_node("EventHeader") as Control
	header.hide()
	var title := surface.get_node("Title") as Label
	var quote := surface.get_node("WizardLine") as Label
	var body := surface.get_node("Description") as Label
	_place(title, Rect2(256,204,768,34), 25)
	_place(quote, Rect2(145,238,990,24), 18)
	_place(body, Rect2(123,262,1034,44), 16)
	body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var reader := view.get("_reader_button") as Button
	reader.position = Vector2(1096,230)
	if body.get_line_count() > 2:
		reader.show()
	var stats := surface.get_node("EventStats") as Control
	stats.position.y = 3
	for key in ["GoldLabel","Gold","Artifacts"]:
		var label := surface.get_node_or_null(key) as Label
		if label != null:
			label.position.y = 7
	var footer := surface.get_node("EventContext") as Panel
	footer.position.y = 667
	footer.size.y = 48
	var hint := footer.get_node("Hint") as Label
	hint.position.y = 1
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for i in cards.size():
		_print_card(cards[i],i)
		cards[i].pressed.connect(_resolve.bind(i, event, footer))
	if id == "whispering_well":
		_well()
	else:
		prop = PROPS.new()
		prop.position = Vector2(640,354)
		add_child(prop)
		prop.install(id, EVENTS.find(id), RunState.can_recruit_companion("knight"))
	stage.body_study.say(quote.text)


func _place(label: Label, rect: Rect2, point: int) -> void:
	label.position = rect.position
	label.size = rect.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",point)
	label.add_theme_color_override("font_shadow_color",Color("090406"))
	label.add_theme_constant_override("shadow_outline_size",4)


func _print_card(b: Button, index: int) -> void:
	# Leave the canonical accessible text, locks, details reader and focus
	# links on the original buttons. Only restyle the printed face.
	var w := 300.0 if cards.size() <= 3 else 257.0
	b.custom_minimum_size = Vector2(w,CARD_H)
	b.size = b.custom_minimum_size
	for child in b.get_children():
		if child is CanvasItem:
			child.hide()
	var page := TextureRect.new()
	page.name = "TablePrint"
	page.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	page.texture = STOCK.unruled_face()
	page.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.size = b.size
	page.pivot_offset = b.size * 0.5
	b.add_child(page)
	faces.append(page)
	lifts.append(0.0)
	var art := TextureRect.new()
	art.texture = b.get_node("ChoiceArt").texture
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.position = Vector2(13,13)
	art.size = Vector2(w-26,60)
	page.add_child(art)
	var action := str(b.get_meta("event_action",""))
	var cost := str(b.get_node("Copy/Cost").text)
	var outcome := str(b.get_node("Copy/Outcome").text)
	var restriction := str(b.get_meta("event_restriction",""))
	var reward := str(b.get_meta("event_reward",""))
	if not reward.is_empty():
		outcome = reward + ("\n" + outcome if not outcome.is_empty() else "")
	var heading := _type(page,"Action",action,74,34,18,SKIN.EVENT_TITLE,Color("2a160c"))
	var price_y := 108 if heading.get_line_count() > 1 else 103
	var price_h := 38 if cost.contains("\n") else 26
	_type(page,"Price",cost,price_y,price_h,17,SKIN.EVENT_TITLE,Color("762217"))
	var seal_y := 201 if b.disabled else 214
	var effect_y := price_y + price_h
	_type(page,"Effect",outcome,effect_y,seal_y-effect_y,17,SKIN.EVENT_STORY,Color("2e180c"))
	var end := _type(page,"Seal",restriction if b.disabled else "ВЫБРАТЬ",seal_y,34 if b.disabled else 20,14,SKIN.EVENT_TITLE,Color("672015"))
	if b.disabled:
		end.add_theme_color_override("font_color",Color("7d170d"))
	_pose(index,0.0)


func _type(page: Control, key: String, value: String, top: float, height: float, point: int, font: Font, ink: Color) -> Label:
	var label := Label.new()
	label.name = key
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font",font)
	label.add_theme_color_override("font_color",ink)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_constant_override("line_spacing",0)
	label.clip_text = true
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.position = Vector2(13,top)
	label.size = Vector2(page.size.x-26,height)
	label.text = value
	page.add_child(label)
	for size_pt in range(point,11,-1):
		label.add_theme_font_size_override("font_size",size_pt)
		if label.get_line_count()*label.get_line_height() <= height:
			break
	return label


func _well() -> void:
	can_rescue = RunState.can_recruit_companion("mage")
	pool = TextureRect.new()
	pool.name = "Pool"
	pool.texture = ART.get_run_card_texture(id)
	pool.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pool.position = Vector2(337,270)
	pool.size = Vector2(606,170)
	pool.mouse_filter = Control.MOUSE_FILTER_IGNORE
	water = ShaderMaterial.new()
	water.shader = WATER
	# Shader uniforms sample the whole backing atlas. Isolate the approved cell.
	if can_rescue:
		var art: Texture2D = cards[0].get_node("ChoiceArt").texture
		if art != null:
			water.set_shader_parameter("portrait",ImageTexture.create_from_image(art.get_image()))
	water.set_shader_parameter("rescue",can_rescue)
	pool.material = water
	add_child(pool)
	coin = Label.new()
	coin.text = "XIII"
	coin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coin.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	coin.add_theme_font_override("font",SKIN.EVENT_TITLE)
	coin.add_theme_font_size_override("font_size",11)
	coin.add_theme_color_override("font_color",Color("673614"))
	coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coin.size = Vector2(36,36)
	coin.hide()
	add_child(coin)


func _resolve(index: int, event: Control, footer: Panel) -> void:
	if selected >= 0 or RunState.has_active_card():
		return
	selected = index
	after = 0.0
	var kind := str(cards[index].get_meta("event_kind",""))
	reaction = 2 if kind == "МОНЕТА" else (1 if kind == "КРОВЬ" else 3)
	if id == "whispering_well":
		reaction = index + 1
	elif kind not in ["ОТКАЗ","МОНЕТА","КРОВЬ"]:
		reaction = 2
	stage.body_study.react_to(["","smirk","respect","disappointment"][reaction])
	origin = cards[index].get_global_rect().get_center()
	# Leave room for the achievement toast when it arrives.
	var voice := footer.get_parent().get_node("WizardLine") as Label
	voice.create_tween().tween_property(voice,"modulate:a",0.0,0.22)
	footer.position.y = 632
	footer.size.y = 78
	event.result_label.position = Vector2(123,638)
	event.result_label.size = Vector2(789,66)
	event.continue_button.position = Vector2(923,649)
	for i in cards.size():
		faces[i].get_node("Seal").text = "ВЫБРАНО" if index == i else ""


func _pose(i: int, delta: float) -> void:
	var face := faces[i]
	var card := cards[i]
	var dist := float(i)-(cards.size()-1)*0.5
	var focus := not card.disabled and (card.is_hovered() or card.has_focus())
	var u := clampf((age-0.18-i*0.095)/0.42,0.0,1.0) if after < 0 else 1.0
	var fly := pow(1.0-u,3.0)
	var down := smoothstep(0.0,0.30,after)
	lifts[i] = lerpf(lifts[i],1.0 if focus else 0.0,1.0-exp(-16.0*delta))
	var lift := lifts[i]
	var center := card.get_global_rect().get_center()
	face.position = (Vector2(268,497)-center)*fly+Vector2(0,-sin(u*PI)*58.0-lift*9.0-down*37.0)
	face.scale = Vector2.ONE*(1.0-0.58*fly+0.025*lift-0.085*down)
	face.rotation = -0.31*fly + 0.016*dist
	var light := (0.67 if i != selected else 1.10) if selected >= 0 else (0.84 if card.disabled else 1.0+lift*0.12)
	face.modulate = Color(light,light,light,smoothstep(0.0,0.25,u))


func _process(delta: float) -> void:
	age += delta
	if after >= 0:
		after += delta
	for i in faces.size():
		_pose(i,delta)
	if prop != null:
		prop.advance(age,after,selected)
	if water != null:
		coin.hide()
		water.set_shader_parameter("age",age)
		water.set_shader_parameter("after",after)
		water.set_shader_parameter("payment",reaction)
	queue_redraw()


func _draw() -> void:
	# Feather the type over the cloak without obscuring the dealer's face.
	for j in 28:
		draw_rect(Rect2(119+j*6,172+j*1.35,1042-j*12,155-j*2.7), Color(0.04,0.02,0.018,0.040))
	if water == null or reaction not in [1,2] or after > 0.51:
		return
	var u := clampf(after/0.51,0,1)
	var p := origin.lerp(Vector2(640,354),u)+Vector2(0,-143*sin(u*PI))
	if reaction == 2:
		draw_set_transform(p,0,Vector2(0.14+0.86*absf(cos(3.0*PI*u)),1))
		draw_circle(Vector2.ZERO,17,Color("7d431c"),true,-1,true)
		draw_circle(Vector2(0,-2),16,Color("e8b866"),true,-1,true)
		draw_arc(Vector2(0,-2),13,0,TAU,32,Color("975326"),1.3,true)
		coin.visible = absf(cos(3*PI*u))>0.72
		coin.position = p-Vector2(18,19)
	else:
		draw_circle(p,7,Color("941312"),true,-1,true)
		draw_circle(p+Vector2(-2,-3),2,Color("f49e86"))
