extends SceneTree
## Compare existing cards on the two real tables. No runtime entry points.
## Use a disposable XDG profile and an absolute output path. See docs/qa/CARDS_93.md.
const STUDY := preload("res://scripts/dev/cards93_study.gd")
const LAYOUTS := preload("res://scripts/dev/cards93_layouts.gd")
const TAROT := preload("res://scripts/dev/cards94_tarot.gd")
const FRAMES := preload("res://scripts/dev/cards95_frames.gd")
const PRINT := preload("res://scripts/dev/cards96_print.gd")
const BOOK := preload("res://scripts/dev/cards97_book.gd")
const WINDOW := preload("res://scripts/dev/cards98_window.gd")
const NORTH := ["north","healthy","wounded"]
const READER := preload("res://scripts/dev/cards94_reader.gd")
const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
const TABLE := "res://scenes/table/table.tscn"
const ROAD := "res://scenes/dev/act2_southern_road_deck.tscn"
var folder: String
var failed := false
var frames := 0
var shots := 0
var flat := false
var live := false
var reader: READER

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, text: String) -> void:
	if not ok:
		failed = true
		push_error(text)

func _save(img: Image, filename: String) -> void:
	_check(img.save_webp(folder.path_join(filename + ".webp"),false)==OK,filename)
	shots += 1

func _lift(b: Button) -> Node:
	return b.get_node("TableCardLift" if b.has_node("TableCardLift") else "PhysicalCardLift")

func _macro(b: Button) -> SubViewport:
	# Render the actual label and texture layers at twice their authored size.
	# Keep the original animated ViewportTexture. No scaling a screenshot.
	var view := SubViewport.new()
	view.size = Vector2i(390,700)
	view.transparent_bg = true
	view.disable_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
	root.add_child(view)
	var sheet := Control.new()
	view.add_child(sheet)
	sheet.size = b.size
	sheet.position = Vector2(10,9)
	sheet.scale = Vector2(2,2)
	for node in b.get_children():
		if not node is Control or not node.visible or node.name == "CardCastShadow":
			continue
		var layer := node.duplicate(0) as Control
		sheet.add_child(layer)
		layer.position = node.position
		layer.size = node.size
		layer.scale = node.scale
		if layer.name == "PrintedAperture" and b.has_node("WindowLight"):
			b.get_node("WindowLight").proof = layer.get_node("Glass/Reflection")
		if layer.name == "Art":
			layer.texture = node.texture
	return view

