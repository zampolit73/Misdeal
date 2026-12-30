extends RefCounted
## Table miniature based on the event's own choice paintings. Sections describe
## the last from the ground up, including the welt, recessed throat and cuff.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const N := 40
const LOOP := [Vector3(0,.779,-.067),Vector3(0,1.211,-.067)]
var host: Node3D
var pairs: Array[Node3D] = []
var ties: Array[Node3D] = []
var purse: Node3D
var mouth: Node3D
var coins: Array[Node3D] = []
var soles: Array[PackedVector3Array] = []
var lamp := OmniLight3D.new()
var chestnut: StandardMaterial3D
var oxblood: StandardMaterial3D
var strap: StandardMaterial3D
var rawhide: StandardMaterial3D
var lining: StandardMaterial3D
var brass: StandardMaterial3D
var stud: StandardMaterial3D
var iron: StandardMaterial3D
var thread: StandardMaterial3D
var gold: StandardMaterial3D

func _finish(hex: String, metal: float, glow: float, pitch:=2.7) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(hex)
	mat.metallic = metal
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = glow
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	CRAFT.finish(mat,pitch,.62,.53 if metal>.51 else .97,Vector3(.91,1.4,.84))
	return mat

func _init(parent: Node3D, stage: Node3D, light: Node3D, heavy: Node3D) -> void:
	host = parent
	chestnut = _finish("965330",.025,.21)
	oxblood = _finish("59251d",.025,.178)
	strap = _finish("854029",.014,.142)
	rawhide = _finish("ae733d",.048,.25)
	lining = _finish("251516",.051,.059)
	brass = _finish("e8ad51",.66,.31,1.45)
	stud = _finish("d3cbb7",.74,.215)
	iron = _finish("666267",.61,.18)
	thread = _finish("f0c485",.017,.26)
	gold = _finish("eeb452",.65,.44,1.6)
	pairs.assign([light,heavy])
	for k in 2:
		stage.add_child(pairs[k])
		soles.append(PackedVector3Array())
		ties.append(host._pivot(pairs[k],LOOP[k]-Vector3.UP*.112))
		for side: int in [-1,1]:
			_boot(k,side)
			var tip := Vector3(.083*side,0,0)
			host._bar(ties[k],tip,Vector3.UP*.112,.029,rawhide if k==0 else strap)
		host._bar(ties[k],Vector3(-.088,.112,0),Vector3(.088,.112,0),.042,brass)
	_moneybag(stage)
	# These eighteen pieces only enter the scene after the payment is confirmed.
	for i in 18:
		var coin: Node3D = host._disc(stage,.097,.029,gold,Vector3.ZERO,16)
		host._rim(coin,.078,.006,brass,Vector3.UP*.015)
		host._block(coin,Vector3(.047,.005,.083),Vector3.UP*.015,rawhide).rotation.y = .64
		coin.hide()
		coins.append(coin)
	stage.add_child(lamp)
	lamp.light_color = Color("ffca9c")
	lamp.omni_range = 3.38
	lamp.position = Vector3(-.19,1.45,.91)

# Suspended from its bottom loop, with a flexible neck and brass draw ring.
func _moneybag(stage: Node3D) -> void:
	purse = host._pivot(stage,Vector3.ZERO)
	purse.hide()
	var ferrule: Node3D = host._rim(purse,.071,.018,brass,Vector3(0,-.067,0))
	ferrule.rotation.x = PI*.5
	_loft(purse,[_ring(Vector4(.104,-.499,-.102,.102),1,true),
		_ring(Vector4(.191,-.411,-.168,.168),1,true),
		_ring(Vector4(.211,-.258,-.198,.198),1,true),
		_ring(Vector4(.142,-.152,-.148,.148),1,true),
		_ring(Vector4(.039,-.117,-.049,.049),1,true)],oxblood)
	host._rim(purse,.062,.023,rawhide,Vector3(0,-.137,0))
	for side: int in [-1,1]:
		host._bar(purse,Vector3(.087*side,-.16,.106),Vector3(.127*side,-.29,.167),.012,rawhide)
		host._bar(purse,Vector3(.127*side,-.29,.167),Vector3(.074*side,-.463,.114),.012,rawhide)
	host._disc(purse,.056,.018,brass,Vector3(0,-.318,.196),8).rotation.x = PI*.5
	mouth = host._pivot(purse,Vector3(0,-.496,0))
	host._rim(mouth,.108,.016,brass,Vector3.ZERO)
	host._rim(mouth,.121,.014,strap,Vector3.DOWN*.042)
	purse.position = Vector3(.9,.867,-.92)

