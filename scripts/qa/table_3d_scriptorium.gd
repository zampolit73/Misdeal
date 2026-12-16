extends "res://scripts/qa/table_3d_stonework.gd"
## Act I. The west aumbry and the east chapel flank two open lancets.
## World-space lighting and draughts share the exterior's clock.
enum { ASHLAR, TILE, CUT, OAK, BRASS, VOLUME, LEAF, TAPER, FLAME, LIGHT, SILK, GLASS, JOURNAL, ARCHIVE, GARNET, SAND, INK, LENS }
const BAY := 6.18
const REAR := -5.96
const DECK := 2.43
const COVER := Vector2(0.87,1.02)
# Slight batter keeps the columns upright in the high-angle table camera.
const ROOM := Transform3D(Vector3.RIGHT,Vector3(0,1,-0.20),Vector3.BACK,Vector3(0,0,0.48))
var wicks: Array[Vector3] = []
var lamps: Array[Vector3] = []
const Builder := preload("res://scripts/qa/table_3d_stonework.gd")
var _air := Builder.new()
var hits: Array[PackedVector3Array] = []

func build() -> void:
	name = "Scriptorium"
	begin()
	frame = ROOM
	block(Vector3(0,3,REAR-0.26),Vector3(10.39,6.5,0.48),ASHLAR,0.68)
	block(Vector3(0,-0.14,-0.4),Vector3(20,0.28,15),TILE)
	for side: float in [-1,1]:
		frame = ROOM
		block(Vector3(side*8.50,3,REAR-0.26),Vector3(2.64,6.5,0.48),ASHLAR)
		block(Vector3(side*8.97,3,-1.92),Vector3(0.48,6.5,8.5),ASHLAR)
		# The paired ribs meet the main arch at the spring line. Their
		# return carries the narrower vault over the two side niches.
		_vault(side)
		_bay(side)
		_pennant(side)
		frame = ROOM*Transform3D(Basis(Vector3.UP,-side*0.69),Vector3(side*7.77,0,-4.57))
		block(Vector3(0,2.71,-0.4),Vector3(2.26,5.44,0.38),ASHLAR,0.8)
		if side<0:
			_cabinet()
		else:
			_chapel()
		_column(-side*0.854,0.13,3.59,0.11)
		_column(side*0.86,0.13,3.59,0.16)
	seal(ROOM_SHADER)
	_air_light()
	var pane := (load("res://assets/story/a1v2/approved_vitrazh_memory.png") as Texture2D).get_image()
	pane.generate_mipmaps()
	finish.set_shader_parameter("history",ImageTexture.create_from_image(pane))
	finish.set_shader_parameter("squad",load("res://assets/pixel/ui/table_navigation_v5/squad_journal.png"))
	finish.set_shader_parameter("archive",load("res://assets/pixel/ui/table_navigation_v5/archive_grimoire.png"))

func light(t: float,phase: int,focus: Vector3,found: Color) -> void:
	_air.finish.set_shader_parameter("hours",t)
	_air.finish.set_shader_parameter("night",float(phase))
	finish.set_shader_parameter("hours",t)
	finish.set_shader_parameter("night",float(phase))
	finish.set_shader_parameter("hovered",focus)
	finish.set_shader_parameter("restored",found.a)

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
	for i: int in range(7):
		var v := Vector3.BACK.rotated(Vector3.UP,(i-3)*0.48)
		shaft(p+v*r*1.10+Vector3.UP*(h-0.225),r*0.09,r*0.34,0.16,CUT,1.45,5)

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
				if t0>u:
					face(path.call(a,u),path.call(a,t0),path.call(b,t0),path.call(b,u),kind,0.41)
				face(path.call(a,t0),path.call(a,v),path.call(b,v),path.call(b,t0),kind,tone*b.z)
			var top_a := _curve(x,h,s*w,rise,u,z-0.22)
			var top_b := _curve(x,h,s*w,rise,v,z-0.22)
			face(top_a,top_b,Vector3(top_b.x,6.7,top_b.z),Vector3(top_a.x,6.7,top_a.z),ASHLAR,0.76)
	var peak := Vector3(x,h+rise-0.06*r,z+0.35*r)
	for side: float in [-1,1]:
		face(peak,peak+Vector3(side*r*0.31,0.89*r,0),peak+Vector3(0,1.26*r,r*0.12),peak+Vector3(0,0.34*r,r*0.23),kind,1.03+side*0.21)
		rod(peak,peak+Vector3(side*r*0.31,0.89*r,0),0.025*r,kind,1.27)
	var jewel := peak+Vector3(0,0.58*r,0.153*r)
	for side: float in [-1,1]:
		face(jewel-Vector3.UP*r*0.36,jewel+Vector3.RIGHT*side*r*0.133,jewel+Vector3.UP*r*0.265,jewel+Vector3.BACK*r*0.115,kind,1.55+side*0.36)

