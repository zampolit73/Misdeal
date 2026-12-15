extends SceneTree
func _initialize():
	test.call_deferred()
func test():
	var router=root.get_node("SceneTransition")
	router.change_to("res://scenes/battle/battle.tscn")
	router.change_to("res://scenes/table/table.tscn")
	print("WORKER ",router._scene_worker!=null)
	await process_frame
	quit()
