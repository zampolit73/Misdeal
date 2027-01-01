extends SceneTree
# Temporary project with only the embroidery mask imported. No release preset or player data.
const MASK := "res://assets/table_3d/keeper_goldwork.svg.import"

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var pack := PCKPacker.new()
	if pack.pck_start(args[1]) != OK:
		quit(1)
		return
	for file: String in [
		"tools/table_3d/body.glb", "tools/table_3d/run_smoke.gd",
		"scripts/event/ritual_anatomy.gd",
		"scripts/qa/dealer_body.gd", "scripts/qa/dealer_hands.gd",
		"scripts/qa/dealer_drape.gd", "scripts/qa/dealer_fabric.gd",
		"scripts/qa/keeper_armhole.gd", "scripts/qa/keeper_mantle.gd",
		"scripts/qa/keeper_pelerine.gd", "scripts/qa/keeper_pelerine.gdshader",
		"scripts/qa/keeper_garment.gdshaderinc",
		"scripts/qa/keeper_cast.tres", "scripts/qa/keeper_xiii.tres",
		"scripts/qa/keeper_face.gd", "scripts/qa/keeper_face.tres",
		"scripts/qa/keeper_groom.gd", "scripts/qa/keeper_tailor.gd",
		"scripts/qa/keeper_acting.gd", "assets/pixel/table/d416_clean_center/table_clean.webp",
	]:
		if pack.add_file("res://"+file,args[0].path_join(file)) != OK:
			push_error("Cannot pack dealer input: "+file)
			quit(2)
			return
	# Pack the actual imported texture and its remap, independent of the editor cache.
	var remap := ConfigFile.new()
	if remap.load(MASK) != OK or not remap.has_section_key("remap","path"):
		push_error("Missing goldwork texture remap")
		quit(3)
		return
	var texture: String = remap.get_value("remap","path")
	for path: String in ["res://project.godot", MASK, texture]:
		if not FileAccess.file_exists(path) or pack.add_file(path, ProjectSettings.globalize_path(path)) != OK:
			push_error("Missing pack input: "+path)
			quit(3)
			return
	quit(0 if pack.flush() == OK else 4)
