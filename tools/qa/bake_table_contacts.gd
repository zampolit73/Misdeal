extends SceneTree
## Offline only. Run after import with godot --headless --script res://tools/qa/bake_table_contacts.gd
## Projects static window relief from the fixed seat, excluding animated fabric and flames.
const Room := preload("res://scripts/qa/table_3d_scriptorium.gd")
const DEST := "res://assets/qa/table_3d/stone_contacts.png"
const EYE := Vector3(0,3.99,7.85)
const W := 2048
const H := 608
const SAMPLES := 32
const BANDS := 8
var mesh := TriangleMesh.new()
var directions := PackedVector3Array()

func _initialize() -> void:
	var room := Room.new()
	root.add_child(room)
	room.build()
	var arrays := room.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var tags: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var faces := PackedVector3Array()
	for i: int in range(0,ids.size(),3):
		var kind := roundi(tags[ids[i]].x)
		if kind not in [0,2,4,13,14] or verts[ids[i]].z> -4.7:
			continue
		for j: int in range(3):
			faces.append(verts[ids[i+j]])
	mesh.create_from_faces(faces)
	for i: int in range(SAMPLES):
		var t := (i+0.5)/SAMPLES
		var a := i*2.39996323
		directions.append(Vector3(cos(a)*sqrt(t),sin(a)*sqrt(t),sqrt(1.0-t)))
	var workers: Array[Thread] = []
	for i: int in range(BANDS):
		var worker := Thread.new()
		worker.start(_trace.bind(i))
		workers.append(worker)
	var buffer := PackedByteArray()
	for worker: Thread in workers:
		buffer.append_array(worker.wait_to_finish())
	var map := Image.create_from_data(W,H,false,Image.FORMAT_L8,buffer)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST.get_base_dir()))
	var result := map.save_png(DEST)
	print("CONTACT_BAKE ",faces.size()/3," triangles ",result)
	quit(result)

func _trace(band: int) -> PackedByteArray:
	var bytes := PackedByteArray()
	for y: int in range(band*H/BANDS,(band+1)*H/BANDS):
		var py := 0.66+(y+0.5)*5.0/H
		for x: int in range(W):
			var px := (x+0.5)*16.8/W-8.4
			var ray := Vector3(px,py-EYE.y,-13.8)
			var hit := mesh.intersect_segment(EYE+0.86*ray,EYE+1.15*ray)
			if hit.is_empty():
				bytes.append(255)
				continue
			var n: Vector3 = hit.normal
			if n.dot(ray)>0:
				n= -n
			var origin: Vector3 = hit.position+n*0.0016
			var basis := Basis(Quaternion(Vector3.BACK,n))
			var shade := 0.0
			for dir: Vector3 in directions:
				var blocker := mesh.intersect_segment(origin,origin+(basis*dir)*0.225)
				if not blocker.is_empty():
					shade+=1.0-smoothstep(0.012,0.225,origin.distance_to(blocker.position))
			bytes.append(roundi(255.0*(1.0-shade/SAMPLES)))
	return bytes