func _bay(s: float) -> void:
	var x := BAY*s
	for side: float in [-1,1]:
		_column(x+side*1.22,REAR+0.06,3.55,0.214)
		_column(x+side*1.52,REAR+0.18,3.85,0.124)
	_arch(x,REAR+0.10,3.55,1.022,0.80,0.555,CUT)
	# A second ring recessed into the reveal, tying the view to the wall thickness.
	_arch(x,REAR-0.155,3.49,0.962,0.738,0.217,CUT)
	for edge: float in [-1,1]:
		_column(x+edge*1.027,REAR-0.126,3.49,0.097)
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
	_lantern(Vector3(x-s*0.46,1.211,REAR+0.13))

func _lantern(p: Vector3) -> void:
	lamps.append(frame*(p+Vector3(0,0.235,0.178)))
	shaft(p,0.178,0.171,0.052,BRASS,0.55,8)
	shaft(p+Vector3.UP*0.054,0.173,0.149,0.035,BRASS,0.92,8)
	shaft(p+Vector3.UP*0.07,0.132,0.132,0.334,LIGHT,1.0,8)
	for i: int in range(6):
		var v := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/6)
		shaft(p+v*0.151,0.021,0.016,0.45,BRASS,0.46,6)
	shaft(p+Vector3.UP*0.40,0.19,0.19,0.036,BRASS,0.70,8)
	shaft(p+Vector3.UP*0.434,0.18,0.052,0.124,BRASS,0.49,8)
	hoop(p+Vector3.UP*0.617,0.074,0.014,BRASS,0.54)
	for s: float in [-1,1]:
		rod(p+Vector3(0.078*s,0.39,0.12),p+Vector3(0.016*s,0.33,0.149),0.012,BRASS,0.63)
		rod(p+Vector3(0.105*s,0.087,0.09),p+Vector3(0.042*s,0.162,0.136),0.013,BRASS,0.63)

func _pennant(s: float) -> void:
	var center := Vector3(4.01*s,3.8,REAR+0.29)
	rod(center-Vector3.RIGHT*0.55,center+Vector3.RIGHT*0.55,0.037,BRASS)
	for side: float in [-1.0,1.0]:
		var knob := center+Vector3.RIGHT*side*0.51
		shaft(knob-Vector3.UP*0.049,0.052,0.052,0.099,BRASS,1.02,8)
		rod(knob,knob-Vector3.BACK*0.39,0.039,BRASS,0.47)
		for spacing: float in [0.13,0.32]:
			var tab := center+Vector3(spacing*side,-0.039,0.012)
			block(tab,Vector3(0.072,0.169,0.07),VOLUME,1.16)
			hoop(tab+Vector3.BACK*0.038,0.020,0.008,BRASS)
	var grid := PackedVector3Array()
	var coords := PackedVector2Array()
	for i: int in range(41):
		for j: int in range(17):
			var u := i/40.0
			var v := j/16.0
			var tear := 0.43*absf(2*u-1)+0.224*maxf(0.0,1.0-absf(8*u-4))+0.034*sin((5.0+s)*PI*u)+0.052*sin(99*u+s*3.81)
			if i in ([12,13,33] if s<0 else [5,23,34]): tear -= 0.165
			var p := center+Vector3((u-0.5)*0.84,-2.01*v-tear*pow(v,4.0),0.046*sin(24*u+s*0.21)+0.016*cos(43*u)+0.017*v)
			grid.append(p)
			coords.append(Vector2(u,v))
			if i>0 and j>0:
				var k := grid.size()-1
				face(grid[k-18],grid[k-17],grid[k],grid[k-1],SILK,s,
					PackedVector2Array([coords[k-18],coords[k-17],coords[k],coords[k-1]]))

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
	block(Vector3(0,0.65,0.01),Vector3(1.88,1.35,0.54),ASHLAR)
	for y: float in [0.17,1.19,1.29]:
		block(Vector3(0,y,0.1),Vector3(1.88,0.098,0.65),CUT,1.28)
	_arch(0,0.038,3.41,0.681,0.86,0.222,CUT)
	for i: int in range(3):
		var x := (i-1)*0.507
		block(Vector3(x,0.675,0.301),Vector3(0.466,0.807,0.095),CUT,0.78)
		block(Vector3(x,0.669,0.352),Vector3(0.374,0.723,0.018),CUT,0.49)
		var centre := Vector3(x,0.669,0.377)
		for j: int in range(4):
			var a := TAU*j/4
			var b := a+PI/2.0
			rod(centre+Vector3(cos(a)*0.176,sin(a)*0.335,0),centre+Vector3(cos(b)*0.176,sin(b)*0.335,0),0.017,CUT,0.67)
		hoop(centre,0.081,0.018,CUT,0.83)
	# Recess the leaded pane behind the stone. A rolled channel catches grazing light.
	for k: float in [-1,1]:
		for j: int in range(14):
			rod(_curve(0,3.41,k*0.669,0.868,j/14.0,0.002),_curve(0,3.41,k*0.669,0.868,(j+1)/14.0,0.002),0.024,BRASS,0.84)
	for x: float in [-0.62,-0.52,0.525]:
		shaft(Vector3(x,0.99+0.073*sin(62*x),0.427),0.012,0.024,0.336-0.073*sin(62*x),TAPER,0.76)
	for side: float in [-1,1]:
		shaft(Vector3(side*0.71,1.33,0.09),0.061,0.055,2.13,BRASS,0.72)
		_candle(side*0.616,1.34,0.32,0.26)
		_candle(side*0.483,1.34,0.29,0.156)
	var start := Vector3(0,1.322,-0.064)
	var left := start-Vector3.RIGHT*0.688
	var right := start+Vector3.RIGHT*0.688
	for i: int in range(17):
		var u := i/16.0
		var a := _curve(0,3.41,-0.688,0.86,u,start.z)
		var b := _curve(0,3.41,0.688,0.86,u,start.z)
		if i == 16:
			face(left,right,a,a,GLASS)
		else:
			face(left,right,b,a,GLASS)
		left = a
		right = b
	_hit(0,2.785,0.0,1.40,2.90)

