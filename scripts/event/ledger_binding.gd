extends RefCounted
## Geometry in book space, X across the binding, -Z towards the head band.
## A board opens about the spine, not about the centre of its fore edge.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const PAPER := preload("res://shaders/ledger_vellum.gdshader")
const STROKE := preload("res://shaders/ledger_stroke.gdshader")
const HINGE := Vector3(0,0.109,0)
const INK := Vector3(1.746,0.356,-0.545)
const GRIP := Vector3(0.275,0.37,-0.055)
var host: Node3D
var book: Node3D
var left: Node3D
var quill: Node3D
var clasp: Node3D
var stroke: MeshInstance3D
var writing := ShaderMaterial.new()
var paper: Array[ShaderMaterial] = []
var turn: MeshInstance3D
var leaf := ShaderMaterial.new()
var brass := _finish("b27a41",0.73,0.26,1.36)
var gold := _finish("edbd66",0.81,0.42,2.1)
var binding := _finish("631c20",0.06,0.22,1.89)
var oak := _finish("3d1c16",0.12,0.11,1.34)
var black := _finish("181320",0.47,0.15,2.4)
var vellum := _finish("cb995c",0.12,0.31,1.97)
var garnet := _finish("9c101d",0.16,0.54,3.0)
var plume := _finish("31334c",0.29,0.27,2.3)
var sheen := _finish("656579",0.31,0.23,2.3)
var nib := _finish("ffe9ae",0.65,0.4,2.3)

