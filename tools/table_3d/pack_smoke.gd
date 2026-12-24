extends SceneTree
# Run from an empty temporary Godot project. No release preset or player data.
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var pack := PCKPacker.new()
	if pack.pck_start(args[1]) != OK:
		quit(1)
		return
	for file: String in ["tools/table_3d/body.glb", "scripts/qa/dealer_body.gd",
			"scripts/qa/keeper_cast.tres", "scripts/qa/keeper_xiii.tres", "scripts/qa/dealer_hands.gd", "scripts/qa/dealer_drape.gd", "scripts/qa/dealer_fabric.gd", "assets/pixel/table/d416_clean_center/table_clean.webp",
			"tools/table_3d/run_smoke.gd"]:
		if pack.add_file("res://"+file,args[0].path_join(file)) != OK:
			quit(2)
			return
	if pack.add_file("res://project.godot",ProjectSettings.globalize_path("res://project.godot")) != OK:
		quit(3)
		return
	quit(0 if pack.flush() == OK else 4)