func _cabinet() -> void:
	_arch(0,0.10,4.02,0.754,0.97,0.183,CUT)
	block(Vector3(0,2.27,-0.143),Vector3(1.66,4.54,0.082),OAK,0.32)
	for y: float in [0.135,0.585,1.207,DECK,3.63]:
		block(Vector3(0,y,0.075),Vector3(1.66,0.086,0.49),OAK,1.27)
		block(Vector3(0,y+0.018,0.327),Vector3(1.66,0.014,0.028),BRASS,0.94)
		block(Vector3(0,y-0.053,0.287),Vector3(1.63,0.028,0.057),OAK,0.84)
		block(Vector3(0,y+0.037,0.327),Vector3(1.65,0.021,0.042),OAK,1.62)
		for x: float in [-0.694,0.694]:
			rod(Vector3(x,y-0.047,0.259),Vector3(x,y-0.237,-0.012),0.037,OAK,1.33)
	for side: float in [-1,1]:
		block(Vector3(0.79*side,2.12,0.068),Vector3(0.081,4.13,0.42),OAK,1.22)
		block(Vector3(0.37*side,0.36,0.21),Vector3(0.721,0.36,0.133),OAK)
		hoop(Vector3(0.195*side,0.365,0.319),0.047,0.013,BRASS)
		for yy: float in [0.57,1.17,2.40,3.59]:
			shaft(Vector3(0.787*side,yy,0.263),0.074,0.054,0.104,BRASS,0.81,8)
		shaft(Vector3(0.787*side,0.15,0.277),0.052,0.047,3.73,OAK,1.56,10)
		for n: int in range(4):
			var u := n/3.0
			rod(Vector3(0,4.06,0.22),Vector3(side*(0.12+0.57*u),4.65-0.53*u*u,0.16),0.012,BRASS,0.85)
		for j: int in range(10):
			rod(_curve(0,4.014,side*0.715,0.853,j/10.0,0.174),_curve(0,4.014,side*0.715,0.853,(j+1)/10.0,0.174),0.039,OAK,1.68)
	hoop(Vector3(0,4.319,0.24),0.142,0.022,BRASS)
	for side: float in [-1,1]:
		hoop(Vector3(0.285*side,4.20,0.21),0.106,0.015,BRASS,0.89)
	# The cloth is caught up beside the cabinet, clear of the two bindings.
	var cloth := PackedVector3Array()
	for i: int in range(19):
		var u := i/18.0
		for j: int in range(17):
			var v := j/16.0
			cloth.append(Vector3(-1.23+u*(0.79-0.434*v),5.42-3.06*v+0.63*u*v,0.46+0.052*sin(u*26)))
			if i>0 and j>0:
				var k := cloth.size()-1
				face(cloth[k-18],cloth[k-17],cloth[k],cloth[k-1],SILK,2.0,PackedVector2Array(
					[Vector2(u-1.0/18,v-0.0625),Vector2(u-1.0/18,v),Vector2(u,v),Vector2(u,v-0.0625)]))

	# Folios and little bundles of letters occupy the darker recesses.
	for i: int in range(12):
		var x := -0.682+i*0.124
		var h := 0.29+0.141*(1+sin(33.2*i))
		_spine(x,3.68,h,i)
		if i<2 or i>9: _spine(x,DECK+0.045,h*1.65,i+3)
		if i<4: _spine(x,1.25,h*1.49,i+7)
	# Two oak book rests take the weight of the inclined folios.
	for y: float in [1.25,DECK+0.046]:
		var middle := 0.014 if y>2.0 else 0.23
		for n: float in [-1.0,1.0]:
			var foot := Vector3(middle+n*0.285,y,0.329)
			block(foot+Vector3.UP*0.029,Vector3(0.122,0.072,0.063),BRASS,1.27)
			rod(foot-Vector3.BACK*0.214,foot+Vector3(0,0.72,-0.426),0.052,OAK,0.85)
	_tome(0.014,DECK+0.046,JOURNAL)
	_tome(0.23,1.25,ARCHIVE)
	_candle(-0.48,1.25,0.282,0.33)
	for x: float in [-0.565,-0.473,-0.449]:
		shaft(Vector3(x,1.045+0.103*sin(x*91.0),0.352),0.012,0.022,0.221-0.103*sin(x*91.0),TAPER,0.76)
	_hourglass(Vector3(-0.447,0.64,0.203))
	for i: int in range(3):
		var p := Vector3(0.201,0.67+0.095*i,0.123+0.025*sin(4.3*i))
		block(p,Vector3(0.73-0.08*i,0.079,0.285),LEAF,0.57)
		block(p+Vector3(0.076-0.049*i,0,0),Vector3(0.049,0.089,0.295),VOLUME,0.8)
		var old := frame
		frame *= Transform3D(Basis(Vector3.RIGHT,PI/2.0),p+Vector3(0.076-0.049*i,0,0.153))
		shaft(Vector3.ZERO,0.054,0.041,0.017,GARNET,1.02,9)
		shaft(Vector3(0,0.018,0),0.027,0.022,0.006,GARNET,0.66,8)
		frame = old

