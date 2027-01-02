extends "res://scripts/qa/table_3d_folio_mesh.gd"
## The hero books stay in a single draw. Keep UV in local binding metres,
## including through the turn, so the baked contact field follows the castings.
# The two mounts and their taper are fixed in cabinet-local space. Share only
# immutable data across returns to the room. Every room keeps its own focus.
var cache: Dictionary = {}
var _mount := Transform3D.IDENTITY

# The board is portrait format. Place each casting separately so round
# bezels and the three seals retain their original aspect ratio.
func _fitting(at: Vector2,seat: Vector2,size: float) -> void:
	var offset := seat-at*size
	_local=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size),
		Vector3(offset.x,offset.y,0.023*(1.0-size)))
	frame=_mount*_local

const FIELD := "res://assets/table_3d/runtime/folio_contact.bin"
const TILE := 640

func begin() -> void:
	if not cache.has("mesh"):
		super.begin()
	else:
		cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func seal(source: String) -> void:
	if not cache.has("mesh"):
		brush.index()
		super.seal(source)
		cache["mesh"] = mesh
	else:
		mesh = cache["mesh"]
		finish.shader = Shader.new()
		finish.shader.code = source
		material_override = finish
	if not cache.has("field") and FileAccess.file_exists(FIELD):
		var bytes := FileAccess.get_file_as_bytes(FIELD).decompress(2*TILE*TILE,FileAccess.COMPRESSION_ZSTD)
		if bytes.size()==2*TILE*TILE:
			var texture := Image.create_from_data(TILE*2,TILE,false,Image.FORMAT_L8,bytes)
			texture.generate_mipmaps()
			cache["field"] = ImageTexture.create_from_image(texture)
	if cache.has("field"):
		finish.set_shader_parameter("relief_map",cache["field"])

func bind_book(squad: bool, mount: Transform3D, fit: Callable) -> void:
	if cache.has("mesh"): return
	_mount=mount
	_local=Transform3D.IDENTITY
	frame = mount
	_squad = squad
	_fit = fit
	_binding()
	if squad:
		_fitting(ARMS,Vector2(-0.018,0.634),0.59)
		_armorial()
	else:
		_fitting(POLE,Vector2(0.0,0.557),0.596)
		_astrolabe()
	_fit = Callable()

# Silk exits between two gatherings, clears the board and drapes over the shelf.
func _bookmark() -> void:
	var path := PackedVector2Array([Vector2(0.034,-0.071),Vector2(-0.029,-0.071),
		Vector2(-0.047,-0.056),Vector2(-0.061,0.017),Vector2(-0.077,0.087),
		Vector2(-0.093,0.117),Vector2(-0.127,0.137),Vector2(-0.196,0.164),Vector2(-0.303,0.184)])
	var previous := PackedVector3Array()
	for i: int in range(path.size()):
		var t := float(i)/(path.size()-1)
		var row := PackedVector3Array()
		for j: int in range(9):
			var u := j*0.25-1.0
			var x := (0.076 if _squad else -0.064)+0.045*u+0.017*sin(t*4.0)
			var notch := 0.032*(1.0-absf(u)) if i==path.size()-1 else 0.0
			row.append(Vector3(x,path[i].x+notch,path[i].y+0.005*t*sin(4.0*u+t)))
		if i>0:
			for j: int in range(8):
				face(previous[j+1],previous[j],row[j],row[j+1],SILK,1.48 if j in [0,7] else 1.0)
		previous=row

func _binding() -> void:
	var board := PackedVector2Array()
	var middle := Vector2(0,HEIGHT*0.5)
	for j: int in range(4):
		var angle := PI*0.5*j
		var corner := Vector2.from_angle(angle+PI*0.25).sign()*Vector2(0.311,HEIGHT*0.5-0.026)
		for i: int in range(5):
			board.append(corner+Vector2.from_angle(angle+i*PI/8.0)*0.026)
	_die(middle,board,PackedVector2Array([Vector2(0.0,-0.198),Vector2(0.972,-0.198),Vector2(1,-0.191),
		Vector2(1,-0.168),Vector2(0.985,-0.156),Vector2(0,-0.156)]),LEATHER,0.78)
	# Individual folded signatures. Their outer cuts vary slightly in
	# depth, with a recessed fold between adjacent bundles of paper.
	var gathered := PackedVector2Array()
	for i: int in range(11):
		var depth := lerpf(-0.158,-0.02,i/11.0)
		var cut := 0.954-0.011*sin(PI*i/11.0)+0.004*sin(i*2.4)
		gathered.append(Vector2(cut-0.007,depth))
		gathered.append(Vector2(cut,depth+0.0025))
		gathered.append(Vector2(cut-0.001,depth+0.0108))
	gathered.append(Vector2(0.947,-0.020))
	_die(middle,board,gathered,FORE_EDGE)
	_die(middle,board,PackedVector2Array([Vector2(0.944,-0.021),Vector2(0.99,-0.021),Vector2(1,-0.013),
		Vector2(1,0.005),Vector2(0.989,0.015),Vector2(0.968,0.021),Vector2(0.947,0.026),Vector2(0.928,0.021),
		Vector2(0.842,0.021),Vector2(0.824,0.017),Vector2(0.796,0.024),Vector2(0,0.024)]),LEATHER)
	_spine()
	_bookmark()
	# Loose stitches follow the rolled board lip, stopping at the fittings.
	for side: float in [-1,1]:
		for i: int in range(10):
			var start := Vector2(-0.209+i*0.043,0.5045+side*0.471)
			_leaf(start,start+Vector2(0.027,0.001*side),0.074,0.024,0.0038,FORE_EDGE,0.94)
		for i: int in range(14):
			if _squad and side>0 and i in [5,6,7,8]: continue
			var start := Vector2(side*0.306,0.207+i*0.043)
			_leaf(start,start+Vector2(0.001*side,0.026),-0.064,0.024,0.0038,FORE_EDGE,0.94)
	for sign_x: float in [-1,1]:
		for sign_y: float in [-1,1]:
			var signs := Vector2(sign_x,sign_y)
			_fitting(Vector2(0,0.5045)+signs*Vector2(0.505,0.439),
				Vector2(0,0.5045)+signs*Vector2(0.289,0.455),0.65)
			_corner(signs)

