extends SceneTree
## Run only with a disposable profile. "hall" records the real 3D camera.
## "prints" takes the Art texture before the stock clips it, via the 2D table.
const ART := preload("res://scripts/ui/card_art_catalog.gd")
const TABLE := "res://scenes/table/table.tscn"
const HALL := [["lost_purse", "jack"], ["grave_bell", "threadbare_theatre"], ["bone_warden"]]
var folder: String
var failed := false
var live := OS.get_environment("MISDEAL_CARDS71") != "0"
var table
var state

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, what: String) -> void:
	if not condition:
		failed = true
		push_error("CARDS72 " + what)

func _save(img: Image, label: String) -> void:
	_check(img.save_webp(folder.path_join(label + ".webp"), false) == OK, label)

func _wait_ready() -> void:
	for tick in 90:
		await process_frame
		if tick >= 4 and table.can_open_table_modal():
			return
	_check(false, "deal timeout")

func _groups() -> Array:
	var ids: Array = state.ACT1_CARD_IDS.duplicate()
	ids.sort()
	_check(ids.size() == 46 and not ids.has("cursed_kennels"), "pool changed")
	var result := []
	for i in range(0, ids.size(), 2):
		result.append(ids.slice(i, i + 2))
	result.append(["cursed_kennels"]) # QA only. Never insert into the draw pool.
	result.append([state.BOSS_CARD_ID])
	return result

func _deal(ids: Array) -> void:
	state.cards_resolved = state.ACT_CARD_TARGET if ids.has(state.BOSS_CARD_ID) else 0
	# Start after the XIII seal reveal. Otherwise the mandatory Fate overlay owns focus.
	state.mark_fate_milestone_shown(state.cards_resolved)
	state.current_offer_ids.assign([] if state.is_boss_due() else ids)
	if table == null:
		return
	table._refresh_table(false)

func _read(slot: Button, id: String) -> void:
	slot.emit_signal("inspect_requested")
	await create_timer(.36).timeout
	_check(table.has_table_modal() and state.active_card_id == "", id + " reader")
	if table.card_lore_inspect != null:
		_check(table.card_lore_inspect.lore_art.texture == slot.get_node("Art").texture, id + " shared image")
		_save(root.get_texture().get_image(), "read_" + id)
		table.close_table_modal()
		await create_timer(.36).timeout
		_check(table.can_open_table_modal(), id + " reader close")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 3 or not args[0].is_absolute_path() or not args[1] in ["hall", "prints", "test"]:
		quit(2)
		return
	folder = args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var hall := args[1] == "hall"
	var count := maxi(12, int(args[2]))
	state = root.get_node("RunState")
	state.reset_run()
	_check(state.choose_protagonist("ranger"), "role")
	seed(7203)
	var groups := HALL.duplicate() if hall else _groups()
	if args.size() > 3:
		groups = []
		for row in args.slice(3):
			groups.append(Array(row.split(",")))
	_deal(groups.front())
	table = load(TABLE).instantiate()
	root.add_child(table)
	current_scene = table
	if hall:
		var scenery = load("res://scripts/table/table_scenery.gd").new()
		table.add_child(scenery)
		scenery.player_view = true
		scenery._mount(table)
		_check(table.has_node("DealerHall/FateCircle"), "hall")
	var seen := {}
	for g in groups.size():
		var ids: Array = groups[g]
		if g:
			_deal(ids)
		await _wait_ready()
		var slots: Array = table.offer_buttons
		_check(slots[1].visible == (ids.size() > 1), "one/two slots")
		_check(table.find_children("LivingPrint_*", "SubViewport", true, false).size() == (ids.size() if live else 0), "surface count " + str(ids))
		var start := {}
		for j in ids.size():
			var id: String = ids[j]
			_check(not seen.has(id), "duplicate " + id)
			seen[id] = true
			var art: TextureRect = slots[j].get_node("Art")
			_check(slots[j].get_meta("card_id") == id and slots[j].visible, id + " slot")
			_check((art.texture is ViewportTexture) == live, id + " binding")
			_check(art.texture.get_size() == Vector2(448,274), id + " size")
			for key in ["Title", "Description", "Hint"]:
				var label: Label = slots[j].get_node(key)
				_check(not label.visible or label.get_visible_line_count() == label.get_line_count(), id + " clipped " + key)
			if not hall:
				_save(ART.get_run_card_texture(id).get_image(), id + "_stock")
		for i in count:
			if i == 1:
				if slots[0].has_focus():
					slots[0].release_focus()
				slots[0].grab_focus()
			if i == int(count * .52) and ids.size() == 2:
				slots[1].grab_focus()
			await RenderingServer.frame_post_draw
			if i == int(count * .44) or i == int(count * .92):
				var j := 0 if i < count * .5 or ids.size() == 1 else 1
				_check(slots[j].get_node("TableCardLift").elevation > .35, str(ids[j]) + " lift")
			if hall:
				_save(root.get_texture().get_image(), "deal_%d_%03d" % [g, i])
			elif i == int(count * .44) or i == int(count * .92):
				_save(root.get_texture().get_image(), "face_%s_%d" % [ids[0], i])
			if args[1] != "prints" and i != 0 and i != count - 1:
				continue
			for j in ids.size():
				var id: String = ids[j]
				var img: Image = slots[j].get_node("Art").texture.get_image()
				if i == 0:
					start[id] = img.get_data()
				if i == count - 1:
					_check((start[id] != img.get_data()) == live, id + " movement")
				if not hall:
					_save(img, "%s_%03d" % [id, i])
		if not hall:
			for j in ids.size():
				if ids[j] in ["lost_purse", "jack", "moon_seal", "grave_bell", "bone_warden"]:
					await _read(slots[j], ids[j])
		_check(state.active_card_id == "" and state.current_offer_ids == ids, str(ids) + " unchanged")
		# A reader may restore focus to a different slot than the last shot.
		for button: Button in slots:
			if button.has_focus():
				button.release_focus()
		print("PRINTS ", g, " ", ids, " ", seen.size())
	if args.size() == 3 and not hall:
		_check(seen.size() == state.CARD_PATHS.size(), "catalog count")
		for id in state.CARD_PATHS:
			_check(seen.has(id), "missing " + id)
	unload_current_scene()
	await process_frame
	await process_frame
	print("CARDS72_RESULT ", "FAIL" if failed else "PASS", " live=", live, " cards=", seen.size(), " mode=", args[1], " frames=", count)
	quit(1 if failed else 0)
