extends "res://scripts/qa/table_3d_masonry.gd"
## Act I. The west aumbry and the east chapel flank two open lancets.
## World-space lighting and draughts share the exterior's clock.
const BAY := 6.18
# Keep the east handle below the bridge traffic and just inside the reveal.
const EAST_LAMP_X := 5.32
const EAST_SCALE := 0.69
const WEST_LAMP_X := 5.72
const REAR := -5.96
const Cabinet := preload("res://scripts/qa/table_3d_cabinet.gd")
var furniture := Cabinet.new()
const RETURN_ANGLE := 1.48
const RETURN_X := 7.62
const RETURN_Z := -4.16
# Slight batter keeps the columns upright in the high-angle table camera.
const ROOM := Transform3D(Vector3.RIGHT,Vector3(0,1,-0.29),Vector3.BACK,Vector3(0,0,0.615))
var wicks: Array[Vector3] = []
var lamps: Array[Vector3] = []
const Builder := preload("res://scripts/qa/table_3d_stonework.gd")
var _air := Builder.new()
var hits: Array[PackedVector3Array] = []

const DRAUGHT := [0.23,0.34,0.46,0.58,1.0]
var _wind_clock := -1.0
var _wind_force := 0.23
var _wind_rate := 0.0

func build(chimneys := PackedVector3Array()) -> void:
	name = "Scriptorium"
	begin()
	frame = ROOM
	block(Vector3(0,3,REAR-0.26),Vector3(10.39,6.5,0.48),ASHLAR,0.68)
	_screen_wall()
	_paving()
	for side: float in [-1,1]:
		frame = ROOM
		block(Vector3(side*8.50,3,REAR-0.26),Vector3(2.64,6.5,0.48),ASHLAR)
		# The paired ribs meet the main arch at the spring line. Their
		# return carries the narrower vault over the two side niches.
		_vault(side)
		_standard_recess(side)
		_bay(side)
		_pennant(side)
		_return_wall(side)
		_corner_pier(side)
	brush.index()
	seal(ROOM_SHADER)
	finish.set_shader_parameter("east_lamp",Vector2(EAST_LAMP_X,EAST_SCALE))
	finish.set_shader_parameter("wall_plane",Vector4(RETURN_X,RETURN_Z,-sin(RETURN_ANGLE),cos(RETURN_ANGLE)))
	# The west side uses mirrored X in the room shader.
	var wick := furniture.wick_position()
	finish.set_shader_parameter("west_wick",Vector3(-wick.x,wick.y,wick.z))
	_air_light(chimneys)
	# Linear visibility, baked from the static geometry at the player seat.
	var contacts := "res://assets/qa/table_3d/stone_contacts.png"
	if ResourceLoader.exists(contacts):
		finish.set_shader_parameter("contact_atlas",load(contacts))
	var pane := (load("res://assets/story/a1v2/approved_vitrazh_memory.png") as Texture2D).get_image()
	pane.generate_mipmaps()
	finish.set_shader_parameter("history",ImageTexture.create_from_image(pane))

# Exact critically damped response. Phase changes alter pressure without
# retiming the waves. A replay seek samples the settled pose directly.
func banner_pressure(t: float,phase: int,seek := false) -> float:
	var target: float = DRAUGHT[clampi(phase,0,4)]
	var dt := t-_wind_clock
	if seek or _wind_clock<0.0 or dt<0.0:
		_wind_force=target
		_wind_rate=0.0
	elif dt>0.0:
		var gap := _wind_force-target
		var slope := _wind_rate+5.0*gap
		var decay := exp(-5.0*dt)
		_wind_force=target+(gap+slope*dt)*decay
		_wind_rate=(_wind_rate-5.0*slope*dt)*decay
	_wind_clock=t
	return _wind_force

func light(t: float,phase: int,focus: Vector3,found: Color,seek := false) -> void:
	finish.set_shader_parameter("wind_force",banner_pressure(t,phase,seek))
	furniture.light(t,phase,focus)
	_air.finish.set_shader_parameter("hours",t)
	_air.finish.set_shader_parameter("night",float(phase))
	finish.set_shader_parameter("hours",t)
	finish.set_shader_parameter("night",float(phase))
	finish.set_shader_parameter("hovered",focus)
	finish.set_shader_parameter("restored",found.a)

# The two side walls run from behind the parapet past the foreground.
# Recess both openings into the same masonry and wrap the foot course
# around the corner. Positive local Z always points into the room.
func _return_wall(side: float) -> void:
	frame = ROOM*Transform3D(Basis(Vector3.UP,-side*RETURN_ANGLE),Vector3(side*RETURN_X,0,RETURN_Z))
	block(Vector3(side*2.08,3,-0.523),Vector3(8.14,6.5,0.60),ASHLAR,1.06)
	for k: float in [-1,1]:
		var extent := 0.634 if k<0 else 4.94
		var edge := side*k
		var mid := edge*(1.352+extent*0.5)
		block(Vector3(mid,2.83,-0.08),Vector3(extent,5.74,0.49),ASHLAR,0.96)
		# Splayed jamb blocks spring from broad square feet, never a gap.
		var pier := Vector3(edge*1.393,0,0.144)
		block(pier+Vector3.UP*0.225,Vector3(0.43,0.45,0.508),CUT,0.93)
		block(pier+Vector3.UP*0.463,Vector3(0.448,0.061,0.546),CUT,1.16)
		block(pier+Vector3.UP*0.511,Vector3(0.348,0.051,0.382),CUT,0.81)
		if side<0:
			_column(pier.x,0.143,4.03,0.118)
		else:
			_column(pier.x,0.135,3.42,0.138)
		for course: Vector3 in [Vector3(0.162,0.324,0.312),Vector3(0.35,0.061,0.346),
				Vector3(1.076,0.175,0.252),Vector3(1.202,0.082,0.305)]:
			block(Vector3(mid,course.x,0.032),Vector3(extent,course.y,course.z+0.20),CUT,0.94)
	if side<0:
		_cabinet()
	else:
		_chapel()

# Shared respond at the rear wall. The ribs over the window and the
# inset meet at a single springer above the returned sill.
func _corner_pier(side: float) -> void:
	frame = ROOM
	var corner := Vector3(side*7.17,0,-5.418)
	_column(corner.x,corner.z,3.89,0.132)
	var start := corner+Vector3.UP*3.89
	for run: Vector3 in [Vector3(-side*1.06,1.56,-0.17),Vector3(side*0.115,1.74,1.34)]:
		for i: int in range(12):
			var a := i/12.0
			var b := (i+1)/12.0
			var here := start+run*Vector3(a*a,a,a*a)
			var there := start+run*Vector3(b*b,b,b*b)
			rod(here,there,0.109,CUT,0.98)
			rod(here-Vector3.RIGHT*side*0.096,there-Vector3.RIGHT*side*0.096,0.034,CUT,1.39)

func _vault(side: float) -> void:
	for s: float in [-1,1]:
		var r := 0.081 if s<0 else 0.105
		var start := Vector3(BAY*side+s*1.50,3.82,REAR+0.19)
		for j: int in range(9):
			var t := (j+1)/9.0
			var edge := start+Vector3(s*0.57*t*t,1.53*t,0.28*t)
			var a := (t-1.0/9)
			var last := start+Vector3(s*0.57*a*a,1.53*a,0.28*a)
			rod(last,edge,r,CUT,0.87)
			rod(last+Vector3.BACK*0.077,edge+Vector3.BACK*0.077,r*0.46,CUT,1.16)
		block(start,Vector3(0.30,0.077,0.32),CUT,1.24)
		block(start+Vector3.UP*0.062,Vector3(0.36,0.044,0.36),CUT,0.86)
	# Stone dado wrapping the gallery behind the torn cloth.
	for y: float in [0.33,1.11,1.19]:
		block(Vector3(2.36*side,y,REAR+0.055),Vector3(4.73,0.066,0.16),CUT,0.87)

# Shallow blind arches behind the two standards. Keep the relief behind
# the cloth and its suspension rail. The outer foot shares the window pier.
const TRACERY := 15
func _standard_recess(side: float) -> void:
	var foot := Vector3(3.183*side,1.19,REAR+0.131)
	_arch(side*4.012,REAR+0.154,3.54,0.725,0.999,0.208,TRACERY)
	shaft(foot,0.092,0.083,2.21,TRACERY,0.90,12)
	for k: int in range(-1,2):
		var flute := foot+Vector3.BACK.rotated(Vector3.UP,k*0.89)*0.077
		shaft(flute,0.026,0.026,2.135,TRACERY,1.09,7)
	for lip: Vector4 in [Vector4(0.0,0.149,0.149,0.066),Vector4(0.066,0.147,0.103,0.089),
			Vector4(0.155,0.11,0.125,0.027),Vector4(1.03,0.115,0.115,0.036),
			Vector4(2.102,0.113,0.12,0.034),Vector4(2.136,0.094,0.149,0.143),
			Vector4(2.279,0.137,0.16,0.041),Vector4(2.320,0.16,0.158,0.037)]:
		shaft(foot+Vector3.UP*lip.x,lip.y,lip.z,lip.w,TRACERY,1.22,12)
	for k: int in range(-1,2):
		var radial := Vector3.BACK.rotated(Vector3.UP,k*0.76)
		_acanthus(foot+Vector3.UP*2.134+radial*0.102,Vector3.UP*0.143,radial*0.061,0.053,TRACERY,1.08)
	# Carry the inner vault rib over the arch into the upper courses.
	var p := Vector3(side*4.11,5.35,REAR+0.47)
	for i: int in range(1,8):
		var t := float(i)/7.0
		var q := Vector3(side*(4.11-1.54*t),5.35+1.88*t-0.72*t*t,REAR+0.47+0.15*t)
		rod(p,q,0.081 if side>0.0 else 0.105,TRACERY,0.84)
		rod(p+Vector3.BACK*0.077,q+Vector3.BACK*0.077,0.043,TRACERY,1.21)
		p=q
	# Stone cornice covers the high joint visible above the last course
	# on the tilted portrait camera. Its projecting lip receives the ribs.
	block(Vector3(side*2.42,6.69,REAR+0.035),Vector3(4.84,1.10,0.34),TRACERY,0.50)
	block(Vector3(side*2.42,6.20,REAR+0.135),Vector3(4.84,0.073,0.46),TRACERY,0.82)
	block(Vector3(side*2.57,6.53,REAR+0.357),Vector3(0.45,0.24,0.86),TRACERY,0.76)

# Individual stones over a recessed bed. Keep a continuous backing under
# the chipped corners, including behind the standard brackets.
const DRESSED := 13
const CARVED := 14

func _screen_wall() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed=57149
	var y := 1.217
	for row: int in range(11):
		var height := rng.randf_range(0.387,0.521)
		var left := -4.79
		while left<4.78:
			var right := left+rng.randf_range(0.79,1.34)
			if left< -4.78 and row%2==0:
				right=left+0.57
			if right>4.31:
				right=4.79
			var depth := rng.randf_range(0.039,0.088)
			var origin := Vector3((left+right)*0.5,y+height*0.5,REAR+depth)
			var half_size := Vector2(right-left-0.009,height-0.008)*0.5
			var weight := rng.randf_range(0.84,1.15)
			var ring := PackedVector3Array()
			var scars := PackedFloat32Array()
			for corner: int in range(4):
				var a := Vector2.RIGHT.rotated(corner*PI*0.5)
				var b := Vector2(-a.y,a.x)
				var tip := (a+b)*half_size
				var cut := rng.randf_range(0.008,0.029)
				if rng.randf()<0.13:
					cut+=0.043
				var edge := tip.lerp((b-a)*half_size,rng.randf_range(0.32,0.68))
				var pit := rng.randf_range(0.001,0.016)
				# Spalls are local wedges. Leave the backing and adjacent
				# stone intact, keeping the course layout stable across edits.
				var chip := smoothstep(0.011,0.016,pit)
				scars.append(maxf(cut-0.032,0.0)*0.54)
				scars.append(maxf(cut-0.027,0.0)*0.92)
				scars.append(chip*0.011)
				scars.append(chip*0.046)
				scars.append(chip*0.004)
				for v: Vector2 in [tip-b*cut,tip-a*cut*1.21,edge+a*0.048,edge-b*pit,edge-a*0.043]:
					ring.append(Vector3(v.x,v.y,0.0))
			for i: int in range(ring.size()):
				var a := ring[i-1]
				var b := ring[i]
				var inset := Vector3(1.0-0.014/half_size.x,1.0-0.012/half_size.y,1)
				var da := scars[i-1]
				var db := scars[i]
				var u := origin+a*inset-a.normalized()*da
				var v := origin+b*inset-b.normalized()*db
				var l := origin+a-Vector3.BACK*(0.018+da*0.64)
				var r := origin+b-Vector3.BACK*(0.018+db*0.64)
				# Local face coordinates keep the weathered rim on this block.
				# The chipped bevel and the recessed joint retain their own normals.
				var uv_a := Vector2(u.x-origin.x,u.y-origin.y)/half_size
				var uv_b := Vector2(v.x-origin.x,v.y-origin.y)/half_size
				face(origin,u,v,v,DRESSED,weight,PackedVector2Array([Vector2.ZERO,uv_a,uv_b,uv_b]))
				if maxf(da,db)>0.008:
					var fracture := l.lerp(r,0.57).lerp(u.lerp(v,0.42),0.48)
					fracture.z-=0.007
					face(l,r,fracture,fracture,DRESSED,weight*0.72)
					face(r,v,fracture,fracture,DRESSED,weight*1.08)
					face(v,u,fracture,fracture,DRESSED,weight*1.19)
					face(u,l,fracture,fracture,DRESSED,weight*0.88)
				else:
					face(l,r,v,u,DRESSED,weight*(1.04 if (a.y+b.y)>0 else 0.68))
				face(l-Vector3.BACK*depth,r-Vector3.BACK*depth,r,l,DRESSED,weight*0.52)
			left=right
		y+=height

# A continuous section through each moulding. Recessed fillets separate
# the rolls. Only the front half needs relief carving.
func _arris(at: Vector3,ray: Vector3,r: float,section: Vector3) -> Vector3:
	var pos := at+Vector3.UP*section.x+ray*r*section.y
	if ray.z<=0.0 or r<0.09:
		return pos
	var stress := sin(at.x*12.13+ray.x*29.7+section.x*18.9)
	var cut := smoothstep(0.81,1.0,stress)*minf(0.018,r*0.092)
	return pos-ray*cut+Vector3.UP*cut*0.36

