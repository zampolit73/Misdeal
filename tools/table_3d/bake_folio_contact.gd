extends SceneTree
## Offline horizon bake from the actual resting meshes. Run from project root:
## godot --headless --script tools/table_3d/bake_folio_contact.gd
const Folios := preload("res://scripts/qa/table_3d_folios.gd")
const N := 640
const W := N*2
const RAYS := [Vector2i(1,0),Vector2i(1,1),Vector2i(0,1),Vector2i(-1,1),
	Vector2i(-1,0),Vector2i(-1,-1),Vector2i(0,-1),Vector2i(1,-1)]
var height := PackedFloat32Array()

func _project(p: Vector3, origin: int) -> Vector2:
	return Vector2(origin+N*(p.x+0.72)/1.32,N*p.y/1.01)-Vector2(0.5,0.5)

func _raster(a: Vector3,b: Vector3,c: Vector3,origin: int) -> void:
	if maxf(a.z,maxf(b.z,c.z))<0.0: return
	var start := _project(a,origin)
	var end := _project(b,origin)
	var top := _project(c,origin)
	var u := end-start
	var v := top-start
	var area := u.cross(v)
	if absf(area)<0.001: return
	var lo := Vector2i(start.min(end).min(top).ceil()).max(Vector2i(origin,0))
	var hi := Vector2i(start.max(end).max(top).floor()).min(Vector2i(origin+N-1,N-1))
	for y: int in range(lo.y,hi.y+1):
		for x: int in range(lo.x,hi.x+1):
			var p := Vector2(x,y)-start
			var s := p.cross(v)/area
			var t := u.cross(p)/area
			if s>=-0.00001 and t>=-0.00001 and s+t<1.00001:
				var id := y*W+x
				height[id] = maxf(height[id],a.z+s*(b.z-a.z)+t*(c.z-a.z))

func _initialize() -> void:
	height.resize(W*N)
	var model := Folios.new()
	model.begin()
	var identity := func(p: Vector3) -> Vector3: return p
	for squad: bool in [false,true]:
		model.bind_book(squad,Transform3D.IDENTITY,identity)
	var arrays := model.brush.commit().surface_get_arrays(0)
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	model.free()
	for i: int in range(0,pos.size(),3):
		_raster(pos[i],pos[i+1],pos[i+2],N if uv[i].x>1.0 else 0)
	var obscurance := PackedFloat32Array()
	obscurance.resize(W*N)
	for ray: Vector2i in RAYS:
		var step := ray.x+ray.y*W
		var inc := (Vector2(ray)*Vector2(1.32,1.01)/N).length()
		var weight := 1.0+0.28*ray.y-0.19*ray.x
		for y: int in range(N):
			for x: int in range(W):
				var i := y*W+x
				if height[i]<=0: continue
				var limit := 64
				if ray.x>0: limit=N-1-x%N
				elif ray.x<0: limit=x%N
				if ray.y>0: limit=mini(limit,N-1-y)
				elif ray.y<0: limit=mini(limit,y)
				var peak := 0.0
				for r: int in [2,5,10,18,32,48]:
					if r>limit: break
					var slope := (height[i+r*step]-height[i]-0.0016)/(r*inc)
					peak=maxf(peak,slope*(1.0-0.013*r))
				obscurance[i]+=weight*peak/sqrt(1.0+peak*peak)
	var pixels := PackedByteArray()
	pixels.resize(W*N)
	for i: int in range(W*N):
		pixels[i]=roundi(255.0*clampf(1.025-1.63*obscurance[i]/8.0,0.26,1.0))
	var file := FileAccess.open("res://tools/table_3d/folio_contact.bin",FileAccess.WRITE)
	if file==null:
		quit(1)
		return
	file.store_buffer(pixels.compress(FileAccess.COMPRESSION_ZSTD))
	file.close()
	quit()
