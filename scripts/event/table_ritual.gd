extends Control
## A visual extension of the live table. The original event scene owns all
## prices, input, recruitment, persistence, the receipt and travel.
const STOCK := preload("res://scripts/ui/tarot_printed_face.gd")
const SKIN := preload("res://scripts/ui/event_choice_skin.gd")
const BACK := preload("res://scripts/ui/tarot_card_stock.gd")
const PROPS := preload("res://scripts/event/ritual_props.gd")
const ACT_ONE := preload("res://scripts/event/act_one_props.gd")
const ORIGINAL := ["whispering_well", "lost_purse", "black_altar", "chained_prisoner", "last_camp"]
const EVENTS := ORIGINAL + ACT_ONE.IDS
const DEAL := preload("res://scripts/event/tarot_deal.gd")
var deal: DEAL
var prop_age := 0.0
var prop: PROPS
var relic_count := 0
var upgrade_count := 0
var opening_gold := 0
var opening_hp := 0.
var previous_upgrade := ""
const CARD_H := 298.0
const TOP := 387.0

var id: String
var age := 0.0
var after := -1.0
var selected := -1
var faces: Array[Control] = []
var cards: Array[Button] = []
var lifts: Array[float] = []
var stage: Node
var reaction := 0
var reverse: Texture2D
var paper: Texture2D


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
	# A live encounter keeps table.tscn as current_scene. Defer archive
	# banners exactly as the standalone decision screen does.
	event.add_to_group("achievement_notice_blocker")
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
	process_priority = 1
	reverse = BACK.back_texture()
	paper = STOCK.unruled_face()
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
	# Clear the cup and both flames while the player reads the price.
	var lift := 38 if id not in ["whispering_well","black_altar"] else (32 if id=="black_altar" else 0)
	if id in ACT_ONE.FINALE:
		# The upper edge of the balance and the lit wicks must clear both lines.
		lift = 63
	_place(title, Rect2(256,204-lift,768,34), 25)
	_place(quote, Rect2(145,238-lift,990,24), 18)
	_place(body, Rect2(123,262-lift,1034,44), 16)
	body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var reader := view.get("_reader_button") as Button
	reader.position = Vector2(1096,230-lift)
	if body.get_line_count() > 2:
		reader.show()
	var stats := surface.get_node("EventStats") as Control
	stats.position.y = 3
	for key in ["GoldLabel","Gold","Artifacts"]:
		var label := surface.get_node_or_null(key) as Label
		if label != null:
			label.position.y = 7
	var footer := surface.get_node("EventContext") as Panel
	footer.position.y = 686
	footer.size.y = 31
	var hint := footer.get_node("Hint") as Label
	hint.position.y = 0
	hint.size.y = 31
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for i in cards.size():
		_print_card(cards[i],i)
		cards[i].pressed.connect(_resolve.bind(i, event, footer))
	var available: bool = RunState.can_recruit_companion("mage" if id in ["whispering_well","black_altar"] else "knight")
	if id in ["ash_rest","rattling_bridge"]:
		available = RunState.can_recruit_companion("ranger")
	prop = ACT_ONE.new() if id in ACT_ONE.IDS else PROPS.new()
	if id=="rattling_bridge" or id in ACT_ONE.FINALE:
		opening_gold = RunState.gold
	elif id=="echo_crypt":
		prop.prior_seal = RunState.get_event_outcome("moon_seal")
		relic_count = RunState.artifact_ids.size()
	elif id in ["faceless_card","blood_ledger","broken_crown","ash_rest"]:
		if id in ["blood_ledger","broken_crown","ash_rest"]:
			opening_gold = RunState.gold
		if id=="blood_ledger":
			opening_hp = RunState.party_hp_bonus
			previous_upgrade = RunState.get_last_hero_upgrade_id()
		relic_count = RunState.artifact_ids.size()
		upgrade_count = RunState.hero_upgrade_ids.size()
	prop.name = "RitualProps"
	stage.add_child(prop)
	prop.install(id, EVENTS.find(id), available, cards[0].get_node("ChoiceArt").texture)
	prop.grip.story = id
	prop.hide()
	deal = DEAL.new()
	deal.name = "KeeperDeal"
	stage.add_child(deal)
	deal.mount(prop.grip,stage.camera,cards,faces,reverse)
	stage.body_study.event_arms.bind_story(id)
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
	var w := 202.0
	b.custom_minimum_size = Vector2(w,CARD_H)
	b.size = b.custom_minimum_size
	for child in b.get_children():
		if child is CanvasItem:
			child.hide()
	var page := TextureRect.new()
	page.name = "TablePrint"
	page.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	page.texture = paper
	page.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.size = b.size
	page.pivot_offset = b.size * 0.5
	b.add_child(page)
	faces.append(page)
	lifts.append(0.0)
	var art := TextureRect.new()
	art.texture = b.get_node("ChoiceArt").texture
	if art.texture==null:
		art.texture = preload("res://scripts/ui/card_art_catalog.gd").get_run_card_texture(id)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.position = Vector2(11,11)
	art.size = Vector2(w-22,97)
	page.add_child(art)
	var arch := art.duplicate() as TextureRect
	arch.name = "Arch"
	arch.texture = STOCK.aperture()
	arch.stretch_mode = TextureRect.STRETCH_SCALE
	page.add_child(arch)
	var rank := _type(page,"Rank",["I","II","III","IV"][index],12,23,17,SKIN.EVENT_TITLE,Color("ffe2a1"))
	rank.add_theme_color_override("font_outline_color",Color("22100b"))
	rank.add_theme_constant_override("outline_size",6)
	var rule := arch.duplicate() as TextureRect
	rule.name = "Rule"
	rule.texture = STOCK.offer_rule()
	rule.position = Vector2(26,257)
	rule.size = Vector2(w-52,9)
	page.add_child(rule)
	var action := str(b.get_meta("event_action",""))
	var cost := str(b.get_node("Copy/Cost").text)
	var outcome := str(b.get_node("Copy/Outcome").text)
	var restriction := str(b.get_meta("event_restriction",""))
	var reward := str(b.get_meta("event_reward",""))
	if not reward.is_empty():
		outcome = reward + ("\n" + outcome if not outcome.is_empty() else "")
	var heading := _type(page,"Action",action,109,38,17,SKIN.EVENT_TITLE,Color("2a160c"))
	var price_y := 147 if heading.get_line_count() > 1 else 141
	var price_h := 36 if cost.contains("\n") else 23
	if id=="blood_ledger" and b.has_meta("event_hp_projection"):
		price_h = 58
	_type(page,"Price",cost,price_y,price_h,17,SKIN.EVENT_TITLE,Color("762217"))
	var seal_y := 250 if b.disabled else 265
	rule.visible = not b.disabled
	var effect_y := price_y + price_h
	var effect := _type(page,"Effect",outcome,effect_y,(seal_y if b.disabled else 256)-effect_y,16,SKIN.EVENT_STORY,Color("2e180c"))
	# Some party upgrades include a long rule. Reclaim illustration height
	# before allowing a consequence to cross the selection mark.
	var overflow := effect.get_line_count()*effect.get_line_height()-int(effect.size.y)
	if overflow>0:
		var reclaim := mini(overflow+4,52)
		for plate in [art,arch]:
			plate.size.y -= reclaim
		heading.position.y -= reclaim
		page.get_node("Price").position.y -= reclaim
		effect.position.y -= reclaim
		effect.size.y += reclaim
	var end := _type(page,"Seal",restriction if b.disabled else "ВЫБРАТЬ",seal_y,36 if b.disabled else 21,14,SKIN.EVENT_TITLE,Color("672015"))
	# Some upgrade and party previews require a taller field than a short
	# price. Reflow the paper instead of truncating the last condition.
	if id in ACT_ONE.IDS:
		var price := page.get_node("Price") as Label
		var extra := 0.0
		for field: Label in [heading,price,effect,end]:
			var needed := field.get_line_count()*field.get_line_height()
			var grow := maxf(0.0,needed-field.size.y)
			field.position.y += extra
			field.size.y += grow
			extra += grow
		if extra>0.0:
			for field: Label in [heading,price,effect,end]:
				field.position.y -= extra
			for plate: TextureRect in [art,arch]:
				plate.size.y = maxf(2.0,plate.size.y-extra)
			rule.position.y = end.position.y-8.0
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