func _proof(cards: Array, v: String, scene: String) -> void:
	var reading := v=="G" or v in FRAMES.VARIANTS or v in PRINT.VARIANTS or v in BOOK.VARIANTS or v in WINDOW.VARIANTS
	if reading and not live:
		_mouse(Vector2(640,158))
	for b: Button in cards:
		if b.has_focus():
			b.release_focus()
		_lift(b).reset()
	await process_frame
	var close: Array[SubViewport] = []
	for b: Button in cards:
		var target := b.get_rect()
		_check(b.size.is_equal_approx(Vector2(185,338)), "unexpected extent "+str(b.size))
		var art: Texture2D = b.get_node("Art").texture
		if v in FRAMES.VARIANTS or v in PRINT.VARIANTS or v in BOOK.VARIANTS or v in WINDOW.VARIANTS:
			var grade := FRAMES.level(current_scene,b)
			var hint_text: String = b.get_node("Hint").text
			_check(hint_text.begins_with("РИСК %d/3"%grade) if grade>0 else not hint_text.begins_with("РИСК "),"risk mismatch")
			var grades: Array = {"north":[1,3],"healthy":[1,2],"wounded":[2,3]}.get(scene,[0,0])
			_check(grade==grades[close.size()],"unexpected grade "+str(grade))
			if v in WINDOW.VARIANTS:
				WINDOW.apply(b,v,grade)
				_check(b.get_node("Art").material==null and not b.has_node("Art/Impression"),"raw surface")
				print("GLASS ",WINDOW.LABELS[v]," ",b.get_meta("card_id")," ",b.get_node("Art").get_rect())
			elif v in BOOK.VARIANTS:
				BOOK.apply(b,v,grade)
				var face := b.get_node("DS3CardFrame") as TextureRect
				_check(face.texture==face.get_meta("open_face"),"inspection material")
				_check(b.get_node("PrintedFooterSeal").texture==BOOK.STOCK.footer(v,grade),"wrong marks")
				print("MATERIAL ",BOOK.LABELS[v]," ",b.get_meta("card_id")," ",face.texture.get_size())
			elif v in PRINT.VARIANTS:
				var stock: Texture2D = b.get_node("DS3CardFrame").texture
				var wear: Texture2D = b.get_node("PrintedWear").texture
				PRINT.apply(b,v,grade)
				_check(stock==b.get_node("DS3CardFrame").texture and wear==b.get_node("PrintedWear").texture,"stock or wear changed")
			else:
				FRAMES.apply(b,v,grade)
			_check(b.get_meta("frame_grade")==grade,"grade binding")
			print("RATING ",scene," ",v," ",b.get_meta("card_id")," ",grade," ",hint_text)
		elif v in ["P","G"]:
			TAROT.apply(b,v)
		elif v in ["D","E","F"]:
			LAYOUTS.apply(b,v)
		elif v!="O":
			STUDY.apply(b,v)
		_check(art is ViewportTexture and b.get_node("Art").texture==art,"live art")
		_check(b.get_rect()==target and not b.disabled, "fixed target "+str(b.size))
		for key in ["Title","Type","Description","DS3Roman","Hint","Hint/Stakes","Hint/Payout"]:
			var label := b.get_node_or_null(key) as Label
			if label == null or not label.visible:
				continue
			var pt := label.get_theme_font_size("font_size")
			var font := label.get_theme_font("font")
			_check(label.get_visible_line_count()==label.get_line_count(),key+" clipped "+label.text)
			if label.autowrap_mode == TextServer.AUTOWRAP_OFF and v!="O":
				_check(font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x <= label.size.x+1,key+" wide "+label.text)
			print("PRINT ",v," ",scene," ",key," ",pt," ",label.get_line_count()," ",label.text)
		close.append(_macro(b))
	if reading:
		reader = READER.new()
		current_scene.add_child(reader)
		reader.setup(current_scene,cards)
		var hint := current_scene.find_child("CardInspectHint",true,false) as Label
		if hint and cards.size()==2:
			hint.text = "SHIFT — СРАВНИТЬ     ·     ПКМ — ПОДРОБНЕЕ"
		for b: Button in cards:
			_check(not b.get_node("Description").visible and not b.get_node("Type").visible,"clean face")
			if v in ["4","J","K","o"]:
				var full := b.get_node("Art") as TextureRect
				_check(not full.has_node("Portrait") and full.stretch_mode==TextureRect.STRETCH_KEEP_ASPECT_CENTERED,"whole canvas")
				_check(absf(full.size.aspect()-full.texture.get_size().aspect())<.001,"whole aspect")
				print("FULL ",b.get_meta("card_id")," ",full.texture.get_size()," in ",full.get_rect())
			elif v in ["I","L"]:
				_check(b.get_node("Art/Impression").get_meta("ink_source")==b.get_node("Art").texture,"moving impression")
			else:
				_check(b.get_node("Art/Portrait").texture.atlas==b.get_node("Art").texture,"live portrait")
	root.disable_3d = true
	await RenderingServer.frame_post_draw
	root.disable_3d = flat
	await RenderingServer.frame_post_draw
	var stem := scene+"_"+v+"_"
	for i in close.size():
		_save(close[i].get_texture().get_image(),stem+"card"+str(i))
		if frames==0:
			close[i].queue_free()
	_save(root.get_texture().get_image(),stem+"rest")
	if reading:
		await _preview(cards,stem,close)
		return
	var before: PackedByteArray = cards[0].get_node("Art").texture.get_image().get_data()
	var count := maxi(frames,12)
	for i in count:
		if i==0:
			cards[0].grab_focus()
		if i==int(count*.5) and cards.size()>1:
			cards[1].grab_focus()
		root.disable_3d = flat or (frames==0 and i!=int(count*.4) and i!=count-1)
		await RenderingServer.frame_post_draw
		if frames>0:
			_save(root.get_texture().get_image(),stem+"%03d"%i)
			for j in close.size():
				_save(close[j].get_texture().get_image(),stem+"macro%d_%03d"%[j,i])
		if i==int(count*.4) or i==count-1:
			var side := 0 if i<count*.5 else cards.size()-1
			_check(_lift(cards[side]).get("elevation")>.3,"focus lift")
			_save(root.get_texture().get_image(),stem+"focus"+str(side))
	if frames>0:
		for detail in close:
			detail.queue_free()
	_check(before!=cards[0].get_node("Art").texture.get_image().get_data(),"motion")
	root.disable_3d = true
	print("PROOF ",scene," ",v," ",root.size)

