extends RefCounted
## Field kit and hunting collar. The tag and the spool use their own pivots.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const PIN := Vector3(0,.582,.795)
const ARM := Vector3(0,0,.449)
const REEL := Vector3(-1.907,.326,.562)
const BOTTLE := Vector3(1.959,0,.536)
const AXES := Vector3(1.376,1.,.384)
const BACKING := Vector3(0,0,.31)
var host: Node3D
var collar: Node3D
var tag: Node3D
var reel: Node3D
var gauze: Node3D
var brass: StandardMaterial3D
var bronze: StandardMaterial3D
var hide: StandardMaterial3D
var piping: StandardMaterial3D
var dark: StandardMaterial3D
var linen: StandardMaterial3D
var thread: StandardMaterial3D
var enamel: StandardMaterial3D
var paw: StandardMaterial3D
var grips: Array[Node3D] = []

func _finish(hex: String, metal: float, glow: float, relief:=.38) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.metallic = metal
	m.emission_enabled = true
	m.emission = m.albedo_color
	m.emission_energy_multiplier = glow
	CRAFT.finish(m,1.59,relief,.86 if metal>.4 else 1.)
	return m

func _init(parent: Node3D, scene: Node3D, belt: Node3D, medal: Node3D) -> void:
	host = parent
	collar = belt
	tag = medal
	scene.add_child(collar)
	scene.add_child(tag)
	brass = _finish("ecba6d",.68,.198)
	bronze = _finish("9f552a",.63,.178)
	hide = _finish("7c2a1e",.034,.149,.78)
	piping = _finish("56211b",.014,.115,.67)
	dark = _finish("2a1916",.043,.101)
	linen = _finish("dfc89b",.015,.22,.63)
	linen.albedo_texture = CRAFT.vellum
	thread = _finish("c78f56",.02,.216)
	enamel = _finish("17504d",.38,.199,.27)
	paw = _finish("db9d50",.69,.21)
	_strap()
	_medal()
	_dressing(scene)
	_apothecary(scene)

# Broad breast plate in front, narrow flexible strap behind. The back
# edge sits below the Keeper's hanging fold even on the retreat.
func _width(z: float) -> float:
	return .395+.605*smoothstep(-.72,.51,z)

func _band(section: PackedVector2Array, finish: Material) -> void:
	var arrays := CRAFT.turn(section).surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for i in vertices.size():
		var v := vertices[i]
		var width := _width(v.z)
		var slope := (_width(v.z+.001)-_width(v.z-.001))*500.
		var n := normals[i]
		n.y /= width
		n.z -= v.y*slope*n.y
		normals[i] = n.normalized()
		vertices[i].y *= width
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	host._piece(collar,mesh,finish,BACKING).scale = AXES

func _strap() -> void:
	# Continuous rounded section, with a rolled rim over a darker suede lining.
	var cross := PackedVector2Array([Vector2(.915,.067),Vector2(.941,.013),Vector2(.994,.009),
		Vector2(1.,.072),Vector2(1.,.504),Vector2(.983,.555),Vector2(.928,.553),
		Vector2(.915,.512),Vector2(.915,.067)])
	_band(cross,hide)
	for y: float in [.047,.52]:
		var edge := PackedVector2Array()
		for k in 11:
			edge.append(Vector2(1.,y)+.036*Vector2.from_angle(TAU*k/10.))
		_band(edge,piping)
	_band(PackedVector2Array([Vector2(.914,.522),Vector2(.914,.035)]),dark)
	# Double saddle stitch. Batch the thread into one mesh.
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	var stitch := BoxMesh.new()
	stitch.size = Vector3(.059,.014,.014)
	batch.mesh = stitch
	batch.instance_count = 144
	for i in 72:
		var a := TAU*i/72.
		var width := _width(cos(a))
		var normal := Vector3(sin(a),0,cos(a))/AXES
		var frame := Basis(Vector3.UP,atan2(normal.x,normal.z))
		var p := BACKING+Vector3(sin(a),0,cos(a))*AXES
		for j in 2:
			batch.set_instance_transform(2*i+j,Transform3D(frame*Basis(Vector3.BACK,.073),p+Vector3.UP*(.114+j*.34)*width))
		if i%4!=0 or i==0: continue
		var rivet: Node3D = host._pivot(collar,p+Vector3.UP*(.281*width))
		rivet.basis = frame.scaled(Vector3.ONE*sqrt(width))
		host._stone(rivet,Vector3.ZERO,.076,bronze).scale.z = .54
		host._stone(rivet,Vector3.BACK*.027,.05,brass).scale.z = .57
	var seams := MultiMeshInstance3D.new()
	seams.multimesh = batch
	seams.material_override = thread
	collar.add_child(seams)
	for s: int in [-1,1]:
		var buckle: Node3D = host._pivot(collar,Vector3(.945*s,.29,.594))
		buckle.rotation.y = s*.264
		for k: int in [-1,1]:
			host._block(buckle,Vector3(.065,.59,.092),Vector3(.196*k,0,.039),brass)
			host._block(buckle,Vector3(.411,.069,.092),Vector3(0,.266*k,.039),bronze)
		if s<0:
			host._bar(buckle,Vector3(-.215,0,.111),Vector3(.153,.013,.096),.031,brass)
		else:
			host._block(buckle,Vector3(.186,.56,.082),Vector3(0,0,.041),piping)
			host._stone(buckle,Vector3(0,0,.078),.072,brass)
		grips.append(host._pivot(buckle,Vector3(.066*s,.296,.05)))
	host._block(collar,Vector3(.207,.527,.122),Vector3(0,.31,.703),piping)
	host._rim(collar,.104,.027,brass,PIN).rotation.x = PI*.5
	host._stone(collar,Vector3(0,.44,.771),.049,brass)