func _spine() -> void:
	# Headcaps, rounded cords, twin collars and a blind-tooled centre panel.
	var shape := PackedVector2Array([Vector2(0,0),Vector2(0,0.098),
		Vector2(0.008,0.114),Vector2(0.021,0.118),Vector2(0.033,0.111),Vector2(0.047,0.108)])
	for y: float in [0.105,0.293,0.714,0.902]:
		for knot: Vector2 in [Vector2(-0.051,0.108),Vector2(-0.034,0.105),Vector2(-0.023,0.115),
				Vector2(-0.014,0.124),Vector2(0,0.129),Vector2(0.014,0.124),Vector2(0.023,0.115),
				Vector2(0.034,0.105),Vector2(0.051,0.108)]:
			shape.append(knot+Vector2(y,0))
		for s: float in [-1,1]:
			var offset := Vector2(y+0.026*s,0)
			_wrap(PackedVector2Array([offset+Vector2(-0.008,0.108),offset+Vector2(-0.005,0.12),
				offset+Vector2(0,0.121),offset+Vector2(0.005,0.12),offset+Vector2(0.008,0.108)]),BRASS)
	shape.append_array(PackedVector2Array([Vector2(0.96,0.108),Vector2(0.982,0.116),
		Vector2(0.997,0.115),Vector2(HEIGHT,0.102),Vector2(HEIGHT,0)]))
	_wrap(shape,SPINE)
	# The relief follows the curved back instead of facing the camera.
	var saved := frame
	_local = Transform3D(Basis(Vector3.UP,-0.82),Vector3(-0.323,0,-0.091))
	frame *= _local
	for y: float in [0.192,0.5035,0.806]:
		var center := Vector2(0,y)
		var r := 0.044 if y>0.3 and y<0.7 else 0.032
		_die(center,_circle(4),PackedVector2Array([Vector2(r,0.095),Vector2(r,0.112),
			Vector2(r*0.78,0.119),Vector2(0,0.119)]),BRASS,1.22)
		_pin(center,r*0.45,0.119,GOLD if _squad else STEEL)
	frame = saved
	_local = Transform3D.IDENTITY

func _wrap(section: PackedVector2Array,kind: int) -> void:
	var center := Vector3(-0.323,0,-0.091)
	var prev := PackedVector3Array()
	var last := PackedVector3Array()
	for i: int in range(section.size()):
		var delta := (section[i]-section[maxi(i-1,0)]).normalized()
		delta += (section[mini(i+1,section.size()-1)]-section[i]).normalized()
		var slope := delta.normalized()
		var line := PackedVector3Array()
		var norms := PackedVector3Array()
		for j: int in range(21):
			var ray := Vector3.BACK.rotated(Vector3.UP,0.24-j*0.181)
			line.append(center+ray*section[i].y+Vector3.UP*section[i].x)
			norms.append(frame.basis*(ray*slope.x-Vector3.UP*slope.y))
		if i>0: _band(last,line,prev,norms,kind,1.02,false)
		last = line
		prev = norms

func _corner(signs: Vector2) -> void:
	# Lobed gilt chapes for the register, split lance tips for the archive.
	var seat := Vector2(0,HEIGHT*0.5)+signs*Vector2(0.505,0.439)
	var shape := PackedVector2Array()
	var half := [Vector2(0.044,0.044),Vector2(0.058,0.023),Vector2(0.058,-0.102),
		Vector2(0.041,-0.143),Vector2(0.021,-0.097),Vector2(0.024,-0.072),
		Vector2(0.005,-0.041),Vector2(-0.013,-0.038),Vector2(-0.041,-0.041)]
	if not _squad:
		half = [Vector2(0.045,0.045),Vector2(0.058,0.020),Vector2(0.057,-0.115),
			Vector2(0.028,-0.076),Vector2(0.021,-0.029),Vector2(-0.018,-0.047),Vector2(-0.066,-0.066)]
	for v: Vector2 in half:
		shape.append(signs*v)
	for i: int in range(half.size()-2,0,-1):
		shape.append(signs*Vector2(half[i].y,half[i].x))
	_die(seat,shape,PackedVector2Array([Vector2(1,0.019),Vector2(1,0.03),Vector2(0.84,0.04),
		Vector2(0,0.04)]),BRASS,0.91)
	_die(seat,_circle(12),PackedVector2Array([Vector2(0.034,0.039),Vector2(0.03,0.046),
		Vector2(0,0.046)]),STEEL,0.60)
	_pin(seat,0.022,0.046,GOLD,1.16)
	for delta: Vector2 in [Vector2(0.036,-0.084),Vector2(-0.084,0.036)]:
		_pin(seat+delta*signs,0.008,0.037,GOLD)

	for flip: bool in [false,true]:
		var along := Vector2(-signs.x,0) if flip else Vector2(0,-signs.y)
		var inside := Vector2(0,-signs.y) if flip else Vector2(-signs.x,0)
		var base := seat+along*0.062-inside*0.034
		_vine(base,base+along*0.15,base+along*0.158+inside*0.071,
			base+along*0.067+inside*0.084,0.030,0.0075,BRASS,1.18)
		_leaf(base+along*0.068,base+along*0.157+inside*0.092,0.23*along.cross(inside),
			0.03,0.02,GOLD if _squad else BRASS,0.98)
		_pin(base+along*0.068+inside*0.084,0.012,0.026,BRASS,1.44)
	_leaf(seat-signs*0.026,seat-signs*(0.123 if _squad else 0.151),0.0,0.036,0.023,BRASS,1.21)

