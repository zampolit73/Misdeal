extends SceneTree
## Real F6 route and native DS3 full reader, no simulated card image.
const HUB := "res://scenes/dev/qa_hub.tscn"
const GALLERY := "res://scenes/dev/armory_card_gallery.tscn"
const CARD := preload("res://resources/cards/qa_combat_diversity/armory_trial.tres")
var checks := 0
var failures := 0
var output := ""

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("ARMORY_CARD_GALLERY_FAIL: "+message)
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

func _run() -> void:
	if not _check(OS.get_user_data_dir().begins_with("/tmp/misdeal-armory411-"),"isolated test data"): return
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
	var catalog: Script = load("res://scripts/ui/card_art_catalog.gd")
	var state := root.get_node("RunState")
	var original_art: Texture2D = catalog.get_run_card_texture("bone_swarm")
	var original_pool: Array = state.ACT1_CARD_IDS.duplicate()
	var original_save: RefCounted = save.instance()
	var original_memory: RefCounted = memory.instance()
	var original_archive: RefCounted = archive.instance()
	change_scene_to_file(HUB)
	var hub := await _wait(HUB)
	if hub==null: return
	for i in range(5): await _frame()
	var session: Node = hub.get("session")
	var entry: Dictionary={}
	for row in hub.get_entries():
		if row.id=="diversity411:armory_card_art": entry=row;break
	if not _check(not entry.is_empty() and entry.isolated,"actual isolated catalog route"): return
	if not _check(session.launch_entry(entry,{}),"launch gallery"): return
	var gallery := await _wait(GALLERY)
	if gallery==null: return
	for i in range(5): await _frame()
	if not _check(gallery.card_count==4 and gallery.missing_art.is_empty() and gallery.gallery_grid.get_child_count()==4,"four native cards, no art gaps"): return
	if not _check(not session.armory_campaign_active() and state.get_card("bone_swarm").title=="КОСТЯНОЙ РОЙ" and catalog.get_run_card_texture("bone_swarm")==original_art and state.ACT1_CARD_IDS==original_pool,"no campaign alias or pool changes"): return
	await _capture("comparison")
	if not _check(CARD.art_path==gallery.ART_DIR+"a.webp" and gallery.gallery_grid.get_node("Card_a/Hint").text=="A · УТВЕРЖДЕНО","owner-selected A marked and bound in trial resource"):return
	var textures: Array[Texture2D]=[]
	for key in ["a","b","c","control"]:
		var card := gallery.gallery_grid.get_node("Card_"+key) as Button
		var art := card.get_node("Art") as TextureRect
		var expected := load(gallery.CONTROL_ART if key=="control" else gallery.ART_DIR+key+".webp") as Texture2D
		if not _check(card.has_node("DS3CardFrame") and art.texture==expected and not textures.has(art.texture),"real DS3 skin and distinct art "+key): return
		textures.append(art.texture)
		if not _check(card.get_node("Title").text==CARD.title and card.get_node("CardTextClip/Description").text==CARD.card_text,"unmodified title and actual compact copy "+key):return
		card.pressed.emit()
		await _frame()
		if not _check(gallery.detail_overlay.visible and gallery.detail_art.texture==expected and gallery.detail_title.text==CARD.title and gallery.detail_copy.text==CARD.card_text,"full native reader "+key):return
		await _capture("reader_"+key)
		gallery._close_reader()
		await _frame()
		if not _check(not gallery.detail_overlay.visible,"reader closes "+key):return
	session.return_to_hub()
	if await _wait(HUB)==null: return
	for name in files:
		if not _check(FileAccess.get_file_as_string("user://"+name)=="PLAYER_SENTINEL:"+name,"player file unchanged "+name):return
	if not _check(not session.armory_campaign_active() and state.ACT1_CARD_IDS==original_pool,"return restores ordinary catalog"):return
	# F6 shutdown restores the initial shared-service identity.
	session.queue_free()
	await _frame()
	if not _check(save.shared==original_save and memory.shared==original_memory and archive.shared==original_archive,"original services restored"):return
	print("ARMORY_CARD_GALLERY_PASS ",JSON.stringify({"checks":checks,"failures":failures}))
	quit(0)