func _medal() -> void:
	host._rim(tag,.084,.021,bronze,-ARM).rotation.z = PI*.5
	host._disc(tag,.389,.083,bronze,Vector3.ZERO,48)
	host._rim(tag,.359,.033,brass,Vector3.UP*.043)
	host._disc(tag,.326,.026,enamel,Vector3.UP*.046,44)
	host._rim(tag,.284,.011,brass,Vector3.UP*.066)
	for i in 16:
		var a := TAU*i/16.
		host._stone(tag,Vector3(.314*sin(a),.063,.314*cos(a)),.014,brass)
	# Four toes, splayed outside claws and a three-lobed pad in relief.
	for i in 4:
		var d := i-1.5
		var toe: Node3D = host._stone(tag,Vector3(.115*d,.078,-.143+.071*(absf(d)-.5)),.057,paw)
		toe.scale = Vector3(.835,.486,1.38)
		toe.rotation.y = -.337*d
	for i in 3:
		var lobe: Node3D = host._stone(tag,Vector3((i-1)*.077,.079,.057+.06*absf(i-1)),.099,paw)
		lobe.scale = Vector3(.912,.31,.895)

func _dressing(scene: Node3D) -> void:
	reel = host._pivot(scene,REEL)
	var stock: Node3D = host._pivot(reel,Vector3.ZERO)
	stock.rotation.z = PI*.5
	host._disc(stock,.309,.637,linen,Vector3.ZERO,44)
	for s: int in [-1,1]:
		for i in 6:
			host._rim(stock,.11+.034*i,.014,linen if i%3 else thread,Vector3.UP*(.319*s))
		host._rim(stock,.31,.014,hide,Vector3.UP*(.247*s))
		host._disc(stock,.109,.031,dark,Vector3.UP*(.321*s))
		host._rim(stock,.094,.019,thread,Vector3.UP*(.335*s))
	host._block(reel,Vector3(.413,.028,.059),Vector3(0,.307,0),thread)
	gauze = host._pivot(scene,Vector3(REEL.x,.016,REEL.z+.523))
	gauze.rotation.y = PI
	host._block(gauze,Vector3(.625,.021,1.),Vector3.BACK*.5,linen)
	for s: int in [-1,1]:
		host._block(gauze,Vector3(.027,.006,1.),Vector3(s*.247,.012,.5),hide)

func _apothecary(scene: Node3D) -> void:
	var flask: Node3D = host._pivot(scene,BOTTLE)
	flask.scale = Vector3.ONE*.872
	var glass := _finish("21615a",.28,.198,.13)
	glass.roughness = .33
	var shape := PackedVector2Array([Vector2(.03,.011),Vector2(.29,.014),Vector2(.342,.092),
		Vector2(.365,.272),Vector2(.321,.481),Vector2(.166,.636),Vector2(.146,.698),
		Vector2(.148,.782),Vector2(.172,.803),Vector2(.172,.851),Vector2(.08,.859)])
	host._piece(flask,CRAFT.turn(shape,12,.029),glass,Vector3.ZERO)
	for y: float in [.094,.465]:
		host._rim(flask,.342,.021,bronze,Vector3.UP*y)
	for i in 5:
		host._rim(flask,.155,.019,thread,Vector3.UP*(.662+i*.029))
	host._disc(flask,.112,.138,thread,Vector3.UP*.909,16)
	host._rim(flask,.173,.019,brass,Vector3.UP*.832)
	var face: Node3D = host._pivot(flask,Vector3(0,.312,.354))
	face.rotation.x = 1.42
	host._disc(face,.158,.046,hide,Vector3.ZERO,13)
	host._rim(face,.139,.011,bronze,Vector3.UP*.025)
	host._bar(face,Vector3(-.057,.027,.082),Vector3(.062,.027,-.094),.012,brass)
	for s: int in [-1,1]:
		var leaf: Node3D = host._stone(face,Vector3(.045*s,.03,.015*s),.049,brass)
		leaf.scale = Vector3(.52,.35,1.21)
		leaf.rotation.y = s*.64
