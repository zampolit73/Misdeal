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

var alloy := ShaderMaterial.new()
static var casting: ArrayMesh
static var alloy_shader: Shader

# A rounded long link, with forged flats and a raised weld on one cheek.
# It is instanced for all three strands. Alternate links rotate about
# their longitudinal axes so the narrow end passes through the next eye.
func _link() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var contour := PackedVector3Array()
	var directions := PackedVector3Array()
	for side: float in [1.0,-1.0]:
		for j in 13:
			var a := PI*(j/12.0-0.5)
			var outward := Vector3(cos(a)*side,0,sin(a)*side)
			contour.append(Vector3.RIGHT*0.0315*side+outward*0.0325)
			directions.append(outward)
		for x: float in [0.008,0.004,-0.004,-0.008]:
			contour.append(Vector3(x,0,0.0325)*side)
			directions.append(Vector3.BACK*side)
	for i in contour.size()+1:
		var k := i%contour.size()
		var weld := k in [14,15]
		for j in 9:
			var a := TAU*(j+0.5)/8.0
			var n := directions[k]*cos(a)+Vector3.UP*sin(a)
			var point := contour[k]+n*(0.014 if weld else 0.0104)
			tool.set_normal(n)
			tool.set_uv(Vector2(1.0 if weld else 0.0,0.5+0.5*cos(a)))
			tool.add_vertex(point)
			if j>0 and i>0:
				var end := i*9+j
				for idx: int in [end-10,end-9,end,end,end-1,end-10]:
					tool.add_index(idx)
	return tool.commit()

func _ready() -> void:
	if casting==null:
		casting = _link()
		alloy_shader = Shader.new()
		alloy_shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec2 heat = vec2(0.0);
varying vec3 axis;
varying vec3 p;
void vertex(){
	axis=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment(){
	vec3 eye=normalize(CAMERA_POSITION_WORLD-p);
	vec3 n=normalize(axis);
	float y=max(0.0,n.y);
	float torch=max(0.0,dot(n,normalize(vec3(0.54,0.56,-0.46))));
	float spec=pow(max(0.0,dot(n,normalize(eye+vec3(-0.64,0.54,0.23)))),20.0);
	float lip=pow(1.0-abs(clamp(dot(n,eye),-1.0,1.0)),3.0);
	float temper=0.46+0.27*sin(116.0*p.z+57.0*p.x)+0.22*sin(177.0*p.x-18.0*p.z);
	vec3 base=mix(vec3(0.131,0.095,0.086),vec3(0.812,0.601,0.38),0.21+0.36*UV.y+0.19*UV.x+0.24*temper);
	vec3 bounce=vec3(0.87,0.13,0.021)*(0.15+0.74*heat.x+heat.y)*(0.17+0.83*(1.0-y));
	ALBEDO=base*0.62;
	EMISSION=base*(0.34+0.51*y+0.23*torch)+vec3(0.66,0.52,0.31)*spec+vec3(0.184,0.209,0.25)*lip+bounce;
	METALLIC=0.79;
	ROUGHNESS=0.31+0.23*temper;
}
"""
	alloy.shader = alloy_shader
	for i in 3:
		var batch := MultiMeshInstance3D.new()
		batch.material_override = alloy
		batch.multimesh = MultiMesh.new()
		batch.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		batch.multimesh.mesh = casting
		batch.multimesh.instance_count = LINKS
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
		strands.append(batch)
	var spark := BoxMesh.new()
	spark.size = Vector3(0.018,0.018,0.06)
	embers = _batch(spark, 27, Color("ff9429"),2.7)
	embers.hide()

func temper(power: Vector2) -> void:
	alloy.set_shader_parameter("heat",power)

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
			var arch := 1.0-pow(absf(offset)/7.0,1.65)
			var at := Vector3(offset*(0.060 if i == 0 else 0.106),0.058+(0.054-i*0.021)*arch,0)
			at.z += sin(j*PI/7.0)*0.014
			at.x += s*u*(0.86+0.23*cos(j))
			at.y += (0.32+0.15*sin(j*1.7))*4.0*u*(1.0-u)
			at.z += sin(j*5.1)*u*0.46
			var basis := Basis(Vector3.RIGHT, (-0.35 if j%2 == 0 else 1.19)+0.095*sin(j*2.1)+s*u*9)
			basis = Basis(Vector3.UP,s*u*5.0)*basis.scaled(Vector3(0.582 if i==0 else 1.0,1,1))
			basis = basis.scaled(Vector3.ONE*maxf(0.001,1.0-smoothstep(0.42,1.0,u)))
			strands[i].multimesh.set_instance_transform(j,Transform3D(turn*basis,turn*at))
	embers.visible = breaking and time >= 0.0 and time < 0.54
	if embers.visible:
		for j in 27:
			var a := Basis(Vector3.UP, j*2.4)
			var t := clampf(time*(1.9+0.7*cos(j*1.6)),0,1)
			var point := Vector3(0,0.13+1.7*t*(1.0-t), t*(0.83+0.5*cos(j)))
			embers.multimesh.set_instance_transform(j,Transform3D(a.scaled(Vector3.ONE*maxf(0.001,1-t)),a*point))