func _mouse(where: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = where
	event.global_position = where
	event.relative = where-root.get_mouse_position()
	root.push_input(event,true)

func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = down
	event.shift_pressed = code==KEY_SHIFT and down
	root.push_input(event,true)

func _preview(cards: Array, stem: String, close: Array[SubViewport]) -> void:
	var art: Texture2D = cards[0].get_node("Art").texture
	var before := art.get_image().get_data()
	var points: Array[Vector2] = []
	for b: Button in cards:
		points.append(b.get_global_rect().get_center())
		for slip in reader.slips:
			_check(not slip.get_global_rect().intersects(b.get_global_rect()),"slip overlap")
	if live:
		print("CARDS94 interactive")
		while not Input.is_key_pressed(KEY_ESCAPE):
			await process_frame
		quit()
		return
	var count := maxi(frames,24)
	var off := Vector2(640,158)
	for i in count:
		if i==int(count*.083):
			_mouse(points[0])
		if i==int(count*.333):
			_mouse(points.back())
		if i==int(count*.584):
			_mouse(off)
			_key(KEY_SHIFT,true)
		if i==int(count*.834):
			_key(KEY_SHIFT,false)
		var phase := ""
		if i==int(count*.29):
			phase = "focus0"
		elif i==int(count*.54):
			phase = "focus1"
		elif i==int(count*.79):
			phase = "compare"
		elif i==count-1:
			phase = "leave"
		root.disable_3d = flat or (frames==0 and phase.is_empty())
		await RenderingServer.frame_post_draw
		if frames>0:
			_save(root.get_texture().get_image(),stem+"%03d"%i)
			for j in close.size():
				_save(close[j].get_texture().get_image(),stem+"macro%d_%03d"%[j,i])
		if phase.is_empty():
			continue
		_save(root.get_texture().get_image(),stem+phase)
		for n in cards.size():
			var expected := phase=="compare" or phase=="focus0" and n==0 or phase=="focus1" and n==cards.size()-1
			var slip := reader.slips[n]
			_check(slip.visible==expected,phase+" visible "+str(n)+" "+str(reader.active))
			if expected and phase!="compare":
				_check(_lift(cards[n]).get("elevation")>.30,phase+" lift")
	if frames>0:
		for detail in close:
			detail.queue_free()
	for b: Button in cards:
		if b.has_node("WindowLight"):
			var light := b.get_node("WindowLight") as WINDOW.Light
			_check(light.brightest>.3 and light.pane.self_modulate.a<.06,"glass on lift and return")
	_check(before!=art.get_image().get_data(),"portrait motion")
	root.disable_3d = true
	for code in [KEY_LEFT,KEY_RIGHT]:
		_key(code,true)
		_key(code,false)
		for tick in 4:
			await process_frame
		var idx := 0 if code==KEY_LEFT else cards.size()-1
		_check(cards[idx].has_focus() and reader.slips[idx].visible,"arrow focus")
	var touch := InputEventScreenTouch.new()
	touch.position = points[0]
	touch.pressed = true
	root.push_input(touch,true)
	touch.pressed = false
	root.push_input(touch,true)
	await process_frame
	_check(cards[0].has_focus() and reader.active==0,"touch preview")
	for down in [true,false]:
		var click := InputEventMouseButton.new()
		click.position = points[0]
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = down
		root.push_input(click,true)
	await process_frame
	_check(cards[0].is_visible_in_tree() and not cards[0].disabled,"click only previews")
	_key(KEY_ENTER,true)
	_key(KEY_ENTER,false)
	await process_frame
	print("PROOF ",stem," pointer / leave / Shift / arrows / touch / click / Enter ",root.size)

func _release_reader() -> void:
	if is_instance_valid(reader):
		reader.get_parent().remove_child(reader)
		reader.queue_free()
		reader = null

func _north(v: String, fixture: String) -> void:
	var state = root.get_node("RunState")
	state.reset_run()
	_check(state.choose_protagonist("ranger"),"role")
	seed(7203)
	var ids := ["bone_patrol","death_wager" if fixture=="north" else "iron_wall"]
	if fixture=="wounded":
		for role in state.party_roles:
			state.record_battle_health(role,state.get_hero_max_hp(role)*.5)
	state.current_offer_ids.assign(ids)
	var table = load(TABLE).instantiate()
	root.add_child(table)
	current_scene = table
	if not flat:
		var scenery = load("res://scripts/table/table_scenery.gd").new()
		table.add_child(scenery)
		scenery.player_view = true
		scenery._mount(table)
	for tick in 90:
		await process_frame
		if tick>=4 and table.can_open_table_modal():
			break
	_check(table.can_open_table_modal(),"table ready")
	await _proof(table.offer_buttons,v,fixture)
	_check(state.active_card_id=="" and state.current_offer_ids==ids,"offer unchanged")
	_release_reader()
	unload_current_scene()
	await process_frame
	await process_frame

func _road(variants: String, scenes: PackedStringArray) -> void:
	seed(88031)
	var host = load(ROAD).instantiate()
	root.add_child(host)
	current_scene = host
	_check(host.start_review(1,8051),"F6")
	if not flat:
		host.road_view = host.ROAD_VIEW.new()
		host.add_child(host.road_view)
		host.road_view.enabled = true
	for scene in scenes:
		if scene in NORTH:
			continue
		for v in variants:
			var route = host.route
			route.setup(8051)
			var turns := 12 if scene=="boss" else 6
			for turn in turns:
				var pair: Array = route.deal()
				_check(route.choose(pair[0].id),"history")
				route._complete("fixture")
			if scene!="boss":
				if scene=="rested":
					# A preceding event resets the chain in this fixture.
					route.history.back().id = "act2_river_healer"
					route.history.back().title = RUN.CATALOG.data[27].title
				for index in [27,30]:
					route.offered.append(RUN.CATALOG.data[index-1])
			host._show_offers()
			var cards: Array = []
			for c in route.deal():
				cards.append(host.screen.get_node("Offer_"+c.id))
			for tick in 80:
				await process_frame
				if not cards.back().disabled:
					break
			await process_frame
			_check(flat or host.road_view.enabled and host.road_view.stage!=null,"road stage")
			if scene!="boss":
				var hp := "25%" if scene=="rested" else "5%"
				_check(cards[1].get_node("Hint").text.ends_with("+"+hp+" HP"),"heal")
			await _proof(cards,v,scene)
			_check(route.active.is_empty() and route.deal().size()==cards.size(),"road unchanged")
			if scene=="south":
				_check(host._inspect_card(cards[1],route.deal()[1],"БОЙ"),"inspect")
				await create_timer(.36).timeout
				if v=="G" or v in FRAMES.VARIANTS or v in PRINT.VARIANTS or v in BOOK.VARIANTS or v in WINDOW.VARIANTS:
					_check(not reader.slips[0].visible and not reader.slips[1].visible,"inspection hides slips")
				_check(not host.choose_card(route.deal()[1].id),"modal blocks choice")
				host.close_table_modal()
				await create_timer(.38).timeout
				_check(cards[1].has_focus() and not host.has_table_modal(),"return")
				if v=="G" or v in FRAMES.VARIANTS or v in PRINT.VARIANTS or v in BOOK.VARIANTS or v in WINDOW.VARIANTS:
					_check(reader.slips[1].visible,"reader return")
			_release_reader()
	host.process_mode = Node.PROCESS_MODE_DISABLED
	var voices: Array[AudioStreamPlayer] = []
	voices.assign(host.find_children("*","AudioStreamPlayer",true,false))
	await root.get_node("SoundDirector").release_for_exit(voices)
	unload_current_scene()
	await process_frame
	await process_frame

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=4 or not args[0].is_absolute_path():
		quit(2)
		return
	folder = args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var scenes := args[2].split(",")
	live = args[3]=="live" and (args[1]=="G" or args[1] in FRAMES.VARIANTS or args[1] in PRINT.VARIANTS or args[1] in BOOK.VARIANTS or args[1] in WINDOW.VARIANTS) and scenes.size()==1
	frames = 0 if live else int(args[3])
	flat = frames<0
	frames = maxi(0,frames)
	root.disable_3d = true
	var road := false
	for fixture in scenes:
		if fixture in NORTH:
			for v in args[1]:
				await _north(v,fixture)
		else:
			road = true
	if road:
		await _road(args[1],scenes)
	print("CARDS93 ", "FAIL" if failed else "PASS"," shots=",shots)
	quit(1 if failed else 0)
