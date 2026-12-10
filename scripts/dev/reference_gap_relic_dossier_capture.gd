extends SceneTree
# Controlled real dossier, all canonical relics, no campaign writes.
var checks := 0
var failures: Array[String] = []
var state: Node
var out := ""
func _initialize() -> void:
	call_deferred("_run")
func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures.append(label)
		push_error("RELIC_DOSSIER_FAIL "+label)
func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		quit(1)
		return
	out = args[0]
	root.size = Vector2i(1280,720)
	state = root.get_node("RunState")
	var save: GDScript = load("res://scripts/core/run_save_service.gd")
	var memory: GDScript = load("res://scripts/memory/memory_profile.gd")
	var archive: GDScript = load("res://scripts/core/wizard_archive.gd")
	save.shared = save.new()
	memory.shared = memory.new()
	archive.shared = archive.new()
	var ids: Array = state.ARTIFACT_PATHS.keys()
	ids.sort()
	_check(ids.size() == 25, "canonical count")
	var seen: Array[String] = []
	var longest := ""
	var longest_id := ""
	for value in ids:
		var id := str(value)
		state.reset_run()
		state.choose_protagonist("knight")
		state.recruit_companion("ranger", "QA")
		state.recruit_companion("mage", "QA")
		_check(state.add_artifact(id), "grant "+id)
		var before: Array = state.artifact_ids.duplicate()
		var scene := (load("res://scenes/table/squad_status.tscn") as PackedScene).instantiate() as Control
		root.add_child(scene)
		var found := false
		for role in ["knight","ranger","mage"]:
			scene.call("_select_role",role,false)
			var items: Array = state.get_artifacts_for_role(role)
			for i in range(3):
				var slot := scene.get_node("Frame/RelicSlot%d" % (i+1)) as Panel
				var label := scene.get_node("Frame/CodexRelicState%d" % (i+1)) as Label
				var picture := slot.get_node("D414ArtifactImage") as TextureRect
				_check(slot.mouse_filter == Control.MOUSE_FILTER_PASS, "hover target "+id)
				if i < items.size():
					var item: ArtifactData = items[i]
					_check(label.text == item.title and slot.tooltip_text == item.title+"\n"+item.description,"name and full tooltip "+id)
					_check(picture.visible and picture.texture == ArtifactArtCatalog.get_reliquary_texture(id),"canonical picture "+id)
					_check(label.clip_text and label.size.x <= 136.0 and label.get_theme_font_size("font_size") >= 11,"caption bounds "+id)
					found = true
					if item.title.length() > longest.length():
						longest = item.title
						longest_id = id
				else:
					_check(not picture.visible and picture.texture == null and label.text == "Пусто" and slot.tooltip_text == "Нет реликвии","empty state "+id)
		_check(found and before == state.artifact_ids,"visible and no inventory mutation "+id)
		if found:
			seen.append(id)
		root.remove_child(scene)
		scene.queue_free()
		await process_frame
	_check(seen.size()==25,"all canonical IDs displayed")
	state.reset_run()
	state.choose_protagonist("knight")
	state.add_artifact("dead_mans_shield")
	state.add_artifact("harvest_ring")
	state.add_artifact("marked_coin")
	var dossier := (load("res://scenes/table/squad_status.tscn") as PackedScene).instantiate() as Control
	root.add_child(dossier)
	for role in ["knight","mage"]:
		dossier.call("_select_role",role,false)
		await process_frame
		await RenderingServer.frame_post_draw
		_check(root.get_texture().get_image().save_png(out.path_join(role+".png"))==OK,"native frame "+role)
	_check(save.shared.path.is_empty() and memory.shared.path.is_empty() and archive.shared.path.is_empty(),"isolated")
	var output := FileAccess.open(out.path_join("observations.json"),FileAccess.WRITE)
	output.store_string(JSON.stringify({"checks":checks,"failures":failures,"ids":seen,"longest_id":longest_id,"longest":longest}))
	output.close()
	print("RELIC_DOSSIER_PASS" if failures.is_empty() else "RELIC_DOSSIER_FAIL")
	quit(0 if failures.is_empty() else 1)
