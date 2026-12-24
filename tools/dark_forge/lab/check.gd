extends SceneTree

func _initialize() -> void:
	var files := OS.get_cmdline_user_args()
	if files.is_empty():
		quit(1)
		return
	for path in files:
		var doc := GLTFDocument.new()
		var data := GLTFState.new()
		if doc.append_from_file(path, data) != OK:
			quit(2)
			return
		var model := doc.generate_scene(data)
		if model == null:
			quit(3)
			return
		root.add_child(model)
		var tris := 0
		var morphs := 0
		for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			tris += part.mesh.get_faces().size() / 3
			morphs += part.get_blend_shape_count()
		if path.ends_with("cloth.glb"):
			var nodes := model.find_children("*", "AnimationPlayer", true, false)
			if nodes.is_empty() or morphs == 0:
				quit(4)
				return
			var player := nodes[0] as AnimationPlayer
			if player.get_animation_list().is_empty():
				quit(5)
				return
			player.play(player.get_animation_list()[0])
			player.advance(0.5)
		elif tris != path.get_file().get_basename().trim_prefix("lod").to_int():
			quit(6)
			return
		print("DF4_IMPORT_PASS ", path.get_file(), " triangles=", tris, " morphs=", morphs)
		model.free()
	quit()