# A four-component section gives radius, height, heel and toe. The two
# lasts are mirrored at the arch. The front of the toe turns up off the table.
func _ring(s: Vector4, side: int, ankle:=false) -> PackedVector3Array:
	var row := PackedVector3Array()
	for i in N:
		var a := TAU*i/N
		var x := sin(a)
		var z := cos(a)
		var u := .5+.5*z
		var y := s.y
		if ankle:
			y += .016*sin(a*2.+.63*side)+.024*z
			x *= 1.+.027*sin(3.*a+side*.74)
		else:
			x = signf(x)*pow(absf(x),.78)
			x *= .81+.19*smoothstep(.34,.74,u)-.129*exp(-pow((u-.41)*7.,2.))
			x += .073*side*sin(u*PI*1.62)
			y += .046*smoothstep(.747,1.,u)
		row.append(Vector3(s.x*x,y,lerpf(s.z,s.w,u)))
	return row

func _loft(boot: Node3D, rows: Array, mat: Material) -> void:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	for j in rows.size():
		for i in N:
			var b := j*N+i
			var c := j*N+(i+1)%N
			var along: Vector3 = rows[j][(i+1)%N]-rows[j][(i+N-1)%N]
			var rise: Vector3 = rows[mini(j+1,rows.size()-1)][i]-rows[maxi(j-1,0)][i]
			vertices.append(rows[j][i])
			normals.append(along.cross(rise).normalized())
			if j>0:
				indices.append_array(PackedInt32Array([b-N,b,c,b-N,c,c-N]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	host._piece(boot,mesh,mat,Vector3.ZERO)

func _boot(k: int, side: int) -> void:
	var boot: Node3D = host._pivot(pairs[k],Vector3(side*.344,0,.028*side))
	boot.rotation.y = side*.12
	var hide := chestnut if k==0 else oxblood
	var floor_y := .006 if k==0 else .042
	var under := _ring(Vector4(.28,floor_y,-.345,.728),side)
	var center := PackedVector3Array()
	for p in under:
		center.append(Vector3(p.x*.005,floor_y,p.z*.005))
		soles[k].append(boot.transform*p)
	_loft(boot,[center,under,_ring(Vector4(.302,floor_y+.026,-.36,.747),side),
		_ring(Vector4(.302,.105,-.36,.747),side)],lining)
	if k==1:
		for i in range(0,N,2):
			var pin := Vector3(under[i].x*.82,under[i].y-.022,under[i].z*.86+.026)
			host._disc(boot,.038,.04,stud,pin,6)
			soles[k].append(boot.transform*(pin+Vector3.DOWN*.02))
		for j in 4:
			host._block(boot,Vector3(.238,.031,.041),Vector3(0,.028,.176+j*.115),iron)
	var edge := _ring(Vector4(.308,.124,-.365,.75),side)
	_loft(boot,[_ring(Vector4(.301,.1,-.36,.747),side),edge,
		_ring(Vector4(.294,.147,-.351,.739),side)],rawhide if k==0 else strap)
	for i in range(0,N,2):
		host._bar(boot,edge[i],edge[i+1],.009,thread if k==0 else brass)
	var neck := _ring(Vector4(.224,.491,-.301,.207),side,true)
	_loft(boot,[_ring(Vector4(.269,.129,-.321,.692),side),
		_ring(Vector4(.291,.175,-.338,.731),side),
		_ring(Vector4(.281,.247,-.327,.697),side),
		_ring(Vector4(.264,.299,-.314,.584),side),
		_ring(Vector4(.242,.33,-.299,.419),side),
		_ring(Vector4(.225,.394,-.302,.281),side),neck],hide)
	# Ridged leather above the instep and a rolled edge around the empty shaft.
	var rim := .661 if k==0 else 1.08
	var top := _ring(Vector4(.281,rim,-.354,.198),side,true)
	var folds := [neck,_ring(Vector4(.238,.519,-.311,.201),side,true),
		_ring(Vector4(.217,.552,-.292,.165),side,true)]
	if k==1:
		folds.append(_ring(Vector4(.242,.61,-.302,.193),side,true))
		folds.append(_ring(Vector4(.22,.68,-.294,.17),side,true))
		folds.append(_ring(Vector4(.244,.84,-.32,.189),side,true))
	folds.append(top)
	_loft(boot,folds,hide)
	var inner := _ring(Vector4(.226,rim+.008,-.302,.155),side,true)
	_loft(boot,[_ring(Vector4(.29,rim-.081,-.358,.204),side,true),top,
		_ring(Vector4(.265,rim+.026,-.351,.188),side,true),inner],strap if k==0 else rawhide)
	_loft(boot,[inner,_ring(Vector4(.212,rim-.142,-.287,.137),side,true),
		_ring(Vector4(.002,rim-.169,-.07,-.066),side,true)],lining)
	if k==0:
		_laces(boot)
	else:
		_armour(boot,side)

func _laces(boot: Node3D) -> void:
	var points := [Vector3(.109,.352,.393),Vector3(.095,.424,.271),
		Vector3(.098,.518,.216),Vector3(.119,.606,.189)]
	for side: int in [-1,1]:
		for i in points.size():
			var p: Vector3 = points[i]
			p.x *= side
			host._stone(boot,p,.026,brass)
			if i>0:
				var other: Vector3 = points[i-1]
				other.x *= -side
				host._bar(boot,p,other,.014,thread)
				other.x *= -1.
				host._bar(boot,p,other,.019,strap)
		var knot := Vector3(0,.601,.215)
		var bow := Vector3(side*.17,.67,.251)
		var loop := Vector3(side*.159,.595,.268)
		host._bar(boot,knot,bow,.013,thread)
		host._bar(boot,bow,loop,.013,thread)
		host._bar(boot,knot,loop,.013,thread)
		host._bar(boot,knot,Vector3(.16*side,.447+.041*side,.297),.012,thread)
	host._stone(boot,Vector3(0,.601,.215),.034,rawhide)

func _armour(boot: Node3D, side: int) -> void:
	# Curved cap follows the front third of the vamp, including its toe spring.
	var bands := []
	for section: Vector4 in [Vector4(.295,.15,-.337,.744),Vector4(.308,.212,-.341,.74),
			Vector4(.294,.273,-.337,.694),Vector4(.275,.301,-.314,.585),
			Vector4(.256,.328,-.3,.478)]:
		var arc := _ring(section,side)
		for i in N:
			arc[i].z = maxf(.411,arc[i].z)
			if i>9 and i<N-9: arc[i].x = arc[i].x*.72
		bands.append(arc)
	_loft(boot,bands,iron)
	for i in range(-8,9,2):
		host._stone(boot,bands[1][posmod(i,N)],.022,stud)
	for j in 2:
		var y := .611+.231*j
		var r := .253+.013*j
		_loft(boot,[_ring(Vector4(r,y-.067,-.327,.219),side,true),
			_ring(Vector4(r+.012,y,-.348,.227),side,true),
			_ring(Vector4(r,y+.065,-.334,.223),side,true)],strap)
		var buckle: Node3D = host._pivot(boot,Vector3(side*.062,y+.022,.227))
		buckle.rotation.y = side*.218
		for signum: int in [-1,1]:
			host._block(buckle,Vector3(.212,.028,.036),Vector3(0,signum*.074,0),brass)
			host._block(buckle,Vector3(.03,.156,.036),Vector3(signum*.089,0,0),brass)
			host._stone(boot,Vector3(.201*signum,y+.015,.123),.023,stud)
		host._bar(buckle,Vector3(-.082,0,.023),Vector3(.027,0,.025),.016,brass)
