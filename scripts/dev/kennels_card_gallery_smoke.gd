extends SceneTree
## Real isolated F6 route, actual DS3 skin and full reader, no live-deck alias.
const HUB := "res://scenes/dev/qa_hub.tscn"
const GALLERY := "res://scenes/dev/kennels_card_gallery.tscn"
const CARD := preload("res://resources/cards/qa_combat_diversity/kennels_trial.tres")
const ART_SHA := "cc9f9bfa552d409580fff0d8e53403f04b201687e0c46b6f421c43c5bfeff0bf"
var checks := 0
var failures := 0
var output := ""

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("KENNELS_CARD_GALLERY_FAIL: "+message)
		quit(1)
	return ok

func _frame() -> void:
	await process_frame
	if DisplayServer.get_name()=="headless":
		RenderingServer.frame_post_draw.emit()

func _wait(path: String) -> Node:
	var deadline := Time.get_ticks_msec()+30000
	while Time.get_ticks_msec()<deadline:
		await _frame()
		if is_instance_valid(current_scene) and current_scene.scene_file_path==path:
			return current_scene
		if DisplayServer.get_name()=="headless": OS.delay_msec(1)
	_check(false,"scene timeout "+path)
	return null

func _capture(name: String) -> void:
	if output.is_empty() or DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image.get_size()==Vector2i(1280,720) and image.save_png(output.path_join(name+".png"))==OK,"native "+name)

func _mouse_button(at: Vector2, index: MouseButton, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.position = at
	event.global_position = at
	event.button_index = index
	event.pressed = pressed
	root.push_input(event, true)

func _run() -> void:
	if not _check(OS.get_user_data_dir().begins_with("/tmp/misdeal-kennels54-"),"isolated test data"): return
	var args := OS.get_cmdline_user_args()
	if not args.is_empty(): output=args[0]
	var files := ["current_run.json","memory_glass.json","wizard_archive.json"]
	for name in files:
		var file := FileAccess.open("user://"+name,FileAccess.WRITE)
		file.store_string("PLAYER_SENTINEL:"+name)
		file.close()
	var save: Script = load("res://scripts/core/run_save_service.gd")
	var memory: Script = load("res://scripts/memory/memory_profile.gd")
	var archive: Script = load("res://scripts/core/wizard_archive.gd")
	var state := root.get_node("RunState")
	var original_pool: Array = state.ACT1_CARD_IDS.duplicate()
	var original_save: RefCounted = save.instance()
	var original_memory: RefCounted = memory.instance()
	var original_archive: RefCounted = archive.instance()
	if not _check(not state.CARD_PATHS.has(CARD.card_id) and not original_pool.has(CARD.card_id),"QA card absent from live pool and lookup"):return
	change_scene_to_file(HUB)
	var hub := await _wait(HUB)
	if hub==null: return
	for i in range(5): await _frame()
	var session: Node = hub.get("session")
	var entry: Dictionary={}
	for row in hub.get_entries():
		if row.id=="diversity54:kennels_card_art": entry=row;break
	if not _check(not entry.is_empty() and entry.isolated,"actual isolated catalog route"): return
	if not _check(session.launch_entry(entry,{}),"launch gallery"): return
	var gallery := await _wait(GALLERY)
	if gallery==null: return
	for i in range(5): await _frame()
	if not _check(gallery.card_count==1 and gallery.missing_art.is_empty() and gallery.gallery_grid.get_child_count()==1,"one approved native card"): return
	var texture := load(CARD.art_path) as Texture2D
	if not _check(texture != null and texture.get_size()==Vector2(448,274) and FileAccess.get_sha256(CARD.art_path)==ART_SHA,"exact approved runtime asset"):return
	var encounter := load(CARD.target_path) as EncounterData
	if not _check(encounter!=null and encounter.encounter_id==CARD.card_id and encounter.title==CARD.title and encounter.card_text==CARD.card_text,"card and exact isolated encounter copy"):return
	var card := gallery.gallery_grid.get_node("Card_b") as Button
	if not _check(card.has_node("DS3CardFrame") and card.get_node("Art").texture==texture and card.get_node("Hint").text=="B · УТВЕРЖДЕНО","actual DS3 frame, selected art, approval"):return
	if not _check(card.get_node("Title").text==CARD.title and card.get_node("CardTextClip/Description").text==gallery._short_copy(CARD.card_text),"correct title and compact copy"):return
	if not _check(state.ACT1_CARD_IDS==original_pool and not session.armory_campaign_active(),"no alias or deck changes"):return
	await _capture("card")
	card.pressed.emit()
	await _frame()
	if not _check(gallery.detail_overlay.visible and gallery.detail_art.texture==texture and gallery.detail_title.text==CARD.title and gallery.detail_copy.text==CARD.card_text,"full reader on left click"):return
	if not _check(gallery.detail_art.stretch_mode==TextureRect.STRETCH_KEEP_ASPECT_CENTERED,"reader shows complete source composition"):return
	await _capture("reader")
	gallery._close_reader()
	await _frame()
	if not _check(not gallery.detail_overlay.visible,"reader closes"):return
	var at := card.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position=at
	motion.global_position=at
	root.push_input(motion, true)
	await _frame()
	_mouse_button(at, MOUSE_BUTTON_RIGHT, true)
	_mouse_button(at, MOUSE_BUTTON_RIGHT, false)
	await _frame()
	if not _check(gallery.detail_overlay.visible and gallery.detail_art.texture==texture and gallery.detail_copy.text==CARD.card_text,"actual viewport right click opens reader"):return
	gallery._close_reader()
	await _frame()
	session.return_to_hub()
	if await _wait(HUB)==null: return
	for name in files:
		if not _check(FileAccess.get_file_as_string("user://"+name)=="PLAYER_SENTINEL:"+name,"player file unchanged "+name):return
	if not _check(not session.armory_campaign_active() and state.ACT1_CARD_IDS==original_pool and not state.CARD_PATHS.has(CARD.card_id),"ordinary catalog remains unchanged"):return
	session.queue_free()
	await _frame()
	if not _check(save.shared==original_save and memory.shared==original_memory and archive.shared==original_archive,"original services restored"):return
	print("KENNELS_CARD_GALLERY_PASS ",JSON.stringify({"checks":checks,"failures":failures}))
	quit(0)