func _finish(tint: String, metal: float, energy: float, pitch: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(tint)
	mat.metallic = metal
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = energy
	CRAFT.finish(mat,pitch,0.51 if metal>0.5 else 0.97,0.91)
	return mat

func _init(parent: Node3D, body: Node3D, codex: Node3D, pen: Node3D) -> void:
	host = parent
	body.add_child(codex)
	body.add_child(pen)
	book = codex
	book.position = Vector3(0,0.274,-0.094)
	quill = pen
	left = host._pivot(book,HINGE)
	var board: Node3D = host._pivot(left,-HINGE)
	_desk(body)
	_half(board,-1.)
	_half(book,1.)
	_tooling(board)
	# Seven independent thread loops and leather sewing supports.
	for i in 7:
		var z := -0.231-0.259*i
		host._bar(book,Vector3(-0.057,0.008,z),Vector3(0.057,0.008,z),0.017,brass)
		host._bar(book,Vector3(-0.11,0.019,z+0.038),Vector3(0.11,0.019,z-0.038),0.008,gold)
	leaf.shader = PAPER
	leaf.set_shader_parameter("turning",true)
	turn = host._piece(book,_sheet(1.),leaf,Vector3.UP*0.011)
	turn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pen()
	writing.shader = STROKE

func _desk(body: Node3D) -> void:
	# A low oak shoe, folding brass stays and one well of iron gall ink.
	host._block(body,Vector3(2.595,0.079,1.011),Vector3(0,0.046,-0.654),oak)
	host._block(body,Vector3(2.779,0.045,0.13),Vector3(0,0.093,-0.078),brass)
	for s: float in [-1.,1.]:
		var post := Vector3(s*1.119,0.131,-0.075)
		host._bar(body,post,post+Vector3(0,0.0,0.159),0.104,oak)
		host._bar(body,post+Vector3(0,0,0.089),post+Vector3(0,0,0.125),0.113,brass)
		host._stone(body,post+Vector3(0,0,0.165),0.052,gold)
		var brace: Node3D = host._pivot(book,Vector3(s*1.14,-0.253,-0.83))
		host._block(brace,Vector3(0.092,0.048,1.61),Vector3.ZERO,brass)
	var pot := CRAFT.turn(PackedVector2Array([Vector2(0,0),Vector2(0.167,0),Vector2(0.199,0.048),Vector2(0.177,0.22),Vector2(0.116,0.283),Vector2(0.122,0.339),Vector2(0.092,0.36),Vector2(0.088,0.249)]),9,0.046)
	var bottle: Node3D = host._piece(body,pot,black,Vector3(INK.x,0,INK.z))
	host._rim(bottle,0.121,0.019,brass,Vector3.UP*0.33)
	host._rim(bottle,0.193,0.015,brass,Vector3.UP*0.049)
	host._disc(bottle,0.096,0.011,garnet,Vector3.UP*0.32)

func _half(root: Node3D, s: float) -> void:
	host._block(root,Vector3(1.488,0.096,1.988),Vector3(0.775*s,-0.175,-0.987),binding)
	host._block(root,Vector3(1.43,0.109,1.879),Vector3(0.741*s,-0.076,-0.991),vellum)
	for i in 5:
		var w := 1.425-0.003*i
		host._block(root,Vector3(w,0.014,1.886+0.004*sin(4.2*i)),Vector3(s*(w*0.5+0.025),-0.106+i*0.023,-0.99),brass if i%3==0 else vellum)
	for z: float in [-1.886,-0.094]:
		var edge := Vector3(1.429*s,-0.169,z)
		host._block(root,Vector3(0.204,0.122,0.2),edge,brass)
		host._stone(root,edge+Vector3(s*0.067,0.061,0),0.038,gold)
	var page := ShaderMaterial.new()
	page.shader = PAPER
	page.set_shader_parameter("verso",s<0.)
	paper.append(page)
	host._piece(root,_sheet(s),page,Vector3.ZERO)

func _tooling(board: Node3D) -> void:
	# Blind-tooled cover revealed only when the player closes the book.
	var p := Vector3(-0.751,-0.231,-0.972)
	for side: float in [-1.,1.]:
		host._block(board,Vector3(0.024,0.015,1.731),p+Vector3(side*0.613,0,0),brass)
		host._block(board,Vector3(1.21,0.015,0.024),p+Vector3(0,0,side*0.854),brass)
		for j: float in [-1.,1.]:
			var corner := p+Vector3(side*0.499,-0.006,j*0.736)
			host._block(board,Vector3(0.176,0.023,0.176),corner,brass).rotation.y = PI/4.
			host._stone(board,corner-Vector3.UP*0.029,0.046,garnet)
		host._bar(board,p+Vector3(side*0.47,0,0),p+Vector3(0,0,0.74),0.013,gold)
		host._bar(board,p+Vector3(side*0.47,0,0),p-Vector3(0,0,0.74),0.013,gold)
	for i in 13:
		var a := i*TAU/13.
		var d := Vector3(sin(a),0,cos(a))
		host._bar(board,p+d*0.236,p+d*(0.414 if i%2 else 0.325),0.016,brass)
		host._stone(board,p+d*0.331,0.024,gold)
	host._disc(board,0.266,0.063,brass,p,32)
	host._rim(board,0.246,0.023,gold,p-Vector3.UP*0.04)
	host._disc(board,0.194,0.046,binding,p-Vector3.UP*0.044,32)
	var seal := p-Vector3.UP*0.074
	host._rim(board,0.189,0.01,gold,seal)
	for side: float in [-1.,1.]:
		host._bar(board,seal+Vector3(-0.128,0,side*0.074),seal+Vector3(-0.033,0,-side*0.074),0.012,gold)
	for i in 3:
		var tick := seal+Vector3(0.017+i*0.053,0,0)
		host._bar(board,tick+Vector3.FORWARD*0.072,tick+Vector3.BACK*0.072,0.012,gold)
	# A hinged tongue fastens the two boards.
	clasp = host._pivot(book,Vector3(1.533,0.448,-0.967))
	host._block(clasp,Vector3(0.337,0.061,0.193),Vector3(-0.14,0,0),brass)
	host._stone(clasp,Vector3(-0.241,0.033,0),0.042,gold)

static func height(x: float,z: float) -> float:
	var u := clampf((absf(x)-0.025)/1.428,0.,1.)
	return 0.004+0.068*sin(PI*pow(u,0.67))+0.005*sin(13.*z+7.*u)+0.012*u*u*cos(6.*z)

func _sheet(side: float) -> ArrayMesh:
	var m := SurfaceTool.new()
	m.begin(Mesh.PRIMITIVE_TRIANGLES)
	const NX := 53
	const NZ := 35
	for row in NZ+1:
		for col in NX+1:
			var uv := Vector2(col/float(NX),row/float(NZ))
			var x := (0.025+1.428*uv.x)*side
			var z := -1.924+1.863*uv.y
			var dx := (height(x+0.002,z)-height(x-0.002,z))*250.
			var dz := (height(x,z+0.002)-height(x,z-0.002))*250.
			m.set_normal(Vector3(-dx,1,-dz).normalized())
			m.set_uv(Vector2(1.-uv.x if side<0. else uv.x,uv.y))
			m.add_vertex(Vector3(x,height(x,z),z))
			if row<NZ and col<NX:
				var k := row*(NX+1)+col
				var face := [0,1,NX+1,1,NX+2,NX+1] if side>0. else [0,NX+1,1,NX+1,NX+2,1]
				for step: int in face: m.add_index(k+step)
	return m.commit()

func _pen() -> void:
	# Split nib, brass ferrule and a notched two-tone raven flight feather.
	var shaft := GRIP.normalized()
	host._bar(quill,Vector3.ZERO,shaft*0.153,0.016,nib)
	host._bar(quill,shaft*0.121,shaft*0.659,0.037,black)
	for d: float in [0.127,0.206,0.328,0.573,0.611]:
		host._bar(quill,shaft*d,shaft*(d+0.023),0.044,gold)
	var root := shaft*0.6
	for i in 24:
		var f := i/24.
		var pos := root+Vector3(0.51*f+0.087*f*f,0.752*f,-0.095*f)
		var next := (i+1)/24.
		host._bar(quill,pos,root+Vector3(0.51*next+0.087*next*next,0.752*next,-0.095*next),0.014-0.009*f,vellum)
		for side: float in [-1.,1.]:
			var width := pow(sin(PI*(0.07+0.93*f)),0.73)
			if (i==7 and side<0.) or (side>0. and i==16): width *= 0.46
			var end := pos+Vector3(0.073+0.138*side,0.128-0.099*side,0.032*sin(i*0.14))*width
			host._bar(quill,pos,end,0.021 if side<0. else 0.017,sheen if (i%5==0 or side<0.) else plume)
			if i in [3,4,12,20]: host._bar(quill,pos.lerp(end,0.6),end,0.014,gold)

static func line_at(u: float, cancel: bool) -> Vector3:
	var x := 0.237+u*1.033
	var z := -0.427-0.126*u
	if not cancel:
		x += 0.053*sin(u*TAU*4.0)
		z += (0.052+0.117*pow(1.-u,3.0))*sin(TAU*u*4.0+0.66)+0.042*sin(11.*TAU*u)
	var y := height(x,z)
	return Vector3(x,y+0.006,z)

func write(cancel: bool) -> void:
	var m := SurfaceTool.new()
	m.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 161:
		var u := i/160.
		var p := line_at(u,cancel)
		var tangent := line_at(u+0.002,cancel)-line_at(u-0.002,cancel)
		var side := Vector3(-tangent.z,0,tangent.x).normalized()
		var width := 0.034 if cancel else 0.014+0.011*sin(31.*u+0.3)
		for j in 2:
			m.set_uv(Vector2(u,float(j)))
			m.set_normal(Vector3.UP)
			m.add_vertex(p+side*width*(2.*j-1.))
		if i<160:
			for k: int in [0,2,1,1,2,3]: m.add_index(i*2+k)
	stroke = host._piece(book,m.commit(),writing,Vector3.ZERO)
	stroke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
