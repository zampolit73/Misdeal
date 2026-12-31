extends SceneTree
## Separate profile only. Make matched offers on the real Southern Road deck.
const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
const SCENE := "res://scenes/dev/act2_southern_road_deck.tscn"
const CAMERA := [[6, 8], [27, 30], [39, 35], [46]]
var host
var folder: String
var failed := false
var live := OS.get_environment("MISDEAL_CARDS80") != "0"
var seen := {}

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error("CARDS80 " + message)

func _save(img: Image, name: String) -> void:
	_check(img.save_webp(folder.path_join(name + ".webp"), false) == OK, name)

func _offer(indices: Array) -> void:
	var road = host.route
	var count := 12 if indices[0] == 46 else 4 * int((indices[0] - 1) / 15) + 2
	road.setup(8051)
	for k in count:
		var pair: Array = road.deal()
		_check(road.choose(pair[0].id), "history")
		road._complete("fixture")
	if count < 12:
		for index in indices:
			road.offered.append(RUN.CATALOG.data[index-1])
	host._show_offers()
	for i in 80:
		await process_frame
		if not host.screen.get_node("Offer_" + road.offered[0].id).disabled:
			break
	await process_frame

func _read(button: Button, data: Dictionary) -> void:
	_check(host._inspect_card(button, data, "БОЙ" if data.has("fight") else "СОБЫТИЕ"), data.id + " inspect")
	await create_timer(.32).timeout
	var panel := host.screen.get_node("JourneyCardReader") as Control
	_check(panel.get("lore_art").texture == button.get_node("Art").texture, "shared illustration")
	_check(not host.choose_card(data.id), "reader prevents choice")
	_save(root.get_texture().get_image(), "read_" + data.id)
	host.close_table_modal()
	await create_timer(.36).timeout
	_check(not host.has_table_modal() and button.has_focus(), "reader return")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 3 or not args[0].is_absolute_path() or not args[1] in ["prints", "test", "camera"]:
		quit(2)
		return
	folder = args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var camera := args[1] == "camera"
	var prints := args[1] == "prints"
	var count := maxi(16, int(args[2]))
	var groups := []
	if args.size() > 3:
		for group in args.slice(3):
			var row := []
			for item in group.split(","):
				row.append(int(item))
			groups.append(row)
	elif camera:
		groups = CAMERA.duplicate()
	else:
		for i in range(1, 45, 2):
			groups.append([i, i+1])
		groups.append([45])
		groups.append([46])
	seed(88031)
	host = load(SCENE).instantiate()
	root.add_child(host)
	current_scene = host
	_check(host.start_review(1, 8051), "F6 deck")
	if camera:
		host.road_view = host.ROAD_VIEW.new()
		host.add_child(host.road_view)
		host.road_view.enabled = true
	for g in groups.size():
		await _offer(groups[g])
		var cards: Array = host.route.deal()
		_check(cards.size() == groups[g].size(), "offer count")
		if camera:
			_check(host.road_view.stage != null and host.road_view.enabled, "3D")
		var slots: Array[Button] = []
		var sources := []
		for c in cards:
			var slot := host.screen.get_node("Offer_" + c.id) as Button
			slots.append(slot)
			_check(slot.visible and not slot.disabled and not seen.has(c.id), c.id + " owner")
			seen[c.id] = true
			var art := slot.get_node("Art") as TextureRect
			var source: Texture2D = host._offer_art(c)
			sources.append(source)
			_check((art.texture is ViewportTexture) == live, c.id + " binding")
			if live:
				var surface := slot.get_node_or_null("SouthernPrint") as SubViewport
				_check(surface != null and surface.get_node("Ink").texture == source and art.texture == surface.get_texture(), "source " + c.id)
				_check(art.texture.get_meta(&"journey_source") == source, c.id + " history art")
				_check(absf(art.texture.get_size().aspect()-source.get_size().aspect()) < .003, "aspect")
			else:
				_check(art.texture == source, "original")
			for key in ["Description","Title","Hint"]:
				var label := slot.get_node(key) as Label
				_check(not label.visible or label.get_visible_line_count() == label.get_line_count(), c.id + " " + key)
		var start := {}
		for i in count:
			if i == 0:
				slots[0].grab_focus()
			if i == int(count*.5) and slots.size() == 2:
				slots[1].grab_focus()
			await RenderingServer.frame_post_draw
			if i == int(count*.40) or i == int(count*.92):
				var side := 0 if i < count*.5 or slots.size() == 1 else 1
				_check(slots[side].get_node("PhysicalCardLift").elevation > .25, "lift " + cards[side].id)
				if not camera:
					_save(root.get_texture().get_image(), "face_" + cards[side].id)
			if camera:
				_save(root.get_texture().get_image(), "pair_%d_%03d" % [g, i])
			if not prints and i != 0 and i != count-1:
				continue
			for j in slots.size():
				var key: String = cards[j].id
				var img: Image = slots[j].get_node("Art").texture.get_image()
				if i == 0:
					start[key] = img.get_data()
					if prints:
						_save(sources[j].get_image(), key + "_stock")
				if prints:
					_save(img,"%s_%03d" % [key,i])
				if i == count-1:
					_check((start[key] != img.get_data()) == live, key + " movement")
		if not camera:
			for j in slots.size():
				if cards[j].id in ["act2_bread_with_crown","act2_two_uniforms","act2_closing_market","act2_signal_horn","act2_gart_xiii"]:
					await _read(slots[j],cards[j])
		_check(host.route.active.is_empty() and host.route.deal() == cards, "offer unchanged")
		print("ROAD ",g," ",groups[g]," count=",seen.size())
	if args.size() == 3 and not camera:
		_check(seen.size() == 46 and seen.has(RUN.BOSS_ID), "catalog")
	await process_frame
	host.process_mode = Node.PROCESS_MODE_DISABLED
	var voices: Array[AudioStreamPlayer] = []
	voices.assign(host.find_children("*","AudioStreamPlayer",true,false))
	await root.get_node("SoundDirector").release_for_exit(voices)
	unload_current_scene()
	await process_frame
	await process_frame
	print("CARDS80_RESULT ", "FAIL" if failed else "PASS"," live=",live," cards=",seen.size()," mode=",args[1]," frames=",count)
	quit(1 if failed else 0)