func _mould(at: Vector3,r: float,layers: Array[Vector3],segments: int) -> void:
	for i: int in range(segments):
		var a := Vector3.BACK.rotated(Vector3.UP,TAU*i/segments)
		var b := Vector3.BACK.rotated(Vector3.UP,TAU*(i+1)/segments)
		for j: int in range(1,layers.size()):
			var lo := layers[j-1]
			var hi := layers[j]
			face(_arris(at,a,r,lo),_arris(at,b,r,lo),_arris(at,b,r,hi),_arris(at,a,r,hi),CARVED,hi.z)

func _cluster(p: Vector3,h: float,r: float,main: bool) -> void:
	var neck := h-(0.429 if main else 0.317)
	var rings := [1.308,1.891,2.538,neck] if main else [1.308,2.046,2.801,neck]
	var count := 32 if main else 20
	shaft(p,r*1.31,r*1.19,1.216,CARVED,0.85,16)
	_mould(p,r,[Vector3(1.19,1.25,1),Vector3(1.216,1.37,0.72),
		Vector3(1.26,1.37,1.15),Vector3(1.292,1.12,1.42),Vector3(1.31,1.12,0.58)],16)
	for k: int in range(3):
		var low: float = rings[k]
		var high: float = rings[k+1]
		var tone := 1.10+0.091*sin(p.x*3.77+k*2.33)
		var a := 1.058-k*0.016
		_mould(p,r,[Vector3(low,0.962,1),Vector3(low+0.016,a,0.67),
			Vector3(high-0.024,a-0.016,tone),Vector3(high-0.006,0.96,1.35),
			Vector3(high,0.962,0.40)],count)
	if main:
		# Nook shafts stop at the neck instead of piercing the foliage.
		for j: int in range(-1,2):
			var outwards := Vector3.BACK.rotated(Vector3.UP,j*0.96)
			var foot := p+outwards*r*0.932
			_mould(foot,0.055,[Vector3(1.26,1.30,1),Vector3(1.303,1.52,0.88),
				Vector3(1.347,1.04,1.44),Vector3(neck-0.056,0.87,1.29),
				Vector3(neck-0.028,1.36,0.67),Vector3(neck,1.40,1.42)],10)
	_crown(p+Vector3.UP*neck,r,h-neck,main)

func _crown(at: Vector3,r: float,h: float,main: bool) -> void:
	_mould(at,r,[Vector3(-0.008,1.08,1),Vector3(0.013,1.32,0.57),
		Vector3(0.046,1.36,1.31),Vector3(0.069,1.14,1.5),Vector3(0.08,1.09,0.53),
		Vector3(h*0.62,1.18,0.69),Vector3(h-0.079,1.49,0.79),
		Vector3(h-0.058,1.58,0.50),Vector3(h-0.035,1.69,1.37),
		Vector3(h,1.69,1.12),Vector3(h+0.025,1.44,1.53)],20)
	shaft(at+Vector3.UP*h,1.44*r,1.44*r,0.029,CARVED,0.88,20)
	for j: int in range(-3,4):
		var axis := Vector3.BACK.rotated(Vector3.UP,j*0.49)
		var root := at+Vector3.UP*0.063+axis*r*1.086
		_acanthus(root,Vector3.UP*(h-0.112),axis*r*0.56,r*0.337,CARVED,1.44)
	if not main: return
	for j: int in range(-2,2):
		var axis := Vector3.BACK.rotated(Vector3.UP,(j+0.5)*0.49)
		var root := at+axis*r*1.10+Vector3.UP*0.066
		_acanthus(root,Vector3.UP*0.167,axis*r*0.46,r*0.259,CARVED,1.38)
		# Return the tip of each carved leaf as a small hooked volute.
		var prev := root+axis*0.061+Vector3.UP*0.114
		for i: int in range(1,10):
			var t := i/9.0
			var angle := t*PI*1.72
			var radius := lerpf(0.062,0.012,t)
			var end := root+Vector3.UP*(0.176-cos(angle)*radius)+axis*(0.061+sin(angle)*radius)
			rod(prev,end,0.021-0.009*t,CARVED,1.29+0.23*cos(angle))
			prev=end

func _column(x: float,z: float,h: float,r: float) -> void:
	var p := Vector3(x,0,z)
	shaft(p,r*1.08,r,h,CUT,1.0,20)
	# Three shallow astragals on the outer shafts. Dark undercuts
	# separate the large blocks even at the smaller window size.
	for k: float in [1.63,2.29,2.97]:
		shaft(p+Vector3.UP*k,r*1.068,r*1.06,0.024,CUT,0.48,16)
		shaft(p+Vector3.UP*(k+0.024),r*1.055,r*1.04,0.018,CUT,1.13,16)
	for step: Vector4 in [Vector4(0,1.48,1.48,0.23),Vector4(0.23,1.48,1.17,0.076),
			Vector4(0.31,1.21,1.12,0.049),Vector4(0.39,1.10,1.18,0.038),
			Vector4(1.14,1.25,1.05,0.11),Vector4(1.27,1.16,1.16,0.047),
			Vector4(h-0.34,1.08,1.20,0.062),Vector4(h-0.27,1.22,1.02,0.05),
			Vector4(h-0.21,1.05,1.50,0.16),Vector4(h-0.052,1.55,1.55,0.091)]:
		shaft(p+Vector3.UP*step.x,r*step.y,r*step.z,step.w,CUT,1.25,12)
	_basket(p+Vector3.UP*(h-0.26),r)

func _curve(x: float,h: float,w: float,rise: float,u: float,z: float) -> Vector3:
	return Vector3(x+w*(1-u*u),h+rise*(1.32*u-0.32*u*u),z)

func _arch(x: float,z: float,h: float,w: float,rise: float,r: float,kind: int) -> void:
	# Recessed voussoirs, chamfered reveal and outer hood mould.
	var profile := [Vector3(0,-0.54,0),Vector3(0,0,0.54),Vector3(0.14,0.13,1.35),
		Vector3(0.36,0.13,0.85),Vector3(0.42,0.04,0.40),Vector3(0.48,0.04,0.69),Vector3(0.57,0.24,1.36),
		Vector3(0.63,0.285,1.14), Vector3(0.69,0.25,0.82),Vector3(0.74,0.15,0.42),
		Vector3(0.78,0.28,1.48),
		Vector3(0.94,0.28,0.94),Vector3(1.0,0.03,0.76),Vector3(1,-0.28,0.56)]
	for s: float in [-1,1]:
		for i: int in range(16):
			var u := i/16.0
			var v := (i+1)/16.0
			var tone := 0.93+0.092*sin(floori(i/2.0)*4.73+s)
			var path := func(k: Vector3,t: float) -> Vector3:
				return _curve(x,h,s*(w+k.x*r),rise+1.3*k.x*r,t,z+r*k.y)
			for j: int in range(1,profile.size()):
				var a: Vector3 = profile[j-1]
				var b: Vector3 = profile[j]
				var t0 := u+0.0031 if i%2==0 else u
				if kind==CARVED:
					# One radial bed per two arc segments. Recess both
					# faces at the joint so the recess survives grazing light.
					var depth := Vector3.FORWARD*0.015
					if i%2==0:
						t0=u+0.006
						face(path.call(a,u)+depth,path.call(a,t0),path.call(b,t0),path.call(b,u)+depth,kind,0.52)
					else:
						var seam := v-0.006
						face(path.call(a,seam),path.call(a,v)+depth,path.call(b,v)+depth,path.call(b,seam),kind,0.74)
						face(path.call(a,t0),path.call(a,seam),path.call(b,seam),path.call(b,t0),kind,tone*b.z)
						continue
				elif t0>u:
					face(path.call(a,u),path.call(a,t0),path.call(b,t0),path.call(b,u),kind,0.41)
				face(path.call(a,t0),path.call(a,v),path.call(b,v),path.call(b,t0),kind,tone*b.z)
			if kind==TRACERY:
				continue # Retain the real stone courses behind the blind arch.
			var top_a := _curve(x,h,s*w,rise,u,z-0.22)
			var top_b := _curve(x,h,s*w,rise,v,z-0.22)
			face(top_a,top_b,Vector3(top_b.x,6.7,top_b.z),Vector3(top_a.x,6.7,top_a.z),ASHLAR,0.76)
	if r>0.50: return
	var peak := Vector3(x,h+rise-0.06*r,z+0.35*r)
	for side: float in [-1,1]:
		face(peak,peak+Vector3(side*r*0.31,0.89*r,0),peak+Vector3(0,1.26*r,r*0.12),peak+Vector3(0,0.34*r,r*0.23),kind,1.03+side*0.21)
		rod(peak,peak+Vector3(side*r*0.31,0.89*r,0),0.025*r,kind,1.27)
	var jewel := peak+Vector3(0,0.58*r,0.153*r)
	for side: float in [-1,1]:
		face(jewel-Vector3.UP*r*0.36,jewel+Vector3.RIGHT*side*r*0.133,jewel+Vector3.UP*r*0.265,jewel+Vector3.BACK*r*0.115,kind,1.55+side*0.36)

# Dog-tooth carving follows the flat band of the outer archivolt.
# Its four cut leaves share a recessed centre and catch light independently.
func _arch_flowers(x: float, edge: float) -> void:
	for j in range(8):
		var t := (j+0.5)/8.0
		var centre := _curve(x,3.55,edge*1.161,0.981,t,REAR+0.172)
		var tangent := Vector3(-2.322*edge*t,0.981*(1.32-0.64*t),0)
		var across := Vector3(tangent.y,-tangent.x,0).normalized()*edge*0.061
		var along := tangent*0.052
		var depth := 0.048+0.009*sin(x+3.41*j+edge)
		var rim := [along,across,-along,-across]
		var bud := centre+Vector3.BACK*depth*0.68
		for k in range(4):
			var direction: Vector3 = rim[k]
			var flank: Vector3 = rim[(k+1)%4]
			var root := centre+direction*0.91+Vector3.BACK*0.004
			var ridge := centre+direction*0.53+Vector3.BACK*depth
			for signum: float in [-1,1]:
				var notch := centre+direction*0.38+flank*signum*0.47+Vector3.BACK*0.009
				face(root,ridge,notch,notch,CARVED,1.36+0.29*signum)
				face(notch,ridge,bud,bud,CARVED,0.76+0.21*signum)

# Splayed courses continue behind the existing round shafts. All new
# stone stays outside the clear opening, even at the narrow spring line.
func _bay_return(x: float, edge: float) -> void:
	var foot := Vector3(x+edge*1.012,1.212,REAR-0.147)
	var back := Vector3(edge*0.164,0,-0.485)
	for i in range(7):
		var a := foot+Vector3.UP*(i*0.325)
		var b := a+Vector3.UP*0.325
		var inset := Vector3.RIGHT*edge*(0.027+0.008*sin(i*3.7+x))
		var low := a+Vector3.UP*0.017
		var high := b-Vector3.UP*0.019
		face(a+inset,a+back+inset,low+back,low,CARVED,0.54)
		face(low,low+back,high+back,high,CARVED,0.96+0.13*sin(x+2.1*i))
		face(high,high+back,b+back+inset,b+inset,CARVED,1.54)
	for level: float in [1.63,2.29,2.97]:
		var ring := Vector3(x+edge*1.027,level,REAR-0.126)
		shaft(ring+Vector3.UP*0.042,0.107,0.118,0.019,CARVED,1.56,12)
		shaft(ring+Vector3.UP*0.061,0.118,0.098,0.028,CARVED,0.83,12)

func _bay(s: float) -> void:
	var x := BAY*s
	for side: float in [-1,1]:
		_cluster(Vector3(x+side*1.22,0,REAR+0.06),3.55,0.214,true)
		_cluster(Vector3(x+side*1.52,0,REAR+0.18),3.85,0.124,false)
	_arch(x,REAR+0.10,3.55,1.022,0.80,0.555,CARVED)
	_boss_stone(Vector3(x,4.60,REAR+0.366),0.57)
	# A second ring recessed into the reveal, tying the view to the wall thickness.
	_arch(x,REAR-0.155,3.49,0.962,0.738,0.217,CARVED)
	for edge: float in [-1,1]:
		_arch_flowers(x,edge)
		_bay_return(x,edge)
		_column(x+edge*1.027,REAR-0.126,3.49,0.097)
	_cusps(Vector3(x,3.421,REAR-0.13))
	# Five open quatrefoils cut through the parapet.
	for i: int in range(-2,3):
		var middle := Vector3(x+0.585*i,0.71,REAR+0.25)
		for j: int in range(40):
			var edges := PackedVector3Array()
			for step: int in [j,j+1]:
				var a := TAU*step/40
				var ray := Vector3(cos(a),sin(a),0)
				var radius := 0.157+0.045*cos(4.0*a)
				var extent := 0.293/maxf(absf(ray.x),absf(ray.y))
				edges.append(middle+ray*extent)
				edges.append(middle+ray*(radius+0.028))
				edges.append(middle+ray*radius+Vector3.FORWARD*0.033)
				edges.append(middle+ray*radius+Vector3.FORWARD*0.24)
			for k: int in range(3):
				face(edges[k],edges[k+1],edges[k+5],edges[k+4],CUT,[0.93,1.23,0.31][k])
	for section: Vector3 in [Vector3(0.197,0.45,0.41),Vector3(0.371,0.09,0.55),Vector3(1.062,0.135,0.62),Vector3(1.167,0.081,0.71)]:
		block(Vector3(x,section.x,REAR+0.07),Vector3(3.12,section.y,section.z),CUT,1.12)
	var base := Vector3(EAST_LAMP_X if s>0 else -WEST_LAMP_X,1.211,REAR+0.13)
	var saved := frame
	var size := EAST_SCALE if s>0 else 1.0
	frame = frame*Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size),base)
	_lantern(Vector3.ZERO)
	frame = saved

func _lantern(p: Vector3) -> void:
	lamps.append(frame*(p+Vector3(0,0.235,0.178)))
	_sill_lamp(p)

# The sun cross sits on a broad central panel. Most of the gathered
# cloth lies under the four tabs. Both hems use the same UV wind field.
# Remaining warp below the D416 mark, in centimetres. The two profiles
# follow the short outside tatters and longer split centre of the 2D cloth.
# One sample per pair of columns, interleaved with broken individual ends.
const WEST_HEM := [
	22,36,14,32,17,10,29,36,19,43,50,27,57,60,39,68,77,
	61,24,49,52,17,40,47,35,12,27,21,9,25,37,15,11]
