extends SceneTree
## Compare existing cards on the two real tables. No runtime entry points.
## Use a disposable XDG profile and an absolute output path. See docs/qa/CARDS_93.md.
const STUDY := preload("res://scripts/dev/cards93_study.gd")
const LAYOUTS := preload("res://scripts/dev/cards93_layouts.gd")
const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
const TABLE := "res://scenes/table/table.tscn"
const ROAD := "res://scenes/dev/act2_southern_road_deck.tscn"
var folder: String
var failed := false
var frames := 0
var shots := 0
var flat := false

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
		if layer.name == "Art":
			layer.texture = node.texture
	return view

func _proof(cards: Array, v: String, scene: String) -> void:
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
		if v in ["D","E","F"]:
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

func _north(v: String) -> void:
	var state = root.get_node("RunState")
	state.reset_run()
	_check(state.choose_protagonist("ranger"),"role")
	seed(7203)
	var ids := ["bone_patrol","death_wager"]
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
	await _proof(table.offer_buttons,v,"north")
	_check(state.active_card_id=="" and state.current_offer_ids==ids,"offer unchanged")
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
		if scene=="north":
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
				_check(not host.choose_card(route.deal()[1].id),"modal blocks choice")
				host.close_table_modal()
				await create_timer(.38).timeout
				_check(cards[1].has_focus() and not host.has_table_modal(),"return")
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
	frames = int(args[3])
	flat = frames<0
	frames = maxi(0,frames)
	root.disable_3d = true
	if scenes.has("north"):
		for v in args[1]:
			await _north(v)
	if scenes.size()>1 or scenes[0]!="north":
		await _road(args[1],scenes)
	print("CARDS93 ", "FAIL" if failed else "PASS"," shots=",shots)
	quit(1 if failed else 0)
