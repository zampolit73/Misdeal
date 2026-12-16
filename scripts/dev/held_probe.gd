extends SceneTree

var state: Node
var save: RefCounted
var old := false
var dest := ""

func _initialize() -> void:
	check.call_deferred()

func capture(tag: String) -> void:
	var table := current_scene
	for i in 16: await process_frame
	print("TABLE ",tag," ",state.current_offer_ids," ",state.wizard_memory_pending_event," ",table.default_wizard_line)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var pic := root.get_texture().get_image()
		assert(pic.save_png(dest+"-"+tag+".png")==OK)

func check() -> void:
	var SAVE:Script=load("res://scripts/core/run_save_service.gd")
	var args := OS.get_cmdline_user_args()
	old=args[0]=="old"
	dest=args[1]
	state=root.get_node("RunState")
	save=SAVE.instance()
	save.path="user://held_probe.json"
	var source: Dictionary=save.read_slot(state,args[2])
	assert(not source.is_empty())
	if args[3]=="reload":
		source=save.read_slot(state)
	assert(save.continue_scene(state,source)==SAVE.TABLE)
	assert(state.cards_resolved==9 and state.get_event_outcome("whispering_well")=="rescue_blood")
	assert(state.has_pending_wizard_meddling()==(args[3]!="reload"))
	change_scene_to_file(SAVE.TABLE)
	for i in 125:await process_frame
	assert(current_scene.can_open_table_modal())
	assert(state.current_offer_ids==["black_altar","firing_square"])
	assert(state.get_wizard_memory_count("held_card_return")==1)
	if args[3]=="reload":
		assert(current_scene.default_wizard_line.contains("Я придержал")==old)
		await capture("reload")
	else:
		assert(current_scene.default_wizard_line.contains("подменил")!=old)
		assert((state.wizard_memory_pending_event=="held_card_return")==old)
		await capture("return")
		var disk:Dictionary=save.read_slot(state)
		assert(disk.state.current_offer_ids==state.current_offer_ids and disk.state.wizard_memory_pending_event==state.wizard_memory_pending_event)
		assert(not disk.state.wizard_meddling_pending)
	print("HELD_ALTAR_PASS ",args)
	await current_scene.get_node("TableAudio").release_for_exit()
	await root.get_node("SoundDirector").release_for_exit()
	for i in 40: await process_frame
	quit()