const EAST_HEM := [
	15,28,9,39,15,24,10,31,37,16,44,52,23,56,65,35,64,
	75,66,36,49,25,40,47,13,22,33,17,29,48,36,12,24]

func _warp_drop(i: int,s: float) -> float:
	var hem := WEST_HEM if s<0 else EAST_HEM
	var index := i>>1
	if i%2==0:
		return 0.01*hem[index]
	var bias := 0.5+0.38*sin(2.31*i+s)
	return 0.01*lerpf(hem[index],hem[index+1],bias)+0.047*sin(4.3*i+2.7*s)

func _pennant(s: float) -> void:
	var center := Vector3(4.012*s,3.775,REAR+0.446)
	rod(center-Vector3.RIGHT*0.562,center+Vector3.RIGHT*0.562,0.033,BRASS,0.89)
	for side: float in [-1,1]:
		var along := Vector3.RIGHT*side
		var mount := center+along*0.484
		rod(mount,mount-Vector3.BACK*0.479,0.035,BRASS,0.58)
		rod(mount-Vector3.BACK*0.374-Vector3.UP*0.169,mount,0.022,BRASS,0.68)
		block(mount+Vector3(0,-0.065,-0.379),Vector3(0.124,0.296,0.084),BRASS,0.50)
		for z: float in [0.484,0.524]:
			rod(center+along*z,center+along*(z+0.034),0.055,BRASS,1.38)
		# Forged lozenge terminal with a ridge facing the camera.
		var joint := center+along*0.591
		for edge: float in [-1,1]:
			var point := joint+Vector3.UP*edge*0.068
			for front: float in [-1,1]:
				var crest := joint+Vector3.BACK*front*0.051
				face(joint-along*0.046,point,crest,crest,BRASS,1.0+0.33*edge)
				face(crest,point,joint+along*0.068,joint+along*0.068,BRASS,1.05+0.34*edge)
		for dist: float in [0.193,0.413]:
			_strap(center+along*dist)
	# A shallow plait hangs from the studs, clear of the moving fabric.
	var pins := [-0.413,-0.193,0.193,0.413]
	for span: int in range(3):
		var anchor := center+Vector3(pins[span],-0.157,0.092)
		var last := anchor
		for j: int in range(1,13):
			var t := j/12.0
			var bow := 4.0*t*(1.0-t)
			var point := anchor+Vector3((float(pins[span+1])-float(pins[span]))*t,
				-bow*(0.071 if span==1 else 0.048),0.012*bow)
			rod(last,point,0.008,BRASS,1.38 if j%2==0 else 0.87)
			last=point
	const COLS := 64
	const ROWS := 28
	var prev := PackedVector3Array()
	var last_uv := PackedVector2Array()
	for j: int in range(ROWS+1):
		var row := PackedVector3Array()
		var uv := PackedVector2Array()
		var row_v := j/float(ROWS)
		var v := minf(row_v,0.75)
		for i: int in range(COLS+1):
			var u := i/float(COLS)
			var lateral := absf(u-0.5)*2.0
			var crest := 0.298*pow(lateral,1.39)+0.274*maxf(0.0,1.0-lateral*3.02)
			var rip := 0.019*sin(79*u+s)+0.011*sin(183*u-1.7*s)
			if i in ([8,19,20,46,55] if s<0 else [11,23,43,53,54]):
				rip-=0.068+0.043*sin(i*2.3)
			rip-=0.217*exp(-pow((u-(0.838 if s>0 else 0.227))*24.0,2.0))
			rip+=0.062*s*(u-0.5)
			# Keep all UVs through row 21 unchanged. The patch ends at
			# v=0.747. Only the seven rows below it taper into torn strips.
			var fall := 1.974*v+(crest+rip)*pow(v,6.0)
			var drop := 0.0
			if row_v>v:
				# Keep the deepest cuts, but group intact warp into wider tongues.
				var strand := _warp_drop(i,s)
				var nearby := 0.5*(_warp_drop(maxi(i-2,0),s)+_warp_drop(mini(i+2,COLS),s))
				var intact := smoothstep(0.12,0.26,strand)*(1.0-smoothstep(0.60,0.76,strand))
				drop=lerpf(strand,nearby,0.55*intact)*(row_v-v)*4.0
			# Keep the stud spacing at the top. The body opens out just below
			# the suspension and draws inward again towards the torn tips.
			var release := smoothstep(0.078,0.42,v)
			var breadth := 0.955+release*(0.178-0.097*v*v)
			var x := (u-0.5)*breadth+0.009*sin(u*22.0+v*3.1+s)
			x+=release*(0.032*sin(5.2*v+s)+0.018*sin(8.3*u-3.6*v+1.4*s))
			# Tension radiates from the four fixed tabs, relaxing down the panel.
			var offset := absf(x)-0.193-0.039*v*sin(9.0*u+s)
			var pinch := minf(absf(offset),absf(offset-0.220))
			var gather := 0.076*smoothstep(0.002,0.176,pinch)*exp(-6.6*v)
			# Four gathers become three broader flutes below the emblem.
			var arc := u-0.5+0.043*v*sin(4.6*v+s*1.7+3.4*u)
			var fold := lerpf(0.060*cos(26.0*arc),0.079*cos(18.4*arc+0.63*s),release)
			fold+=0.014*cos(45.0*arc-1.9*v+s)
			fold*=0.23+0.77*smoothstep(0.12,0.69,lateral)
			var z := 0.016+fold*(0.32+0.68*smoothstep(0.0,0.22,v))+0.064*v*v
			z+=0.035*sin(9*u+3.1*v+s)*v
			z+=0.046*sin(35.0*pinch-5.2*v)*exp(-5.1*v)-0.018*exp(-11.0*v)
			z+=0.062*sin(10.0*u+4.5*v+1.3*s)*v*v
			# Shallow diagonal creases run from the tabs into the outer folds.
			var tension := smoothstep(0.07,0.18,v)*smoothstep(0.11,0.39,lateral)
			var ridge := lateral-0.86+0.68*v+0.038*s*sin(7.0*v+u*4.2)
			z+=tension*(0.035*exp(-81.0*ridge*ridge)-0.018*exp(-120.0*pow(ridge+0.12,2)))
			z+=release*smoothstep(0.78,1.0,lateral)*0.037*sin(10.1*v+u*4.5+s)
			# Ease the outer threads inward where the selvedge has worn away.
			if i==0 or i==COLS:
				x-=signf(x)*smoothstep(0.24,0.81,v)*(0.007+0.006*sin(mini(j,21)*5.37+x*11.0+s))
			# Extend each bundle along gravity from its last intact weave.
			# Adjacent strips of different lengths must not cross in the rest pose.
			var p := center+Vector3(x,-0.061-fall-gather,z)
			p+=Vector3(0.025*s,-1.0,0.087+0.053*sin(17.0*u+s))*drop
			row.append(p)
			# Keep the weft level across cuts. Spreading a whole UV interval
			# over each strip would pull horizontal fibres into chevrons.
			uv.append(Vector2(u,v+drop*0.46))
			if i>0 and j>0:
				face(prev[i-1],row[i-1],p,prev[i],SILK,s,
					PackedVector2Array([last_uv[i-1],uv[i-1],uv[i],last_uv[i]]))
			if j>0 and j<=21 and (i==5 or i==59):
				# Raised piping. Same UV for all three vertices of a section
				# so the wind cannot separate the seam from the cloth.
				var lip := Vector3(0,0,0.017)
				var welt := Vector3(0.009,0,0.003)
				var seam := PackedVector2Array([last_uv[i],uv[i],uv[i],last_uv[i]])
				for flank: float in [-1,1]:
					face(prev[i]+welt*flank,p+welt*flank,p+lip,prev[i]+lip,SILK,5*s,seam)
			if j>0 and (i==0 or i==COLS):
				# A split edge hangs from the side instead of a continuous rolled hem.
				var outwards := signf(x)
				var roll := Vector3(0.016*outwards,0,0.018)
				var back := Vector3(0.012*outwards,0,-0.018)
				var edge_uv := PackedVector2Array([last_uv[i],uv[i],uv[i],last_uv[i]])
				if j<=8:
					face(prev[i],p,p+roll,prev[i]+roll,SILK,3*s,edge_uv)
					face(prev[i]+roll,p+roll,p+back,prev[i]+back,SILK,3*s,edge_uv)
				else:
					var snag := 0.5+0.5*sin(2.61*j+s+outwards*1.93+1.42*cos(j*3.79+s))
					var loose := Vector3(outwards*(0.003+0.015*snag),0,0.004)
					face(prev[i],p,p+loose,prev[i]+loose*0.36,SILK,3*s,edge_uv)
					if snag>0.44:
						var tip := p+loose+Vector3(0.006*outwards,-0.13*snag*snag,0.005)
						face(p,p+loose,tip,tip,SILK,4*s,PackedVector2Array([uv[i],uv[i],uv[i],uv[i]]))
			if i>0 and j==ROWS:
				var end_uv := PackedVector2Array([uv[i-1],uv[i],uv[i],uv[i-1]])
				var a := row[i-1]
				var hem := Vector3(0,-0.009,0.007)
				face(a,p,p+hem,a+hem,SILK,3*s,end_uv)
				# Uneven bundles of fibre taper from two points on the cut.
				var length := 0.012+0.032*absf(sin(i*2.31+s))+0.096*pow(absf(cos(i*1.81+s)),9)
				var tip := a.lerp(p,0.61)+Vector3(0.006*sin(i),-length,0.012)
				var root := uv[i-1]
				var thread_uv := PackedVector2Array([root.lerp(uv[i],0.16),root.lerp(uv[i],0.85),
					root.lerp(uv[i],0.61),root.lerp(uv[i],0.61)])
				face(a.lerp(p,0.16),a.lerp(p,0.85),tip,tip,SILK,4*s,thread_uv)
		prev=row
		last_uv=uv

func _strap(at: Vector3) -> void:
	var across := Vector3.RIGHT*0.041
	var tail := at+Vector3(0,-0.196,0.066)
	var start := at+Vector3(0,-0.113,-0.043)
	for j: int in range(11):
		var angle := PI*j/10.0
		var stop := at+Vector3(0,sin(angle),-cos(angle))*0.048
		face(start-across,start+across,stop+across,stop-across,VOLUME,1.23)
		start=stop
	face(start-across,start+across,tail+across,tail-across,VOLUME,1.32)
	for side: float in [-1,1]:
		var offset := across*side+Vector3.BACK*0.004
		rod(start+offset,tail+offset,0.006,BRASS,0.94)
	var stud := tail+Vector3(0,0.039,0.005)
	rod(stud,stud+Vector3.BACK*0.021,0.024,BRASS,1.37)
	hoop(stud+Vector3.BACK*0.021,0.018,0.007,BRASS,1.35)

func _hit(x: float,y: float,z: float,w: float,h: float) -> void:
	var corners := PackedVector3Array()
	for a: float in [-1,1]:
		for b: float in [-1,1]:
			corners.append(frame*Vector3(x+a*w*0.5,y+b*h*0.5,z))
	hits.append(corners)

func _candle(x: float,y: float,z: float,h: float) -> void:
	var foot := Vector3(x,y,z)
	shaft(foot,0.063,0.054,h,TAPER)
	for i: int in range(4):
		shaft(foot+Vector3.BACK.rotated(Vector3.UP,i*1.24)*0.051+Vector3.UP*h*0.52,0.009,0.018,h*0.49,TAPER,0.72,5)
	shaft(foot,0.119,0.11,0.024,TAPER,0.78)
	for k: float in [-1,1]:
		shaft(foot+Vector3(k*0.047,0.0,0.057),0.039,0.026,0.058,TAPER,0.86)
	var wick := foot+Vector3.UP*h
	shaft(wick,0.011,0.007,0.048,INK,0.64)
	wicks.append(frame*(wick+Vector3(0,0.067,0.054)))
	shaft(wick+Vector3.UP*0.022,0.027,0.002,0.169,FLAME,1,7)
	shaft(wick+Vector3.UP*0.018,0.026,0.037,0.056,FLAME,1.3,8)

func _chapel() -> void:
	# Continuous masonry under the sill, coursed into both responds.
	_blind_arcade()
	block(Vector3(0,0.568,-0.012),Vector3(2.777,1.181,0.473),ASHLAR,1.31)
	for course: Vector4 in [Vector4(0.159,0.32,0.287,0.94),Vector4(0.336,0.048,0.312,1.15),
			Vector4(0.380,0.047,0.266,1.09),Vector4(1.106,0.064,0.272,0.72),
			Vector4(1.16,0.050,0.352,1.05),Vector4(1.234,0.116,0.427,1.32),
			Vector4(1.308,0.036,0.454,1.48)]:
		block(Vector3(0.094,course.x,course.z*0.5-0.105),Vector3(2.539,course.y,course.z+0.21),CUT,course.w)
	_arch(0,0.119,3.39,1.067,0.87,0.313,CUT)
	# The rebate returns down the sides of the pane to the stone sill.
	for side: float in [-1,1]:
		block(Vector3(1.212*side,2.345,-0.029),Vector3(0.284,2.102,0.291),CUT,0.86)
		for j: int in range(14):
			var a := _curve(0,3.39,side*1.064,0.87,j/14.0,0.011)
			var b := _curve(0,3.39,side*1.064,0.87,(j+1)/14.0,0.011)
			rod(a,b,0.025,BRASS,0.83)
		shaft(Vector3(side*1.063,1.326,0.014),0.033,0.032,2.07,BRASS,0.82)
		shaft(Vector3(side*1.178,1.326,0.133),0.076,0.076,2.08,CUT,1.02)
		_candle(side*0.955,1.326,0.301,0.301+0.039*side)
		_candle(side*0.751,1.326,0.272,0.156-0.018*side)
	for x: float in [-0.99,-0.89,0.74]:
		shaft(Vector3(x,1.074+0.070*sin(62*x),0.453),0.012,0.024,0.264-0.07*sin(62*x),TAPER,0.73)
	# Use local pane UVs so the story art stays registered for any return angle.
	var left := Vector3(-1.085,1.304,-0.048)
	var right := Vector3(1.085,1.304,-0.048)
	for i: int in range(17):
		var u := i/16.0
		var a := _curve(0,3.39,-1.085,0.89,u,left.z)
		var b := _curve(0,3.39,1.085,0.89,u,left.z)
		var coords := PackedVector2Array()
		for vertex: Vector3 in [left,right,b,a]:
			coords.append(Vector2(0.5+vertex.x/2.17,(4.28-vertex.y)/2.976))
		face(left,right,b,a,GLASS,1.0,coords)
		left = a
		right = b
	_hit(0,2.785,0.01,2.15,2.91)