func _armorial() -> void:
	# A rolled edge with a narrow dark channel separates the raised
	# escutcheon from the smooth enamel and the chased central cross.
	var shield := PackedVector2Array()
	var edge := [Vector2(0,0.263),Vector2(0.047,0.238),Vector2(0.102,0.222),
		Vector2(0.158,0.219),Vector2(0.203,0.221),Vector2(0.252,0.235),
		Vector2(0.255,0.216),Vector2(0.244,0.091),Vector2(0.242,0.025),
		Vector2(0.232,-0.031),Vector2(0.212,-0.079),Vector2(0.18,-0.12),
		Vector2(0.136,-0.159),Vector2(0.073,-0.205),Vector2(0,-0.259)]
	for v: Vector2 in edge: shield.append(v)
	for i: int in range(edge.size()-2,0,-1):
		shield.append(Vector2(-edge[i].x,edge[i].y))
	_die(ARMS,shield,PackedVector2Array([Vector2(1.072,0.023),Vector2(1.065,0.045),
		Vector2(1.024,0.053),Vector2(0,0.053)]),BRASS,0.58)
	_die(ARMS,shield,PackedVector2Array([Vector2(1.034,0.048),Vector2(1.011,0.064),
		Vector2(0.985,0.066),Vector2(0.958,0.059),Vector2(0.878,0.061),
		Vector2(0.856,0.072),Vector2(0.83,0.072),Vector2(0.823,0.061)]),GOLD,1.13)
	_die(ARMS,shield,PackedVector2Array([Vector2(0.834,0.055),Vector2(0.827,0.065),
		Vector2(0.762,0.071),Vector2(0.56,0.083),Vector2(0.3,0.089),Vector2(0,0.091)]),ENAMEL)
	for i: int in range(shield.size()):
		var a := shield[i-1]*0.921
		var b := shield[i]*0.921
		if i%2==0: _pin(ARMS+b,0.009,0.061,BRASS,1.25)
		if a.distance_to(b)>0.082: _pin(ARMS+a.lerp(b,0.5),0.0075,0.061,BRASS,1.17)

	# Pair of swept, ribbed laurel sprays tied under the point of the shield.
	for s: float in [-1,1]:
		var a := ARMS+Vector2(s*0.024,-0.282)
		var b := ARMS+Vector2(s*0.39,-0.216)
		var c := ARMS+Vector2(s*0.257,0.081)
		var d := ARMS+Vector2(s*0.327,0.204)
		_vine(a,b,c,d,0.032,0.008,BRASS,1.06,false,18)
		for j: int in range(8):
			var u := 0.046+j*0.113
			var stalk := a.bezier_interpolate(b,c,d,u)
			var tangent := a.bezier_derivative(b,c,d,u).normalized()
			var tip := stalk+tangent*(0.077+0.029*sin(PI*u))+tangent.orthogonal()*s*0.056
			var hue := 0.81+0.19*sin(2.7*j)
			_leaf(stalk,tip,-0.175*s,0.039,0.023,GOLD,hue)
			_leaf(stalk,stalk+tangent*0.074-tangent.orthogonal()*s*0.019,0.17*s,0.042,0.013,BRASS,1.37)
		_pin(a,0.014,0.029,GOLD)

	var heart := ARMS+Vector2(0,0.056)
	var cross_shape := PackedVector2Array()
	for i: int in range(4):
		var reach := 0.18 if i!=3 else 0.24
		if i==1: reach = 0.128
		for v: Vector2 in [Vector2(0.038,-0.038),Vector2(reach-0.058,-0.029),
				Vector2(reach-0.016,-0.043),Vector2(reach,-0.059),Vector2(reach,0.059),
				Vector2(reach-0.016,0.043),Vector2(reach-0.058,0.029)]:
			cross_shape.append(v.rotated(PI*0.5*i))
	_die(heart,cross_shape,PackedVector2Array([Vector2(1,0.066),Vector2(1,0.094),
		Vector2(0.947,0.103),Vector2(0.907,0.103),Vector2(0.888,0.101),
		Vector2(0.84,0.105),Vector2(0,0.109)]),GOLD,1.17)
	for i: int in range(4):
		var v := Vector2.from_angle(i*PI*0.5)
		var extent := 0.163 if i%2==0 else (0.113 if i==1 else 0.219)
		_leaf(heart+v*0.053,heart+v*extent,0,0.108,0.013,BRASS,1.33)
		for s: float in [-1,1]:
			_pin(heart+v*extent+s*v.orthogonal()*0.031,0.0065,0.103,BRASS)
	_die(heart,_circle(4),PackedVector2Array([Vector2(0.085,0.1),Vector2(0.076,0.119),
		Vector2(0,0.119)]),BRASS,1.17)
	_jewel(heart,0.049,0.118,RUBY,8)
	_fitting(Vector2(0,0.207),Vector2(0,0.226),0.56)
	for i: int in range(3):
		_medallion(Vector2((i-1)*0.299,0.207),i==0)
	_local=Transform3D.IDENTITY
	frame=_mount
	_clasp()

