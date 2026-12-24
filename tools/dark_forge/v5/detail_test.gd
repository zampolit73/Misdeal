extends SceneTree

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var rig = preload("detail.gd").new()
	root.add_child(rig)
	var counts := []
	for path in OS.get_cmdline_user_args():
		var gltf := GLTFDocument.new()
		var state := GLTFState.new()
		if gltf.append_from_file(path,state)!=OK:
			quit(2)
			return
		var model := gltf.generate_scene(state)
		rig.add_child(model)
		var count := 0
		var box := AABB()
		for m: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
			count+=m.mesh.get_faces().size()/3
			box=box.merge(m.global_transform*m.get_aabb())
		counts.append(count)
		if rig.diameter==0:
			rig.diameter=box.size.length()
		assert(absf(box.size.length()/rig.diameter-1.0)<0.02)
	assert(counts==[5752,3500,2000])
	var camera := Camera3D.new()
	root.add_child(camera)
	var used := []
	for distance: float in [2,5,15,5,2]:
		camera.position.z=distance*rig.diameter
		used.append(rig.track(camera,Vector2(1280,720)))
		assert(rig.get_children().filter(func(n): return n.visible).size()==1)
	assert(used==[0,1,2,1,0])
	assert(rig.select_pixels(150)==0 and rig.select_pixels(135)==1 and rig.select_pixels(165)==1)
	print("DF55_LOD_PASS ",counts," ",used)
	quit()
