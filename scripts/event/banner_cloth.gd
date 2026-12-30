extends RefCounted
## Two indexed cloth panels share a seam until the blades reach it.
## UV coordinates follow the thread through the cut, curl and fall.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const WEAVE := preload("res://shaders/banner_weave.gdshader")
const SEAM := .835
const WIDTH := 2.24
const ROWS := 24
const LEVEL := .938
const RADIUS := .098
var material := ShaderMaterial.new()
var panels: Array[ArrayMesh] = []
var buffers: Array[Array] = []
var columns := [42,8]
var cut := 0.
var drop := 0.
var low := 2.
var joint_error := 0.
var scroll := Vector3.ZERO
var rail: Node3D
var settled := -1
var wave := 0.
var lift := 0.
var flutter := 0.
var release := 0.

func _init(parent: Node3D, root: Node3D, bar: Node3D) -> void:
	rail = bar
	material.shader = WEAVE
	material.set_shader_parameter("thread_map",CRAFT.grain)
	for side in 2:
		var nx: int = columns[side]
		var uv := PackedVector2Array()
		var print_uv := PackedVector2Array()
		var indices := PackedInt32Array()
		for j in ROWS+1:
			for i in nx+1:
				var u := lerpf(0. if side==0 else SEAM,SEAM if side==0 else 1.,float(i)/nx)
				uv.append(Vector2(u,float(j)/ROWS))
				print_uv.append(Vector2(WIDTH*(u-.5),_length(u)*float(j)/ROWS-.354))
				if j==ROWS or i==nx: continue
				var a := j*(nx+1)+i
				var b := a+nx+1
				indices.append_array(PackedInt32Array([a,a+1,b,b,a+1,b+1]))
		var data := []
		data.resize(Mesh.ARRAY_MAX)
		data[Mesh.ARRAY_TEX_UV] = uv
		data[Mesh.ARRAY_TEX_UV2] = print_uv
		data[Mesh.ARRAY_INDEX] = indices
		buffers.append(data)
		var surface := ArrayMesh.new()
		panels.append(surface)
		var sheet: MeshInstance3D = parent._piece(root,surface,material,Vector3.ZERO)
		sheet.custom_aabb = AABB(Vector3(-1.7,-.2,-.7),Vector3(3.4,2.1,2.))

func _length(u: float) -> float:
	var rag := .044*sin(279.*u)+.027*sin(73.*u+.53)
	return lerpf(.824-.386*absf(u-.5)*2.+rag,.695,smoothstep(.708,SEAM,u))

func fabric(u: float,v: float) -> Vector3:
	var x := WIDTH*(u-.5)
	var y := -_length(u)*v
	var lag := v*v
	var wrinkle := sin(31.*u+.694*v)+.46*sin(53.*u-1.78*v)
	var z := .196*v+(.054+.036*v)*wrinkle
	z += lag*(.154*wave+.138*flutter*sin(10.1*u-2.44*v)+.093*lift)
	y += lag*(.042*absf(wave)+.035*flutter*sin(16.*u))
	x += lag*.058*wave
	return rail.transform*Vector3(x,y,z)

func edge() -> Vector3:
	return fabric(SEAM,1.-cut)

func _peel(u: float,v: float) -> Vector3:
	var start := 1.-cut
	if v<=start and cut<1.: return fabric(u,v)
	var a := fabric(u,start)
	var turn := (v-start)*.695/RADIUS
	var rad := RADIUS-.012*(v-start)
	var hinge := a+Vector3.BACK*RADIUS
	var center := Vector3(WIDTH*(u-.5)-.185*release,.116,.634)
	var roll := hinge.lerp(center,drop)
	roll.y += .039*sin(PI*release)
	turn += drop*2.91+release*.49
	scroll = roll
	return roll+Vector3(0,-rad*sin(turn),-rad*cos(turn))

func advance(t: float,amount: float,raised: float,progress: float) -> void:
	material.set_shader_parameter("fill",amount)
	cut = progress
	material.set_shader_parameter("unstitched",cut)
	drop = pow(clampf((t-.91)/.259,0.,1.),2.) if cut>=1. else 0.
	release = smoothstep(1.169,1.31,t) if cut>=1. else 0.
	# Only deform while an object is moving. The resting sheet and the
	# detached scroll keep their original GPU buffers between frames.
	var pose := 0 if cut==0. and raised==0. else (1 if release==1. else -1)
	if pose>=0 and settled==pose: return
	settled = pose
	lift = raised
	wave = sin(8.35*t)*raised
	flutter = raised+sin(PI*cut)*.36
	for side in 2:
		var data := buffers[side]
		var nx: int = columns[side]
		var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
		var verts := PackedVector3Array()
		var normals := PackedVector3Array()
		verts.resize(uv.size())
		normals.resize(uv.size())
		for i in uv.size():
			var p := uv[i]
			verts[i] = _peel(p.x,p.y) if side==1 else fabric(p.x,p.y)
			low = minf(low,verts[i].y)
		for j in ROWS+1:
			var row := j*(nx+1)
			for i in nx+1:
				var k := row+i
				var across := verts[mini(k+1,row+nx)]-verts[maxi(k-1,row)]
				var down := verts[k+nx+1 if j<ROWS else k]-verts[k-nx-1 if j else k]
				normals[k] = down.cross(across).normalized()
			if side==1 and float(j)/ROWS<1.-cut:
				var joined: PackedVector3Array = buffers[0][Mesh.ARRAY_VERTEX]
				var col: int = columns[0]
				joint_error = maxf(joint_error,verts[row].distance_to(joined[j*(col+1)+col]))
		data[Mesh.ARRAY_VERTEX] = verts
		data[Mesh.ARRAY_NORMAL] = normals
		panels[side].clear_surfaces()
		panels[side].add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