# Non-persistent decisions use the same resolved presentation fields as
# Travel. Keep the table independent of whether transitions are enabled.
func _confirmed_action(event: Control, index: int) -> String:
	var action := RunState.get_event_outcome(id)
	match id:
		"gravedigger_shop","candle_seller":
			return str(event.get("presentation_choice_role"))
		"curse_forge":
			return str(event.get("presentation_action"))
		"bone_tax":
			if index==1: return "scar" if RunState.has_rescue_scar("knight") else "blood"
			return "gold" if index==0 else "force"
		"debtor_bones":
			if action=="gamble":
				return "gamble_success" if event.get("presentation_roll_success")==true else "gamble_failure"
			if action.is_empty(): return str(event.get("presentation_action"))
	return action


func _resolve(index: int, event: Control, footer: Panel) -> void:
	if selected >= 0 or RunState.has_active_card():
		return
	selected = index
	after = 0.0
	deal.commit(index)
	var kind := str(cards[index].get_meta("event_kind",""))
	reaction = 2 if kind == "МОНЕТА" else (1 if kind == "КРОВЬ" else 3)
	if id == "whispering_well":
		reaction = index + 1
	elif id in ACT_ONE.FINALE:
		var action := _confirmed_action(event,index)
		prop.cabinet.confirm(action,maxi(0,opening_gold-RunState.gold))
		if action in ["leave","passed","refuse","gamble_failure"]: reaction = 3
		elif action in ["blood","force","break","silence"]: reaction = 1
		else: reaction = 2
	elif id=="borrowed_boots":
		prop.footwear.outcome = RunState.get_event_outcome(id)
		reaction = {"repair":2,"hobnails":1,"passed":3}.get(prop.footwear.outcome,3)
	elif id=="banner_seamstress":
		prop.banner.outcome = RunState.get_event_outcome(id)
		reaction = {"bandages":1,"standard":2,"passed":3}.get(prop.banner.outcome,3)
	elif id=="rattling_bridge":
		prop.span.confirm(event.presentation_action,event.presentation_roll_success,RunState.gold-opening_gold)
		reaction = {"recruit":2,"win":2,"abandon":3,"careful":3}.get(prop.span.outcome,1)
	elif id=="jack":
		prop.bond.outcome = RunState.get_event_outcome("jack")
		reaction = {"recruited":2,"passed":3,"token":1}.get(prop.bond.outcome,3)
	elif id=="ash_rest":
		# The protagonist may already be the Ranger. Bind to the pre-choice
		# recruitment gate and the actual resolution, never the Tarot text.
		var learned := ""
		var badge: Texture2D
		if RunState.hero_upgrade_ids.size()>upgrade_count:
			learned = RunState.get_last_hero_upgrade_id()
			badge = preload("res://scripts/ui/card_art_catalog.gd").get_upgrade_texture(learned)
		prop.embers.confirm(index,RunState.gold-opening_gold,learned,badge)
		reaction = [2,1,3][index] if prop.rescue else (3 if index==3 else 2)
	elif id=="broken_crown":
		var token := ""
		var imprint: Texture2D
		if index==2 and RunState.hero_upgrade_ids.size()>upgrade_count:
			token = RunState.get_last_hero_upgrade_id()
			imprint = preload("res://scripts/ui/card_art_catalog.gd").get_upgrade_texture(token)
		prop.crown.confirm(index,RunState.gold-opening_gold,token,imprint)
		reaction = [2,1,2,3][index]
	elif id=="blood_ledger":
		# Bind the receipt to the actual item, including the fallback when the
		# last available relic is gone. Erasure needs the pre-commit ID.
		var mark := ""
		var icon: Texture2D
		var skill := false
		if RunState.artifact_ids.size()>relic_count:
			mark = RunState.artifact_ids.back()
			icon = preload("res://scripts/ui/artifact_art_catalog.gd").get_texture(mark)
		elif RunState.hero_upgrade_ids.size()!=upgrade_count:
			skill = true
			mark = previous_upgrade if index==2 else RunState.get_last_hero_upgrade_id()
			icon = preload("res://scripts/ui/card_art_catalog.gd").get_upgrade_texture(mark)
		prop.ledger.confirm(index,RunState.gold-opening_gold,opening_hp-RunState.party_hp_bonus,mark,icon,skill)
		reaction = [2,1,2,3][index]
	elif id=="faceless_card":
		# The event has committed this exact outcome. Do not draw another
		# reward, infer it from localized text, or reveal a card on hover.
		var result := str(event.travel_context.get("visual_action",""))
		var item := ""
		var image: Texture2D
		if result.ends_with("_relic") and RunState.artifact_ids.size()>relic_count:
			item = RunState.artifact_ids.back()
			image = preload("res://scripts/ui/artifact_art_catalog.gd").get_texture(item)
		elif RunState.hero_upgrade_ids.size()>upgrade_count:
			item = RunState.get_last_hero_upgrade_id()
			image = preload("res://scripts/ui/card_art_catalog.gd").get_upgrade_texture(item)
		prop.faceless.confirm(result,item,image)
		reaction = 3 if result=="leave" else (1 if result.begins_with("bribe") else 2)
	elif id=="echo_crypt":
		# Read the actual committed prize. Never roll or preview an artifact here.
		var prize := ""
		var art: Texture2D
		if index==0 and RunState.artifact_ids.size()>relic_count:
			prize = RunState.artifact_ids.back()
			art = preload("res://scripts/ui/artifact_art_catalog.gd").get_texture(prize)
		prop.crypt.confirm(index,prize,art)
		reaction = [1 if prop.crypt.scar else 2,1,2,3][index]
	elif id=="moon_seal":
		reaction = [2,1,1,3][index]
	elif id=="lost_purse":
		reaction = [2,1,1,3][index]
	elif id=="last_camp":
		reaction = [1,2,3][index] if prop.rescue else (3 if index==3 else 2)
	elif id=="chained_prisoner":
		reaction = [2,1,3][index] if prop.rescue else [2,1,1,3][index]
	elif id=="black_altar":
		reaction = index+1 if prop.rescue else (3 if index==3 else 1)
	elif kind not in ["ОТКАЗ","МОНЕТА","КРОВЬ"]:
		reaction = 2
	stage.body_study.react_to(["","smirk","respect","disappointment"][reaction])
	# Leave room for the achievement toast when it arrives.
	var voice := footer.get_parent().get_node("WizardLine") as Label
	var description := footer.get_parent().get_node("Description") as Label
	description.create_tween().tween_property(description,"modulate:a",0.0,0.21)
	if id!="whispering_well":
		var heading := footer.get_parent().get_node("Title") as Label
		heading.create_tween().tween_property(heading,"modulate:a",0.0,0.19)
	voice.create_tween().tween_property(voice,"modulate:a",0.0,0.22)
	footer.position.y = 632
	footer.size.y = 78
	event.result_label.position = Vector2(123,638)
	event.result_label.size = Vector2(789,66)
	event.continue_button.position = Vector2(923,649)
	for i in cards.size():
		faces[i].get_node("Seal").text = "ВЫБРАНО" if index == i else ""


