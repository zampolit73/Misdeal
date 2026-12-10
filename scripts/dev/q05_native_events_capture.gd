extends SceneTree
## Four representative current native event screens. No choice resolved.
## Uses actual Act I scene and shared Act II campaign controller (isolated).
const ROAD := preload("res://scripts/core/act2_southern_road_run.gd")
var output := ""
var state: Node
var failures: Array[String] = []
var observations: Array[Dictionary] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> bool:
	if not ok:
		failures.append(message)
		push_error("Q05_EVENTS_FAIL: " + message)
	return ok

func _labels(node: Node, result: Array) -> void:
	if node is Label and node.is_visible_in_tree() and not node.text.is_empty():
		var r: Rect2 = node.get_global_rect()
		result.append({"path":str(node.get_path()),"text":node.text,"rect":[r.position.x,r.position.y,r.size.x,r.size.y],"font_size":node.get_theme_font_size("font_size"),"lines":node.get_line_count(),"visible_lines":node.get_visible_line_count()})
	for child in node.get_children():
		_labels(child,result)

func _buttons(row: Control) -> Array:
	var result: Array = []
	for node in row.get_children():
		if node is Button and node.is_visible_in_tree():
			var r: Rect2=node.get_global_rect()
			result.append({"name":str(node.name),"disabled":node.disabled,"focus":node.has_focus(),"rect":[r.position.x,r.position.y,r.size.x,r.size.y]})
	return result

func _capture(profile: String, scene: Control, row: Control, gold: int, id: String) -> void:
	await create_timer(1.0).timeout
	await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	_check(image!=null and image.get_size()==Vector2i(1280,720),profile+" native frame")
	if image!=null:
		_check(image.save_png(output.path_join(profile+".png"))==OK,profile+" capture")
	var labels: Array=[]
	_labels(scene,labels)
	var buttons:=_buttons(row)
	_check(buttons.size()>=2,profile+" real options")
	_check(state.gold==gold and state.cards_resolved==0,profile+" no choice applied")
	observations.append({"profile":profile,"id":id,"gold":gold,"labels":labels,"buttons":buttons})

func _run() -> void:
	var args:=OS.get_cmdline_user_args()
	if not _check(args.size()==1 and DisplayServer.get_name()!="headless","native output required"):
		quit(1)
		return
	output=args[0]
	DirAccess.make_dir_recursive_absolute(output)
	root.size=Vector2i(1280,720)
	state=root.get_node("RunState")
	var save: GDScript=load("res://scripts/core/run_save_service.gd")
	save.shared=save.new()
	load("res://scripts/memory/memory_profile.gd").shared=load("res://scripts/memory/memory_profile.gd").new()
	load("res://scripts/core/wizard_archive.gd").shared=load("res://scripts/core/wizard_archive.gd").new()
	for profile: String in ["boots","well"]:
		state.reset_run()
		_check(state.choose_protagonist("knight"),"Act I protagonist")
		state.gold=0
		var id: String="borrowed_boots" if profile=="boots" else "whispering_well"
		state.active_card_id=id
		var card: RunCardData=state.get_active_card()
		if not _check(card!=null and card.resolution_type=="event","Act I card"):
			quit(1)
			return
		var scene: Control=load(card.target_path).instantiate()
		root.add_child(scene)
		current_scene=scene
		await process_frame
		var row: Control=scene.get_node_or_null("Panel/Choices" if profile=="boots" else "Choices")
		if not _check(row!=null,"real Act I choice row"):
			quit(1)
			return
		await _capture(profile,scene,row,0,id)
		current_scene=null
		scene.free()
		await process_frame
	for profile: String in ["road_opening","road_ledger"]:
		state.reset_run()
		_check(state.choose_protagonist("knight"),"Act II protagonist")
		var gold: int=0 if profile=="road_opening" else 100
		state.gold=gold
		var event: Dictionary={}
		if profile=="road_opening":
			event=ROAD.CATALOG.data[0]
		else:
			for candidate in ROAD.CATALOG.data:
				if candidate.id=="act2_grain_ledger":
					event=candidate
					break
		if not _check(not event.is_empty(),"real road catalog event"):
			quit(1)
			return
		var deck: Control=load("res://scenes/dev/act2_southern_road_deck.tscn").instantiate()
		root.add_child(deck)
		current_scene=deck
		deck.route.setup(4201)
		deck.route.active=event
		deck._show_card()
		await process_frame
		var row: Control=deck.screen.get_node_or_null("EventChoices")
		if not _check(row!=null,"real road choices"):
			quit(1)
			return
		await _capture(profile,deck,row,gold,event.id)
		_check(deck.route.history.is_empty() and deck.route.active.id==event.id,"Act II event uncommitted")
		current_scene=null
		deck.free()
		await process_frame
	_check(save.shared.path.is_empty(),"no player slot")
	var file:=FileAccess.open(output.path_join("observations.json"),FileAccess.WRITE)
	if file==null:
		quit(1)
		return
	file.store_string(JSON.stringify({"observations":observations,"failures":failures,"scope":"representative isolated event screens; no input or outcome applied"},"\t"))
	file.close()
	if failures.is_empty():
		print("Q05_EVENTS_CAPTURE_PASS")
	quit(0 if failures.is_empty() else 1)
