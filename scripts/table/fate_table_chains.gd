extends Node3D
## Three lengths of interlocking brass links. Local time only, no gameplay RNG.
var strands: Array[MultiMeshInstance3D] = []
var embers: MultiMeshInstance3D
const LINKS := 15

func _batch(mesh: Mesh, n: int, color: Color, glow: float) -> MultiMeshInstance3D:
	var batch := MultiMeshInstance3D.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.52
	material.roughness = 0.36
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = glow
	mesh.material = material
	batch.multimesh = MultiMesh.new()
	batch.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	batch.multimesh.mesh = mesh
	batch.multimesh.instance_count = n
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	return batch

func _ready() -> void:
	for i in 3:
		var link := TorusMesh.new()
		link.inner_radius = 0.021
		link.outer_radius = 0.042
		link.rings = 16
		link.ring_segments = 8
		strands.append(_batch(link, LINKS, Color("b99170"),0.24))
	var spark := BoxMesh.new()
	spark.size = Vector3(0.018,0.018,0.06)
	embers = _batch(spark, 27, Color("ff9429"),2.7)
	embers.hide()

func pose(done: int, breaking: bool, time: float) -> void:
	for i in 3:
		var snapping := breaking and i == done-1
		strands[i].visible = i >= done or (snapping and time < 0.64)
		if not strands[i].visible:
			continue
		var angle: float = [0.0,0.97,-0.97][i]
		var turn := Basis(Vector3.UP,angle)
		for j in LINKS:
			var offset := j - 7
			var s := signf(offset + 0.25)
			var u := clampf((time - absf(offset)*0.017)/0.52,0,1) if snapping else 0.0
			var at := Vector3(offset*(0.073 if i == 0 else 0.106),0.105-i*0.025,0)
			at.x += s*u*(0.86+0.23*cos(j))
			at.y += (0.32+0.15*sin(j*1.7))*4.0*u*(1.0-u)
			at.z += sin(j*5.1)*u*0.46
			var basis := Basis(Vector3.RIGHT, (0.22 if j%2 else 1.04)+s*u*9)
			basis = Basis(Vector3.UP,s*u*5.0)*basis.scaled(Vector3(1.88,1,1))
			basis = basis.scaled(Vector3.ONE*maxf(0.001,1.0-smoothstep(0.42,1.0,u)))
			strands[i].multimesh.set_instance_transform(j,Transform3D(turn*basis,turn*at))
	embers.visible = breaking and time >= 0.0 and time < 0.54
	if embers.visible:
		for j in 27:
			var a := Basis(Vector3.UP, j*2.4)
			var t := clampf(time*(1.9+0.7*cos(j*1.6)),0,1)
			var point := Vector3(0,0.13+1.7*t*(1.0-t), t*(0.83+0.5*cos(j)))
			embers.multimesh.set_instance_transform(j,Transform3D(a.scaled(Vector3.ONE*maxf(0.001,1-t)),a*point))