func _cabinet() -> void:
	_arch(0,0.121,4.02,1.169,0.97,0.24,CUT)
	furniture.build(frame)
	add_child(furniture)
	hits.append_array(furniture.targets)
	wicks.append(furniture.glow_point)
	# The cloth is caught up beside the cabinet, clear of the two bindings.
	var cloth := PackedVector3Array()
	for i: int in range(19):
		var u := i/18.0
		for j: int in range(17):
			var v := j/16.0
			cloth.append(Vector3(-2.133+u*(0.823-0.305*v)-0.073*sin(PI*v),5.42-3.09*v+0.57*u*v-0.058*sin(PI*u)*v,0.523+0.093*sin(u*19.0+0.93*v+0.32*sin(4.0*v))*lerpf(1.0,0.25,smoothstep(0.82,1.0,u))))
			if i>0 and j>0:
				var k := cloth.size()-1
				face(cloth[k-18],cloth[k-17],cloth[k],cloth[k-1],SILK,2.0,PackedVector2Array(
					[Vector2(u-1.0/18,v-0.0625),Vector2(u-1.0/18,v),Vector2(u,v),Vector2(u,v-0.0625)]))

const ROOM_SHADER := """
shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D standard_map : source_color, hint_default_black, filter_linear_mipmap, repeat_disable;
uniform sampler2D contact_atlas : hint_default_white, filter_linear_mipmap, repeat_disable;
uniform sampler2D history : source_color,filter_linear_mipmap,repeat_disable;
uniform vec4 wall_plane;
uniform vec2 east_lamp;
uniform vec3 west_wick;
uniform float hours;
uniform float night;
uniform float city_light;
uniform float wind_force;
uniform float overcast;
uniform vec3 hovered;
uniform float restored;
varying vec3 p;
varying float drape_rest;
varying vec3 n;
float hash(vec2 s){
	vec3 v=fract(s.xyx*vec3(0.1031,0.1030,0.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float grain(vec2 s){
	vec2 k=floor(s);
	vec2 f=fract(s);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(k),hash(k+vec2(1,0)),f.x),mix(hash(k+vec2(0,1)),hash(k+vec2(1)),f.x),f.y);
}
float pool(vec3 d){return exp(-dot(d,d));}
float line(float x,float w){return 1.0-smoothstep(w,w+0.011,abs(x));}
float cloth_pressure(float side){
	return wind_force*(1.0+0.21*overcast)*(0.68+0.32*sin(hours*1.29+side*0.77));
}
float cloth_sway(float side,float fall){
	float h=clamp(fall/1.98,0.0,1.0);
	return cloth_pressure(side)*h*h*(0.137+0.096*sin(hours*1.85+side*1.31-3.4*h)
		+0.034*sin(3.43*hours+side*1.51-5.0*h));
}
void vertex(){
	drape_rest=VERTEX.z+0.29*VERTEX.y-0.615;
	if(abs(UV2.x-10.0)<0.2){
		float t=hours*(1.25+night*0.44)+UV2.y;
		float edge=UV.y*UV.y;
		if(UV2.y==2.0){
			float wind=0.45+night*0.28+step(3.9,night)*0.70;
			float curl=sin(t-UV.y*5.0+UV.x*3.0);
			VERTEX.z+=edge*wind*(0.108*curl+0.047*sin(2.3*t+UV.x*8.1));
			VERTEX.x+=edge*wind*(0.059*sin(t*0.93-UV.y*3.9)+0.012*curl);
			VERTEX.y+=edge*wind*0.043*curl;
		}else{
			// Undo the room shear. Bend from hem to shoulder in the rest
			// frame, so each lower section inherits the weight above it.
			float side=sign(UV2.y);
			float u=(UV.x-0.5)*side;
			float fall=3.47-VERTEX.y;
			float sway=cloth_sway(side,fall);
			float force_scale=cloth_pressure(side);
			vec2 yz=vec2(VERTEX.y,drape_rest);
			for(int j=6;j>=0;j--){
				float band=float(j)/6.0;
				float hinge=0.283*float(j);
				float flex=smoothstep(0.0,0.21,fall-hinge);
				float slow=sin(hours*1.85+side*1.31-5.23*band+0.33*u);
				float fast=sin(3.43*hours-7.9*band+side*1.51+1.14*u);
				float bend=force_scale*flex*((j==0?0.071:0.014)
					+(0.078+0.049*band)*slow+(0.024+0.032*band)*fast);
				vec2 pivot=vec2(3.47-hinge,-5.488+0.03*hinge);
				vec2 delta_yz=yz-pivot;
				yz=pivot+cos(bend)*delta_yz+sin(bend)*vec2(delta_yz.y,-delta_yz.x);
			}
			// A travelling twist crosses the cloth. The free ends respond last.
			float delay=2.16*hours-2.74*fall+side*1.18;
			float lift=force_scale*smoothstep(0.12,1.91,fall);
			yz.y+=lift*(0.129*u*sin(delay+1.58*u)+0.028*smoothstep(0.75,1.02,UV.y)
				*sin(1.84*delay+9.0*u));
			yz.x+=0.65*sway*sway/max(fall,0.1);
			VERTEX.x-=side*sway;
			VERTEX.y=yz.x;
			VERTEX.z=yz.y-0.29*yz.x+0.615;
		}
	}
	if(abs(UV2.x-8.0)<0.1){
		VERTEX.x+=0.014*sin(hours*8.1+VERTEX.x*17.0)*(1.0-UV.y);
	}
	p=vec3(VERTEX.xy,VERTEX.z+0.29*VERTEX.y-0.615);
	n=NORMAL;
}
void fragment(){
	bool carved=UV2.x>12.5;
	float mat=carved?2.0:UV2.x;
	float value=UV2.y;
	vec3 q=vec3(abs(p.x),p.yz);
	float t=hours;
	float bay=q.x-6.18;
	float bay_edge=abs(bay);
	float side=sign(p.x);
	float flicker=0.95+0.091*sin(t*5.83+sign(p.x))+0.067*cos(t*9.37+sign(p.x)*2.63)+0.042*sin(t*14.2);
	// Evaluate brass, glass and the contact shadow in the same local frame.
	vec3 lamp_q=q;
	if(p.x>0.0){
		lamp_q=(q-vec3(east_lamp.x,1.211,-5.83))/east_lamp.y+vec3(5.72,1.211,-5.83);
	}
	// In the same mirrored, unscaled frame on both sills. The bright
	// part moves less than the tip and drives the bar shadows as well.
	vec3 cage=lamp_q-vec3(5.72,1.211,-5.83);
	float gust_phase=t*4.26+1.85*side;
	float draught=(0.78+0.32*wind_force)*(0.033*sin(gust_phase)+0.014*sin(9.3*t-side)+0.009*cos(13.7*t+side));
	vec3 ember=vec3(draught*0.42,0.202+0.011*sin(7.13*t+side),0.011*sin(gust_phase*1.31));
	float lamp=pool((lamp_q-vec3(5.72,1.43,-5.80))*vec3(1.88,2.21,1.73));
	// Side-wall coordinates shared by the lamp pools, shelves and floor.
	vec2 offset=q.xz-wall_plane.xy;
	float depth_in=dot(offset,wall_plane.zw);
	float along=dot(offset,vec2(wall_plane.w,-wall_plane.z));
	vec3 local=vec3(along,p.y,depth_in);
	vec3 source=local-(side<0.0?west_wick:vec3(0.853*sign(along),1.622,0.29));
	float taper=pool(source*vec3(1.85,1.69,1.54));
	if(side>0.0) taper+=0.31*pool((local-vec3(0,1.71,0.03))*vec3(0.94,1.42,1.49));
	float glow=(lamp+taper)*flicker;
	float moon=pool((q-vec3(6.14,2.32,-6.0))*vec3(0.63,0.36,1.12));
	float crisis=smoothstep(1.4,4.2,night);
	vec3 amber=vec3(0.34,0.145,0.034);
	vec3 blue=mix(vec3(0.089,0.173,0.288),vec3(0.254,0.059,0.032),crisis);
	blue*=1.0-0.42*overcast;
	vec3 normal=normalize(n);
	vec2 st=abs(n.x)>0.70?p.zy:p.xy;
	if(abs(n.y)>0.85||abs(mat-1.0)<0.25) st=p.xz;
	vec3 area_axis=cross(dFdx(p),dFdy(p));
	vec3 cloth_axis=area_axis*inversesqrt(max(1e-20,dot(area_axis,area_axis)));
	if(cloth_axis.z<0.0) cloth_axis=-cloth_axis;
	vec2 stamp=(UV-vec2(0.5,0.446))/vec2(0.94,0.602)+0.5;
	vec2 cloth_dx=dFdx(stamp);
	vec2 cloth_dy=dFdy(stamp);
	vec2 uv_span=fwidth(UV);
	float needle_width=max(uv_span.x,uv_span.y*2.16)*0.51;
	// Match tools/qa/bake_table_contacts.gd in the unsheared camera frame.
	vec2 projected=vec2(0.0,3.99)+(p.xy-vec2(0.0,3.99))*
		(13.8/max(1.0,7.85-(p.z-0.29*p.y+0.615)));
	vec2 contact_uv=(projected+vec2(8.4,-0.66))/vec2(16.8,5.0);
	vec2 contact_dx=dFdx(contact_uv);
	vec2 contact_dy=dFdy(contact_uv);
	float sample_width=max(length(dFdx(st)),length(dFdy(st)));
	float detail=1.0-smoothstep(0.006,0.029,sample_width);
	float fine=mix(0.5,hash(floor((st+0.14*p.zy)*95.0)),detail);
	float mineral=grain(st*4.2);
	// Chisel facets in world space. Fade the small-scale split before it
	// drops below two samples. Take derivatives before material selection.
	float shale=grain(st*vec2(9.7,18.4)+vec2(2.6*mineral,0.78*mineral));
	float strata=grain(st*vec2(2.4,8.3)+0.46*shale);
	float relief=0.010*strata+0.005*shale*detail;
	// Broken sediment bands and shallow open pores. Filter independently
	// before differentiating the height, including at glancing angles.
	if(carved){
		vec2 bed=st+vec2(0.021*shale,0.036*mineral+0.013*shale);
		float fine_cut=grain(bed*vec2(36.0,63.0));
		float flint=grain(bed*vec2(17.0,38.0));
		float pinhole=smoothstep(0.63,0.89,grain(st*104.0+2.1*fine_cut));
		relief+=0.012*(abs(strata-0.49)-0.26)+0.009*(flint-0.5);
		relief+=detail*(0.006*(fine_cut-0.5)-0.004*pinhole);
	}
	vec2 rake_slope=vec2(dFdx(relief),dFdy(relief))/max(0.004,sample_width);
	float chip=grain(st*23.4+0.8*mineral);
	float grit=0.75+0.26*mineral+0.15*chip+0.082*fine;
	float dusk=1.0-smoothstep(3.78,5.41,p.y);
	float radius=length(p.xz);
	float feather=0.77+0.23*grain(st*vec2(8.6,3.7));
	// The stone facing the opening catches cold light. A narrow falloff
	// at the wall junction keeps the attached shafts readable in silhouette.
	float jamb=pool(vec3((bay_edge-1.08)*3.62,(p.y-2.17)*0.52,(p.z+5.90)*2.15));
	float arch=pool(vec3(bay*0.84,(p.y-4.04+bay*bay*0.56)*3.27,(p.z+6.02)*1.93));
	float arch_shadow=pool(vec3((bay_edge-1.44)*3.09,(p.y-2.44)*0.50,(p.z+5.99)*2.62));
	float iron=1.0-smoothstep(0.0,0.115,abs(p.y-1.18));
	float wall=1.0-smoothstep(-5.68,-5.29,p.z);
	vec3 col=vec3(0.0);
	if(mat<2.5){
		bool floor_tile=mat>0.5&&mat<1.5;
		vec2 grid=st/(floor_tile?vec2(1.31,1.03):vec2(1.02,0.421));
		grid+=vec2(chip,mineral)*0.013;
		if(mat>1.5) grid=vec2(grid.x*0.62,p.y*1.49+0.49);
		grid.x+=0.50*mod(floor(grid.y),2.0)+hash(vec2(1,floor(grid.y)))*0.15;
		float stone=hash(floor(grid));
		vec2 joints=min(fract(grid),1.0-fract(grid));
		float d=min(joints.x,joints.y*(floor_tile?0.84:0.45));
		float nick=smoothstep(0.64,0.91,chip)*smoothstep(0.41,0.72,mineral);
		float crack=1.0-smoothstep(0.015,0.032,abs(grain(st*7.5)-0.53));
		d-=0.024*nick+0.007*(fine-0.5);
		float bevel=smoothstep(0.001,0.023,d);
		float upper=step(0.5,fract(grid.y));
		float rim=smoothstep(0.009,0.018,d)*(1.0-smoothstep(0.020,0.038,d));
		float age=grit*(0.83+0.21*stone)*(1.0-0.28*nick-0.135*crack*step(mineral,0.41));
		if(mat>1.5){
			age=grit*(0.95+0.11*stone)*(1.0-0.226*nick-0.165*crack*step(mineral,0.47));
			bevel=0.84+0.16*bevel;
		}
		float lit=0.46+0.54*abs(dot(normal,normalize(vec3(-0.79*side,0.54,0.43))));
		float moon_n=abs(dot(normal,normalize(vec3(-sign(bay)*side,0.53,-0.38))));
		// Catch the edges facing the sky and leave the undercut in shade.
		float facet=abs(dot(normal,normalize(vec3(-side*0.83,0.46,0.24))));
		float frost=wall*(0.13+0.8*moon+0.15*arch)*(0.4+0.6*mineral);
		float bounce=abs(dot(normal,normalize(vec3(-0.29*side,0.89,0.09))));
		vec3 stone_color=vec3(0.134,0.129,0.157)*lit;
		stone_color+=blue*(moon*0.23+0.80*jamb*moon_n+1.03*arch*moon_n);
		stone_color+=amber*glow*(0.89+1.09*bounce);
		stone_color+=vec3(0.053,0.042,0.033)*lit*feather*mineral;
		float crevice=1.0-0.41*wall*(arch_shadow+iron*0.41);
		float behind=pool(vec3((q.x-4.03)*2.16,(p.y-2.71)*0.76,(p.z+5.96)*3.0));
		// Soft penumbra on the wall, displaced away from the window.
		if(wall>0.0 && abs(q.x-3.91)<1.03){
			float dx=cloth_sway(side,3.47-p.y);
			float release=smoothstep(0.16,0.86,3.71-p.y);
			float belly=0.068*release;
			float outline=1.0-smoothstep(0.418+belly,0.626+belly,abs(q.x-3.913+dx));
			float drop=smoothstep(1.244,1.751,p.y)*(1.0-smoothstep(3.65,3.87,p.y));
			behind=max(behind*0.75,0.90*wall*outline*drop);
		}
		stone_color*=crevice*(1.0-0.82*behind);
		if(mat<0.5){
			stone_color*=0.80+0.20*smoothstep(-5.81,-4.74,p.z);
			stone_color+=blue*0.23*moon;
		}
		if(mat>1.5) stone_color+=vec3(0.080,0.055,0.033)*pow(lit,4.0);
		if(!floor_tile){
			// Cold stone is brightest on the inner reveal. The underside of
			// the springing and the mouldings interrupt this grazing light.
			float crown=exp(-3.4*abs(p.y-3.56));
			float lip=pow(facet,5.0);
			float reveal=exp(-5.6*abs(bay_edge-0.996))*wall;
			float sill=exp(-5.3*abs(p.y-1.21))*wall;
			float channel=exp(-32.0*abs(p.y-1.004))+exp(-34.0*abs(p.y-3.272));
			float base_shadow=exp(-4.3*max(0.0,p.y-0.23));
			float wear=0.59+0.34*chip+0.28*mineral;
			stone_color*=1.0-0.31*channel*wall-0.23*base_shadow;
			stone_color+=blue*(frost*lip*0.78+reveal*(0.23+0.81*lip)+sill*0.22)*wear;
			stone_color+=vec3(0.143,0.101,0.066)*wall*wear*(lip+0.16)*(crown+0.52*arch);
			float mould=exp(-24.0*abs(p.y-0.408))+exp(-37.0*abs(p.y-1.118));
			stone_color*=1.0-0.43*mould;
			vec3 hearth=vec3(0.34,0.142,0.033)*flicker;
			float pool_lamp=pool((lamp_q-vec3(5.72,1.36,-5.73))*vec3(1.02,2.45,1.82));
			float bars=0.0;
			float reach=length(cage.xz);
			if(reach>0.165 && reach<1.72 && abs(cage.y)<1.48){
				// Intersect the ray from the hot core with the eight upright bars.
				vec2 axis=(cage.xz-ember.xz)/length(cage.xz-ember.xz);
				float offset_l=dot(ember.xz,axis);
				float hit_l=sqrt(max(0.0,0.154*0.154-dot(ember.xz,ember.xz)+offset_l*offset_l))-offset_l;
				vec2 post=ember.xz+axis*hit_l;
				float intercept=mix(ember.y,cage.y,hit_l/length(cage.xz-ember.xz));
				float delta=abs(sin(4.0*atan(post.x,post.y+0.00001)));
				float blur=0.12+0.32*smoothstep(0.24,1.35,reach);
				bars=(1.0-smoothstep(0.08,0.34+blur,delta))*smoothstep(0.074,0.117,intercept)*(1.0-smoothstep(0.318,0.408,intercept));
				bars*=smoothstep(0.17,0.26,reach)*(1.0-smoothstep(0.65,1.65,reach));
			}
			stone_color+=hearth*pool_lamp*(0.45+0.68*bounce)*(1.0-0.86*bars);
			stone_color*=1.0-0.44*bars*pool_lamp;
			float foot_lamp=pool((lamp_q-vec3(5.72,1.21,-5.83))*vec3(5.7,14.0,5.7));
			stone_color*=1.0-0.79*foot_lamp;
			float side_bay=pool((local-vec3(0.0,2.57,0.13))*vec3(0.61,0.57,1.63));
			float trace=exp(-6.3*abs(abs(along)-1.12));
			stone_color+=side_bay*(vec3(0.144,0.072,0.029)*trace+blue*facet*0.22);
			if(side>0.0){
				float ledge=1.0-smoothstep(0.78,1.49,abs(along));
				stone_color*=1.0-0.52*ledge*exp(-5.25*abs(p.y-1.014));
				stone_color+=hearth*ledge*0.46*exp(-3.21*abs(p.y-1.173));
			}
			if(mat<0.5){
				float patina=grain(st*vec2(6.7,1.09)+0.39*chip);
				stone_color*=0.89+0.20*patina;
				stone_color+=blue*0.28*wall*feather*(0.33+moon);
			}
		}
		if(floor_tile){
			// The geometry now defines each joint. Reserve the shader
			// for broken specular reflections, wear and the aisle border.
			bevel=1.0;
			rim=0.0;
			float edge_face=1.0-abs(normal.y);
			float vein=grain(st*vec2(2.4,11.8)+mineral*1.6);
			age=(0.68+0.27*vein+0.21*mineral+0.16*chip)*(1.0-0.34*nick);
			age*=1.0-0.38*edge_face;
			// Project the moon through the splayed reveals. The pierced
			// balustrade interrupts the low end of the two beams.
			float depth=p.z+5.83;
			float beam_x=q.x-6.71+depth*0.177;
			float ripple=(chip-0.5)*0.053+(vein-0.5)*0.084;
			beam_x+=ripple;
			float footprint=exp(-0.18*pow(abs(depth-2.12),2.0));
			float ray=exp(-beam_x*beam_x*2.43)*footprint;
			float window=(1.0-smoothstep(0.46,1.17,abs(beam_x)))*footprint;
			float tracer=0.52+0.48*smoothstep(0.09,0.30,abs(sin((beam_x+0.176)*5.31)));
			float lace=mix(tracer,1.0,smoothstep(0.18,1.92,depth));
			float worn=grain(st*vec2(6.6,25.0));
			float scuff=0.64+0.29*worn+0.26*mineral;
			float roughness=0.60+0.31*worn+0.09*chip;
			stone_color=vec3(0.055,0.063,0.089)+blue*0.19;
			stone_color+=blue*(0.32*window+0.89*ray)*scuff*lace;
			float streak=(beam_x+0.13+depth*0.104);
			float spec=exp(-streak*streak*9.5-0.72*(depth-1.38)*(depth-1.38));
			stone_color+=mix(vec3(0.20,0.245,0.317),vec3(0.34,0.094,0.036),crisis)*spec*roughness;
			// Light cuts through actual open quatrefoils before reaching the floor.
			float across=beam_x+0.34;
			vec2 slit=vec2((fract(across/0.598+0.5)-0.5)*0.598,(depth-1.827)*0.41);
			float arc_radius=0.174+0.041*cos(4.0*atan(slit.y,slit.x+0.0001));
			float tracery=1.0-smoothstep(arc_radius-0.069,arc_radius+0.101,length(slit));
			stone_color+=blue*0.55*tracery*scuff*window;
			float stripe=exp(-10.5*abs(depth-0.85));
			stone_color*=1.0-stripe*window*0.58;
			// Continue the same drifting bands onto the individual flagstones.
			float travel=p.z+0.615+5.93;
			float track=(q.x-6.18+travel*0.14)*1.35-0.132*travel
				+0.04*sin(hours*(0.26+0.087*night)+side*2.13)+ripple;
			float reach=smoothstep(1.26,1.82,travel)*(1.0-smoothstep(3.33,4.42,travel));
			float ribbon=exp(-9.5*track*track)+0.50*exp(-68.0*(track-0.43)*(track-0.43));
			stone_color+=blue*0.61*ribbon*reach*scuff;
			float hot=beam_x+0.25+depth*0.041;
			float sheen=exp(-5.0*hot*hot-0.229*(depth-2.97)*(depth-2.97));
			stone_color+=blue*sheen*(0.19+0.51*vein+0.31*chip);
			stone_color+=vec3(0.13,0.138,0.149)*edge_face*max(0.0,-normal.z)*(0.41+window);
			float line_x=q.x-7.31+depth*0.154;
			float candles=exp(-line_x*line_x*3.72-0.51*(depth-2.43)*(depth-2.43));
			stone_color+=vec3(0.248,0.105,0.046)*candles*flicker*scuff;
			if(side<0.0){
				// Stretch a broken reflection towards the seated eye. The
				// stone joints and the foot occlusion below interrupt it.
				float reach=source.z;
				float drift=source.x-reach*1.31+0.17*(worn-0.5)+0.062*(chip-0.5);
				float broad=exp(-drift*drift*2.25-2.6*(reach-0.69)*(reach-0.69));
				float core=exp(-drift*drift*17.0-5.7*(reach-0.84)*(reach-0.84));
				stone_color+=vec3(0.272,0.139,0.065)*flicker*scuff*(0.86*broad+core*roughness);
			}
			// Distorted reflection follows the colours and state of the actual mosaic.
			vec2 pane=vec2((p.x-7.03+0.40*(p.z+3.9))*0.65,(p.z+3.93)*0.29);
			vec3 glass=texture(history,vec2(0.5+pane.x,pane.y)+vec2(chip,worn)*0.024).rgb;
			float pool_glass=pool(vec3(2.03*pane.x,1.73*(pane.y-0.42),0.0));
			vec3 prism=pow(max(glass,vec3(0.0)),vec3(1.53))*vec3(1.48,0.79,1.04);
			float lattice=0.45+0.55*smoothstep(0.01,0.19,abs(sin(9.0*pane.x+vein*0.3)));
			float splits=0.5+0.5*sin(19.0*pane.x+7.0*pane.y+chip);
			vec3 caustic=mix(vec3(0.022,0.073,0.16),vec3(0.24,0.047,0.014),splits);
			stone_color+=(prism+caustic*0.24)*pool_glass*(0.94+restored*0.59+hovered.z*0.40)*scuff*lattice;
			// A worn brass fillet set into the stone follows the table.
			float radial=radius-6.11;
			float cycle=atan(p.z,q.x+0.001)*42.0;
			float tooth=abs(fract(cycle/3.141593+0.5)-0.5)*0.456;
			float patina=clamp(0.13+0.51*mineral+0.42*chip,0.0,1.0);
			float pad=clamp(sample_width*0.62,0.004,0.048);
			float rule=1.0-smoothstep(0.009-pad,0.009+pad,abs(abs(radial)-0.123));
			float mark=1.0-smoothstep(0.012-pad,0.012+pad,abs(abs(radial)+tooth-0.078));
			float fillet=max(rule,mark)*min(1.0,0.014/pad);
			float band=1.0-smoothstep(0.12,0.161,abs(radial));
			stone_color*=1.0-0.37*band;
			stone_color+=vec3(0.31,0.184,0.074)*fillet*patina*(0.35+window*0.86+candles);
			stone_color+=vec3(0.19,0.084,0.026)*flicker*exp(-14.3*pow(abs(beam_x+0.466),2.0)-0.65*pow(abs(depth-2.2),2.0))*scuff;
			// Contact at the table, the angled side cabinets and both plinths.
			float foot=mix(side<0.0?0.362:0.283,0.414,smoothstep(1.14,1.26,abs(along)));
			float cove=depth_in-foot;
			float cavity=smoothstep(-0.02,0.57,cove+0.054*mineral);
			float seam=0.18+0.82*smoothstep(-0.034,0.099,cove);
			float corner=pool((q-vec3(7.17,0,-5.418))*vec3(2.51,4.0,2.51));
			float occlusion=(0.33+0.67*cavity)*seam*(1.0-0.68*corner);
			occlusion*=0.22+0.78*smoothstep(-5.72,-5.03,p.z);
			stone_color*=occlusion*(0.18+0.82*smoothstep(4.17,5.69,radius));
			stone_color*=0.56+0.44*smoothstep(3.51,6.74,radius);
			rim*=(0.65+0.35*window)*occlusion;
		}
		// Mineral splitting catches different sides of the cut at each window.
		float flake=dot(rake_slope,vec2(side*sign(bay)*0.89,-0.46));
		float wash=smoothstep(0.22,0.86,strata);
		float broken=clamp(flake*1.68,-0.29,0.34);
		float raking=clamp(0.33+moon+glow+0.32*facet,0.0,1.0);
		if(!floor_tile){
			vec2 edge_dir=sign(fract(grid)-0.5);
			float face_up=mix(edge_dir.x*sign(bay)*side,edge_dir.y,step(joints.y*0.45,joints.x));
			float cut_lip=(carved?0.0:1.0)*smoothstep(0.003,0.018,d)*(1.0-smoothstep(0.018,0.048,d));
			float wet=exp(-2.7*abs(p.y-0.18))*(1.0-wash);
			stone_color*=0.85+0.25*wash+broken*raking-0.38*wet;
			stone_color+=mix(blue,amber,clamp(glow,0.0,1.0))*max(0.0,face_up)*cut_lip*raking*0.25;
			stone_color*=1.0-0.31*cut_lip*max(0.0,-face_up);
			stone_color+=blue*max(0.0,broken-0.09)*(0.16+0.56*moon);
		}else{
			stone_color*=0.95+0.09*wash+broken*0.49;
		}
		if(carved){
			// Joints belong to the blocks and drums, never to a projected grid.
			bevel=1.0;
			rim=0.0;
			float deposit=grain(st*vec2(2.31,13.5)+0.85*mineral+0.22*shale);
			float cuts=grain(st*vec2(52.0,15.0)+vec2(2.5*st.y,2.3*chip));
			float surface=0.76+0.25*mineral+0.18*deposit+0.12*(cuts-0.5)*detail;
			age=surface*(1.0-0.24*nick)*(0.95+0.10*shale);
			if(UV2.x<13.5){
				float joint=1.0-smoothstep(-5.965,-5.922,p.z);
				float lateral=exp(-1.54*abs(q.x-4.61));
				float runoff=smoothstep(0.53,0.89,grain(st*vec2(13.2,1.42)+0.2*shale));
				stone_color*=vec3(1.14,1.09,1.03)*(1.0-0.31*joint-0.17*runoff);
				float bedding=grain(st*vec2(6.3,31.7)+1.15*deposit);
				float pits=grain(st*72.0+3.8*chip);
				float tooth=mix(0.5,pits,detail);
				age*=0.66+0.32*bedding+0.25*tooth+0.11*detail*(fine-0.5);
				stone_color+=blue*(0.035+0.17*lateral)*mix(0.34,1.0,feather);
				stone_color*=0.63+0.24*lateral;
				stone_color*=1.0-0.44*exp(-8.1*abs(q.x-4.57));

				// Raking courtyard light across the dressed back wall only.
				// Project the sill and window bars along a sloping shaft in
				// room space. Let the same night transition tint the spill.
				float reach=p.y-0.29*p.x;
				float opening=smoothstep(2.86,4.38,reach)*(1.0-smoothstep(5.19,6.34,reach));
				float mullion=1.0-0.58*exp(-pow(abs(reach-4.91)*4.3,2.0));
				float shaft=opening*mullion*smoothstep(-3.87,2.04,p.x);
				float west=pool(vec3((p.x+3.61)*0.49,(p.y-4.06)*0.95,0.0));
				float spill=(0.56*shaft+0.24*west)*(1.0-smoothstep(4.08,4.77,q.x));
				// Candle bounce is confined to the exposed sides of the
				// seat. No point lights or changes to the dealer layer.
				float hearth_side=pool(vec3((p.x+2.64)*0.77,(p.y-3.39)*1.11,0.0));
				float return_side=pool(vec3((p.x-2.91)*0.95,(p.y-3.04)*1.13,0.0));
				float warm=(0.46*hearth_side+0.19*return_side)*(0.68+0.32*flicker);
				float split=clamp(0.87-0.56*rake_slope.x+0.22*wash,0.53,1.44);
				float chisel=0.64+0.36*max(0.0,normal.z)+0.43*abs(normal.x);
				float bed_light=(1.0-0.79*joint-0.12*runoff)*chisel*split;
				stone_color+=(blue*spill+amber*warm)*bed_light*(1.0-0.74*behind);
				// A cool rake travels from the west reveal above the chair.
				// The jamb breaks the light. At the end of the night the same
				// patch takes its colour from the burning courtyard.
				float height=p.y+0.25*p.x;
				float fan=smoothstep(2.81,3.61,height)*(1.0-smoothstep(4.18,4.91,height));
				float split_ray=1.0-0.61*pool(vec3(0.0,5.15*(height-3.96),0.0));
				float rake=fan*split_ray*(1.0-smoothstep(-2.85,1.98,p.x));
				float sky_bounce=0.88+0.12*sin(0.54*t+0.76*p.x+0.41*shale);
				float north=pool(vec3((p.x-2.68)*0.54,(p.y-4.29)*1.27,0.0));
				vec3 skylight=blue*sky_bounce*(0.48*rake+0.39*north);
				vec3 firelight=amber*(0.15+0.23*warm)*flicker*pool(vec3((q.x-3.14)*0.86,(p.y-2.88)*1.51,0.0));
				vec3 wash_light=(skylight+firelight)*(1.0-0.91*behind);
				stone_color+=wash_light*bed_light;
				// Read the real perimeter of each face. Moister beds stay dark
				// below the lip. Broken upper edges retain a thin chalk deposit.
				if(normal.z>0.995){
					vec2 edge_px=(1.0-abs(UV))/max(uv_span,vec2(0.0001));
					float margin=min(edge_px.x,edge_px.y);
					float worn_edge=1.0-smoothstep(0.38,2.44,margin+0.86*(chip-0.5));
					float bed=1.0-smoothstep(0.0,0.29,UV.y+1.0);
					float chalk=smoothstep(0.38,0.73,0.54*deposit+0.46*chip);
					float tint=smoothstep(0.86,1.12,value);
					stone_color*=mix(vec3(0.83,0.91,1.07),vec3(1.10,1.03,0.94),tint);
					stone_color*=1.0-0.23*bed-0.12*worn_edge+0.12*(bedding-0.5);
					float catch_light=clamp(0.46+0.42*UV.y+0.28*UV.x*side,0.0,1.0);
					stone_color+=(vec3(0.075,0.066,0.057)+wash_light)*worn_edge*catch_light*(0.22+0.96*chalk);
				}else{
					float cut=max(0.0,normal.y*0.73+side*normal.x*0.51);
					stone_color*=0.72+0.72*cut;
					stone_color+=(blue*0.36+wash_light)*cut*(0.52+0.48*chip)*(1.0-joint);
				}
				// Analytic contact behind the added relief. Invert the same
				// quadratic used in _curve at the midline of the stone band.
				float u_arch=clamp((p.y-3.54)/1.134,0.0,1.0);
				float arch_t=(1.32-sqrt(1.7424-1.28*u_arch))/0.64;
				float rib_distance=abs(abs(q.x-4.012)-0.829*(1.0-arch_t*arch_t));
				float penumbra=1.0-smoothstep(0.055,0.26+0.13*arch_t,rib_distance);
				stone_color*=1.0-0.63*penumbra*(1.0-smoothstep(4.63,4.86,p.y));
			}else{
				float grazed=max(0.0,dot(normal,normalize(vec3(-side*sign(bay),0.32,0.21))));
				float throat=exp(-15.0*abs(p.y-3.17))+exp(-18.0*abs(p.y-3.59));
				float neck=smoothstep(3.02,3.33,p.y)*(1.0-smoothstep(3.84,4.54,p.y));
				age*=0.88+0.14*deposit+0.12*chip+0.15*(fine-0.5)*detail;
				float candle=exp(-1.93*max(p.y-1.2,0.0))*step(q.x,5.4);
				stone_color*=1.02-0.36*throat;
				stone_color+=blue*(0.049+0.39*grazed)*(0.66+0.43*neck);
				stone_color+=vec3(0.225,0.084,0.029)*candle*flicker*(0.27+grazed);
				stone_color+=vec3(0.046,0.039,0.034)*neck*(0.61+0.43*normal.y);
			}
		}
		if(carved){
			float visibility=textureGrad(contact_atlas,contact_uv,contact_dx,contact_dy).r;
			// The fixed contact atlas contains the original window reveals.
			// Use the new relief's own depth for shading its inset surfaces.
			if(UV2.x>14.5){
				visibility=0.60+0.40*smoothstep(-5.88,-5.68,p.z);
				stone_color+=vec3(0.094,0.049,0.025)*max(0.0,normal.y)*flicker;
				float high_rib=smoothstep(3.29,4.29,p.y);
				float window_side=max(0.0,side*normal.x+0.32*normal.y);
				stone_color+=blue*(0.16+0.61*window_side)*high_rib*feather;
				stone_color+=amber*flicker*(0.11+0.33*window_side)*(1.0-high_rib)*feather;
			}
			float cavity=1.0-visibility;
			float flank=clamp(dot(rake_slope,vec2(-0.91*sign(bay)*side,0.52)),-0.32,0.32);
			float rough_patch=smoothstep(0.28,0.77,0.66*mineral+0.34*strata);
			float sparkle=smoothstep(0.04,0.30,flank)*detail*(0.24+0.56*rough_patch+0.42*nick);
			vec3 edge_light=mix(blue,vec3(0.40,0.22,0.11),clamp(glow+0.24,0.0,1.0));
			stone_color*=1.15+(0.36+0.38*rough_patch)*flank;
			stone_color+=edge_light*(0.043+0.16*sparkle)*smoothstep(-0.11,0.15,flank);
			stone_color*=1.0-0.86*cavity;
		}
		// The pierced parapet has real openings. Follow the same five
		// centres and four lobes as _bay, leaving the hollow fully open.
		if(mat>1.5 && !carved && bay_edge<1.463 && p.y<1.206 && p.z< -5.50 && p.z> -6.03){
			vec2 inset=vec2(mod(bay+0.2925,0.585)-0.2925,p.y-0.71);
			float a=atan(inset.y,inset.x+0.00001);
			float lip_dist=length(inset)-0.157-0.045*cos(4.0*a);
			float roll=1.0-smoothstep(0.008,0.046,abs(lip_dist-0.026));
			float chase=1.0-smoothstep(0.003,0.021,abs(lip_dist-0.082));
			float cold_edge=0.61+0.39*max(0.0,cos(a+0.86));
			float stone_face=smoothstep(-5.764,-5.713,p.z);
			float screen=smoothstep(0.409,0.453,p.y)*(1.0-smoothstep(0.962,1.006,p.y));
			float flame=exp(-2.65*(bay+0.46)*(bay+0.46))*flicker;
			vec3 rake=blue*(0.47+0.49*cold_edge)+vec3(0.258,0.106,0.029)*flame;
			// Recess the cut behind the shoulder of the moulding. A short
			// line on the rail picks up the light below each lantern.
			stone_color*=1.0-screen*(0.40*chase+0.22*(1.0-stone_face));
			stone_color+=rake*screen*(0.71+0.36*chip+0.21*mineral)*(roll*0.89+0.17*stone_face);
			float fillet=exp(-76.0*abs(p.y-1.113))+0.72*exp(-79.0*abs(p.y-0.397));
			stone_color+=rake*fillet*0.92;
			bevel=1.0;
			rim=0.0;
		}
		// Water collects in beds and under the gallery return. Keep the
		// paving and the existing baked contact map independent.
		if(mat<0.5 || mat>1.5){
			float pit=smoothstep(0.61,0.83,chip+0.14*mineral);
			float spall=(0.38+0.62*rim)*pit;
			float damp=(1.0-smoothstep(0.18,1.31,p.y+0.32*chip))*mineral;
			float soot=pool((source-vec3(0.0,0.63,-0.33))*vec3(5.1,1.21,3.1));
			float ledge=clamp(0.48+0.52*normal.y,0.0,1.0);
			// Mineral streaks below the rear lancets, broken where a projecting
			// block sheds water. Use the existing stone samples.
			float seep=pool(vec3((q.x-4.78+0.06*chip)*4.8,(p.y-2.7)*0.47,(p.z+5.68)*3.6));
			float streaked=seep*smoothstep(0.18,0.82,mineral+0.34*chip);
			stone_color*=vec3(1.0)-vec3(0.35,0.24,0.18)*damp-vec3(0.21,0.12,0.08)*streaked;
			stone_color+=vec3(0.043,0.043,0.035)*streaked*ledge*rim;
			// Old masonry above the chair stays darker at the springing.
			float recess_wall=pool(vec3(q.x*0.35,(p.y-4.1)*0.72,(p.z+5.7)*3.7));
			stone_color*=1.0-recess_wall*(0.14+0.27*rim+0.14*chip);
			stone_color+=blue*recess_wall*ledge*mineral*0.13;
			stone_color*=1.0-0.41*soot-0.26*spall-0.18*(1.0-clamp(bevel,0.0,1.0));
			stone_color+=vec3(0.046,0.042,0.036)*ledge*spall*(0.28+0.72*upper);
			// The hanging wool casts a broad, moving shadow behind its hem.
			float curtain_x=abs(q.x-4.012+0.038*wind_force+0.012*sin(t*2.4+p.y*6.0));
			float lower_hem=1.84+0.42*curtain_x+0.057*wind_force;
			float shadow_band=(1.0-smoothstep(0.39,0.68,curtain_x))*smoothstep(lower_hem-0.16,lower_hem+0.11,p.y);
			stone_color*=1.0-0.48*wall*shadow_band*(1.0-smoothstep(3.62,3.87,p.y));
			if(p.x>6.0){
				float spill=pool(vec3((abs(along)-1.17)*3.6,(p.y-2.58)*0.91,depth_in*1.7));
				stone_color+=mix(vec3(0.028,0.061,0.109),vec3(0.161,0.034,0.012),mineral)*spill*(0.51+restored);
			}
		}
		// Restrict the city bounce to stone within the two window surrounds.
		// Coordinates are local to the original room, before the wall batter.
		if(!floor_tile && bay_edge<1.68 && p.y>1.05 && p.y<5.09 && p.z< -5.37){
			float dusk_city=clamp(1.0-city_light,0.0,1.0);
			float cold_city=clamp(city_light-1.0,0.0,1.0);
			float burning=1.0-dusk_city-cold_city;
			vec3 outside=dusk_city*vec3(0.51,0.294,0.15)+burning*vec3(0.79,0.163,0.044)*flicker+cold_city*vec3(0.085,0.47,0.56);
			float hood=smoothstep(3.35,3.92,p.y);
			float edge_mask=smoothstep(0.71,0.94,bay_edge)*(1.0-smoothstep(1.16,1.61,bay_edge));
			float upper_mask=hood*(1.0-smoothstep(4.55,5.06,p.y));
			float sill_mask=1.0-smoothstep(0.022,0.163,abs(p.y-1.18));
			float surround=max(max(edge_mask,upper_mask),sill_mask)*(1.0-smoothstep(-5.77,-5.37,p.z));
			vec3 from_bay=normalize(vec3(-side*bay*0.92,2.91-p.y,-0.62));
			float grazing=min(1.0,abs(dot(normal,from_bay)));
			float sunken=smoothstep(-6.42,-5.78,p.z);
			float worn=smoothstep(0.24,0.76,chip*0.60+mineral*0.40);
			float undercut=1.0-smoothstep(0.32,0.91,value);
			float recess_contact=0.28*undercut+0.18*(1.0-sunken)+0.19*pow(1.0-grazing,3.0);
			float chisel=smoothstep(0.90,1.47,value)*(0.42+0.58*worn);
			float abrasion=smoothstep(0.54,0.81,chip+0.15*fine)*chisel;
			stone_color+=vec3(0.118,0.097,0.071)*surround*abrasion*(0.36+0.64*grazing);
			float glint=0.88+0.12*cos(t*1.36+3.09*p.y+side);
			float reflected=(0.108+0.32*grazing+0.24*chisel)*(1.0-0.36*overcast)*glint;
			stone_color*=1.0-surround*recess_contact;
			stone_color+=surround*(outside*reflected+vec3(0.11,0.096,0.077)*chisel)*(0.46+0.54*sunken)*(1.0-0.77*undercut);
		}
		col=value*stone_color*age*(0.35+0.65*bevel);
		col+=vec3(0.066,0.057,0.052)*rim*(0.26+0.56*upper)*age;
	}else if(mat<7.5){
		float timber=grain(st*vec2(55.0,3.5)+mineral*1.15);
		float polish=0.42+0.38*abs(normal.z)+0.37*abs(normal.y);
		float warmth=0.87+0.70*glow;
		float aisle=depth_in;
		float recess=0.56+0.52*smoothstep(-0.134,0.27,aisle);
		float trim=min(min(abs(p.y-1.18),abs(p.y-2.40)),abs(p.y-3.60));
		float under=1.0-0.45*(1.0-smoothstep(0.0,0.182,trim))*step(aisle,0.27);
		float ridge=pow(clamp(abs(dot(normal,normalize(vec3(0.52,0.45,0.8)))),0.0,1.0),11.0);
		if(mat<3.5) col=vec3(0.235,0.102,0.045)*(0.43+timber*0.91+0.26*fine);
		else if(mat<4.5) col=vec3(0.43,0.228,0.089)*(0.50+0.81*pow(abs(normal.y),3.0)+0.32*chip+0.93*ridge);
		else if(mat<5.5) col=mix(vec3(0.175,0.113,0.084),vec3(0.28,0.083,0.031),smoothstep(0.64,1.14,value))*(0.55+0.59*timber);
		else if(mat<6.5) col=vec3(0.55,0.337,0.159)*(0.82+0.18*sin(424.0*p.y));
		else col=vec3(0.92,0.56,0.227)*(0.64+0.37*ridge);
		if(mat<6.5&&p.x < -6.4){
			float reflection=pool((local-vec3(0.14,3.56,0.19))*vec3(0.77,0.92,2.4));
			warmth*=recess*under*(1.04+0.55*reflection);
			if(mat>4.5&&mat<5.5) warmth*=1.20;
		}
		if(mat>3.5&&mat<4.5&&bay_edge>0.96&&wall>0.5){
			col+=vec3(0.214,0.135,0.064)*ridge+blue*0.26;
		}
		if(mat>3.5&&mat<4.5&&bay_edge<0.72&&wall>0.5) warmth*=0.52;
		if(mat>3.5&&mat<4.5&&abs(q.x-4.012)<0.69&&p.y>3.45){
			// Brass studs on the upper rail share the window's cool edge.
			col+=blue*(0.16+0.54*max(0.0,normal.x*side))+amber*ridge*0.67;
		}
		col=(col*warmth*grit*value*polish+amber*glow*0.19);
		if(mat>3.5&&mat<4.5){
			float bronze=pool((lamp_q-vec3(5.72,1.47,-5.83))*vec3(3.0,2.91,3.0));
			col+=vec3(0.418,0.19,0.035)*(ridge+0.23*chip)*flicker*bronze;
			col+=blue*0.59*bronze*pow(abs(normal.x),4.0);
			if(length(cage.xz)<0.219 && cage.y>=-0.003 && cage.y<0.761){
				float hammer=grain(st*92.0)+0.37*grain(st*171.0);
				float oxide=smoothstep(0.39,0.88,hammer+0.19*mineral);
				float polish_edge=smoothstep(0.98,1.48,value);
				float lip_wear=clamp(0.18+0.74*polish_edge+0.26*ridge,0.0,1.0);
				float copper=lip_wear*(0.84-0.52*oxide);
				vec3 metal=mix(vec3(0.034,0.026,0.023),vec3(0.31,0.159,0.057),copper);
				float angle=atan(cage.x,cage.z+0.00001);
				float vent=1.0-smoothstep(0.15,0.42,abs(sin(8.0*angle+1.57)));
				vent*=smoothstep(0.499,0.513,cage.y)*(1.0-smoothstep(0.539,0.554,cage.y));
				float reflected_fire=abs(dot(normal,normalize(ember-cage)));
				metal*=0.46+0.63*hammer+0.54*abs(normal.y);
				metal+=vec3(0.38,0.138,0.027)*flicker*reflected_fire*(0.24+0.76*ridge);
				metal+=blue*(0.21+0.58*ridge)*max(0.0,normal.y);
				col=mix(metal,vec3(0.016,0.009,0.006)+vec3(0.34,0.082,0.009)*flicker,vent);
			}
		}
	}else if(mat<9.5){
		col=vec3(1.42,0.71,0.135)*value*1.18*flicker;
		if(mat>8.5){
			// Project the wick through each pane onto the axial plane.
			// The eye and frame use the same pre-batter room coordinates.
			vec3 sight=q-vec3(0.0,3.99,8.392);
			vec2 wick_uv=cage.xy-cage.z*sight.xy/sight.z;
			float height_l=0.183+0.016*sin(7.13*t+side)+0.012*cos(11.2*t+side);
			float h=clamp((wick_uv.y-0.137)/height_l,0.0,1.0);
			float bend=draught*h*h+0.008*h*sin(gust_phase*2.11-7.0*h);
			float across=abs(wick_uv.x-bend);
			float width_l=0.045*pow(max(0.0,sin(h*3.14159)),0.61)*(1.26-0.81*h);
			float soft=clamp(sample_width*0.67,0.003,0.025);
			float body=(1.0-smoothstep(width_l-soft,width_l+soft,across))*smoothstep(0.132,0.155,wick_uv.y)*(1.0-smoothstep(0.137+height_l-soft,0.137+height_l+soft,wick_uv.y));
			float core=exp(-pow(across*38.0,2.0)-pow(abs(h-0.29)*4.16,2.0))*step(0.137,wick_uv.y);
			float halo=pool(vec3((wick_uv-ember.xy)*vec2(10.2,7.8),0.0));
			float soot=smoothstep(0.256,0.404,cage.y+0.052*(chip-0.5)+0.024*mineral);
			float edge_glass=1.0-smoothstep(0.04,0.21,min(UV.x,1.0-UV.x));
			float transmission=clamp(0.97-0.65*soot-0.21*edge_glass-0.12*chip,0.12,1.0);
			vec3 flame_color=vec3(1.69,0.638,0.073)*body+vec3(1.81,1.65,0.86)*core;
			float wick_line=(1.0-smoothstep(0.005,0.012,abs(wick_uv.x)))*(1.0-smoothstep(0.146,0.164,wick_uv.y));
			col=vec3(0.045,0.023,0.016)+blue*(0.04+0.16*edge_glass+0.11*mineral);
			col+=transmission*flicker*(flame_color+vec3(1.16,0.394,0.044)*halo+vec3(0.15,0.034,0.006));
			col*=1.0-0.81*wick_line;
			col+=vec3(0.14,0.102,0.066)*smoothstep(0.79,0.93,chip)*edge_glass;
		}
	}else if(mat<10.5){
		if(abs(value-2.0)>0.25){
			// Use the actual D416 fabric. A single upright copy is fixed to
			// the weave on both sides. Blend only the perimeter into the silk.
			vec2 margin=min(stamp,1.0-stamp);
			float panel_mask=smoothstep(0.0,0.075,min(margin.x,margin.y));
			vec3 ink=textureGrad(standard_map,stamp,cloth_dx,cloth_dy).rgb;
			float beam=abs(UV.x-0.5);
			float aa=clamp(needle_width,0.0012,0.018);
			float fade=smoothstep(0.56,1.0,UV.y);
			float fleck=grain(UV*vec2(42.0,93.0));
			// Brocade resolves into a quiet average once threads shrink below a pixel.
			float visible_yarn=1.0-smoothstep(0.0013,0.0038,aa);
			float warp=sin(492.0*UV.x+2.4*sin(14.0*UV.y));
			float weft=sin(1030.0*UV.y+warp*0.61);
			float yarn=visible_yarn*(0.068*warp+0.057*weft+0.054*weft*warp);
			// Track dye loss in the weave, not in world space as it sways.
			float bleach=smoothstep(0.02,0.47,side*(UV.x-0.5))*smoothstep(0.12,0.88,UV.y+0.27*fleck);
			float nap=grain(UV*vec2(12.7,5.4));
			float wear=0.88+0.17*fleck-0.15*fade-0.13*nap;
			float slope=cloth_axis.x*sign(value);
			// Cool grazing light from above and warm bounce from the
			// sill separate inward folds from edges lifted by the wind.
			float facing_sky=max(0.0,dot(cloth_axis,normalize(vec3(0.88*side,0.48,0.18))));
			float facing_lamp=max(0.0,dot(cloth_axis,normalize(vec3(0.66*side,-0.62,0.32))));
			float fold_shade=smoothstep(-0.058,0.043,drape_rest+5.506-0.053*UV.y*UV.y);
			float facet=clamp(0.50+0.37*cloth_axis.z+0.46*slope+0.14*fold_shade,0.24,1.32);
			float velvet=pow(1.0-abs(cloth_axis.z),1.7);
			float glint=pow(max(0.0,dot(cloth_axis,normalize(vec3(0.46*sign(value),0.19,0.87)))),9.0);
			float sill=smoothstep(-0.45,0.44,sign(value)*(UV.x-0.5));
			vec3 sky_edge=mix(vec3(0.121,0.175,0.324),vec3(0.46,0.109,0.024),crisis);
			vec3 cloth=mix(vec3(0.13,0.006,0.019),vec3(0.32,0.021,0.036),0.75*nap+0.25*fleck);
			// Sample the original dye along the light axis for a raised thread edge.
			vec2 step_uv=vec2(0.0057*side,-0.0046);
			float high=textureGrad(standard_map,stamp+step_uv,cloth_dx,cloth_dy).r;
			float low=textureGrad(standard_map,stamp-step_uv,cloth_dx,cloth_dy).r;
			float relief=clamp(4.5*(low-high),-1.0,1.0)*panel_mask;
			float floss=smoothstep(0.065,0.32,ink.r)*panel_mask;
			float satin=0.76+0.24*visible_yarn*sin(679.0*UV.x+912.0*UV.y+warp);
			cloth=mix(cloth,ink*vec3(1.33,1.44,1.65),panel_mask);
			cloth*=1.0+0.46*min(relief,0.0);
			cloth+=vec3(0.37,0.116,0.046)*satin*(max(relief,0.0)+floss*(0.23+0.47*glint));
			// The eastern hanging faces the chapel. Preserve the heraldry.
			float exposed_edge=smoothstep(0.28,0.49,beam)*(1.0-panel_mask);
			float worn_wool=exposed_edge*(0.36+0.28*side+0.36*fleck)*smoothstep(0.22,0.82,UV.y);
			cloth=mix(cloth,vec3(0.33,0.084,0.058),bleach*0.34+worn_wool*0.47);
			cloth*=1.0-0.18*exposed_edge*(1.0-fleck);
			float gather=0.55+0.45*smoothstep(-0.037,0.061,drape_rest+5.525-0.049*UV.y);
			cloth*=facet*wear*(1.0+yarn)*gather;
			float anchor_d=min(abs(beam-0.202),abs(beam-0.432));
			float under_tab=1.0-smoothstep(0.038,0.082,anchor_d);
			cloth*=1.0-0.58*under_tab*(1.0-smoothstep(0.051,0.084,UV.y));
			float pile=0.56+0.44*grain(vec2(34.0*UV.x+nap,8.0*UV.y));
			cloth+=pile*(vec3(0.111,0.019,0.038)*glint+sky_edge*sill*(0.34*velvet+0.29*glint));
			cloth+=sky_edge*facing_sky*facing_sky*sill*0.52;
			float nap_light=pow(max(0.0,1.0-abs(cloth_axis.z)),2.7);
			cloth+=vec3(0.269,0.051,0.044)*nap_light*(0.24+0.76*facing_lamp);
			float bracket_shade=1.0-smoothstep(0.03,0.20,UV.y+0.035*nap);
			cloth*=1.0-0.39*bracket_shade;
			cloth+=vec3(0.149,0.047,0.013)*flicker*fade*(0.29+facing_lamp*sill);
			float thin=(0.38+0.62*bleach)*(0.26+0.74*fleck)*(1.0-panel_mask);
			cloth=mix(cloth,vec3(0.128,0.059,0.047),thin*0.24);
			cloth+=vec3(0.18,0.024,0.008)*thin*fade*facing_sky*fold_shade;
			cloth*=0.86+0.14*fold_shade;
			col=cloth*(0.61+0.39*smoothstep(0.006,0.102,UV.y))*(1.0-0.28*fade);
			if(abs(value)>2.5) col*=0.72;
			if(abs(value)>3.5) col=cloth*(0.54+0.54*fleck);
			if(abs(value)>4.5) col=cloth*(0.79+0.27*slope);

			// The original print stays intact. Only bare cloth has abraded
			// fibres. Use the weave coordinates so wear travels with the hem.
			float bare=1.0-panel_mask;
			if(bare>0.0){
				float bundle=grain(UV*vec2(25.0,7.0)+0.21*nap+side);
				float cross_thread=grain(UV*vec2(9.0,57.0)+0.18*bundle);
				float slub=mix(0.5,fleck,1.0-smoothstep(0.009,0.019,aa));
				float fray=smoothstep(0.61,0.91,UV.y+0.19*(bundle-0.5));
				float loose=smoothstep(0.37,0.50,beam+0.052*(cross_thread-0.5));
				float rubbed=max(fray,loose*smoothstep(0.16,0.62,UV.y));
				float fuzz=clamp(0.31*bundle+0.25*cross_thread+0.44*slub,0.0,1.0);
				vec3 wool=col*(0.57+0.53*bundle+0.52*slub);
				// Little tufts of exposed warp pick up the sill light. Leave
				// the valleys dark instead of a bright line along the edge.
				float tuft=smoothstep(0.21,0.82,fuzz);
				float grazing=0.55+0.26*facing_lamp+0.22*fold_shade;
				vec3 fibre=vec3(0.33,0.044,0.023)*(0.78+0.22*flicker);
				wool+=fibre*tuft*rubbed*grazing;
				wool+=sky_edge*velvet*(0.04+0.08*loose)*tuft;
				col=mix(col,wool,bare);
			}
			// Worn couched cord along the existing welt. Filter the stitches
			// down to their mean coverage before the gaps become subpixel.
			float running=0.73+0.27*sin(368.0*UV.y+side)*(1.0-smoothstep(0.003,0.008,aa));
			float rubbed_out=smoothstep(0.55,0.76,UV.y+0.08*(fleck-0.5));
			float cord=(0.27+0.73*fleck)*running*(1.0-rubbed_out)*smoothstep(0.05,0.13,UV.y);
			float seam=1.0-smoothstep(0.001,0.003+aa,abs(beam-0.445));
			float trim=abs(value)>4.5?1.0:0.42*seam*min(1.0,0.003/aa);
			col+=vec3(0.49,0.217,0.072)*trim*cord*gather*(0.55+0.68*facing_lamp+0.47*glint);
		}else{
			float worn=0.68+0.32*chip+0.12*fine;
			// A faded six-pointed ornament woven into the near curtain.
			vec2 cloth=vec2(UV.x-0.585,(UV.y-0.72)*2.65);
			float a=atan(cloth.y,cloth.x+0.0001);
			float r=length(cloth);
			float knot=r*(0.97+0.26*cos(6.0*a));
			float stitch_mark=line(knot-0.243,0.015)+line(r-0.263,0.009)+line(knot-0.121,0.012);
			float pleat=0.52+0.48*sin(19.0*UV.x+0.93*UV.y+0.32*sin(4.0*UV.y)+0.72);
			col=vec3(0.262,0.020,0.022)*(0.32+0.73*pleat)*worn;
			col+=vec3(0.159,0.018,0.007)*stitch_mark*pleat*worn;
			col+=vec3(0.105,0.011,0.004)*pleat*smoothstep(0.30,0.94,UV.y);
			float selvedge=line(UV.x-0.964,0.007)+line(UV.y-0.979,0.005);
			float threads=0.78+0.22*sin(UV.y*260.0+UV.x*27.0);
			col*=0.68+0.39*pleat;
			col+=vec3(0.162,0.052,0.016)*selvedge*threads*worn;
			col+=vec3(0.101,0.008,0.007)*pow(pleat,5.0)*smoothstep(0.4,0.83,UV.y);
			col*=0.46+0.54*smoothstep(0.11,0.67,UV.y);
		}
		if(abs(value-2.0)<0.25) col*=0.57+0.43*smoothstep(0.0,0.04,min(UV.x,1.0-UV.x));
	}else if(mat<11.5){
		// Lead cames follow the two figures and the castle on the original
		// memory pane. Cast a narrow lip across both sides of the joint.
		vec2 uv=UV;
		vec2 tile=uv*vec2(7.0,9.0);
		float piece=hash(floor(tile+0.15*sin(tile.yx)));
		vec2 bubble=vec2(grain(tile*1.7),grain(2.3*tile+3.7))-0.5;
		vec2 bend=(bubble*0.0039+vec2(piece-0.5,0.0)*0.0026);
		float px=clamp(max(fwidth(uv.x),fwidth(uv.y)),0.001,0.023);
		vec3 pigment=texture(history,uv+bend,-0.52).rgb;
		vec3 near_mix=texture(history,uv+bend,1.07).rgb;
		pigment=max(vec3(0.0),pigment+0.67*(pigment-near_mix));
		float u=uv.x-0.50;
		float castle=abs(length(vec2(u,(uv.y-0.20)*1.21))-0.208);
		float crest=abs(uv.y-(0.623+0.97*abs(u)-0.61*u*u));
		float arch_left=abs(length((uv-vec2(0.095,0.531))*vec2(1.0,1.16))-0.264);
		float arch_right=abs(length((uv-vec2(0.903,0.524))*vec2(1.0,1.15))-0.268);
		float joint=min(min(arch_left,arch_right),min(castle,crest));
		float edge=abs(abs(u)-0.463);
		float saddle=abs(abs(uv.y-0.52)-0.222);
		float metal=min(joint,min(edge,saddle*0.74));
		float came=1.0-smoothstep(0.002,0.005+0.42*px,metal);
		float bead=1.0-smoothstep(0.001,0.002+0.38*px,abs(metal-0.006));
		float weakness=abs(uv.x-0.784-0.31*(uv.y-0.27)-0.006*sin(173.0*uv.y)-0.012*sin(63.0*uv.y));
		float crack=(1.0-smoothstep(0.0006,0.0016+px*0.32,weakness))*(1.0-smoothstep(0.018,0.14,abs(uv.y-0.31)));
		// The 24 existing memories progressively backlight separate pieces.
		float awake=smoothstep(0.68*piece+0.12*uv.y,0.20+0.68*piece+0.12*uv.y,restored);
		float lit=0.60+0.66*awake+0.21*hovered.z;
		float luma=dot(pigment,vec3(0.26,0.63,0.11));
		vec3 transmitted=max(vec3(0.0),mix(vec3(luma),pigment,1.34));
		vec3 reflected=mix(vec3(0.029,0.058,0.112),vec3(0.157,0.030,0.009),crisis);
		float pane_light=pool(vec3(5.8*u,4.45*(uv.y-0.173),0.0));
		col=transmitted*lit*(0.79+0.43*piece)+reflected*(0.24+0.45*piece);
		col+=vec3(0.24,0.076,0.018)*pane_light*(0.64+0.36*flicker);
		col*=1.0-0.26*crack;
		col=mix(col,vec3(0.018,0.012,0.019),0.92*came);
		col+=vec3(0.132,0.087,0.051)*bead*(0.23+0.68*piece)*flicker;
		col+=amber*taper*0.15*flicker;
	}else{
		col=vec3(0.04,0.021,0.012);
	}
	// Warm grazing light catches the nearest stone edges and shelf.
	vec3 wick=source*vec3(2.28,2.3,2.16);
	float shelf=pool((source+vec3(0,0.436,-0.027))*vec3(1.73,3.63,1.86));
	if(side>0.0) shelf+=0.42*pool((local-vec3(0,1.38,0.37))*vec3(1.18,3.93,2.5));
	col+=vec3(0.154,0.065,0.012)*flicker*(pool(wick)+0.63*shelf);
	if(mat<2.5){
		float edge=smoothstep(0.0,0.32,min(abs(p.y-1.04),abs(p.y-3.50)));
		float carving=pool((q-vec3(6.18,2.52,-5.85))*vec3(0.51,0.26,1.46));
		col*=1.0-0.43*(1.0-edge)*carving;
		col*=0.58+0.42*dusk;
		if(mat<0.5||mat>1.5){
			float inside=1.0-smoothstep(0.36,0.58,depth_in);
			float base=0.42+0.58*smoothstep(-0.02,0.22,p.y);
			float lintel=pool(vec3(0,6.44*(p.y-1.10),0))*inside;
			float joint=pool(vec3((q.x-7.25)*3.15,0,(p.z+5.73)*3.83));
			col*=base*(1.0-0.43*joint);
			if(side>0.0) col*=1.0-0.46*lintel;
			if(side>0.0&&along>1.20) col*=1.0-0.24*inside;
			if(mat<0.5) col+=vec3(0.025,0.018,0.017)*grit*inside*dusk;
		}
	}
	if(mat>=2.5&&mat<7.5&&p.x< -6.4){
		col*=0.36+0.64*smoothstep(0.012,0.174,p.y);
	}
	// Warm candle edges and gentle peripheral falloff keep the cards dominant.
	float outer=smoothstep(7.41,9.31,q.x+0.25*max(0.0,p.y-3.51));
	ALBEDO=col*(1.0-0.32*outer);
}
"""