func _clasp() -> void:
	# A bent return, not two intersecting boards. The strap wraps over
	# the front lip and turns back onto the rear cover.
	var turn := [Vector2(0.418,0.054),Vector2(0.501,0.042),Vector2(0.551,0.043),
		Vector2(0.578,0.031),Vector2(0.593,0.007),Vector2(0.594,-0.176),
		Vector2(0.587,-0.197),Vector2(0.566,-0.209),Vector2(0.460,-0.21)]
	for i: int in range(1,turn.size()):
		var a: Vector2 = turn[i-1]
		var b: Vector2 = turn[i]
		var p := Vector3(a.x*0.59,0.446,a.y)
		var q := Vector3(b.x*0.59,0.446,b.y)
		var lip := Vector3.UP*0.044
		var offset := (q-p).normalized().cross(Vector3.UP)*0.016
		face(p-lip,p+lip,q+lip,q-lip,STRAP)
		for s: float in [-1,1]:
			face(p+s*lip,q+s*lip,q+s*lip-offset,p+s*lip-offset,STRAP,0.79)
	_fitting(Vector2(0.426,0.519),Vector2(0.247,0.446),0.64)
	for y: float in [0.465,0.573]:
		_pin(Vector2(0.551,y),0.01,0.043)
	var clasp := Vector2(0.426,0.519)
	_turn(clasp,PackedVector2Array([Vector2(0.096,0.022),Vector2(0.103,0.059),
		Vector2(0.094,0.069),Vector2(0.084,0.064),Vector2(0,0.063)]),BRASS,0.83)
	for i: int in range(6):
		var v := Vector2.from_angle(i*PI/3+PI*0.5)
		_leaf(clasp+v*0.015,clasp+v*0.115,0.0,0.07,0.035,GOLD,1.16)
		_pin(clasp+v.rotated(PI/6)*0.074,0.01,0.066,BRASS,1.38)
	_jewel(clasp,0.043,0.09,RUBY,8)

func _medallion(center: Vector2,gilt: bool) -> void:
	var metal := GOLD if gilt else STEEL
	_turn(center,PackedVector2Array([Vector2(0.130,0.022),Vector2(0.135,0.034),
		Vector2(0.132,0.051),Vector2(0.127,0.056),Vector2(0.12,0.055),
		Vector2(0.117,0.046),Vector2(0.109,0.044),Vector2(0,0.044)]),BRASS,0.97 if gilt else 0.72,40)
	_turn(center,PackedVector2Array([Vector2(0.109,0.043),Vector2(0.114,0.056),
		Vector2(0.108,0.066),Vector2(0.099,0.068),Vector2(0.092,0.062),
		Vector2(0.079,0.062),Vector2(0.077,0.069),Vector2(0.07,0.073),
		Vector2(0,0.076)]),metal,1.0,40)
	for i: int in range(20):
		var ray := Vector2.from_angle(TAU*i/20)
		_pin(center+ray*0.087,0.0078,0.062,metal,1.44)
		if i%2==0:
			_leaf(center+ray*0.006,center+ray*0.071,0.2,0.076,0.021,metal,1.15)
	_turn(center,PackedVector2Array([Vector2(0.043,0.07),Vector2(0.039,0.094),
		Vector2(0.028,0.109),Vector2(0.016,0.116),Vector2(0,0.118)]),metal,1.14,22)

