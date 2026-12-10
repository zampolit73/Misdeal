extends SceneTree
## Native first-deal table and linked interface audit. No authored asset edits,
## forced card choices, save writes, or synthetic input to gameplay actions.
var output := ""
var state: Node
var observations: Array[Dictionary] = []
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> bool:
	if not ok:
		failures.append(message)
		push_error("Q05_TABLE_FAIL: " + message)
	return ok

func _bounds(control: Control) -> Array:
	var r := control.get_global_rect()
	return [r.position.x,r.position.y,r.size.x,r.size.y]

func _visible_labels(node: Node, items: Array) -> void:
	if node is Label and node.is_visible_in_tree() and not node.text.is_empty():
		items.append({"path":str(node.get_path()),"text":node.text,"rect":_bounds(node),"font_size":node.get_theme_font_size("font_size"),"lines":node.get_line_count(),"visible_lines":node.get_visible_line_count()})
	for child in node.get_children():
		_visible_labels(child, items)

func _capture(name: String, table: Control) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image != null and image.get_size() == Vector2i(1280,720), name + " native framebuffer")
	if image != null:
		_check(image.save_png(output.path_join(name + ".png")) == OK, name + " native screenshot")
	var labels: Array = []
	_visible_labels(table, labels)
	var focus := root.gui_get_focus_owner()
	observations.append({"screen":name,"labels":labels,"offer_ids":Array(state.current_offer_ids),"role":state.protagonist_role,"cards_resolved":state.cards_resolved,"modal":table.has_table_modal(),"focus":str(focus.get_path()) if is_instance_valid(focus) else ""})

func _settle(seconds: float = 0.9) -> void:
	await create_timer(seconds).timeout
	await process_frame

func _close_modal(table: Control, ids: Array) -> void:
	_check(table.close_table_modal(), "close real modal")
	await _settle(0.45)
	_check(not table.has_table_modal(), "modal closed")
	_check(table.cards_root.visible, "deal restored")
	_check(Array(state.current_offer_ids) == ids and state.cards_resolved == 0, "inspection never resolves card")
	_check(table.can_open_table_modal(), "controls restored")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not _check(args.size() == 1 and DisplayServer.get_name() != "headless", "native output required"):
		quit(1)
		return
	output = args[0]
	DirAccess.make_dir_recursive_absolute(output)
	root.size = Vector2i(1280,720)
	state = root.get_node("RunState")
	var save: GDScript = load("res://scripts/core/run_save_service.gd")
	save.shared = save.new()
	load("res://scripts/memory/memory_profile.gd").shared = load("res://scripts/memory/memory_profile.gd").new()
	load("res://scripts/core/wizard_archive.gd").shared = load("res://scripts/core/wizard_archive.gd").new()
	seed(731210)
	state.reset_run()
	if not _check(state.choose_protagonist("ranger"), "select real Ranger"):
		quit(1)
		return
	var table: Control = load("res://scenes/table/table.tscn").instantiate()
	root.add_child(table)
	current_scene = table
	await _settle(1.1)
	var ids := Array(state.current_offer_ids)
	if not _check(ids.size() == 2 and table.can_open_table_modal(), "natural two-card opening deal ready"):
		quit(1)
		return
	for button: Button in table.offer_buttons:
		_check(button.visible and not button.disabled and button.has_node("DS3CardFrame"), "actual approved card ready")
	await _capture("table", table)
	table.fate_spread_button.pressed.emit()
	await _settle()
	_check(is_instance_valid(table.fate_spread_overlay) and not table.cards_root.visible, "real Fate Spread owns view")
	await _capture("fate", table)
	await _close_modal(table, ids)
	table.squad_button.pressed.emit()
	await _settle()
	_check(is_instance_valid(table.squad_status) and not table.cards_root.visible, "real squad inspection owns view")
	await _capture("squad", table)
	_check(table.squad_status.has_node("Frame/CodexBook"), "approved Codex artwork active")
	for host_path in ["Frame", "Frame/PortraitFrame", "Frame/BuildPanel", "Frame/RelicsPanel", "Frame/CommonPanel"]:
		var chrome: Control = table.squad_status.get_node_or_null(host_path + "/_MisdealChrome")
		_check(chrome != null and not chrome.is_visible_in_tree(), "no duplicate chrome " + host_path)
	await _close_modal(table, ids)
	table.offer_buttons[0].emit_signal("inspect_requested")
	await _settle()
	_check(is_instance_valid(table.card_lore_inspect), "real card reader")
	await _capture("card_reader", table)
	await _close_modal(table, ids)
	_check(save.shared.path.is_empty(), "player slot never used")
	var report := FileAccess.open(output.path_join("observations.json"), FileAccess.WRITE)
	if report == null:
		quit(1)
		return
	report.store_string(JSON.stringify({"observations":observations,"failures":failures,"scope":"real opening deal, three read-only overlays; signal entrypoints, not physical mouse/keyboard"}, "\t"))
	report.close()
	if failures.is_empty():
		print("Q05_TABLE_CAPTURE_PASS")
	quit(0 if failures.is_empty() else 1)