func _pose(i: int, delta: float) -> void:
	var face := faces[i] as TextureRect
	var card := cards[i]
	var dist := float(i)-(cards.size()-1)*0.5
	var focus := not card.disabled and (card.is_hovered() or card.has_focus())
	var down := smoothstep(0.0,0.30,after)
	lifts[i] = lerpf(lifts[i],1.0 if focus else 0.0,1.0-exp(-16.0*delta))
	var lift := lifts[i]
	var keep := smoothstep(2.46,2.95,after) if selected==i else 0.0
	var offset := 640.0-card.get_global_rect().get_center().x
	face.position = Vector2(offset*keep,-lift*9.0-down*31.0)
	face.scale = Vector2.ONE*(1.0+0.025*lift-0.174*down)
	face.rotation = 0.013*dist*(1.0-keep)
	var light := (0.67 if i != selected else 1.10) if selected >= 0 else (0.84 if card.disabled else 1.0+lift*0.12)
	face.modulate = Color(light,light,light,1.0)


func _input(event: InputEvent) -> void:
	if deal!=null and deal.opening and event.is_pressed():
		for action in ["ui_left","ui_right","ui_focus_next","ui_focus_prev"]:
			if event.is_action(action):
				deal.reveal()
				break


func _process(delta: float) -> void:
	age += delta
	if after >= 0:
		after += delta
	for i in faces.size():
		_pose(i,delta)
	# Input and receipts never wait for the presentation. Fast keyboard
	# choices can finish the deal early, leaving the full reaction intact.
	if not deal.opening or age>=DEAL.DEAL_END-0.12:
		prop.show()
		prop_age += delta
		if after>=0.0:
			prop_age = maxf(prop_age,minf(ACT_ONE.SETTLE if prop is ACT_ONE else PROPS.READY[prop.story],after*4.6))
		prop.grip.prepare(prop_age,after,selected)
		prop.advance(prop_age,after,selected,reaction,delta)
	deal.advance(age,after)
	# The prop and the returning cards can both write the same wrist.
	# Only the final pose owns elbow placement.
	var actor = stage.body_study
	var efforts := Vector2.ZERO
	var action := ""
	if actor.event_arms.linked:
		efforts = deal.shoulder_effort(age,after)
		if id in ["candle_seller","debtor_bones"]: action = prop.cabinet.outcome
	actor.event_arms.solve(actor.rig,actor.elbows,actor.wrists,actor.head,id,prop_age,after,
		prop.grip.carry_load,delta,efforts,action)
	if actor.event_arms.clothed: actor.finish_event_cloth()
	if id in ACT_ONE.FINALE and prop.visible:
		prop.cabinet.trace()
	if id=="borrowed_boots" and prop.visible:
		prop.footwear.trace()
	if id=="banner_seamstress" and prop.visible:
		prop.banner.trace()
	if id=="whispering_well" and prop.visible:
		# Sample the final hand pose after both the prop and card solvers.
		prop.ground.trace(prop.grip,prop.scenery,prop_age,prop.after)
	queue_redraw()


func _exit_tree() -> void:
	if is_instance_valid(stage) and is_instance_valid(stage.body_study):
		var actor = stage.body_study
		actor.event_arms.bind_story("")
		if is_instance_valid(actor.rig):
			actor.event_arms.restore(actor.rig)


func _draw() -> void:
	# Feather the type over the cloak without obscuring the dealer's face.
	var shade := 1.0 - 0.87*smoothstep(0.0,0.25,after)
	var top := 154 if id!="whispering_well" else 172
	var depth := 116 if id!="whispering_well" else 155
	for j in 28:
		draw_rect(Rect2(119+j*6,top+j*1.35,1042-j*12,depth-j*2.7), Color(0.04,0.02,0.018,0.040*shade))