# One depth-tested layer for light scattered in the dust. Anchor each pool
# to its actual wick so the near column can occlude it as the camera moves.
func _air_light(chimneys: PackedVector3Array) -> void:
	_air.name = "WindowLight"
	_air.begin()
	for flue in chimneys:
		var width := Vector3.RIGHT*0.49
		var drift := Vector3(0.48,1.55,0)
		_air.face(flue-width,flue+width,flue+width+drift,flue-width+drift,4,flue.x)
	for origin: Vector3 in wicks+lamps:
		var lantern := origin in lamps
		var toward := (Vector3(0,3.99,7.85)-origin).normalized()
		var at := origin+toward*0.057
		if not lantern:
			var root := at+Vector3.UP*0.105
			var ribbon := Vector3.RIGHT*0.137
			var rise := Vector3.UP*0.78
			_air.face(root-ribbon,root+ribbon,root+ribbon+rise,root-ribbon+rise,3,origin.x)
		var spread := (0.614*EAST_SCALE if origin.x>0 else 0.614) if lantern else (0.482 if origin.x<0.0 else 0.646)
		var span := Vector3.UP.cross(toward).normalized()*spread
		var height := toward.cross(span)*1.19
		_air.face(at-span-height,at+span-height,at+span+height,at-span+height,0,1.13 if lantern else (1.31 if origin.x<0.0 else 0.88))
	for side: float in [-1,1]:
		# Integrate along the flight of the light. Slice positions are in
		# metres, independent of the camera and shared by both windows.
		for j: int in range(9):
			var d := (j+0.5)*0.42
			var z := -5.93+d
			var base := Vector3(side*(6.18-0.14*d),0.01,z)
			var span := Vector3.RIGHT*(1.11+d*0.068)
			var up := Vector3.UP*maxf(0.12,4.19-0.86*d)
			_air.face(base-span,base+span,base+span+up,base-span+up,1,d)
		# Sparse motes are tiny, depth-tested diamonds within the same batch.
		var rng := RandomNumberGenerator.new()
		rng.seed = 5114+int(side)
		for j: int in range(92):
			var d := rng.randf_range(0.37,3.57)
			var x := side*(6.18-0.14*d+rng.randf_range(-0.88,0.88))
			var at := Vector3(x,rng.randf_range(0.17,3.87-0.91*d),d-5.93)
			var r := rng.randf_range(0.007,0.018)
			var u := Vector3.RIGHT*r
			var v := Vector3.UP*r
			_air.face(at-u-v,at+u-v,at+u+v,at-u+v,2,rng.randf_range(0.0,61.0))
	_air.seal(SCATTER)
	add_child(_air)