func _astrolabe() -> void:
	# Dark recessed limb with turned rails on both edges. The eight raised
	# bridges carry the rhumb points and join the outer graduations.
	_turn(POLE,PackedVector2Array([Vector2(0.293,0.02),Vector2(0.291,0.037),
		Vector2(0.285,0.046),Vector2(0.275,0.042),Vector2(0.273,0.032),
		Vector2(0.213,0.031),Vector2(0.209,0.044),Vector2(0.199,0.043),
		Vector2(0.196,0.023)]),BRASS,0.98,64)
	_turn(POLE,PackedVector2Array([Vector2(0.258,0.031),Vector2(0.254,0.04),
		Vector2(0.246,0.044),Vector2(0.226,0.044),Vector2(0.22,0.041),
		Vector2(0.217,0.031)]),BRASS,1.14,64)
	_turn(POLE,PackedVector2Array([Vector2(0.179,0.023),Vector2(0.177,0.033),
		Vector2(0.173,0.038),Vector2(0.167,0.035),Vector2(0.164,0.023)]),GOLD,0.79,48)
	for i: int in range(32):
		var v := Vector2.from_angle(i*PI/16)
		if i%4:
			_pin(POLE+v*0.266,0.0055,0.033,GOLD,1.1)
			if i%2==0:
				_leaf(POLE+v*0.135,POLE+v*0.222,0,0.033,0.014,BRASS,1.22)
			continue
		var major := i%8==0
		var reach := 0.389 if major else 0.252
		var base := 0.060 if major else 0.043
		var point := POLE+v*reach
		var root := POLE+v*0.068
		var crown := 0.119 if major else 0.096
		var heel := _raise(root,crown)
		var tip := _raise(point,0.053)
		for s: float in [-1,1]:
			var value := (1.34 if s>0 else 0.74)*(1.0 if major else 0.89)
			var border := v.orthogonal()*s*base
			var a := _raise(root+border,0.06)
			var b := _raise(root+v*(reach-0.068)*0.37+border*0.49,0.056)
			var knee := _raise(root+v*(reach-0.068)*0.37,0.076 if major else 0.068)
			face(a,b,knee,heel,GOLD,value)
			face(b,tip,knee,knee,GOLD,value)
			face(a,b,b-Vector3.BACK*0.029,a-Vector3.BACK*0.029,BRASS,0.68)
			face(b,tip,tip-Vector3.BACK*0.029,b-Vector3.BACK*0.029,BRASS,0.65)
			if major:
				rod(a,b,0.0045,BRASS,1.34)
				rod(b,tip,0.0038,GOLD,1.07)
		var bearing := POLE+v*(0.404 if major else 0.318)
		var r := 0.037 if major else 0.026
		_turn(bearing,PackedVector2Array([Vector2(r,0.022),Vector2(r,0.034),
			Vector2(r*0.8,0.045),Vector2(0,0.045)]),BRASS,0.96,14)
		_pin(bearing,r*0.55,0.045,GOLD,1.11)
		if not major:
			for s: float in [-1,1]:
				var wing := s*v.orthogonal()
				_leaf(bearing,bearing+v*0.089+wing*0.021,-0.21*s,0.031,0.012,BRASS,1.38)
	# A single sculpted north finial breaks the rotational symmetry.
	for s: float in [-1,1]:
		var foot := POLE+Vector2(0,0.365)
		_vine(foot,foot+Vector2(s*0.115,0.047),foot+Vector2(s*0.049,0.099),
			foot+Vector2(s*0.043,0.049),0.043,0.008,GOLD,0.96)
		_leaf(foot+Vector2(s*0.018,-0.004),foot+Vector2(s*0.089,0.101),s*0.19,0.035,0.022,BRASS,1.31)
	_leaf(POLE+Vector2(0,0.399),POLE+Vector2(0,0.487),0,0.049,0.024,GOLD,1.12)
	_turn(POLE,PackedVector2Array([Vector2(0.105,0.031),Vector2(0.111,0.087),
		Vector2(0.105,0.103),Vector2(0.094,0.109),Vector2(0.088,0.106),
		Vector2(0.085,0.115),Vector2(0,0.125)]),BRASS,1.06,40)
	for i: int in range(16):
		_pin(POLE+Vector2.from_angle(i*PI/8)*0.094,0.009,0.106,GOLD)
	_jewel(POLE,0.071,0.12,BERYL,14)
	_fitting(STAMP,Vector2(0.167,0.205),0.64)
	_seal()

func _seal() -> void:
	for s: float in [-1,1]:
		var line := Vector2(-0.81 if s<0 else 0.31,-1.0).normalized()
		var across := Vector2(-line.y,line.x)
		var prev := PackedVector3Array()
		for i: int in range(8):
			var u := i/7.0
			var row := PackedVector3Array()
			for j: int in range(9):
				var x := j/4.0-1.0
				var drop := u*(0.227-0.025*(1.0-absf(x)))
				var v := STAMP+line*drop+across*(s*0.021+x*0.046+0.006*sin(TAU*u))
				var fold := (0.016+0.012*cos(4.3*x+u*2.6))*u
				row.append(_raise(v,0.03+fold+0.004*absf(x)))
			if i>0:
				for j: int in range(8):
					face(prev[j],prev[j+1],row[j+1],row[j],SILK,1.34 if j==0 or j==7 else 0.9)
			prev = row
	# Each section has a separate eccentricity and height. The liquid rim
	# undulates around a circular depression left by the signet.
	var profile := [Vector3(0.152,0.024,1),Vector3(0.158,0.034,1),Vector3(0.157,0.046,1),
		Vector3(0.15,0.064,0.99),Vector3(0.14,0.078,0.92),Vector3(0.13,0.087,0.74),
		Vector3(0.121,0.087,0.35),Vector3(0.114,0.082,0.1),Vector3(0.112,0.071,0),
		Vector3(0.107,0.067,0),Vector3(0.103,0.069,0),Vector3(0.10,0.078,0),
		Vector3(0.095,0.079,0),Vector3(0.091,0.068,0),Vector3(0.087,0.066,0)]
	var last := PackedVector3Array()
	var prev := PackedVector3Array()
	for i: int in range(profile.size()):
		var row := PackedVector3Array()
		var norms := PackedVector3Array()
		var p: Vector3 = profile[i]
		var step: Vector3 = profile[mini(i+1,profile.size()-1)]-profile[maxi(0,i-1)]
		for j: int in range(80):
			var a := TAU*j/80
			var swell := 0.067*sin(5*a)+0.045*cos(7*a+0.5)+0.017*cos(13*a)
			var ray := Vector2.from_angle(a)
			var r := p.x*(1.0+p.z*swell)
			var z := p.y+0.008*p.z*sin(4*a+0.3*i)+0.004*p.z*cos(9*a)
			row.append(_raise(STAMP+ray*r,z))
			norms.append(frame.basis*_raise(ray*step.y,-step.x).normalized())
		if i>0: _band(last,row,prev,norms,WAX,1.05)
		last = row
		prev = norms
	_die(STAMP,_circle(80),PackedVector2Array([Vector2(0.088,0.066),Vector2(0,0.066)]),WAX,0.8)
	var signet := PackedVector2Array()
	for i: int in range(16):
		var v := Vector2.from_angle(i*PI/8)
		signet.append(v*(0.031 if i%2 else (0.084 if i%4==0 else 0.065)))
	_die(STAMP,signet,PackedVector2Array([Vector2(1,0.065),Vector2(0.93,0.076),
		Vector2(0.49,0.081),Vector2(0,0.086)]),WAX,1.44)
	_turn(STAMP,PackedVector2Array([Vector2(0.024,0.079),Vector2(0.021,0.093),
		Vector2(0.016,0.094),Vector2(0,0.089)]),WAX,1.06,20)
	for i: int in range(8):
		_pin(STAMP+Vector2.from_angle((i+0.5)*PI/4)*0.072,0.006,0.066,WAX,1.22)
	for dot: Vector2 in [Vector2(-0.151,0.033),Vector2(0.103,0.111),Vector2(-0.129,-0.103)]:
		_pin(STAMP+dot,0.019,0.024,WAX,1.06)

