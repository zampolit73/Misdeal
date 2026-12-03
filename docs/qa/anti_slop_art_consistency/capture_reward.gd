extends SceneTree
var out:String
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	out=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	root.size=Vector2i(1280,720)
	change_scene_to_file("res://scenes/dev/qa_hub.tscn")
	for i in range(600):
		await process_frame
		if current_scene!=null and current_scene.has_method("get_entries") and not current_scene.get_entries().is_empty(): break
	var entries:Array=current_scene.get_entries().duplicate(true)
	var session:=root.get_node("QAHubSession")
	var state:=root.get_node("RunState")
	session.hidden_panel=true
	for prep:String in ["reward_major","reward_loot","reward_elite","reward_wager","reward_empty"]:
		var entry:Dictionary={}
		for r:Dictionary in entries:
			if r.prep==("reward_elite" if prep=="reward_empty" else prep):
				entry=r
				break
		if entry.is_empty():
			push_error("missing "+prep)
			continue
		if not session.launch_entry(entry,{"roles":["knight","ranger","mage"],"gold":200,"seed":713,"upgrades":false}):
			push_error(session.error_message)
			continue
		if prep=="reward_empty":
			state.artifact_ids.assign(state.ARTIFACT_PATHS.keys())
		for i in range(25): await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out.path_join(prep+".png"))
		print("capture ",prep)
	quit()