func _hourglass(p: Vector3) -> void:
	shaft(p,0.155,0.151,0.045,BRASS)
	shaft(p+Vector3.UP*0.447,0.15,0.154,0.044,BRASS)
	for s: float in [-1,1]:
		shaft(p+Vector3.RIGHT*s*0.131,0.019,0.017,0.46,BRASS)
	for side: float in [-1,1]:
		var neck := p+Vector3.UP*0.236
		for i: int in range(7):
			var a := float(i)/7
			var b := (i+1)/7.0
			var radius_a := 0.013+0.092*smoothstep(0,0.78,a)-0.021*smoothstep(0.74,1,a)
			var radius_b := 0.013+0.092*smoothstep(0,0.78,b)-0.021*smoothstep(0.74,1,b)
			shaft(neck+Vector3.UP*0.20*a*side,radius_a,radius_b,side*0.20/7.0,LENS,side*a,16)
	for y: float in [0.05,0.422]:
		shaft(p+Vector3.UP*y,0.116,0.116,0.018,BRASS,1.24)

func _spine(x: float,y: float,h: float,i: int) -> void:
	var z := 0.076+0.045*sin(14*i)
	block(Vector3(x,y+h/2,z),Vector3(0.114,h,0.238),VOLUME,0.85+0.29*cos(i*2.5))
	for v: float in [0.16,0.75,0.84]:
		block(Vector3(x,y+h*v,z+0.12),Vector3(0.115,0.019,0.014),BRASS,0.71)

