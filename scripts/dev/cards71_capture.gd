extends SceneTree
## Disposable profile only. Use the same --fixed-fps and output size on both sides.
const TABLE := "res://scenes/table/table.tscn"
const PAIRS := [["lost_purse", "bone_patrol"], ["whispering_well", "lost_purse"]]
var out: String
var failed := false
var live := OS.get_environment("MISDEAL_CARDS71") != "0"


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, why: String) -> void:
	if not ok:
		failed = true
		push_error("CARDS71: " + why)


func _save(img: Image, label: String) -> void:
	_check(img.save_webp(out.path_join(label+".webp"), false, .96) == OK, label)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 3 or not args[0].is_absolute_path() or not args[1] in ["hall","print","test"]:
		quit(2)
		return
	out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var hall := args[1] != "print"
	var state := root.get_node("RunState")
	state.reset_run()
	_check(state.choose_protagonist("knight"), "profile")
	seed(7103)
	state.current_offer_ids.assign(PAIRS[0])
	var table = load(TABLE).instantiate()
	root.add_child(table)
	current_scene = table
	if hall:
		# Standalone SceneTree drivers use the same hall mount as TablePresentation.
		var scenery = load("res://scripts/table/table_scenery.gd").new()
		table.add_child(scenery)
		scenery.player_view = true
		scenery._mount(table)
		_check(table.has_node("DealerHall/FateCircle"), "3D table")
	for pair in PAIRS.size():
		if pair > 0:
			state.current_offer_ids.assign(PAIRS[pair])
			table._refresh_table(false)
		for tick in 100:
			await process_frame
			if tick >= 4 and table.can_open_table_modal():
				break
		_check(table.can_open_table_modal(), "ready")
		var count := maxi(10, int(args[2]))
		var slots: Array = table.offer_buttons
		var first: Button = slots[0]
		var second: Button = slots[1]
		for j in 2:
			var face: TextureRect = slots[j].get_node("Art")
			_check(slots[j].get_meta("card_id") == PAIRS[pair][j], "card identity")
			_check((face.texture is ViewportTexture) == live, "texture class")
			_check(face.texture.get_size() == Vector2(448,274), "illustration dimensions")
			for key in ["Title","Description","Hint"]:
				var label: Label = slots[j].get_node(key)
				_check(not label.visible or label.get_visible_line_count() == label.get_line_count(), "clipped copy " + key)
		var previous: Array = []
		for i in count:
			if i == int(count*.12):
				first.grab_focus()
			if i == int(count*.55):
				second.grab_focus()
			if i == int(count*.94):
				second.release_focus()
			await RenderingServer.frame_post_draw
			if hall:
				_save(root.get_texture().get_image(),"table_%d_%03d" % [pair,i])
			if not hall or i in [0,count-1]:
				for j in 2:
					var id: String = PAIRS[pair][j]
					var art := slots[j].get_node("Art") as TextureRect
					var img := art.texture.get_image()
					_check(img != null and not img.is_empty(), "rendered image")
					if i == 0:
						previous.append(img.get_data())
					if i == count-1:
						_check((previous[j] != img.get_data()) == live, "motion " + id)
					if pair == 0 or j == 0:
						_save(img,"%s_%03d" % [id,i])
			if i == int(count*.44) or i == int(count*.8):
				var slot: Button = first if i < count*.5 else second
				_check(slot.get_node("TableCardLift").elevation > .3, "focus lift")
		_check(state.current_offer_ids == PAIRS[pair] and state.active_card_id == "", "passive display")
		print("CARDS71_PAIR ",pair," ", root.size," ",count)
	var inspect := table.get_node("Cards/BonePatrolCard") as Button
	inspect.emit_signal("inspect_requested")
	_check(state.active_card_id == "", "no choice on inspect")
	await create_timer(.36).timeout
	_check(table.has_table_modal(), "reader")
	_check(table.card_lore_inspect.lore_art.texture == inspect.get_node("Art").texture, "same reader print")
	_save(root.get_texture().get_image(), "reader")
	table.close_table_modal()
	await create_timer(.36).timeout
	_check(state.current_offer_ids == PAIRS[1] and state.active_card_id == "", "inspect did not choose")
	state.current_offer_ids.assign(["grave_bell","bone_crush"])
	table._refresh_table(false)
	await process_frame
	await process_frame
	# Both targets now have their own animation. Never keep a previous print.
	var views: Array[Node] = table.find_children("LivingPrint_*", "SubViewport", true, false)
	_check(views.size() == (2 if live else 0), "replacement views")
	for slot: Button in table.offer_buttons:
		var view: Node = table.get_node_or_null("LivingPrint_" + String(slot.name))
		if live:
			_check(view is SubViewport and view.get("_id") == slot.get_meta("card_id"), "fresh subject")
		_check((slot.get_node("Art").texture is ViewportTexture) == live, "replacement texture")
	# The last redeal queues sound and completion timers. Let the real
	# transition finish before destroying the disposable profile.
	for frame in 90:
		if table.can_open_table_modal():
			break
		await process_frame
	_check(table.can_open_table_modal(), "final deal complete")
	unload_current_scene()
	await process_frame
	await process_frame
	print("CARDS71_RESULT ", "FAIL" if failed else "PASS"," live=",live)
	quit(1 if failed else 0)