const SCATTER := """
shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled;
uniform float hours;
uniform float night;
varying vec3 p;
void vertex(){
	if(UV2.x>2.5){
		float rise=1.0-UV.y;
		VERTEX.x+=rise*0.079*sin(hours*1.44+UV2.y);
	}else if(UV2.x>1.5){
		float seed=UV2.y;
		float t=hours*(0.32+0.11*night)+seed;
		VERTEX.x+=0.121*sin(t)+0.061*cos(1.83*t+seed);
		VERTEX.y+=0.174*sin(t*0.79+seed);
		VERTEX.z+=0.17*cos(0.87*t);
	}
	p=VERTEX;
}
void fragment(){
	float side=sign(p.x);
	float flicker=0.95+0.091*sin(hours*5.83+side)+0.067*cos(hours*9.37+side*2.63)+0.042*sin(hours*14.2);
	if(UV2.x>2.5){
		float h=1.0-UV.y;
		float wave=hours*1.37-8.2*h+UV2.y*3.2;
		float curl=0.07*sin(wave)+h*0.14*cos(1.84*wave-0.6*hours);
		float strand=(UV.x-0.5-curl)/(0.041+0.23*h);
		float whorl=exp(-strand*strand)*(0.61+0.39*sin(wave+3.0*h));
		ALBEDO=vec3(0.52,0.39,0.32);
		if(UV2.x>3.5){
			ALBEDO=mix(vec3(0.16,0.22,0.33),vec3(0.52,0.15,0.071),smoothstep(1.5,4.0,night));
		}
		ALPHA=(UV2.x>3.5?0.43:0.18)*whorl*smoothstep(0.0,0.17,h)*(1.0-smoothstep(0.21,0.98,h));
	}else if(UV2.x<0.5){
		bool west_flame=side<0.0&&UV2.y>1.2;
		vec2 d=2.0*(UV-0.5);
		d.x+=0.018*sin(hours*6.5+p.x*5.91);
		if(west_flame){
			d.y+=0.074;
			d*=vec2(1.23,0.74);
		}
		float r=length(d);
		float core=exp(-dot(d,d)*32.0);
		float veil=pow(max(1.0-r,0.0),2.67);
		ALBEDO=vec3(0.91,0.338,0.049)*veil+vec3(0.51,0.30,0.109)*core;
		if(west_flame){
			ALBEDO=vec3(1.19,0.266,0.016)*veil+vec3(0.68,0.226,0.041)*core;
		}
		// Keep scattered light off the centre of the lantern glass.
		if(abs(UV2.y-1.13)<0.02){
			ALBEDO*=0.49+0.45*smoothstep(0.09,0.52,r);
		}
		ALPHA=0.47*UV2.y*flicker;
	}else{
		// Back-project the point into the lancet. Occlusion by the sill,
		// shoulders and cusp tips travels through the beam with depth.
		float d=p.z+5.93;
		float x=abs(p.x)-6.18+d*0.14;
		float y=p.y+d*0.92;
		float a=abs(x);
		float blur=0.067+0.082*d;
		float crown=4.16-0.41*a-0.28*a*a-0.13*exp(-90.0*(a-0.61)*(a-0.61));
		float gap=min(0.925-a,min(crown-y,y-1.215));
		float stop=smoothstep(-blur,blur,gap);
		float red=smoothstep(1.58,4.15,night);
		float mist=smoothstep(0.0,1.36,night);
		float wind=hours*(0.26+0.087*night);
		float streak=x*1.35+y*0.15-0.27*d+0.04*sin(wind+side*2.13);
		float key=exp(-9.5*streak*streak);
		float glint=exp(-72.0*(streak-0.43)*(streak-0.43));
		float cut=exp(-93.0*(streak+0.61)*(streak+0.61));
		float ripple=0.82+0.12*sin(3.1*x-1.7*y+wind)+0.06*cos(3.3*d+2.1*y-wind*1.12);
		float density=stop*ripple*(0.14+0.96*key+0.55*glint+0.43*cut);
		vec3 tint=mix(vec3(0.29,0.53,0.95),vec3(1.0,0.249,0.059),red);
		if(UV2.x<1.5){
			float tail=1.0-smoothstep(2.01,3.85,d);
			float floor_fade=smoothstep(0.0,0.49,p.y);
			ALBEDO=tint;
			float west=1.0-step(0.0,side);
			float haze=0.068+0.032*west*key;
			ALPHA=haze*density*tail*floor_fade*(1.0+0.36*mist)*(1.0-0.29*red);
		}else{
			vec2 delta=UV*2.0-1.0;
			float disc=1.0-smoothstep(0.02,0.99,dot(delta,delta));
			float pulse=0.48+0.45*sin(UV2.y*2.7+wind*1.71);
			ALBEDO=mix(tint,vec3(1.0,0.86,0.63),0.56);
			ALPHA=min(0.63,1.18*density*disc*pulse)*smoothstep(0.02,0.44,p.y);
		}
	}
}
"""