func _tome(x: float,y: float,kind: int) -> void:
	var previous := frame
	frame *= Transform3D(Basis(Vector3.RIGHT,-0.202),Vector3(x,y+0.025,0.257))
	var w := COVER.x/2
	var h := COVER.y
	block(Vector3(0,h/2,-0.091),Vector3(w*1.91,h*0.97,0.134),LEAF)
	for z: float in [0,-0.18]:
		block(Vector3(0,h/2,z),Vector3(w*2,h,0.039),VOLUME)
	shaft(Vector3(-w,0,-0.085),0.098,0.098,h,VOLUME,1.16)
	for yy: float in [0.08,0.184,0.79,0.94]:
		shaft(Vector3(-w,yy,-0.085),0.108,0.108,0.031,BRASS)
	# Correct for perspective in the two existing, obliquely painted covers.
	var uvs := PackedVector2Array([Vector2(0.642,0.674),Vector2(0.919,0.601),Vector2(0.68,0.03),Vector2(0.34,0.13)])
	if kind == ARCHIVE:
		uvs = PackedVector2Array([Vector2(0.087,0.625),Vector2(0.49,0.73),Vector2(0.607,0.089),Vector2(0.218,0.013)])
	face(Vector3(-w,0,0.026),Vector3(w,0,0.026),Vector3(w,h,0.026),Vector3(-w,h,0.026),kind,1.0,uvs)
	for xx: float in [-w,w]:
		rod(Vector3(xx,0,0.03),Vector3(xx,h,0.03),0.014,BRASS,1.27)
		for yy: float in [0.055,h-0.055]:
			block(Vector3(xx*0.87,yy,0.052),Vector3(0.072,0.082,0.024),BRASS,1.36)
	if kind == JOURNAL:
		block(Vector3(0.292,0.31,0.063),Vector3(0.312,0.107,0.066),VOLUME)
		hoop(Vector3(0.184,0.31,0.114),0.049,0.019,BRASS,1.52)
	else:
		hoop(Vector3(0.035,0.344,0.049),0.15,0.023,GARNET,1.21)
	_hit(-0.029,0.52,0.04,1.073,1.09)
	frame = previous