const MATERIAL := """
shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float hours;
uniform float night;
uniform vec2 focus;
uniform vec3 hinges;
uniform float rise;
varying float interest;
uniform vec3 candle;
uniform sampler2D relief_map : hint_default_white, filter_linear_mipmap, repeat_disable;
varying vec3 p;
varying vec3 normal_case;
varying vec3 to_eye;
float hash(vec2 k){
	vec3 a=fract(k.xyx*vec3(0.1031,0.1030,0.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float grain(vec2 k){
	vec2 i=floor(k);
	vec2 u=fract(k);
	u=u*u*(3.0-2.0*u);
	return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),u.x),u.y);
}
float roll(float d,float w){return exp(-d*d*w);}
// Fade small tooled details instead of flashing thin lines at table scale.
float impression(float d,float half_width,float pixel){
	float pad=max(0.0006,pixel*0.62);
	return 1.0-smoothstep(half_width-pad,half_width+pad,abs(d));
}

// Gilt rules and intaglio are filtered by the projected size of the book.
float linework(float d,float width,float px){
	return min(1.0,2.0*width/px)*impression(d,width,px);
}
float ellipse(vec2 d,vec2 radii,float width,float px){
	return linework((length(d/radii)-1.0)*min(radii.x,radii.y),width,px);
}
float cuts(vec2 d,float count,float inner,float outer,float width,float px){
	float r=length(d);
	float a=atan(d.y,d.x+0.00001);
	return linework(r*sin(count*0.5*a)*2.0/count,width,px)
		*smoothstep(inner-px,inner+px,r)*(1.0-smoothstep(outer-px,outer+px,r));
}
float gilding(vec2 q,vec2 delta,float squad,float px){
	vec2 edge=vec2(0.337,0.5045)-abs(q-vec2(0.0,0.5045));
	float border=min(edge.x,edge.y);
	float fillet=linework(border-0.033,0.004,px)+linework(border-0.044,0.0014,px);
	fillet+=linework(border-0.080,0.002,px);
	// Repeated blind stamps terminate under the chapes.
	float along=edge.x<edge.y?q.y+0.007:q.x;
	float tooth=abs(fract(along/0.057+0.5)-0.5)*0.057;
	fillet+=0.71*linework(abs(border-0.066)+tooth-0.015,0.0026,px);
	// Paired leaf scrolls pressed in each corner.
	vec2 e=edge-vec2(0.11);
	float arc=ellipse(e-vec2(0.029,0.066),vec2(0.029,0.066),0.0029,px);
	arc+=ellipse(e.yx-vec2(0.029,0.066),vec2(0.029,0.066),0.0029,px);
	arc+=ellipse(e-vec2(0.076),vec2(0.028),0.003,px);
	arc+=linework(abs(e.x-e.y)+abs(e.x+e.y-0.15)-0.026,0.0034,px);
	float r=length(delta);
	float decoration=0.0;
	if(squad>0.5){
		vec2 fan=delta*vec2(1.0,1.13);
		decoration=cuts(fan,72.0,0.224,0.33,0.0014,px)+cuts(fan,24.0,0.232,0.349,0.0025,px);
		decoration*=smoothstep(0.097,0.129,border)*smoothstep(0.321,0.4,q.y);
		decoration+=linework(length(vec2(abs(abs(q.x)-0.084)-0.084,q.y-0.226))-0.081,0.003,px);
	}else{
		vec2 orbit=vec2(delta.x+delta.y,delta.x-delta.y)*0.7071;
		decoration=ellipse(orbit,vec2(0.394,0.174),0.0022,px);
		decoration+=ellipse(orbit,vec2(0.174,0.394),0.0022,px);
		decoration+=0.72*cuts(delta,64.0,0.275,0.291,0.0021,px);
		decoration+=cuts(delta,16.0,0.274,0.31,0.003,px);
		decoration+=linework(r-0.313,0.0024,px)+linework(r-0.181,0.002,px);
		decoration+=cuts(delta,32.0,0.111,0.172,0.0017,px);
	}
	return min(1.0,fillet+arc+decoration);
}
void vertex(){
	float upper=step(1.0,UV.x);
	vec2 binding=vec2(upper,1.0-upper);
	interest=smoothstep(0.0,1.0,dot(binding,focus));
	if(interest>0.0){
		// Undo the linear part of _fit at the two shelf heights before
		// rotating. Reapply it so both ends stay seated on the same rail.
		float taper=0.946-0.074*VERTEX.x;
		vec2 pivot=vec2(dot(binding,hinges.xy),hinges.z);
		vec2 relative=vec2((VERTEX.y-0.116)/taper,VERTEX.z)-pivot;
		float a=rise*interest;
		mat2 turn=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
		vec2 swung=pivot+turn*relative;
		VERTEX.yz=vec2(0.116+taper*swung.x,swung.y);
		NORMAL.yz=turn*NORMAL.yz;
	}
	p=VERTEX;
	normal_case=NORMAL;
	to_eye=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.0)).xyz-p;
}
void fragment(){
	float mat=UV2.x;
	float squad=step(1.0,UV.x);
	vec2 q=UV-vec2(squad*2.0,0.0);
	vec2 d=(q-mix(vec2(0.0,0.557),vec2(-0.018,0.634),squad))/mix(0.596,0.59,squad);
	float px=max(0.0001,max(length(dFdx(q)),length(dFdy(q))));
	// The two square height fields are projected along the binding normal.
	vec2 page=clamp((q+vec2(0.72,0.0))/vec2(1.32,1.01),vec2(0.002),vec2(0.998));
	float ao=texture(relief_map,vec2((page.x+squad)*0.5,page.y)).r;
	float fine=1.0-smoothstep(0.002,0.009,px);
	vec3 eye=normalize(to_eye);
	vec3 n=normalize(normal_case);
	if(dot(n,eye)<0.0) n=-n;
	float t=hours;
	float pulse=0.95+0.091*sin(t*5.83-1.0)+0.067*cos(t*9.37-2.63)+0.042*sin(t*14.2);
	vec3 ray=candle+vec3(0.023*sin(6.3*t),0.039,0.068)-p;
	vec3 l=normalize(ray);
	float fire=pulse*(1.0-0.72*squad)/(1.0+3.6*dot(ray,ray));
	float grain1=grain(q*7.1);
	float cloud=grain(q*16.0+vec2(grain1,0.3));
	float grain2=mix(0.5,grain(q*69.0+cloud),1.0-smoothstep(0.006,0.021,px));
	float pore=mix(0.5,grain(q*277.0+vec2(1.8*grain2,grain1)),fine);
	float tooth=0.65*grain1+0.35*grain2;
	vec3 warm=vec3(1.0,0.517,0.17);
	vec3 moon=mix(vec3(0.68,0.81,1.0),vec3(1.0,0.45,0.25),smoothstep(1.5,4.0,night));
	float view=abs(dot(n,eye));
	float edge=1.0-view;
	float exposure=clamp(0.83+0.19*n.y-0.23*n.x+0.22*n.z,0.34,1.26);
	float flicker=pow(max(0.0,dot(n,normalize(l+eye))),22.0);
	float sky=pow(max(0.0,dot(n,normalize(eye+vec3(-0.26,0.96,0.66)))),19.0);
	float key=pow(max(0.0,dot(n,normalize(eye+vec3(0.71,0.32,0.76)))),14.0);
	vec3 color=vec3(0.0);
	float r=length(d);
	float depth=min(0.337-abs(q.x),0.5045-abs(q.y-0.5045));
	vec2 boss=vec2(abs(abs(q.x)-0.08372)-0.08372,q.y-0.226)/0.56;
	if(mat<1.5){
		vec3 hide=mix(vec3(0.073,0.09,0.108),vec3(0.331,0.036,0.022),squad);
		float wear=smoothstep(0.58,0.88,grain2*0.49+grain1*0.23+0.28*cloud);
		hide*=0.58+0.22*grain1+0.27*cloud+0.19*grain2+0.18*pore;
		float broken=abs(pore-0.5);
		hide*=1.0-0.15*smoothstep(0.14,0.4,broken);
		hide+=vec3(0.052,0.031,0.017)*wear;
		float tooling=0.0;
		if(mat<0.5){
			tooling=gilding(q,d,squad,px);
			float gouge=linework(depth-0.081,0.008,px)+linework(depth-0.029,0.007,px);
			hide*=1.0-0.52*gouge;
			float rim=1.0-smoothstep(0.005,0.035,depth);
			hide+=vec3(0.27,0.14,0.05)*(wear+0.16)*rim;
			hide*=1.0-0.37*roll(q.x+0.298,6000.0);
		}else{
			float cord=abs(abs(q.y-0.5035)-0.3045)-0.094;
			hide*=0.86+0.29*roll(cord,1021.0);
			hide*=1.0-0.41*roll(abs(cord)-0.032,9300.0);
			tooling=linework(abs(cord)-0.044,0.003,px)+linework(cord,0.005,px);
			tooling+=linework(abs(q.y-0.505)+abs(q.x+0.384)*2.0-0.105,0.004,px);
		}
		color=hide*exposure+moon*(0.012+0.045*edge+0.073*sky)*(0.62+pore)+warm*fire*0.14;
		color+=vec3(0.228,0.146,0.101)*key*(0.08+tooth*0.35);
		color=mix(color,vec3(0.779,0.465,0.196)*(0.53+0.39*cloud+0.26*pore),tooling*(0.24+0.43*grain2));
		// Feather the case shadow even when the final mip has merged castings.
		color*=1.0-0.15*roll(depth-0.005,450.0);
	}else if(mat<2.5){
		float pages=grain(vec2(p.y*5.0,(p.z+0.251*q.y)*354.0));
		color=vec3(0.747,0.527,0.29)*(0.54+0.61*pages)*exposure;
	}else if(mat<5.5){
		vec3 brass=vec3(0.551,0.294,0.108);
		vec3 gold=vec3(0.852,0.515,0.163);
		vec3 steel=vec3(0.193,0.176,0.172);
		vec3 metal=mat<3.5?brass:(mat<4.5?gold:steel);
		float polish=0.66+0.18*cloud+0.17*grain2+0.14*pore;
		float brush_marks=mix(0.5,grain(vec2(q.x*81.0,q.y*481.0+q.x*72.0)),fine);
		polish*=0.89+0.19*brush_marks;
		float bounce=0.42+0.31*dot(n,normalize(vec3(-0.5,0.58,0.83)))+0.19*grain1;
		vec3 reflected=reflect(-eye,n);
		float window=roll(reflected.y-0.673,48.0)+0.39*roll(reflected.y+0.19,130.0);
		// Broken window highlights and a darker band reflected off the shelf.
		float sweep=dot(q,vec2(0.82,0.38))+0.23*reflected.x+0.013*(cloud-0.5);
		float gleam=roll(sweep-0.23,59.0)+0.76*roll(sweep+0.20,149.0);
		float hall=0.94-0.41*roll(sweep-0.006,180.0)-0.35*roll(sweep-0.44,243.0);
		color=metal*polish*(bounce+0.16*edge+0.11*key+0.39*fire)*hall;
		color+=mix(vec3(0.42,0.292,0.139),vec3(0.154,0.141,0.129),step(4.5,mat))*gleam*polish;
		color+=mix(vec3(1.0,0.753,0.392),moon,step(4.5,mat))*(0.25*sky+0.17*window+0.054*key+0.17*gleam*sky);
		float glint=pow(sky,3.0)+0.58*pow(key,4.0);
		color+=warm*(fire*flicker*1.34+0.08*edge);
		color+=vec3(0.98,0.88,0.65)*glint*(0.22+0.38*brush_marks);
		color*=1.0-0.23*smoothstep(0.61,0.83,0.55*cloud+0.45*grain2)*(1.0-ao);
		if(squad<0.5){
			float marks=cuts(d,96.0,0.229,0.25,0.0019,px)+cuts(d,32.0,0.218,0.252,0.003,px);
			if(mat<3.5) color*=1.0-0.88*min(1.0,marks);
		}else if(q.y<0.35){
			float dist=length(boss);
			float side_glint=roll(boss.y-0.056+0.36*boss.x,851.0);
			color*=0.90+0.15*boss.y/0.135-0.34*roll(dist-0.08,123487.0)-0.44*roll(dist-0.114,88000.0);
			color+=mix(vec3(0.54,0.372,0.169),vec3(0.19,0.179,0.172),step(4.5,mat))*side_glint*polish*0.51;
		}
	}else if(mat<6.5){
		float pattern=cuts(d,40.0,0.031,0.313,0.002,px);
		color=vec3(0.539,0.042,0.021)*(0.32+0.38*cloud+0.52*roll(r,55.0)+0.24*pattern);
		color+=vec3(0.19,0.074,0.044)*roll(d.y-0.091-0.22*d.x,161.0);
		float relief=min(abs(d.x-0.009),abs(d.y-0.057));
		color*=0.46+0.54*smoothstep(0.022,0.063,relief);
	}else if(mat<8.5){
		vec2 facet=d/0.055;
		if(mat<7.5) facet=q.x>0.19?(q-vec2(0.247,0.446))/0.01856:(d-vec2(0.0,0.063))/0.04;
		vec3 glass=mat<7.5?vec3(0.68,0.027,0.012):vec3(0.047,0.245,0.272);
		float flash=roll(length(facet+vec2(0.33,-0.39)),41.0);
		float caustic=roll(length(facet-vec2(0.08,-0.44)),3.4);
		color=glass*(0.19+0.45*abs(n.x)+0.21*n.y+caustic*1.53);
		color+=vec3(0.98,0.883,0.73)*(0.31*sky+0.24*flicker+0.064*key+0.86*flash);
	}else if(mat<9.5){
		float rim=length((q-vec2(0.167,0.205))/0.64);
		color=vec3(0.386,0.021,0.013)*(0.56+0.29*cloud+0.25*grain2)*exposure;
		color*=1.0-0.68*roll(rim-0.097,30083.0);
		float seal_crease=cuts((q-vec2(0.167,0.205))/0.64,8.0,0.018,0.078,0.003,px);
		color*=0.88+0.39*roll(rim-0.126,1935.0)-0.31*seal_crease;
		color+=vec3(0.23,0.08,0.03)*roll(rim-0.11,52061.0)*(0.28+0.57*cloud);
		color+=vec3(0.447,0.157,0.083)*(0.51*sky+0.57*flicker+0.27*key+0.12*edge);
	}else if(mat<10.5){
		color=(q.y<0.0?vec3(0.56,0.045,0.018):vec3(0.335,0.017,0.024))*(0.76+0.36*cloud+0.23*pore+0.39*sky);
	}else{
		color=vec3(0.225,0.028,0.011)*(0.53+grain2)*exposure;
		color+=warm*linework(abs(q.y-0.446)-0.038,0.003,px)*0.54;
	}
	float emphasis=interest;
	float rim_light=0.73+0.27*smoothstep(0.0,0.156,depth);
	float contact=0.68+0.32*smoothstep(0.0,0.114,q.y);
	float cavity=1.0-ao;
	color*=1.0-cavity*(mat<1.5 ? 0.98 : 0.77);
	color*=UV2.y*contact*rim_light*(1.02+0.089*fire);
	color+=moon*0.035*edge*ao;
	// One passing reflection during the existing, reversible focus swing.
	float strike=roll(q.x+0.38*(q.y-0.49)-1.82*(interest-0.49),34.0);
	float moving=4.0*interest*(1.0-interest)*strike;
	float fittings=step(2.5,mat)*(1.0-step(5.5,mat));
	float seal=step(8.5,mat)*(1.0-step(9.5,mat));
	color+=vec3(1.0,0.74,0.36)*moving*(0.026+0.36*fittings+0.14*seal);
	color*=1.0+emphasis*(0.24+0.095*fittings);
	color+=emphasis*warm*(0.039+0.103*edge+0.073*key);
	ALBEDO=min(color,vec3(0.8))+vec3(0.195)*(1.0-exp(-max(color-vec3(0.8),vec3(0.0))*5.1));
}
"""