const ROOM_SHADER := """
shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D history : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D squad : source_color,filter_linear,repeat_disable;
uniform sampler2D archive : source_color,filter_linear,repeat_disable;
uniform float hours;
uniform float night;
uniform vec3 hovered;
uniform float restored;
varying vec3 p;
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
void vertex(){
	if(abs(UV2.x-10.0)<0.2){
		float wind=0.45+night*0.28+step(3.9,night)*0.70;
		float t=hours*(1.25+night*0.44)+UV2.y;
		float edge=UV.y*UV.y;
		float curl=sin(t-UV.y*5.0+UV.x*3.0);
		VERTEX.z+=edge*wind*(0.108*curl+0.047*sin(2.3*t+UV.x*8.1));
		VERTEX.x+=edge*wind*(0.059*sin(t*0.93-UV.y*3.9)+0.012*curl);
		VERTEX.y+=edge*wind*0.043*curl;
	}
	if(abs(UV2.x-8.0)<0.1){
		VERTEX.x+=0.014*sin(hours*8.1+VERTEX.x*17.0)*(1.0-UV.y);
	}
	p=vec3(VERTEX.xy,VERTEX.z+0.20*VERTEX.y-0.48);
	n=NORMAL;
}
void fragment(){
	float mat=UV2.x;
	float value=UV2.y;
	vec3 q=vec3(abs(p.x),p.yz);
	float t=hours;
	float bay=q.x-6.18;
	float bay_edge=abs(bay);
	float side=sign(p.x);
	float flicker=0.95+0.091*sin(t*5.83+sign(p.x))+0.067*cos(t*9.37+sign(p.x)*2.63)+0.042*sin(t*14.2);
	float lamp=pool((q-vec3(5.72,1.43,-5.80))*vec3(1.88,2.21,1.73));
	float taper=pool((p-vec3(-8.00,1.63,-4.03))*vec3(1.61,1.50,1.51))
		+pool((p-vec3(7.58,1.61,-4.39))*vec3(1.19,1.50,1.20));
	float glow=(lamp+taper)*flicker;
	float moon=pool((q-vec3(6.14,2.32,-6.0))*vec3(0.63,0.36,1.12));
	float crisis=smoothstep(1.4,4.2,night);
	vec3 amber=vec3(0.34,0.145,0.034);
	vec3 blue=mix(vec3(0.073,0.146,0.247),vec3(0.244,0.046,0.028),crisis);
	vec3 normal=normalize(n);
	vec2 st=abs(n.x)>0.70?p.zy:p.xy;
	if(abs(n.y)>0.85||abs(mat-1.0)<0.25) st=p.xz;
	float fine=hash(floor((st+0.14*p.zy)*95.0));
	float mineral=grain(st*4.2);
	float chip=grain(st*23.4);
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
		float lit=0.49+0.56*abs(dot(normal,normalize(vec3(-0.79*side,0.54,0.43))));
		float moon_n=abs(dot(normal,normalize(vec3(-sign(bay)*side,0.53,-0.38))));
		float bounce=abs(dot(normal,normalize(vec3(-0.29*side,0.89,0.09))));
		vec3 stone_color=vec3(0.134,0.129,0.157)*lit;
		stone_color+=blue*(moon*0.23+0.80*jamb*moon_n+1.03*arch*moon_n);
		stone_color+=amber*glow*(0.89+1.09*bounce);
		stone_color+=vec3(0.053,0.042,0.033)*lit*feather*mineral;
		float crevice=1.0-0.41*wall*(arch_shadow+iron*0.41);
		float behind=pool(vec3((q.x-4.03)*2.16,(p.y-2.71)*0.76,(p.z+5.96)*3.0));
		stone_color*=crevice*(1.0-0.82*behind);
		if(mat<0.5){
			stone_color*=0.80+0.20*smoothstep(-5.81,-4.74,p.z);
			stone_color+=blue*0.23*moon;
		}
		if(mat>1.5) stone_color+=vec3(0.080,0.055,0.033)*pow(lit,4.0);
		if(floor_tile){
			// Project the moon through the splayed reveals. The pierced
			// balustrade interrupts the low end of the two beams.
			float depth=p.z+5.83;
			float beam_x=q.x-6.56+depth*0.097;
			float footprint=exp(-0.18*pow(abs(depth-2.12),2.0));
			float ray=exp(-beam_x*beam_x*2.43)*footprint;
			float window=(1.0-smoothstep(0.46,1.17,abs(beam_x)))*footprint;
			float tracer=0.52+0.48*smoothstep(0.09,0.30,abs(sin((beam_x+0.176)*5.31)));
			float lace=mix(tracer,1.0,smoothstep(0.18,1.92,depth));
			float worn=grain(st*vec2(6.6,25.0));
			float scuff=0.64+0.29*worn+0.26*mineral;
			float roughness=0.60+0.31*worn+0.09*chip;
			stone_color=vec3(0.050,0.055,0.082)+blue*0.17;
			stone_color+=blue*(0.32*window+0.89*ray)*scuff*lace;
			float streak=(beam_x+0.13+depth*0.104);
			float spec=exp(-streak*streak*9.5-0.72*(depth-1.38)*(depth-1.38));
			stone_color+=mix(vec3(0.20,0.245,0.317),vec3(0.34,0.094,0.036),crisis)*spec*roughness;
			float line_x=q.x-7.36+depth*0.091;
			float candles=exp(-line_x*line_x*3.72-0.51*(depth-2.43)*(depth-2.43));
			stone_color+=vec3(0.248,0.105,0.046)*candles*flicker*scuff;
			// Distorted reflection follows the colours and state of the actual mosaic.
			vec2 pane=vec2((p.x-7.03+0.40*(p.z+3.9))*0.65,(p.z+3.93)*0.29);
			vec3 glass=texture(history,vec2(0.5+pane.x,pane.y)+vec2(chip,worn)*0.024).rgb;
			float pool_glass=pool(vec3(2.03*pane.x,1.73*(pane.y-0.42),0.0));
			stone_color+=glass*pool_glass*(0.52+restored*0.23+hovered.z*0.27)*scuff;
			// Contact at the table, the angled side cabinets and both plinths.
			float cove=dot(vec2(q.x-7.77,p.z+4.57),vec2(-0.637,0.771));
			float cavity=smoothstep(0.22,0.89,cove+0.07*mineral);
			float occlusion=(0.44+0.56*cavity)*(0.28+0.72*smoothstep(-5.64,-5.06,p.z));
			stone_color*=occlusion*(0.18+0.82*smoothstep(4.17,5.69,radius));
			stone_color*=0.56+0.44*smoothstep(3.51,6.74,radius);
			rim*=0.65+0.35*window;
		}
		col=value*stone_color*age*(0.35+0.65*bevel);
		col+=vec3(0.066,0.057,0.052)*rim*(0.26+0.56*upper)*age;
	}else if(mat<7.5){
		float timber=grain(st*vec2(55.0,3.5)+mineral*1.15);
		float polish=0.42+0.38*abs(normal.z)+0.37*abs(normal.y);
		float warmth=0.87+0.70*glow;
		float aisle=dot(vec2(q.x-7.77,p.z+4.57),vec2(-0.637,0.771));
		float recess=0.53+0.47*smoothstep(-0.04,0.33,aisle);
		float trim=min(min(abs(p.y-1.18),abs(p.y-2.40)),abs(p.y-3.60));
		float under=1.0-0.52*(1.0-smoothstep(0.0,0.182,trim))*step(aisle,0.27);
		float ridge=pow(clamp(abs(dot(normal,normalize(vec3(0.52,0.45,0.8)))),0.0,1.0),11.0);
		if(mat<3.5) col=vec3(0.235,0.102,0.045)*(0.43+timber*0.91+0.26*fine);
		else if(mat<4.5) col=vec3(0.43,0.228,0.089)*(0.50+0.81*pow(abs(normal.y),3.0)+0.32*chip+0.93*ridge);
		else if(mat<5.5) col=mix(vec3(0.175,0.113,0.084),vec3(0.28,0.083,0.031),smoothstep(0.64,1.14,value))*(0.55+0.59*timber);
		else if(mat<6.5) col=vec3(0.55,0.337,0.159)*(0.82+0.18*sin(424.0*p.y));
		else col=vec3(0.92,0.56,0.227)*(0.64+0.37*ridge);
		if(mat<6.5&&p.x < -6.4) warmth*=recess*under;
		if(mat>3.5&&mat<4.5&&bay_edge<0.72&&wall>0.5) warmth*=0.52;
		col=(col*warmth*grit*value*polish+amber*glow*0.19);
	}else if(mat<9.5){
		col=vec3(1.42,0.71,0.135)*value*1.18*flicker;
		if(mat>8.5){
			float core=pool((q-vec3(5.72,1.437,-5.67))*vec3(11.6,7.9,3.78));
			col=vec3(0.29,0.103,0.029)+vec3(2.46,1.52,0.54)*core*flicker;
		}
	}else if(mat<10.5){
		vec2 k=vec2(UV.x-0.5,(UV.y-0.315)*2.78);
		float ring=line(length(k)-0.225,0.017);
		float rays=max(line(k.x,0.016),line(k.y,0.017))*step(abs(k.x),0.40);
		rays=max(rays,line(abs(k.x)-0.052,0.009)*step(abs(sin(k.y*24.0)),0.41)*step(0.24,k.y));
		float stitch=line(abs(k.x)-0.447,0.009);
		float ink=max(max(ring,rays),max(stitch,line(abs(k.x)+abs(k.y)-0.080,0.014)));
		float turn=UV.x*24.0+0.21*value+0.22*sin(t*1.65+value+3.2*UV.y)*UV.y;
		float fold=0.82+0.21*sin(turn)+0.085*cos(43.0*UV.x);
		float hem=1.0-smoothstep(0.009,0.019,abs(0.941-UV.y));
		ink=max(ink,hem*0.61);
		fold*=0.68+0.32*smoothstep(0.0,0.135,UV.y);
		float worn=0.68+0.32*chip+0.12*fine;
		if(value>1.5) ink=0.0;
		col=mix(vec3(0.339,0.036,0.047),vec3(0.706,0.422,0.156),ink*worn)*fold;
		col*=worn*(0.91-0.23*UV.y+0.044*night);
		col+=blue*0.43*pow(max(0.0,sin(turn+1.23)),4.0)*smoothstep(0.13,0.55,abs(k.x));
		col*=0.57+0.43*smoothstep(0.0,0.04,min(UV.x,1.0-UV.x));
	}else if(mat<11.5){
		float u=dot(p.xz-vec2(7.811,-4.619),vec2(0.771,0.637))/1.376;
		vec2 uv=vec2(0.5+u,(4.27-p.y)/2.95);
		col=texture(history,uv).rgb;
		float edge=1.0-smoothstep(0.374,0.5,abs(u));
		float seam=1.0-smoothstep(0.003,0.006,abs(fract(uv.y*3.25+0.14)-0.5));
		col=col*vec3(1.062,0.966,0.995)*(0.79+0.26*restored+0.29*hovered.z);
		col*=0.65+0.35*edge;
		col*=1.0-0.29*seam;
		col+=vec3(0.13,0.051,0.009)*smoothstep(0.47,0.86,col.r);
		col+=amber*taper*0.22*flicker;
	}else if(mat<13.5){
		col=mat<12.5?texture(squad,UV).rgb:texture(archive,UV).rgb;
		float book_y=mat<12.5?p.y-2.49:p.y-1.27;
		float shadow=(0.54+0.46*smoothstep(0.0,0.24,book_y))*(1.0-0.44*smoothstep(0.79,1.02,book_y));
		col=col*(0.88+0.26*glow+0.46*(mat<12.5?hovered.x:hovered.y))*shadow+amber*0.053;
	}else if(mat<14.5){
		col=vec3(0.29,0.032,0.021)*grit*value;
	}else{
		float fresnel=pow(1.0-abs(dot(normal,normalize(vec3(8.21,2.97,11.43)))),2.4);
		float sand=1.0-smoothstep(-0.703,-0.526,value);
		sand+=smoothstep(0.08,0.21,value)*(1.0-smoothstep(0.47,0.54,value));
		col=vec3(0.048,0.033,0.034)+vec3(0.58,0.364,0.151)*sand;
		col+=vec3(0.36,0.36,0.40)*fresnel+vec3(0.56,0.29,0.083)*pow(abs(normal.z),14.0);
	}
	// Warm grazing light catches the nearest stone edges and shelf.
	vec3 candle=(p-vec3(-8.00,1.65,-4.06))*vec3(2.2,2.3,1.85);
	vec3 east=(p-vec3(7.81,1.63,-4.57))*vec3(1.28,2.59,1.52);
	col+=vec3(0.205,0.077,0.014)*flicker*(pool(candle)+pool(east));
	// Candle spill falls across the sill. Recesses under the mouldings stay dark.
	float sill=pool((p-vec3(7.77,1.40,-4.31))*vec3(1.38,3.15,1.57));
	float shelf=pool((p-vec3(-7.65,1.14,-4.18))*vec3(1.14,1.43,1.25));
	col+=flicker*vec3(0.19,0.077,0.016)*(sill+0.48*shelf);
	if(mat<2.5){
		float edge=smoothstep(0.0,0.32,min(abs(p.y-1.04),abs(p.y-3.50)));
		float carving=pool((q-vec3(6.18,2.52,-5.85))*vec3(0.51,0.26,1.46));
		col*=1.0-0.43*(1.0-edge)*carving;
		col*=0.53+0.47*dusk;
		if(mat<0.5) col*=0.66+0.34*smoothstep(0.0,0.63,p.y);
	}
	// Warm candle edges and gentle peripheral falloff keep the cards dominant.
	float outer=smoothstep(7.41,9.31,q.x+0.25*max(0.0,p.y-3.51));
	ALBEDO=col*(1.0-0.32*outer);
}
"""

# One depth-tested layer for light scattered in the dust. Anchor each pool
# to its actual wick so the near column can occlude it as the camera moves.
func _air_light() -> void:
	_air.name = "WindowLight"
	_air.begin()
	for origin: Vector3 in wicks+lamps:
		var lantern := origin in lamps
		var toward := (Vector3(0,3.99,7.85)-origin).normalized()
		var at := origin+toward*0.057
		var spread := 0.614 if lantern else 0.646
		var span := Vector3.UP.cross(toward).normalized()*spread
		var height := toward.cross(span)*1.19
		_air.face(at-span-height,at+span-height,at+span+height,at-span+height,0,1.13 if lantern else 0.88)
	for side: float in [-1,1]:
		var start := Vector3(6.18*side,4.20,-6.21)
		var end := Vector3(5.63*side,0.03,-2.81)
		var x := Vector3.RIGHT
		_air.face(end-x*1.25,end+x*1.25,start+x,start-x,1,side)
	_air.seal(SCATTER)
	add_child(_air)

const SCATTER := """
shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled;
uniform float hours;
uniform float night;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
	float side=sign(p.x);
	float flicker=0.95+0.091*sin(hours*5.83+side)+0.067*cos(hours*9.37+side*2.63)+0.042*sin(hours*14.2);
	if(UV2.x<0.5){
		vec2 d=2.0*(UV-0.5);
		d.x+=0.018*sin(hours*6.5+p.x*5.91);
		float r=length(d);
		float core=exp(-dot(d,d)*32.0);
		float veil=pow(max(1.0-r,0.0),2.67);
		ALBEDO=vec3(0.91,0.338,0.049)*veil+vec3(0.51,0.30,0.109)*core;
		ALPHA=0.47*UV2.y*flicker;
	}else{
		float red=smoothstep(1.58,4.15,night);
		float cross_section=abs(UV.x-0.5)*2.0;
		float width=1.0-smoothstep(0.09,0.98,cross_section);
		float ends=smoothstep(0.01,0.32,UV.y)*(1.0-smoothstep(0.63,1.0,UV.y));
		float ray=0.77+0.16*sin(24.0*UV.x+side*0.53)+0.057*sin(45.0*UV.x);
		ALBEDO=mix(vec3(0.235,0.42,0.649),vec3(0.93,0.251,0.052),red);
		ALPHA=0.118*width*ends*ray*(0.92+0.08*sin(hours*0.53+2.03*side));
	}
}
"""
