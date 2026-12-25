extends "res://scripts/qa/table_3d_stonework.gd"
## The courtyard has its own time, independent of the dealer's gesture clock.
## Sky, skyline, viaduct, patrol and particles share one draw surface.
enum { SKY, WALL, SLATE, PANE, BRIDGE, COAT, STRIDE, TORCH, CROW, BLAZE, ASH, DUST, BEACON, STANDARD, ROSE, LANCET, LIMEWASH = 24, OAK, OAK_RAIL }

static func phase_for(resolved: int,boss: bool) -> int:
	return 4 if boss else clampi(floori(resolved/3.0),0,3)

# Smooth, deterministic banks. No lightning flashes beside the cards.
const CLOUD_WEIGHT := [0.54,0.88,1.0,0.64,0.17]

static func cloud_transit(seconds: float, phase: int) -> float:
	var bank := 0.55*sin(seconds*0.51-1.22)+0.31*sin(seconds*0.83)+0.14*cos(seconds*0.27)
	return smoothstep(-0.14,0.82,bank)*float(CLOUD_WEIGHT[clampi(phase,0,4)])

var chimneys := PackedVector3Array()

# UI card I appears at zero resolved. Preserve the five independent
# gallery lighting phases and the dealer's existing performance.
const CROSSING_SECONDS := 2.4
var _layer := 0
var _last_count := -1
var _crossing_start := -100.0
var _played := false

static func district_for(resolved: int, boss: bool) -> int:
	if boss or resolved >= 9:
		return 2
	return 1 if resolved >= 4 else 0

func city_at(resolved: int, boss: bool, seconds: float, returning: bool) -> float:
	var target := district_for(resolved,boss)
	if resolved != _last_count:
		_played = false
		_crossing_start = -100.0
		_last_count = resolved
	if not boss and resolved in [4,9]:
		if returning and not _played:
			_crossing_start = seconds
			_played = true
		if _played:
			return float(target-1)+smoothstep(0.0,CROSSING_SECONDS,seconds-_crossing_start)
	return float(target)

# Stonework emits every primitive through face(). Reserve UV2 banks
# for the three exclusive sets. Common masonry remains in bank zero.
func face(a: Vector3,b: Vector3,c: Vector3,d: Vector3,kind: int,tone := 1.0,uvs := PackedVector2Array()) -> void:
	super.face(a,b,c,d,kind+32*_layer,tone,uvs)


# Three different silhouettes, all beyond the lintels and in the courtyard batch.
func _town(district: int) -> void:
	if district==0:
		for k in range(4):
			var x: float = [-10.22,-9.46,-8.44,-7.71][k]
			var eave: float = [0.68,0.18,0.28,0.63][k]
			var base := Vector3(x,eave,-12.88-0.28*(k%2))
			_tenement(base,0.405,k+31)
			for s: float in [-1,1]:
				rod(base+Vector3(0.326*s,0,0.37),base+Vector3(0,0.49,0.37),0.025,OAK,0.92)
				rod(base+Vector3(0.337*s,-0.05,0.37),base+Vector3(0,-0.37,0.37),0.021,OAK,0.62)
			_window(base+Vector3(0,0.082,0.38),0.146,0.204,1.76)
		# Lanterns strung between the outer gables.
		for side: float in [-1,1]:
			for i in range(20):
				var u := i/20.0
				var v := (i+1)/20.0
				var anchor := Vector3(side*8.35,1.12 if side<0 else 2.54,-11.78)
				var a := anchor+Vector3(3.52*(u-0.5),-1.67*u*(1.0-u)+side*u*0.26,0)
				var b := anchor+Vector3(3.52*(v-0.5),-1.67*v*(1.0-v)+side*v*0.26,0)
				rod(a,b,0.008,BRIDGE,0.47)
				if i in [1,5,12,17]:
					rod(a,a-Vector3.UP*0.114,0.008,BRIDGE,0.66)
					shaft(a-Vector3.UP*0.125,0.043,0.015,0.049,BRIDGE,1.61,6)
					shaft(a-Vector3.UP*0.233,0.026,0.033,0.111,16,float(i),6)
					shaft(a-Vector3.UP*0.249,0.031,0.037,0.023,BRIDGE,1.16,6)
	elif district==1:
		for p: Vector3 in [Vector3(-9.30,0.31,-14.64),Vector3(-11.47,0.57,-15.12),Vector3(10.01,0.42,-17.33),Vector3(12.47,0.86,-17.29)]:
			if p.x<0:
				# Put the base of each plume behind a real ridge. Carry the
				# roof along the view ray so the silhouette covers its origin.
				var gable := Vector3(p.x+0.11,p.y-0.47,p.z+0.47)
				_tenement(gable,0.493,34 if p.x< -10.0 else 37)
				_window(gable+Vector3(0,0.062,0.384),0.118,0.212,2.26)
			var w := Vector3.RIGHT*0.51
			var h := Vector3.UP*2.58
			face(p-w-0.31*h,p+w-0.31*h,p+w+h,p-w+h,BLAZE,11.0)
		# Twin needle chapels and their outlying pinnacles.
		for side: float in [-1,1]:
			for k in range(4):
				var x: float = [9.14,9.76,12.12,12.71][k]
				var p := Vector3(side*x,1.37+0.5*sin(k*2.7+side),-16.68)
				_keep(p,0.211 if k%2==0 else 0.305,true)
				shaft(p+Vector3.UP*0.21,0.215,0.012,1.02+k%2*0.48,SLATE,1.58,8)
				rod(p+Vector3(0,0.37,0),p+Vector3(side*0.52,-0.29,0),0.057,WALL,1.51)
				for y: float in [0.29,0.68,1.08]:
					shaft(p+Vector3.UP*y,0.22*(1.0-y*0.58),0.19*(1.0-y*0.58),0.037,WALL,1.9,8)
	else:
		# Shattered north towers lift away from their foundations.
		for side: float in [-1,1]:
			for i in range(23):
				# Broken masonry loses mass as it rises. Keep each shard rigid.
				var key := i+(63 if side>0 else 0)
				var y := 0.45+3.29*_seed(key+155)
				var x := side*(9.7+_seed(key+121)*4.56)
				var p := Vector3(x,y,-18.37-2.1*_seed(key+51))
				var r := (0.023+0.075*_seed(key+312))*(1.0-0.17*y)
				var a := p+Vector3(-1.0,0.12,0.22)*r
				var b := p+Vector3(0.54,0.78,0.18)*r
				var c := p+Vector3(0.76,-0.47,-0.35)*r
				var d := p+Vector3(-0.13,-0.66-_seed(key),0.48)*r
				var e := p+Vector3(-0.37,0.16,-0.96)*r
				face(a,b,c,d,17,float(key))
				face(b,a,e,e,17,float(key))
				face(c,b,e,e,17,float(key))
				face(d,c,e,e,17,float(key))
				face(a,d,e,e,17,float(key))
		# Hooded pilgrims in single file with irregular gaps, below the rose.
		for i in range(5):
			var mid := Vector3(0,0,-16.45-0.08*(i%2))
			var w := Vector3.RIGHT*(0.58+0.08*sin(i*3.9))
			face(mid-w,mid+w,mid+w+Vector3.UP*(1.01+0.146*cos(i*4.6)),mid-w+Vector3.UP*(1.01+0.146*cos(i*4.6)),18,float(i))

func build() -> void:
	name = "CastleWatch"
	extra_cull_margin = 8.0
	begin()
	face(Vector3(-32,-15,-31),Vector3(32,-15,-31),Vector3(32,13,-31),Vector3(-32,13,-31),SKY)
	for side: float in [-1,1]:
		for i: int in range(13):
			var x := side*(9.0+i*0.767)
			var y := -1.15+0.48*sin(34.9*i+side)+0.34*sin(12.4*i)
			var z := -20.4-1.68*cos(i*19.4)
			var post := Vector3(x,y,z)
			block(post-Vector3.UP*1.52,Vector3(1.02,3.06,1.02),WALL,0.65)
			shaft(post,0.81,0.002,0.78+0.37*sin(i*9.0),SLATE,0.85,4)
			for j: int in range(3):
				_window(post+Vector3(0.235*(j-1),-0.31,0.54),0.109,0.156)
		_high_ward(side)
	# Square west gatehouse, paired turrets on the distant eastern ridge.
	_gatehouse(Vector3(-10.93,1.73,-15.68))
	_keep(Vector3(-12.31,1.21,-21.2),0.384,true)
	_belfry(Vector3(13.58,1.29,-21.41))
	# Lower walls break up the negative space between the bridge and the keep.
	for side: float in [-1,1]:
		for i: int in range(7):
			var centre := Vector3(side*(9.02+0.82*i),-1.61+0.19*sin(i*5.41),-18.6)
			block(centre,Vector3(0.84,2.03,0.39),WALL,0.86)
			for x: float in [-0.30,0,0.30]:
				block(centre+Vector3(x,1.02,0),Vector3(0.161,0.22,0.29),WALL,0.91)
				_window(centre+Vector3(x,0.63,0.218),0.071,0.14)
	# A stepped inhabited ward, behind the patrol and in front of the ridge.
	for side: float in [-1,1]:
		for j: int in range(9):
			var x := 9.34+0.86*j
			var eave := -0.59+0.071*j+0.53*sin(j*2.17+side*3.6)
			var depth := -18.02-0.72*(j%2)-0.14*cos(j*0.83)
			_tenement(Vector3(side*x,eave,depth),0.36+0.038*sin(j*3.61),j+(11 if side>0 else 0))
	for district in 3:
		_layer = district+1
		_town(district)
	_layer = 0
	_viaduct()
	_patrol()
	_patrol(true)
	_birds()
	# Plumes sit at separate depths behind the gate and the bridge.
	for side: float in [-1,1]:
		for i: int in range(5):
			var p := Vector3(side*(10.18+i*0.90),-0.865+0.37*sin(4.33*i),-18.75+0.18*i)
			var w := Vector3.RIGHT*(0.75+0.12*sin(5.69*i))
			var h := Vector3.UP*(2.87+0.56*cos(i*18.1))
			# Extend the plume into the hollow. Fade it into the fog below the skyline.
			var drop := h*0.42
			face(p-w-drop,p+w-drop,p+w+h,p-w+h,BLAZE,float(i))
		for i: int in range(83):
			var p := Vector3(side*(5.26+2.23*_seed(i*3)),0.38+4.11*_seed(i*3+1),-5.10-1.14*_seed(i*3+2))
			var r := 0.006+0.009*_seed(i+810)
			if i<30:
				p.z+=0.87
				p.x*=0.90
			face(p-Vector3.RIGHT*r,p+Vector3.RIGHT*r,p+Vector3.UP*r*2.29,p-Vector3.UP*r*1.53,DUST if i<30 else ASH,float(i))
	# Adjacent rings share normals and material tags, so reuse their vertices.
	brush.index()
	seal(NIGHT_SHADER)

func advance(seconds: float,phase: int,march: bool,silenced: bool) -> void:
	finish.set_shader_parameter("hours",seconds)
	finish.set_shader_parameter("night",float(phase))
	finish.set_shader_parameter("south",march)
	finish.set_shader_parameter("silent",silenced)

func _seed(i: int) -> float:
	return fposmod(sin(i*144.72+0.17)*321.41,1.0)

func _window(p: Vector3,w: float,h: float,intensity := 1.0) -> void:
	var x := Vector3.RIGHT*w*0.651
	var y := Vector3.UP*h*1.28
	face(p-x,p+x,p+x+y,p-x+y,PANE,intensity*(0.3+0.7*_seed(roundi(130*p.x+9*p.z+19*p.y))))

func _keep(p: Vector3,r: float,spire: bool, gallery := false) -> void:
	shaft(p-Vector3.UP*5.0,r,r,5.01,WALL,1.0,12)
	shaft(p-Vector3.UP*0.171,r*1.025,r*1.17,0.126,WALL,1.44)
	shaft(p-Vector3.UP*0.045,r*1.17,r*1.17,0.069,WALL,1.26)
	if not gallery:
		for j: int in range(3):
			var x := (j-1)*r*0.48
			_window(p+Vector3(x,-0.72,sqrt(r*r-x*x)+0.015),r*0.134,r*0.35)
			if j!=1: _window(p+Vector3(x,-1.55,r*0.90),r*0.10,r*0.29)
	# Cornice, corbels and an inset string course below the window line.
	shaft(p-Vector3.UP*(1.32 if gallery else 0.902),r*1.04,r*1.026,0.048,WALL,1.6)
	for k: int in range(9):
		var brace := Vector3.BACK.rotated(Vector3.UP,TAU*k/9)
		shaft(p+brace*r*1.035-Vector3.UP*0.36,r*0.08,r*0.158,0.24,WALL,1.3,5)
	if spire:
		# Flared skirt, steep slate courses and a capped timber finial.
		var height := r*(2.56+0.72*_seed(roundi(p.x*31.0)))
		shaft(p,r*1.29,r*0.92,height*0.19,SLATE,1.26,10)
		shaft(p+Vector3.UP*height*0.19,r*0.93,r*0.37,height*0.44,SLATE,0.96,10)
		shaft(p+Vector3.UP*height*0.62,r*0.43,0.016,height*0.38,SLATE,1.24,10)
		shaft(p+Vector3.UP*height,0.034,0.012,r*0.54,WALL,1.41,6)
		var front := Vector3(-signf(p.x)*0.40,0,0.9165)
		_dormer(p+front*r*0.88+Vector3.UP*height*0.18,front,r*0.26)
	else:
		# Course the parapet around its radius, with chipped coping stones.
		var count := 15 if p.x<0 else 12
		for j: int in range(count):
			var out := Vector3.BACK.rotated(Vector3.UP,TAU*j/count)
			var run := Vector3.UP.cross(out)*r*0.124
			var b := p+out*r*1.013
			var wear := _seed(j+27)
			var height := Vector3.UP*r*(0.215+0.064*wear)
			for layer in range(2):
				var foot := b+height*0.5*layer
				var edge := run*(1.0-0.063*layer)
				var rise := height*0.485
				var front := foot+out*r*0.132
				var back := foot-out*r*0.132
				var cut := rise*(0.56+0.44*wear) if layer==1 else rise
				face(front-edge,front+edge,front+edge+cut,front-edge+rise,WALL,0.82+wear*0.48)
				face(front+edge,back+edge,back+edge+cut,front+edge+cut,WALL,0.74)
				face(back-edge,front-edge,front-edge+rise,back-edge+rise,WALL,0.69)
				face(front-edge+rise,front+edge+cut,back+edge+cut,back-edge+rise,WALL,1.5)
				face(back+edge,back-edge,back-edge+rise,back+edge+cut,WALL,0.82)

# A projecting sill, narrow jambs and two sloping stones around each
# west light. Each opening sits tangent to the round wall, below the corbels.
func _watch_gallery(p: Vector3) -> void:
	for i: int in range(-2,3):
		var normal := Vector3.BACK.rotated(Vector3.UP,0.432+i*0.491)
		var across := Vector3.UP.cross(normal)
		var base := p+normal*0.685-Vector3.UP*1.193
		var width := across*0.108
		var rise := Vector3.UP*0.722
		face(base-width,base+width,base+width+rise,base-width+rise,LANCET,4.0+i)
		var sill := base+normal*0.032
		rod(sill-across*0.147,sill+across*0.147,0.038,WALL,1.94)
		for side: float in [-1,1]:
			var foot := sill+width*side
			var knot := foot+Vector3.UP*0.514
			rod(foot,knot,0.024,WALL,1.48)
			rod(knot,sill+rise,0.030,WALL,1.96)
			rod(knot-across*0.033,knot+across*0.033,0.026,WALL,1.72)
		# Keep the lower defensive slit recessed in its darker course.
		if i%2==0:
			var slit := base-Vector3.UP*0.84
			face(slit-width*0.37,slit+width*0.37,slit+width*0.37+rise*0.47,slit-width*0.37+rise*0.47,LANCET,0.47)
	shaft(p-Vector3.UP*1.432,0.669,0.715,0.119,WALL,1.27)

# A stone rose with a splayed reveal. Face it down the eastern causeway.
# The coloured panes sit behind the lip and share the tower's camera shear.
func _rose_window(p: Vector3) -> void:
	var normal := Vector3(-0.421,0,0.907).normalized()
	var across := Vector3.UP.cross(normal)
	var hub := p+normal*0.615-Vector3.UP*0.756
	var w := across*0.408
	var h := Vector3.UP*0.408
	face(hub-w-h,hub+w-h,hub+w+h,hub-w+h,ROSE)
	for j: int in range(32):
		var a := j*TAU/32.0
		var b := (j+1)*TAU/32.0
		var u := across*cos(a)+Vector3.UP*sin(a)
		var v := across*cos(b)+Vector3.UP*sin(b)
		var front := hub+normal*0.078
		var tone := 1.22+0.45*sin(a+0.28)+0.16*cos(11.0*a)
		face(hub+u*0.384,hub+v*0.384,front+v*0.419,front+u*0.419,WALL,tone)
		face(front+u*0.419,front+v*0.419,front+v*0.473,front+u*0.473,WALL,tone*1.44)
		var bed := hub-normal*0.31
		face(front+u*0.473,front+v*0.473,bed+v*0.49,bed+u*0.49,WALL,0.67)
		if j%4==0:
			rod(front+u*0.395,front+u*0.501,0.029,WALL,2.55)

# Pointed relieving arches. The two inner curves meet above the clear opening.
func _arcade(centre: Vector3, across: Vector3, height: float, width: float) -> void:
	for side: float in [-1,1]:
		for j in range(6):
			var points: Array[Vector3] = []
			for t: float in [j/6.0,(j+1)/6.0]:
				var along := side*(1.0-t*t)
				var rise := t*(1.24-0.24*t)
				var edge := centre+across*along+Vector3.UP*height*rise
				points.append(edge)
				points.append(edge+width*(Vector3.UP*t+across.normalized()*along))
			face(points[0],points[2],points[3],points[1],WALL,1.53+0.36*cos(j*3.1))
			var lip := Vector3.UP*width*0.27+Vector3.BACK*0.008
			face(points[1],points[3],points[3]+lip,points[1]+lip,WALL,2.22)

func _gatehouse(p: Vector3) -> void:
	_keep(p,0.668,false,true)
	_watch_gallery(p)
	# West gate. A pair of flying buttresses frames the occupied gallery.
	for side: float in [-1,1]:
		var pier := p+Vector3(side*1.084,-1.25,0.04)
		shaft(pier-Vector3.UP*2.5,0.158,0.098,2.61,WALL,1.21,6)
		shaft(pier,0.164,0.151,0.086,WALL,1.78,6)
		shaft(pier+Vector3.UP*0.084,0.143,0.081,0.284,WALL,1.32,6)
		shaft(pier+Vector3.UP*0.36,0.16,0.009,0.69,SLATE,1.51,6)
		shaft(pier+Vector3.UP*1.035,0.026,0.003,0.186,WALL,1.63,6)
		var link := Vector3(-side*0.292,0,0.12)
		_arcade(pier+link-Vector3.UP*0.202,link,0.368,0.083)
		rod(pier+Vector3.UP*0.147,pier+2.0*link+Vector3.UP*0.493,0.056,WALL,1.82)
		for y: float in [-0.12,-0.46,-0.93]:
			shaft(pier+Vector3.UP*y,0.128,0.131,0.042,WALL,1.9,6)
	for i in range(5):
		var outward := Vector3.BACK.rotated(Vector3.UP,0.432+(i-2)*0.491)
		var centre := p+outward*0.732-Vector3.UP*0.681
		_arcade(centre,Vector3.UP.cross(outward)*0.126,0.234,0.035)
	for s: float in [-1,1]:
		var foot := p+Vector3(0.71*s,-0.67+0.16*s,-0.42)
		_keep(foot,0.243,true)
		for y: float in [-0.89,-1.84]:
			var pier := p+Vector3(0.48*s,y,0.427)
			shaft(pier-Vector3.UP*0.87,0.099,0.077,0.91,WALL,1.29,5)
			shaft(pier,0.108,0.073,0.122,WALL,1.43,5)
	for k: int in range(5):
		var x := (k-2)*0.21
		var cornice := p+Vector3(x,-0.18,sqrt(0.668*0.668-x*x))
		shaft(cornice-Vector3.UP*0.20,0.033,0.068,0.205,WALL,1.32,6)
	var staff := p+Vector3(-0.25,0.0,0.09)
	shaft(staff,0.021,0.015,0.879,WALL)
	shaft(staff+Vector3.UP*0.874,0.045,0.001,0.103,SLATE)
	# Two tapered tongues on the watch standard. UV.y runs down the fly.
	for j: int in range(8):
		for i: int in range(24):
			var coords := PackedVector2Array()
			var verts := PackedVector3Array()
			for corner: Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
				var u := (i+corner.x)/24.0
				var v := (j+corner.y)/8.0
				coords.append(Vector2(u,v))
				var tear := pow(u,7.0)*(0.112*(1.0-absf(2.0*v-1.0))+0.046*_seed(roundi(8*v)))
				var sag := 0.073*sin(PI*u)*(0.73+0.27*v)
				verts.append(staff+Vector3((0.91-0.22*v)*u-tear,0.83-0.355*v+u*(0.104*v-0.211)-sag,0.012))
			face(verts[0],verts[1],verts[2],verts[3],STANDARD,1.0,coords)

# Recessed attic with two slate returns seated in the parent roof.
func _dormer(base: Vector3, outward: Vector3, w: float) -> void:
	var across := Vector3.UP.cross(outward)*w
	var sill := base+outward*w*0.63
	var head := sill+Vector3.UP*w*1.21
	var peak := head+Vector3.UP*w*1.08
	var back := outward*w*2.17
	face(sill-across,sill+across,head+across,head-across,WALL,1.38)
	face(head-across,head+across,peak,peak,WALL,1.07)
	for sign_x: float in [-1,1]:
		var side := across*sign_x
		face(sill+side,sill+side-back,head+side-back,head+side,WALL,0.63)
		var drip := head+1.18*side+outward*0.018
		face(drip,peak,peak-back,drip-back,SLATE,1.43)
	var jamb := across*0.42
	var low := sill+outward*0.008+Vector3.UP*0.014
	face(low-jamb,low+jamb,low+jamb+Vector3.UP*w,low-jamb+Vector3.UP*w,PANE,0.66)
	rod(sill-across,sill+across,0.014,WALL,1.66)

func _belfry(p: Vector3) -> void:
	# A roof lantern and an open tier of paired piers break up the
	# conical roofs on the distant ridge without moving the bridge.
	_keep(p,0.584,false,true)
	_rose_window(p)
	var floor_at := p+Vector3.UP*0.096
	shaft(floor_at,0.54,0.452,0.118,WALL,1.44,8)
	# Orient the open bay towards the seat. No central column through the bell.
	var outward := Vector3(-0.421,0,0.907).normalized()
	var across := Vector3.UP.cross(outward)
	for side: float in [-1,1]:
		for depth: float in [-1,1]:
			var base := floor_at+across*0.337*side+outward*0.245*depth+Vector3.UP*0.105
			shaft(base,0.072,0.054,0.652,WALL,1.41,7)
			shaft(base,0.105,0.084,0.087,WALL,1.93,7)
			shaft(base+Vector3.UP*0.51,0.066,0.123,0.121,WALL,1.88,7)
		var pinn := floor_at+across*0.516*side
		shaft(pinn,0.103,0.074,0.62,WALL,1.38,6)
		shaft(pinn+Vector3.UP*0.58,0.114,0.009,0.51,SLATE,1.45,6)
	_arcade(floor_at+outward*0.264+Vector3.UP*0.535,across*0.34,0.23,0.06)
	# Timber braces and the beam bear the weight of the bell above the bay.
	var beam := floor_at+Vector3.UP*0.646
	rod(beam-across*0.36,beam+across*0.36,0.049,OAK,0.47)
	for s: float in [-1,1]:
		var joint := beam+across*0.328*s
		rod(joint+outward*0.245,joint-outward*0.245,0.037,OAK,0.66)
		rod(joint-Vector3.UP*0.231+outward*0.217,beam+across*0.153*s+outward*0.217,0.024,OAK,0.53)
	var back := floor_at-outward*0.31+Vector3.UP*0.1
	var rise := Vector3.UP*0.636
	face(back-across*0.38,back+across*0.38,back+across*0.38+rise,back-across*0.38+rise,20)
	# The bell uses local coordinates. Its yoke is the origin for both swings.
	_profile(Vector3.ZERO,[Vector4(0,-372,0,0),Vector4(0,-372,184,184),
		Vector4(0,-349,191,191),Vector4(0,-332,182,182),Vector4(0,-325,164,164),Vector4(0,-314,172,172),Vector4(0,-305,155,155),Vector4(0,-265,138,138),
		Vector4(0,-118,112,112),Vector4(0,-75,91,91),Vector4(0,-52,27,27),
		Vector4(0,0,24,24)],19,1.0,16)
	shaft(Vector3(0,-0.43,0),0.017,0.012,0.39,19,3.0,7)
	shaft(Vector3(0,-0.449,0),0.032,0.042,0.054,19,3.0,7)
	var roof := floor_at+Vector3.UP*0.753
	shaft(roof,0.539,0.569,0.067,WALL,1.22,8)
	shaft(roof+Vector3.UP*0.065,0.607,0.298,0.442,SLATE,1.42,8)
	# A recessed octagonal stage separates the spire from the lower skirt.
	var collar := roof+Vector3.UP*0.516
	shaft(collar,0.237,0.226,0.274,WALL,0.59,8)
	shaft(collar+Vector3.UP*0.25,0.251,0.321,0.064,WALL,1.86,8)
	shaft(collar+Vector3.UP*0.308,0.347,0.214,0.175,SLATE,1.39,8)
	shaft(collar+Vector3.UP*0.483,0.214,0.018,0.588,SLATE,1.12,8)
	for s: float in [-1,1]:
		var facing := (outward+across*s*0.96).normalized()
		_dormer(roof+Vector3.UP*0.136+facing*0.50,facing,0.105)
	for i: int in range(8):
		var radial := Vector3.BACK.rotated(Vector3.UP,i*TAU/8.0)
		var shoulder := roof+radial*0.307+Vector3.UP*0.498
		rod(roof+radial*0.612+Vector3.UP*0.069,shoulder,0.018,WALL,2.01)
		var pillar := collar+radial*0.249
		shaft(pillar,0.034,0.026,0.26,WALL,1.79,5)
		var axis := radial.rotated(Vector3.UP,PI/8.0)
		var lip := collar+axis*0.239+Vector3.UP*0.032
		var jamb := Vector3.UP.cross(axis)*0.048
		face(lip-jamb,lip+jamb,lip+jamb+Vector3.UP*0.195,lip-jamb+Vector3.UP*0.195,PANE,0.89)
		rod(collar+radial*0.215+Vector3.UP*0.48,roof+Vector3.UP*1.568,0.011,WALL,1.62)
	shaft(roof+Vector3.UP*0.481,0.337,0.332,0.043,WALL,2.13,8)
	shaft(roof+Vector3.UP*1.556,0.034,0.008,0.363,WALL,1.3)
	for s: float in [-1,1]:
		var turret := p+Vector3(s*0.799,-0.219-0.29*s,0.159)
		_keep(turret,0.332,true)
		var spire := turret+Vector3.UP*0.353
		shaft(spire,0.214,0.029,0.949+0.21*s,SLATE,1.19,8)
		for k: int in range(4):
			var buttress := turret+Vector3.BACK.rotated(Vector3.UP,PI*k*0.5)*0.293
			shaft(buttress-Vector3.UP*1.11,0.073,0.057,1.118,WALL,1.08,6)

# Lay out the distant district in the sky plane, then project each terrace
# onto its own depth. This preserves the clear notch beneath the west moon.
func _high_ward(side: float) -> void:
	for tier in range(3):
		var count: int = [35,24,17][tier]
		var lane: float = [16.12,16.55,17.01][tier] if side>0 else [15.67,15.41,15.03][tier]
		for j in range(count):
			var key := 103*tier+j+(53 if side>0 else 0)
			var spacing := 9.1/count
			var x := 13.42+(j+0.5+0.13*sin(key*17.1))*spacing
			var width := spacing*(0.76+0.39*_seed(key+71))
			var channel := absf(x-lane)
			if channel<spacing*0.59 and tier>0:
				continue
			var skyline := 1.43-0.69*tier+0.24*sin(x*2.64+side)+0.48*_seed(key+1)
			skyline-=0.53*exp(-channel*channel*2.3)
			var roof := floori(5.99*_seed(key+213))
			if roof>=3 and roof<=4 and key%4!=0:
				roof=5 if key%2==0 else 0
			var rise := width*(0.41+_seed(key+321)*0.57)
			if roof==3:
				rise*=1.46
			if side<0 and absf(x-17.24)<1.41:
				skyline=minf(skyline,1.51-rise)
			var z := -29.89+3.15*tier+0.47*_seed(key+29)
			_ridge_house(side*x,skyline,z,width,rise,roof,key)
	# A pair of stepped towers above a transverse nave. The east ridge is
	# deliberately lower than the roof lantern of the existing belfry.
	var site := 19.65 if side<0 else 15.59
	_ridge_house(side*site,1.62,-28.96,1.21,0.56,1,137)
	for s: float in [-1,1]:
		_ridge_house(side*(site+s*0.49),1.92+s*0.11,-28.38,0.31,0.86+s*0.21,3 if s>0 else 4,145+int(s))
	_ridge_house(side*(14.79 if side<0 else 19.24),1.39,-25.01,0.67,0.67,4,182)

func _ridge_house(x: float, y: float, z: float, width: float, rise: float, roof: int, key: int) -> void:
	var scale_at := (7.85-z)/38.85
	var eave := Vector3(x*scale_at,3.99+(y-3.99)*scale_at,z)
	var span := Vector3.RIGHT*width*scale_at*0.5
	var up := Vector3.UP*rise*scale_at
	var depth := Vector3.FORWARD*width*0.48
	var bottom := Vector3.DOWN*4.3
	var a := eave-span
	var b := eave+span
	var tint := float(key+1)
	# A projected course stays level as the eye looks down the hill.
	var floors := 7.0+floorf(2.99*_seed(key+420))
	var bays := clampf(roundf(width*5.6),2.0,6.0)
	face(a+bottom,b+bottom,b,a,21,tint,PackedVector2Array([
		Vector2(0,floors),Vector2(bays,floors),Vector2(bays,0),Vector2.ZERO]))
	var near := a if x>0 else b
	face(near+bottom,near+depth+bottom,near+depth,near,22,tint)
	var lip := Vector3.BACK*0.013
	face(a+lip-Vector3.UP*0.047,b+lip-Vector3.UP*0.047,b+lip,a+lip,23,tint)
	# Projecting storeys cast narrow shadows across the upper facades.
	if key%3!=0:
		var course := bottom/floors
		for level in [1,2]:
			var at := eave+course*float(level)+lip*1.61
			var edge := span*1.055
			var drop := Vector3.DOWN*0.052
			face(at-edge+drop,at+edge+drop,at+edge,at-edge,23,tint)
			face(at-edge,at+edge,at+edge-lip*2.0,at-edge-lip*2.0,22,tint)
	if roof==0 or roof==5:
		var ridge := eave+up+span*0.22*(_seed(key+47)-0.5)
		face(a,b,ridge,ridge,22,tint)
		face(near,ridge,ridge+depth,near+depth,23,tint)
		var end := ridge+lip
		for side: Vector3 in [a,b]:
			var drip := side+lip
			face(drip,end,end-Vector3.UP*0.035,drip-Vector3.UP*0.035,23,tint)
		if roof==5 or key%3==0:
			var chimney := eave+span*0.46+up*0.16+lip
			var cap := chimney+Vector3.UP*(0.13+up.y*(0.67+0.36*_seed(key+128)))
			var width_vec := span*0.25
			face(chimney,chimney+width_vec,cap+width_vec,cap,22,tint)
			face(cap-width_vec*0.16,cap+width_vec*1.16,cap+width_vec*1.16+Vector3.UP*0.052,cap-width_vec*0.16+Vector3.UP*0.052,23,tint)
	elif roof==2:
		for k in range(3):
			var merlon := a+span*0.76*k
			face(merlon,merlon+span*0.47,merlon+span*0.47+up*0.29,merlon+up*0.29,22,tint)
	else:
		var tip := eave+up+depth*0.5
		if roof==3:
			# Two stone shoulders and a timber needle above the steep roof.
			shaft(tip-Vector3.UP*0.034,0.025,0.005,0.19,22,tint,4)
			for s: float in [-1,1]:
				var buttress := eave+span*0.92*s+lip
				var foot := buttress-Vector3.UP*0.55
				var rib := span*0.134
				face(foot-rib,foot+rib,buttress+rib,buttress-rib,23,tint)
				face(buttress-rib,buttress+rib,buttress+up*0.33,buttress+up*0.33,22,tint)
		var top := span*(0.58 if roof==1 else 0.06)
		if roof==4:
			# Copper lantern, two chamfers and a short needle.
			var last := span
			var centre := eave
			for row: Vector2 in [Vector2(0.27,1.08),Vector2(0.56,0.82),Vector2(0.78,0.22),Vector2(1.25,0.03)]:
				var next := eave+up*row.x
				face(centre-last,centre+last,next+span*row.y,next-span*row.y,23,tint)
				last=span*row.y
				centre=next
		else:
			face(a,b,tip+top,tip-top,23,tint)
			var corner := tip-top if x>0 else tip+top
			face(near,near+depth,corner,corner,22,tint)

func _tenement(p: Vector3,r: float,k: int) -> void:
	var rise := 0.55+0.32*_seed(k+9)
	var end := p+Vector3.BACK*0.31
	var slope := Vector3.RIGHT*r
	var peak := Vector3.UP*rise+Vector3.RIGHT*r*0.14*(_seed(k+51)-0.5)
	var tone := 0.86+0.44*_seed(k+31)
	block(p-Vector3.UP*1.08,Vector3(r*2,2.16,0.62),LIMEWASH,tone)
	face(end-slope,end+slope,end+peak,end+peak,LIMEWASH,tone)
	var ridge := end+peak+Vector3.BACK*0.048
	for s: float in [-1,1]:
		var drip := end+slope*s*1.10+Vector3(0,-0.055,0.048)
		face(drip,ridge,ridge-Vector3.BACK*0.77,drip-Vector3.BACK*0.77,SLATE,1.46 if s<0 else 0.71)
		rod(drip,ridge,0.021,SLATE,1.32)
		rod(drip,drip-Vector3.BACK*0.77,0.024,OAK,0.54)
		block(end+Vector3(0.86*r*s,-0.56,0.009),Vector3(0.035,1.12,0.035),OAK,0.46)
		if k>=30 or k%3!=1:
			rod(end+Vector3(s*r*0.83,0.018,0.038),end+Vector3(0,rise*0.65,0.038),0.021,OAK,0.53)
			rod(end+Vector3(s*r*0.82,-0.035,0.041),end+Vector3(s*r*0.14,-0.456,0.041),0.018,OAK,0.47)
		for level: int in range(2):
			var jamb := end+Vector3(0.444*r*s,-0.38-0.53*level,0.027)
			var occupied := _seed(k*13+level*3+(1 if s>0 else 0))
			_window(jamb,0.089,0.18,0.31+0.59*occupied)
			block(jamb-Vector3.UP*0.014,Vector3(0.162,0.024,0.065),OAK_RAIL,1.32)
			# A single weathered shutter lies back against the plaster.
			if occupied<0.57:
				block(jamb+Vector3(-s*0.097,0.111,0.003),Vector3(0.067,0.224,0.021),OAK,0.38)
	_window(end+Vector3(0,0.094,0.021),0.087,0.115,0.41)
	for line: float in [0.0,-0.49,-1.03]:
		block(end+Vector3(0,line,0.021),Vector3(2.06*r,0.047,0.076),OAK_RAIL,1.73)
	if k%3!=1:
		var flue := p+Vector3(0.51*r,rise+0.16,-0.11)
		block(flue-Vector3.UP*0.34,Vector3(0.136,0.68,0.136),WALL,1.16)
		if _layer==0:
			chimneys.append(flue+Vector3(-signf(flue.x)*0.103*flue.y,0.032,0))
		block(flue-Vector3.UP*0.124,Vector3(0.152,0.048,0.152),WALL,1.49)
		block(flue,Vector3(0.175,0.073,0.175),WALL,1.74)

func _viaduct() -> void:
	# The far gate is uphill. Leave the arches open to fog and fires.
	for i: int in range(6):
		var x := 7.77+1.16*i
		var y := -0.67+0.16*(x-9.0)
		for j: int in range(14):
			var a := PI*j/14
			var b := PI*(j+1)/14
			var left := Vector3(x-0.58*cos(a),y-0.943+0.75*sin(a),-17.16)
			var right := Vector3(x-0.58*cos(b),y-0.943+0.75*sin(b),-17.16)
			face(left,right,Vector3(right.x,y-0.16*0.58*cos(b),right.z),Vector3(left.x,y-0.16*0.58*cos(a),left.z),BRIDGE)
		# Taper each voussoir into the curve. Leave mortar between blocks.
			var outer := 0.114 if j in [6,7] else 0.077
			var ring := PackedVector3Array()
			for angle: float in [a+0.009,b-0.009]:
				for depth: float in [0.0,outer]:
					ring.append(Vector3(x-(0.58+depth)*cos(angle),y-0.943+(0.75+depth)*sin(angle),-17.137))
			face(ring[0],ring[2],ring[3],ring[1],BRIDGE,1.52+0.34*_seed(14*i+j))
		block(Vector3(x-0.58,y-2.02,-17.22),Vector3(0.19,2.63,0.35),BRIDGE)
		var middle := Vector3(x,y,-17.11)
		var half_span := Vector3(0.581,0.093,0)
		rod(middle-half_span,middle+half_span,0.044,BRIDGE,2.12)
		rod(middle-half_span-Vector3.UP*0.099,middle+half_span-Vector3.UP*0.099,0.027,BRIDGE,1.65)
		for u: float in [-0.8,-0.4,0.0,0.4,0.8]:
			block(middle+half_span*u+Vector3(0,0.059,-0.136),Vector3(0.12,0.19,0.12),BRIDGE,0.84)
		if i%2==0:
			shaft(middle,0.049,0.028,0.18,BRIDGE)
			# Tallow light behind a dark iron cage on the coping.
			var base := middle+Vector3.UP*0.18
			shaft(base,0.031,0.054,0.027,BRIDGE,1.42,6)
			shaft(base+Vector3.UP*0.027,0.037,0.036,0.086,BEACON,1.0,6)
			for j: int in range(4):
				var bar := base+Vector3.BACK.rotated(Vector3.UP,j*PI*0.5)*0.041
				shaft(bar+Vector3.UP*0.022,0.006,0.006,0.094,BRIDGE,0.51,4)
			shaft(base+Vector3.UP*0.113,0.058,0.013,0.045,BRIDGE,1.15,6)

# Elliptical cross sections, from bottom to top. Each row is (centre X,
# height, X radius, Z radius) in thousandths of one model unit. Accumulate
# normals across the rings, but never across a seam such as a cuff or welt.
func _profile(origin: Vector3, rows: Array[Vector4], kind: int, part: float, sides := 12, axis := Basis.IDENTITY) -> void:
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	for j: int in range(rows.size()):
		var row := rows[j]
		var delta := rows[mini(j+1,rows.size()-1)]-rows[maxi(0,j-1)]
		for i: int in range(sides):
			var a := TAU*i/sides
			var x := cos(a)
			var z := sin(a)
			var pos := Vector3(row.x+row.z*x,row.y,row.w*z)
			var tangent := Vector3(-row.z*z,0,row.w*x)
			var lengthwise := Vector3(delta.x+delta.z*x,delta.y,delta.w*z)
			var normal := lengthwise.cross(tangent).normalized()
			if row.z==0.0:
				normal = Vector3.DOWN if j==0 else Vector3.UP
			points.append(origin+axis*pos*0.001)
			normals.append(axis*normal)
	brush.set_uv2(Vector2(kind,part))
	for j: int in range(rows.size()-1):
		for i: int in range(sides):
			var a := j*sides+i
			var b := j*sides+(i+1)%sides
			if rows[j].z>0.0:
				for k: int in [a,a+sides,b]:
					brush.set_normal(normals[k])
					point(points[k],Vector2.ZERO)
			if rows[j+1].z>0.0:
				for k: int in [b,a+sides,b+sides]:
					brush.set_normal(normals[k])
					point(points[k],Vector2.ZERO)


func _oval(p: Vector3, radii: Vector3, part: float, sides := 10) -> void:
	var rows: Array[Vector4] = []
	for i: int in range(7):
		var a := PI*i/6.0
		var r := sin(a) if i>0 and i<6 else 0.0
		rows.append(Vector4(0,-cos(a)*radii.y,r*radii.x,r*radii.z))
	_profile(p,rows,COAT,part,sides)


func _arm(root: Vector3, joint: Vector3, grip: Vector3, sleeve: float, bracer: float, glove: float) -> void:
	var upper := joint-root
	var lower := grip-joint
	var u := upper.length()*1000.0
	var v := lower.length()*1000.0
	_profile(root,[Vector4(0,-24,0,0),Vector4(0,-12,34,37),Vector4(0,8,36,37),
		Vector4(-3,u*0.43,34,34),Vector4(0,u*0.66,31,31),Vector4(0,u*0.76,34,34),Vector4(0,u*0.88,27,27),Vector4(0,u,29,29),
		Vector4(0,u+19,24,24),Vector4(0,u+29,0,0)],COAT,sleeve,10,Basis(Quaternion(Vector3.UP,upper.normalized())))
	var axis := Basis(Quaternion(Vector3.UP,lower.normalized()))
	_profile(joint,[Vector4(0,-18,0,0),Vector4(0,-10,26,26),Vector4(0,7,34,35),
		Vector4(0,v*0.28,31,30),Vector4(0,v*0.61,25,24),Vector4(0,v-23,22,23),
		Vector4(0,v-8,21,21)],COAT,bracer,10,axis)
	_profile(joint,[Vector4(0,v-48,25,25),Vector4(0,v-45,31,31),
		Vector4(0,v-39,29,29),Vector4(0,v-29,27,28),Vector4(0,v-26,22,22)],COAT,bracer,10,axis)
	_oval(joint,Vector3(32,32,32),bracer)
	for i in range(3):
		_oval(grip+Vector3(0.014,0.012-0.012*i,0.006),Vector3(16,8,19),glove,7)
	_oval(grip,Vector3(29,24,22),glove)
	_oval(grip+Vector3(-0.009,0.014,0.019),Vector3(17,12,13),glove,8)


func _watch_leg(z: float, part: float) -> void:
	var hip := Vector3(0,0,z)
	# Rounded toe box, instep, narrow ankle and the calf below the knee.
	_profile(hip,[Vector4(19,1,0,0),Vector4(20,1,52,29),Vector4(21,5,58,32),
		Vector4(21,13,59,32),Vector4(19,22,55,31),Vector4(12,29,44,30),
		Vector4(4,38,34,29),Vector4(0,52,27,26),Vector4(-2,70,27,25),
		Vector4(-5,96,34,30),Vector4(-5,114,36,33),Vector4(-2,139,33,31),
		Vector4(1,154,32,31),Vector4(7,165,32,31),Vector4(8,177,33,32),
		Vector4(4,191,32,31),Vector4(0,218,38,36),Vector4(-3,255,43,40),
		Vector4(0,285,43,39),Vector4(0,306,0,0)],STRIDE,part)
	_profile(hip,[Vector4(-4,119,33,32),Vector4(-4,125,39,37),Vector4(-3,136,40,37),
		Vector4(-2,140,38,36),Vector4(-2,141,31,30)],STRIDE,part)


	if part<24.0:
		_profile(hip,[Vector4(11,144,25,29),Vector4(17,156,32,35),Vector4(18,172,33,36),
			Vector4(13,185,28,34),Vector4(9,192,24,30)],STRIDE,part,9)

func _watch_head(runner: bool, tag: float) -> void:
	var iron := tag+2.0
	var skin := tag+5.0
	var dark := tag+6.0
	_oval(Vector3(0.021,0.558,0),Vector3(49,58,46),skin,14)
	_oval(Vector3(0.068,0.565,0),Vector3(16,10,43),dark)
	_oval(Vector3(0.076,0.544,0),Vector3(12,17,12),skin)
	_profile(Vector3.ZERO,[Vector4(38,499,19,22),Vector4(40,514,32,34),
		Vector4(36,541,39,42),Vector4(30,562,39,40)],COAT,skin)
	_oval(Vector3(0.066,0.524,0),Vector3(10,4,27),dark)
	_oval(Vector3(0.029,0.496,0),Vector3(44,15,60),tag+4.0)
	if runner:
		# A soft cowl with a rolled edge, gathered behind the jaw.
		_profile(Vector3.ZERO,[Vector4(-16,476,62,62),Vector4(-26,495,79,81),
			Vector4(-30,512,71,77),Vector4(-24,540,68,73),Vector4(-18,565,78,76),
			Vector4(-11,583,91,80),Vector4(-9,598,94,78),Vector4(-12,622,84,70),
			Vector4(-19,642,65,51),Vector4(-28,652,39,31),Vector4(-34,657,0,0)],COAT,tag+1.0,16)
		_oval(Vector3(-0.087,0.607,0),Vector3(49,23,36),tag+1.0)
		_oval(Vector3(0.032,0.584,0),Vector3(55,9,65),tag+7.0)
		# Knotted scarf with two independent tails.
		for k in range(2):
			for i in range(7):
				var ends: Array[Vector3] = []
				for j in [i,i+1]:
					var u := float(j)/7.0
					var c := Vector3(-0.049-u*(0.39-0.087*k),0.508+u*(0.066-0.11*k)+0.018*sin(u*8.0+k),0.04+u*0.071)
					var d := Vector3.UP*(0.023-0.014*u)
					ends.append_array([c-d,c+d])
				face(ends[0],ends[2],ends[3],ends[1],COAT,tag+16.0+k)
	else:
		# The lower rings sweep backwards from the brow into the neck guard.
		_profile(Vector3.ZERO,[Vector4(-78,535,0,0),Vector4(-69,537,64,44),
			Vector4(-51,548,80,63),Vector4(-26,564,92,75),Vector4(-8,575,98,81),
			Vector4(-3,585,97,83),Vector4(-3,601,91,81),Vector4(-4,619,82,76),
			Vector4(-6,635,68,65),Vector4(-14,650,47,44),Vector4(-16,661,17,19),
			Vector4(-16,667,0,0)],COAT,iron,20)
		_oval(Vector3(0.041,0.58,0),Vector3(72,6,76),iron,16)
		# Overlapping visor, eye slit and bevor below the brow.
		_oval(Vector3(0.052,0.561,0),Vector3(57,15,69),dark,12)
		_profile(Vector3.ZERO,[Vector4(22,488,40,43),Vector4(29,518,57,60),
			Vector4(36,545,75,66),Vector4(31,553,67,65)],COAT,iron,12)
		rod(Vector3(-0.065,0.634,0),Vector3(-0.097,0.684,0),0.015,COAT,tag+3.0)
		for k in range(3):
			for i in range(8):
				var tips: Array[Vector3] = []
				for j in [i,i+1]:
					var u := float(j)/8.0
					var c := Vector3(-0.088-u*(0.155+0.03*k),0.671+0.049*sin(PI*u)-u*u*(0.05+0.049*k),0.012*k)
					var d := Vector3.UP*(0.003+0.019*sin(u*PI))
					tips.append_array([c-d,c+d])
				face(tips[0],tips[2],tips[3],tips[1],COAT,16.0+(k%2))
		_oval(Vector3(0.002,0.641,0),Vector3(51,22,6),tag+3.0)
		for s: float in [-1.0,1.0]:
			_oval(Vector3(-0.004,0.548,s*0.056),Vector3(38,38,14),iron)
			_oval(Vector3(0.008,0.558,s*0.074),Vector3(6,6,4),tag+3.0,8)
			var shoulder := Vector3(0,0.427,s*0.092)
			for i in range(3):
				var base := shoulder+Vector3(-0.005*i,-0.012-0.018*i,s*0.009*i)
				_profile(base,[Vector4(0,0,61-i*4,57-i*4),Vector4(0,5,64-i*4,59-i*4),
					Vector4(0,22,56-i*4,52-i*4)],COAT,iron,10)
			_profile(shoulder,[Vector4(0,0,66,68),Vector4(0,17,66,68),Vector4(0,39,58,58),
				Vector4(0,55,40,41),Vector4(0,62,0,0)],COAT,iron)
			_profile(shoulder,[Vector4(0,-3,60,60),Vector4(0,0,69,70),
				Vector4(0,3,69,70),Vector4(0,6,64,65)],COAT,tag+3.0)


# UV2.y stores a costume piece. The courier occupies the second bank.
# All parts remain in the existing courtyard surface.
# Architecture varies tone per face. Costumes use that channel as a rigid part ID.
func _watch_case(p: Vector3, size: Vector3, part: float) -> void:
	var x := Vector3.RIGHT*size.x*0.5
	var y := Vector3.UP*size.y*0.5
	var z := Vector3.BACK*size.z*0.5
	for side: float in [-1.0,1.0]:
		face(p-x-y+z*side,p+x-y+z*side,p+x+y+z*side,p-x+y+z*side,COAT,part)
		face(p+x*side-y-z,p+x*side-y+z,p+x*side+y+z,p+x*side+y-z,COAT,part)
		face(p-x+y*side+z,p+x+y*side+z,p+x+y*side-z,p-x+y*side-z,COAT,part)

func _patrol(runner := false) -> void:
	var tag := 32.0 if runner else 0.0
	var cloth := tag+1.0
	var iron := tag+2.0
	var brass := tag+3.0
	var hide := tag+4.0
	_watch_leg(-0.045,tag+1.0)
	_watch_leg(0.045,tag+2.0)
	_profile(Vector3.ZERO,[Vector4(-11,230,94,103),Vector4(-8,266,90,102),
		Vector4(0,309,77,88),Vector4(0,349,62,74)],COAT,cloth)
	_profile(Vector3.ZERO,[Vector4(0,333,64,74),Vector4(0,366,69,84),
		Vector4(7,410,83,105),Vector4(9,441,89,113),Vector4(0,465,77,106),
		Vector4(-6,480,60,86)],COAT,iron if not runner else cloth)
	shaft(Vector3(0,0.335,0),0.082,0.083,0.028,COAT,hide,12)
	_watch_case(Vector3(0.079,0.352,0.023),Vector3(0.016,0.032,0.038),brass)
	# Raised collar meets the jaw even at the top of a stride.
	_profile(Vector3.ZERO,[Vector4(-8,451,98,123),Vector4(-9,466,93,118),
		Vector4(-12,480,81,92),Vector4(-9,486,72,81),Vector4(-8,504,65,74),
		Vector4(-8,522,58,64)],COAT,cloth if runner else iron,14)
	_profile(Vector3.ZERO,[Vector4(-9,473,89,106),Vector4(-9,477,88,107),
		Vector4(-9,481,84,99)],COAT,hide if runner else brass)
	if runner:
		for j in range(3):
			var collar := Vector3(-0.011,0.47+0.016*j,0)
			_profile(collar,[Vector4(0,0,78-j*4,94-j*6),Vector4(0,8,85-j*4,99-j*6),
				Vector4(0,19,76-j*4,87-j*6)],COAT,cloth,12,Basis(Vector3.BACK,0.12-0.12*j))
	_watch_head(runner,tag)
	if runner:
		# Cross-body strap, tooled dispatch pouch, flap and clasp.
		rod(Vector3(0.062,0.482,0.076),Vector3(-0.063,0.317,0.102),0.016,COAT,hide)
		_watch_case(Vector3(-0.069,0.308,0.099),Vector3(0.132,0.098,0.055),hide)
		_watch_case(Vector3(-0.069,0.334,0.134),Vector3(0.132,0.044,0.014),tag+7.0)
		_watch_case(Vector3(-0.069,0.308,0.146),Vector3(0.023,0.030,0.011),brass)
	else:
		rod(Vector3(-0.02,0.337,0.096),Vector3(-0.259,0.128,0.098),0.017,COAT,hide)
		rod(Vector3(-0.237,0.147,0.098),Vector3(-0.259,0.128,0.098),0.018,COAT,brass)
	# The back arm holds a light. A rigid wrist transform keeps the grip closed.
	var hand := Vector3(0.197,0.402 if runner else 0.464,-0.058)
	var elbow := Vector3(0.044,0.353,-0.091)
	_arm(Vector3(0,0.459,-0.079),elbow,hand,tag+18.0,tag+19.0,tag+9.0)
	if runner:
		var lamp := hand-Vector3.UP*0.155
		rod(hand,lamp,0.009,COAT,tag+9.0)
		shaft(lamp,0.048,0.048,0.086,TORCH,tag+1.0,6)
		for h: float in [0.0,0.088]:
			_profile(lamp+Vector3.UP*h,[Vector4(0,0,55,55),Vector4(0,22,35,35),Vector4(0,24,0,0)],COAT,tag+9.0,8)
		for s: float in [-1.0,1.0]:
			var bar := lamp+Vector3(s*0.045,0,0.022)
			rod(bar,bar+Vector3.UP*0.09,0.007,COAT,tag+9.0)
	else:
		var cup := hand+Vector3(0.038,0.167,0)
		rod(hand-(cup-hand)*0.64,cup,0.014,COAT,9.0)
		_profile(cup,[Vector4(0,0,23,23),Vector4(0,54,49,49),Vector4(0,55,0,0)],COAT,9.0,8)
		# Three lobes share the wick. Their roots stay fixed to the basket.
		_profile(cup,[Vector4(0,50,30,28),Vector4(2,81,43,36),
			Vector4(-6,113,32,26),Vector4(5,154,23,18),Vector4(2,185,13,11),
			Vector4(-5,235,0,0)],TORCH,1.0,8)
		for s: float in [-1,1]:
			var root := cup+Vector3(s*0.018,0,0.014)
			_profile(root,[Vector4(0,51,13,14),Vector4(18*s,79,17,11),
				Vector4(24*s,106,12,9),Vector4(17*s,150+14*s,0,0)],TORCH,2.5+0.5*s,6)
			rod(cup+Vector3(0,0.005,0.023),cup+Vector3(s*0.031,0.064,0.039),0.006,COAT,9.0)
	# Near arm and convex heater shield.
	var near_arm := tag+20.0
	var fist := Vector3(0.087,0.392 if runner else 0.365,0.141)
	var near_elbow := Vector3(-0.041,0.356,0.138 if runner else 0.125)
	_arm(Vector3(0,0.445,0.103),near_elbow,fist,near_arm,tag+21.0,tag+22.0)
	if not runner:
		# The shield rim must clear the outermost glove even at full swing.
		# Z is unchanged by the arm and shield animation.
		var boss := Vector3(0.049,0.344,0.219)
		var outline := [Vector2(-0.096,0.090),Vector2(0,0.122),Vector2(0.096,0.090),Vector2(0.076,-0.052),Vector2(0,-0.149),Vector2(-0.076,-0.052)]
		for i in range(outline.size()):
			var u: Vector2 = outline[i]
			var v: Vector2 = outline[(i+1)%outline.size()]
			var a := boss+Vector3(u.x,u.y,-0.033)
			var b := boss+Vector3(v.x,v.y,-0.033)
			face(a,b,boss,boss,COAT,11.0 if i<3 else 12.0)
			rod(a,b,0.006,COAT,13.0)
			_oval(a.lerp(boss,0.13)+Vector3.BACK*0.005,Vector3(6,6,5),13.0,6)
		rod(boss,boss+Vector3.BACK*0.016,0.017,COAT,13.0)
		for delta: Vector3 in [Vector3(0,0.102,-0.024),Vector3(0,-0.122,-0.024),Vector3(0.068,0.029,-0.012),Vector3(-0.068,0.029,-0.012)]:
			rod(boss+Vector3.BACK*0.007,boss+delta,0.009,COAT,13.0)
	# Joined folds, carried at the neck. The free hem trails the stride.
	for j: int in range(5):
		for k: int in range(6):
			var a := _watch_fold(j,k,runner)
			var b := _watch_fold(j+1,k,runner)
			face(a,b,_watch_fold(j+1,k+1,runner),_watch_fold(j,k+1,runner),COAT,tag+14.0+float(k%2))

func _watch_fold(row: int, column: int, runner: bool) -> Vector3:
	var u := (column-3)/3.0
	var v := row/5.0
	var x := -0.037-v*(0.292 if runner else 0.19)+0.072*u*u*v+0.023*cos(column*PI)
	return Vector3(x,0.492-v*(0.267 if runner else 0.334)+0.021*v*sin(column*2.2),u*(0.072+0.068*v))


func _birds() -> void:
	for i: int in range(3):
		var id := float(i)
		shaft(Vector3(0.0,-0.037,0),0.051,0.04,0.081,CROW,id,6)
		rod(Vector3(-0.058,0.002,0),Vector3(0.08,0.016,0),0.037,CROW,id)
		face(Vector3(-0.201,0.029,0),Vector3(-0.016,0.026,0),Vector3(-0.018,-0.026,0),Vector3(-0.177,-0.044,0),CROW,id)
		face(Vector3(0.057,0.05,0),Vector3(0.151,0.015,0),Vector3(0.071,-0.004,0),Vector3(0.057,0.05,0),CROW,id)
		for s: float in [-1,1]:
			var wrist := Vector3(s*0.174,0.112,-0.048)
			var heel := Vector3(s*0.156,0.008,0.071)
			var elbow := Vector3(s*0.098,0.053,0.018)
			face(Vector3(s*0.011,0.025,-0.03),elbow,heel,Vector3(s*0.014,-0.032,0.056),CROW,id)
			face(elbow,wrist,heel,heel,CROW,id)
			# A solid hand wing breaks into primaries only near its tip.
			var finger := Vector3(s*0.29,0.11,-0.065)
			var trailing := Vector3(s*0.268,0.026,0.064)
			face(wrist,finger,trailing,heel,CROW,id)
			for j in 6:
				var f := j/6.0
				var reach := 0.373+0.032*sin(0.98*j)-0.008*j
				var tip := Vector3(s*reach,0.122-0.017*j,-0.048+0.025*j)
				face(finger.lerp(trailing,f),tip,tip-Vector3(s*0.027,0.013,-0.005),
					finger.lerp(trailing,f+0.167),CROW,id)


const NIGHT_SHADER := """
shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D standard_map : source_color, hint_default_black, filter_linear_mipmap, repeat_disable;
uniform float hours;
uniform float district_id;
uniform float overcast;
uniform float night;
uniform bool south;
uniform bool silent;
varying vec3 p;
varying vec3 n;
varying float visible_part;
varying vec3 costume;
varying vec3 weave_pos;
varying vec3 carried;
varying float rest_y;
float route(float seconds,bool courier){
	return courier?mod(seconds+11.23,13.0)/7.1:mod(seconds+3.85,30.0)/14.6;
}
float beat_at(float travel,bool courier){
	return travel*(courier?11.0:13.0);
}
vec2 wrist_delta(float cycles,bool courier){
	float a=cycles*6.2831853;
	return vec2(0.026*cos(a-0.29),0.022*sin(a+0.15))*(courier?1.35:0.86);
}
float body_rise(float cycles,bool courier){
	float step_wave=sin(cycles*6.2831853);
	return step_wave*step_wave*(courier?0.022:0.012);
}
float lamp_offset(float travel,bool courier){
	float stride_time=beat_at(travel,courier);
	float lean=courier?0.03822:0.0;
	return ((courier?0.197:0.235)+lean+wrist_delta(stride_time,courier).x)*(courier?0.95:1.08);
}
float hash(vec2 v){
	vec3 q=fract(v.xyx*vec3(0.1031,0.103,0.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float noise_at(vec2 v){
	vec2 q=floor(v);
	vec2 f=fract(v); f=f*f*(3.0-2.0*f);
	return mix(mix(hash(q),hash(q+vec2(1,0)),f.x),mix(hash(q+vec2(0,1)),hash(q+vec2(1)),f.x),f.y);
}
float cloud(vec2 v){return noise_at(v)*0.58+noise_at(v*2.54)*0.28+noise_at(v*5.38)*0.14;}
// Rotated octaves hide the noise lattice. Filter the smallest billows
// against the pixel footprint before they start to shimmer in the hall.
float billows(vec2 pos,float footprint){
	mat2 spin=mat2(vec2(0.8,0.6),vec2(-0.6,0.8));
	float total=0.0;
	float weight=0.52;
	for(int j=0;j<5;j++){
		float fade=1.0-smoothstep(0.28,0.84,footprint);
		total+=weight*fade*(noise_at(pos)-0.5);
		pos=spin*pos*2.05+vec2(13.73,8.92);
		footprint*=2.05;
		weight*=0.49;
	}
	return 0.5+total;
}
// Profile in pane coordinates. The chin recedes below a projecting brow.
float passer(float x,float y,float beat){
	float jaw=abs(x-0.041-0.37*(y-0.36))-0.114+0.44*max(y-0.424,0.0);
	float brow=max(abs(y-0.397)-0.012,abs(x-0.057)-0.161);
	float crown=length(vec2(x-0.031,1.39*(y-0.396)))-0.129;
	float head=min(brow,min(crown,max(jaw,abs(y-0.436)-0.067)));
	float torso=max(0.472+abs(x)*0.42-y,abs(x+0.04)-0.194-0.053*sin(y*10.0+2.0));
	float arm=length(vec2(x-0.214-0.062*cos(beat),y-0.662+0.087*sin(beat)))-0.095;
	return 1.0-smoothstep(-0.013,0.023,min(head,min(torso,arm)));
}
mat2 watch_turn(float a){
	return mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
}
// Transform a rest segment onto the articulated centreline without scaling its radius.
vec2 watch_link(vec2 point_in,vec2 root,vec2 tip,vec2 a,vec2 b){
	vec2 d=normalize(tip-root);
	vec2 e=normalize(b-a);
	vec2 rel=point_in-root;
	return a+e*dot(rel,d)*(length(b-a)/length(tip-root))+vec2(-e.y,e.x)*dot(rel,vec2(-d.y,d.x));
}
void vertex(){
	float mat=mod(floor(UV2.x+0.5),32.0);
	float seed=UV2.y;
	float t=hours;
	float town_phase=(2.90+0.05*min(night,2.0))*(1.0-abs(district_id-1.0));
	if(mat>20.5){
		VERTEX.x-=sign(VERTEX.x)*0.103*VERTEX.y;
	}else if(mat>19.5){
		VERTEX.x-=0.103*VERTEX.y;
	}else if(mat>18.5){
		float toll=sin(t*2.64-(seed>2.5?0.57:0.0));
		float swing=toll*(0.14+0.53*town_phase/3.0)*(seed>2.5?1.24:1.0);
		VERTEX.xy=watch_turn(swing)*VERTEX.xy;
		VERTEX+=vec3(13.58,2.032,-21.41);
		VERTEX.x-=0.103*VERTEX.y;
	}else if(mat>17.5){
		float x=13.94-0.824*t+seed*0.83+0.14*sin(seed*7.3);
		VERTEX.x+=x;
		VERTEX.y+=-0.56+0.16*(x-9.0)+0.045*sin((2.1+0.16*seed)*t+seed*3.2);
	}else if(mat>16.5){
		VERTEX.x+=0.044*sin(t*0.53+seed);
		VERTEX.y+=0.19*cos(t*0.91+seed*5.13);
		VERTEX.x+=0.11*sin(t*0.81+seed*4.3);
	}else if(mat>15.5){
		VERTEX.x+=0.012*sin(2.1*t+0.086*seed);
	}
	visible_part=1.0;
	rest_y=VERTEX.y;
	weave_pos=VERTEX;
	costume=vec3(0.0);
	carried=vec3(0.0);
	if(mat>4.5&&mat<7.5){
		bool runner=seed>24.0;
		float piece=runner?seed-32.0:seed;
		float walk=route(t,runner);
		float dir=runner?-1.0:(south?1.0:-1.0);
		float x=10.69+dir*(walk-0.50)*5.46;
		float cycles=beat_at(walk,runner);
		float pace=cycles*6.2831853;
		float body_scale=runner?0.95:1.08;
		float bounce=body_rise(cycles,runner);
		vec2 wrist=wrist_delta(cycles,runner);
		// Longer stride silhouette, smaller cranium and independent neck pitch.
		float crown=smoothstep(0.49,0.56,VERTEX.y);
		if(mat<5.5&&piece<8.0 || abs(piece-16.0)<0.1 || abs(piece-17.0)<0.1){
			VERTEX.xz*=1.0-0.26*crown;
			VERTEX.y-=0.19*crown*(VERTEX.y-0.51);
			VERTEX.x+=crown*(0.005*sin(pace+0.44)+0.011*cos(t*1.9));
			VERTEX.y+=crown*0.004*cos(2.0*pace+0.52);
		}
		if(mat>5.5&&mat<6.5){
			// During stance the boot moves backwards by exactly the distance
			// the actor travels. Both ends of swing match this velocity.
			float phase=fract(cycles+step(1.5,piece)*0.5);
			float duty=runner?0.43:0.57;
			float reach=5.46/((runner?11.0:13.0)*body_scale);
			float swing=clamp((phase-duty)/(1.0-duty),0.0,1.0);
			float stride=reach*(0.5*duty-phase+smoothstep(0.0,1.0,swing));
			float lift=sin(3.14159265*swing);
			float toe=lift*lift*(runner?0.098:0.063);
			// Solve the knee from the hip and ankle. Flat stance follows the bridge.
			vec2 hip=vec2(0.0,0.327+bounce);
			vec2 ankle=vec2(stride,0.041+toe+0.16*dir*stride);
			vec2 leg=ankle-hip;
			float span=length(leg);
			float bone=runner?0.154:0.151;
			float arc=sqrt(max(0.00012,bone*bone-0.25*span*span));
			vec2 knee=hip+leg*0.5+vec2(-leg.y,leg.x)*(arc/span);
			vec2 boot=VERTEX.xy-vec2(0.0,0.041);
			float roll=-0.46*sin(6.2831853*swing)*lift*lift*(runner?1.0:0.56);
			boot=watch_turn(roll)*boot;
			boot.y+=0.16*dir*boot.x;
			vec2 shin=watch_link(VERTEX.xy,vec2(0.0,0.041),vec2(0.0,0.166),ankle,knee);
			vec2 thigh=watch_link(VERTEX.xy,vec2(0.0,0.166),vec2(0.0,0.282),knee,hip);
			VERTEX.xy=mix(ankle+boot,mix(shin,thigh,smoothstep(0.141,0.191,rest_y)),smoothstep(0.033,0.071,rest_y));
		}else{
			// Keep the lantern vertical below the courier's fist.
			bool held=mat>6.5||abs(piece-9.0)<0.1;
			float lean=runner?0.21:0.0;
			if(held){
				VERTEX.xy+=wrist+vec2(lean*0.182,0.0);
			}else if(piece>=17.5&&piece<19.5){
				vec2 shoulder=vec2(0.0,0.459);
				vec2 joint=vec2(0.044,0.353);
				vec2 grip=vec2(0.197,runner?0.402:0.464);
				vec2 a=shoulder+vec2(lean*0.239,0.0);
				vec2 c=grip+wrist+vec2(lean*0.182,0.0);
				vec2 axis=c-a;
				float along=0.5+(dot(joint-shoulder,joint-shoulder)-dot(grip-joint,grip-joint))/(2.0*dot(axis,axis));
				float depth=sqrt(max(0.0002,dot(joint-shoulder,joint-shoulder)-along*along*dot(axis,axis)));
				vec2 b=a+axis*along+normalize(vec2(axis.y,-axis.x))*depth;
				VERTEX.xy=piece<18.5?watch_link(VERTEX.xy,shoulder,joint,a,b):watch_link(VERTEX.xy,joint,grip,b,c);
			}else if(piece>=19.5||(piece>=10.5&&piece<13.5)){
				vec2 root=vec2(0.0,0.445);
				vec2 elbow=vec2(-0.041,0.356);
				vec2 palm=vec2(0.087,runner?0.392:0.365);
				float drive=cos(pace-0.18);
				mat2 upper=watch_turn((runner?0.91:0.24)*drive-(runner?0.27:0.0));
				mat2 lower=watch_turn((runner?0.68:0.12)*cos(pace-0.48));
				vec2 joint=root+vec2(lean*0.225,0.0)+upper*(elbow-root);
				vec2 fist=joint+lower*(palm-elbow);
				if(abs(piece-20.0)<0.1) VERTEX.xy=joint+upper*(VERTEX.xy-elbow);
				else if(piece>20.5) VERTEX.xy=fist+lower*(VERTEX.xy-palm);
				else VERTEX.xy=fist+watch_turn(0.083*drive)*(VERTEX.xy-palm);
			}else if(piece>15.5){
				float trail=smoothstep(0.08,0.38,-VERTEX.x);
				VERTEX.y+=trail*(0.029*sin(t*7.3+VERTEX.x*15.0+piece)+0.011*cos(pace));
				VERTEX.z+=trail*0.031*sin(t*5.3+VERTEX.x*9.0);
			}else if(piece>=13.5){
				float free_hem=smoothstep(0.015,0.32,0.492-VERTEX.y);
				float gust=sin(5.5*t+9.1*VERTEX.y+7.4*VERTEX.z);
				VERTEX.x+=free_hem*(0.031*gust-0.032*overcast);
				VERTEX.z+=free_hem*0.034*sin(pace-8.0*VERTEX.y);
				VERTEX.y+=free_hem*(0.014*gust+0.013*cos(2.0*pace));
			}
			if(runner&&!held&&piece<17.5) VERTEX.x+=lean*max(0.0,VERTEX.y-0.22);
			if(mat>6.5&&!runner){
				// Hot gas rises out of the cup before the crosswind catches it.
				float h=clamp((rest_y-0.682)/0.184,0.0,1.0);
				float tongue=piece-1.0;
				float roll=t*13.2-6.3*h+2.12*tongue;
				float draft=0.034+0.043*overcast+0.023*sin(t*5.1);
				VERTEX.x+=h*(0.035*sin(roll)+0.014*sin(1.43*roll)-draft*h);
				VERTEX.z+=h*0.017*cos(roll*0.84);
				VERTEX.y+=h*(0.031*sin(t*8.6+tongue)+0.012*cos(roll));
			}
			VERTEX.y+=bounce;
		}
		costume=VERTEX;
		carried=vec3(lamp_offset(walk,runner)/body_scale,(runner?0.293:0.73)+bounce+wrist.y,-0.058);
		if(mat<5.5||mat>6.5) VERTEX.y+=0.045;
		VERTEX*=body_scale;
		VERTEX.x=x+dir*VERTEX.x;
		VERTEX.y+=-0.615+0.16*(x-9.0);
		VERTEX.z-=runner?16.65:16.90;
		if(district_id>1.5||walk>1.0||(runner?town_phase<2.5:town_phase>3.5)) visible_part=0.0;
	}else if(mat>7.5&&mat<8.5){
		float age=mod(t-1.53,31.0)-seed*0.67;
		float stroke=age*(10.7+0.64*seed)+seed*1.77;
		float coast=smoothstep(0.39,0.91,cos(2.9*age+seed));
		// The wrist leads the feather tips through the downstroke.
		float feather=smoothstep(0.13,0.36,abs(VERTEX.x));
		float flap=stroke-0.94*feather;
		float wing=mix(sin(flap)+0.16*sin(2.0*flap),0.21,coast);
		float lift=smoothstep(0.08,0.38,abs(VERTEX.x));
		float bank=sin(2.19*age+seed)*0.34;
		VERTEX.y+=lift*(0.229*wing-0.105)+bank*VERTEX.x;
		VERTEX.z+=0.081*feather*(1.0-coast)*cos(flap);
		VERTEX.x*=1.0-0.23*wing*wing*lift-0.13*feather*(1.0-coast)*max(0.0,cos(flap));
		VERTEX.z+=0.11*lift*cos(stroke)*(1.0-coast);
		VERTEX*=0.78+0.072*cos(seed*3.7);
		VERTEX+=vec3(-13.51+age*1.65,3.21-0.21*seed+0.18*sin(age*1.93+seed),-15.40+seed*0.44);
		if(age<0.0||age>4.5) visible_part=0.0;
	}else if(mat>9.5&&mat<11.5){
		bool ash=mat<10.5;
		float cycle=fract(seed*0.713+t*(ash?0.27:0.091));
		float draft=sin(t*0.72+seed);
		VERTEX.x+=draft*0.117+(ash?1.32:0.19)*(cycle-0.5);
		VERTEX.y+=(ash?-1.76:-0.52)*(cycle-0.5);
		visible_part=smoothstep(0.0,0.13,cycle)*(1.0-smoothstep(0.84,1.0,cycle));
		if(ash&&(town_phase<2.5||seed>33.0+19.0*(town_phase-3.0)*3.0)) visible_part=0.0;
	}
	// A small correction for the steep seated camera keeps tall masonry
	// upright, while the bridge and the patrol stay on the same plane.
	if(mat>12.5 && mat<13.5){
		float gust=sin(t*1.77+1.17*town_phase-UV.x*5.1);
		float flex=UV.x*(0.62+0.25*town_phase+0.21*overcast);
		VERTEX.y+=flex*(0.089*gust+0.041*cos(t*4.18-UV.x*8.6));
		VERTEX.z+=flex*(0.15*sin(6.4*UV.x-2.36*t)+0.065*sin(13.9*UV.x+1.43*UV.y-2.37*t));
		VERTEX.x+=0.103*VERTEX.y;
	}
	if((mat>0.5&&mat<3.5)||(mat>13.5&&mat<15.5)) VERTEX.x-=sign(VERTEX.x)*0.103*VERTEX.y;
	// Cull exclusive geometry before rasterization outside the transition.
	float batch=floor((UV2.x+0.25)/32.0);
	if(batch>0.5 && abs(batch-1.0-district_id)>0.69) VERTEX=vec3(0.0,0.0,-32.0);
	p=VERTEX;
	n=NORMAL;
	if(mat>4.5&&mat<7.5) n.x*=seed>24.0?-1.0:(south?1.0:-1.0);
}
// Integrate only the air beyond the bridge. Stop at the visible surface so
// the west standard, patrol, and near stonework stay in front of the haze.
vec3 ward_light(vec3 base,vec3 surface,float time_s,float dawn_mix,float siege_mix,float eclipse_mix,float cover_mix){
	vec3 eye=vec3(0.0,3.99,7.85);
	vec3 ray=(surface-eye)/(eye.z-surface.z);
	float extent=clamp(-surface.z-17.45,0.0,12.95);
	float step_len=extent*0.25;
	float west=step(ray.x,0.0);
	vec3 light_tint=dawn_mix*vec3(1.0,0.55,0.244)+siege_mix*vec3(1.0,0.244,0.086)+eclipse_mix*vec3(0.125,0.76,0.88);
	vec3 air_tint=dawn_mix*vec3(0.285,0.206,0.323)+siege_mix*vec3(0.337,0.121,0.19)+eclipse_mix*vec3(0.045,0.213,0.292);
	float through=1.0;
	vec3 scatter=vec3(0.0);
	for(int tap=0;tap<4;tap++){
		vec3 q=eye+ray*(25.30+(float(tap)+0.5)*step_len);
		float drift_air=noise_at(vec2(q.x*0.59+q.z*0.34-time_s*0.116,q.y*1.47+q.z*0.21));
		// Low fog collects in the lanes and thins above the roof ridge.
		// Advect in world space so adjacent facades share the same bank.
		float strata=noise_at(vec2(q.x*0.92+q.z*0.21-time_s*0.21,q.y*3.83+drift_air*1.9));
		float height=q.y-0.84*drift_air-0.28*strata;
		float stratum=1.0-smoothstep(0.19,2.54,height);
		float hollow=exp(-1.74*abs(height-0.16))*smoothstep(0.23,0.74,strata);
		float extinction=0.005+(0.014+0.018*drift_air)*stratum+0.086*hollow;
		float trans=exp(-extinction*step_len);
		// Broad shafts through cloud breaks, narrow towards the lunar side.
		float slope=mix(0.53,-0.45,west);
		float lateral=q.x+slope*(2.85-q.y)+mix(-0.36,0.24,west)*(-q.z-24.0);
		float opening=noise_at(vec2(1.65*lateral+0.052*time_s,0.027*time_s));
		float beam=smoothstep(0.32,0.78,opening)*(1.0-0.53*cover_mix);
		float lift=exp(-0.82*abs(q.y-1.61))*west;
		float flare=siege_mix*(1.0-smoothstep(0.42,2.56,q.y))*(0.44+0.18*sin(2.3*time_s+q.x));
		vec3 source=air_tint*0.87+light_tint*(0.083+0.38*beam+0.32*lift+flare+0.26*hollow);
		scatter+=through*(1.0-trans)*source;
		through*=trans;
	}
	return base*through+scatter;
}
void fragment(){
	// 24..26 use the wall lighting and projection in all three districts.
	float finish_id=mod(floor(UV2.x+0.5),32.0);
	float mat=finish_id>=23.5?1.0:finish_id;
	float seed=UV2.y;
	float t=hours;
	float town_phase=(2.90+0.05*min(night,2.0))*(1.0-abs(district_id-1.0));
	if(visible_part<0.08) discard;
	float layer=floor((UV2.x+0.25)/32.0);
	float red=smoothstep(1.7,4.4,town_phase);
	float fog_amount=smoothstep(0.0,1.52,town_phase);
	float distant=smoothstep(11.8,26.3,-p.z);
	float drift=t*(0.066+0.021*town_phase);
	float fog=cloud(p.xy*vec2(0.58,1.9)+vec2(-drift*1.6,0.018*t));
	float low=1.0-smoothstep(-1.97,1.76+fog_amount*1.82,p.y-0.179*(p.z+22.0)-fog*0.72);
	vec3 haze=mix(vec3(0.118,0.232,0.382),vec3(0.52,0.128,0.064),red);
	float dawn=clamp(1.0-district_id,0.0,1.0);
	float eclipse=clamp(district_id-1.0,0.0,1.0);
	float siege=1.0-dawn-eclipse;
	haze=mix(haze,vec3(0.203,0.185,0.195),dawn);
	haze=mix(haze,vec3(0.088,0.177,0.209),eclipse);
	// A soft moving bank passes over the silhouette as the skyline changes.
	float passage=fract(district_id);
	float gate=0.35+0.3*fog;
	float bank=1.0-smoothstep(0.015,0.30,abs(passage-gate));
	float district=floor(district_id)+step(gate,passage);
	if(layer>0.5 && abs(layer-1.0-district)>0.4) discard;
	float cinder=smoothstep(1.72,3.36,town_phase);
	float ground=1.0-smoothstep(-1.3,3.90,p.y);
	float mist=cloud(vec2(p.x*0.43-t*0.071,p.y*2.91-p.z*0.19))*0.71+0.26;
	float glow=0.9+0.10*sin(t*4.5+p.x*3.7)+0.062*cos(t*7.0+p.y*4.4);
	vec3 col=vec3(0.0);
	if(mat>20.5){
		// Distant walls, returns and roofs. Light sits in fixed window cells,
		// while haze travels more slowly across the upper terrace.
		float far_bank=smoothstep(22.4,30.25,-p.z);
		float hill_fog=cloud(vec2(p.x*0.72-t*(0.14-0.085*far_bank),p.y*2.72+p.z*0.64));
		float hollow=1.0-smoothstep(0.29,2.39,p.y+0.56*hill_fog);
		vec3 rim_sky=dawn*vec3(0.59,0.282,0.186)+siege*vec3(0.52,0.092,0.068)+eclipse*vec3(0.067,0.46,0.51);
		vec3 rock=dawn*vec3(0.061,0.042,0.11)+siege*vec3(0.074,0.027,0.064)+eclipse*vec3(0.017,0.054,0.10);
		float grade=0.48+0.78*fract(seed*0.618);
		col=rock*grade*(mat>22.5?0.72:(mat>21.5?0.55:1.0));
		if(mat<21.5){
			vec2 plot=UV;
			vec2 cell=floor(plot);
			float home=hash(cell+seed*0.71);
			vec2 pane=abs(fract(plot)-0.5);
			// Deep openings and narrow stone dividers read even in silhouette.
			float detail=1.0-smoothstep(0.12,0.46,fwidth(plot.x));
			float sill=fract(plot.y);
			float head=abs(fract(plot.x)-0.5);
			float arch=0.26*head+0.21+0.063*home;
			float plaster=noise_at(vec2(p.x*12.7+seed,p.y*6.4));
			float wash=smoothstep(0.23,0.73,plaster+0.29*noise_at(vec2(p.x*37.0,p.y*3.1)));
			float district_dye=hash(vec2(seed,18.34));
			vec3 lime=mix(vec3(0.116,0.084,0.067),vec3(0.252,0.209,0.159),district_dye);
			float sill_beam=smoothstep(0.406,0.498,max(pane.x,pane.y));
			float brace=1.0-smoothstep(0.03,0.095,abs(pane.x-0.91*pane.y));
			float timber=step(0.52,fract(seed*0.312));
			col+=lime*(0.22+0.67*wash)*(0.31+0.61*grade);
			col*=1.0-detail*(0.43*sill_beam+0.21*brace*timber);
			float lamp=(1.0-smoothstep(0.128,0.235,pane.x))*smoothstep(arch,arch+0.12,sill)
				*(1.0-smoothstep(0.51,0.59,sill));
			float mullion=smoothstep(0.01,0.067,pane.x);
			lamp*=1.0-0.63*detail*(1.0-mullion);
			col*=1.0-0.66*lamp-0.26*exp(-12.0*sill);
			col+=rim_sky*0.067*detail*(1.0-smoothstep(0.01,0.079,abs(sill-0.68)))*(1.0-1.73*head);
			float lit=step(0.67+0.11*siege+0.19*eclipse,home)*(silent?0.0:1.0);
			float hearth=hash(cell+seed*0.43);
			lit*=0.24+0.49*hearth;
			col*=0.72+0.26*noise_at(vec2(p.x*8.3,p.y*1.9))+0.13*home;
			vec3 glass=dawn*vec3(1.0,0.61,0.24)+siege*vec3(1.0,0.26,0.047)+eclipse*vec3(0.46,0.64,0.61);
			col+=glass*lamp*lit*(0.82+0.16*sin(t*1.91+home*193.0));
			col+=rim_sky*0.165*(1.0-smoothstep(0.0,0.19,UV.x));
		}else{
			float slope=abs(dot(n,vec3(0.76,0.52,-0.38)));
			float lap=p.y*13.7+0.81*fract(seed*0.452);
			float resolve=1.0-smoothstep(0.36,0.98,fwidth(lap));
			float slates=noise_at(vec2(p.x*8.0+p.z*3.4,p.y*19.0));
			float rain=noise_at(vec2(p.x*5.0+seed,p.y*2.61));
			vec3 sheen=mix(vec3(0.106,0.143,0.19),rim_sky,0.42);
			col+=sheen*(0.086+0.41*slates)*(0.29+rain)*slope;
			col+=sheen*resolve*(0.017+0.119*slates)*smoothstep(0.68,0.96,fract(lap+0.14*slates));
		}
		float aerial=0.028+0.206*far_bank+0.073*hill_fog+0.096*hollow;
		col=mix(col,mix(rim_sky,haze,0.31+0.48*hollow),aerial);
		// A low drifting veil unifies adjacent houses without flattening
		// the upper silhouettes. Catch light in the gaps between terraces.
		float passage_y=p.y+0.19*(-p.z-24.0);
		float smoke=cloud(vec2(p.x*0.74-0.083*t,p.z*0.41+passage_y*2.3+hill_fog));
		float drift_band=exp(-abs(passage_y-1.3*smoke)*2.25);
		col=mix(col,rim_sky*0.42+0.42*haze,drift_band*0.36*(0.34+smoke));
		col+=rim_sky*0.16*siege*hill_fog*glow;
		// Reflected light in the gap between the gate and the upper town.
		if(p.x<0.0){
			vec2 portal=vec2(p.x*38.85/(7.85-p.z)+17.48,3.99+(p.y-3.99)*38.85/(7.85-p.z)-1.27);
			float gleam=exp(-0.36*portal.x*portal.x-0.78*portal.y*portal.y);
			col+=gleam*(0.29+0.13*hill_fog)*mix(rim_sky,vec3(0.64,0.48,0.39),0.22*dawn);
		}
	}else if(mat>19.5){
		// Light rising from the stairwell dies beneath the wooden yoke.
		float bay=exp(-4.1*abs(UV.x-0.38)-2.03*(1.0-UV.y));
		bay+=0.096*noise_at(UV*vec2(5.0,11.0));
		bay*=0.83+0.07*glow+0.12*siege;
		col=mix(vec3(0.99,0.52,0.155),vec3(1.0,0.175,0.032),siege);
		col=mix(col,vec3(0.14,0.86,0.83),eclipse)*bay*(silent?0.12:1.0)+0.38*haze;
	}else if(mat>18.5){
		float bronze=0.14+0.44*max(0.0,dot(n,vec3(-0.71,0.37,0.57)));
		col=vec3(0.32,0.176,0.067)*bronze+0.09*haze;
		float patina=cloud(weave_pos.xy*vec2(19.0,32.0));
		float catch_light=pow(abs(dot(n,normalize(vec3(-0.81,0.18,0.56)))),9.0);
		col*=0.57+0.73*patina;
		col+=vec3(0.22,0.149,0.063)*smoothstep(0.57,0.94,abs(n.y));
		col+=mix(vec3(0.31,0.176,0.078),vec3(0.069,0.22,0.21),eclipse)*catch_light*(0.52+patina);
	}else if(mat>17.5){
		// Tapered ragged shroud, shaded hood and a light behind its opening.
		vec2 q=vec2(UV.x-0.5,UV.y);
		float wake=sin(t*2.6+seed*1.7-q.y*7.0);
		float stoop=0.051*sin(seed*4.7)+0.034;
		q.x+=stoop*(1.0-smoothstep(0.07,0.49,q.y));
		q.x-=q.y*q.y*(0.15+0.052*wake);
		float side=q.x+0.058*(1.0-q.y);
		float hood_width=0.012+0.072*smoothstep(0.025,0.189,q.y);
		float shroud=0.058+0.110*smoothstep(0.197,0.303,q.y)-0.041*smoothstep(0.32,0.46,q.y)+0.082*smoothstep(0.44,0.91,q.y);
		float edge=abs(side)-(0.92+0.13*cos(seed*2.7))*mix(hood_width,shroud,smoothstep(0.181,0.221,q.y));
		float tatters=0.91+0.028*sin(63.0*q.x+2.1*t)+0.034*wake-0.13*abs(side);
		float staff_x=q.x+0.224-0.071*q.y;
		float crook=abs(length(vec2(staff_x,q.y-0.118))-0.041);
		bool staff=mod(seed,2.0)<0.5&&((abs(staff_x)<0.009&&q.y>0.155&&q.y<0.89)||crook<0.009);
		float sleeve=length(vec2(max(0.0,abs(q.x+0.142)-0.061),q.y-0.424-0.37*(q.x+0.15)));
		if((edge>0.0||q.y>tatters||q.y<0.028)&&!staff&&!(mod(seed,2.0)<0.5&&sleeve<0.043)) discard;
		float fold=0.5+0.5*cos(side*65.0+1.1*wake+q.y*3.5);
		float hem=smoothstep(0.63,0.92,q.y);
		float trim=exp(-abs(edge+0.009)*89.0);
		float mantle=exp(-abs(q.y-0.372+0.25*abs(side))*82.0);
		col=vec3(0.025,0.062,0.116)+vec3(0.14,0.59,0.54)*(fold*0.21+hem*0.38+trim*0.42+0.51*mantle);
		float recess=length(vec2((side+0.039)*1.14,(q.y-0.165)*0.84));
		if(staff) col=vec3(0.29,0.72,0.64);
		if(recess<0.047) col=vec3(0.018,0.016,0.043);
		col+=vec3(0.95,0.82,0.34)*exp(-119.0*length(vec2(side+0.019,q.y-0.303)));
	}else if(mat>16.5){
		col=vec3(0.029,0.052,0.094)+vec3(0.084,0.21,0.213)*abs(n.y)*glow;
	}else if(mat>15.5){
		float wick=exp(-12.0*(UV.y-0.56)*(UV.y-0.56));
		float frame_edge=smoothstep(0.01,0.16,min(UV.x,1.0-UV.x));
		float flicker=0.89+0.11*sin(seed*1.37+t*5.1)+0.07*cos(seed+t*7.4);
		col=mix(vec3(0.42,0.115,0.027),vec3(1.09,0.74,0.32),wick)*flicker*(0.56+0.44*frame_edge);
	}else if(mat<0.5){
		// Shared view through both windows. A fixed moon behind two moving
		// decks keeps the direction of the terminator independent of wind.
		vec2 lunar=p.xy-vec2(-17.24,2.93);
		float d=length(lunar);
		float px=clamp(max(fwidth(p.x),fwidth(p.y)),0.003,0.18);
		float horizon=1.0-smoothstep(1.09,4.68,p.y);
		vec3 zenith=dawn*vec3(0.055,0.095,0.173)+siege*vec3(0.062,0.051,0.102)+eclipse*vec3(0.032,0.047,0.095);
		vec3 sunset=dawn*vec3(0.622,0.379,0.241)+siege*vec3(0.78,0.206,0.063)+eclipse*vec3(0.057,0.283,0.312);
		vec3 sky=mix(zenith,sunset,horizon);
		vec3 light_dye=dawn*vec3(1.0,0.897,0.701)+siege*vec3(1.0,0.484,0.188)+eclipse*vec3(0.53,0.86,0.92);
		float radius=0.354+0.083*siege+0.139*eclipse;
		float edge=d-radius;
		float disc=1.0-smoothstep(-0.59*px,0.59*px,edge);
		float halo=exp(-max(0.0,edge)*1.53);
		float diffuse=exp(-d*d*0.31);
		sky+=light_dye*(0.091*diffuse+0.11*halo);
		vec2 unit_xy=lunar/radius;
		vec3 sphere=vec3(unit_xy,sqrt(max(0.0,1.0-dot(unit_xy,unit_xy))));
		vec3 solar=normalize(mix(vec3(-0.73,-0.49,-0.57),vec3(-0.25,0.38,0.92),siege));
		float incidence=dot(sphere,solar);
		float day=mix(smoothstep(-0.056-px,0.083+px,incidence),1.0,siege);
		float maria=billows(unit_xy*3.26+vec2(5.1,3.4),px*3.26/radius);
		float basin=smoothstep(0.43,0.66,maria);
		float grain=noise_at(unit_xy*17.6)*(1.0-smoothstep(0.014,0.041,px));
		float albedo=0.99-0.19*basin+0.067*grain;
		vec3 earthshine=sky*(0.93-0.18*siege)+vec3(0.009,0.012,0.015);
		vec3 moon=light_dye*albedo*(0.94+0.44*sqrt(max(0.0,incidence)));
		moon=mix(earthshine,moon,day);
		moon=mix(moon,vec3(0.013,0.017,0.033),eclipse);
		col=mix(sky,moon,disc);
		// Preserve a clean occulting limb. Irregular radial streamers are
		// tied to the disc, while thin foreground cloud veils the rim.
		vec2 ray=lunar/max(d,0.01);
		float streamer=noise_at(ray*4.32+vec2(8.71,1.35));
		float corona=exp(-max(0.0,edge)*(3.1+4.6*streamer));
		float rim=exp(-abs(edge)/max(0.026,px*0.49));
		col+=light_dye*eclipse*(0.74*rim+(1.0-disc)*corona*(0.31+0.4*streamer));

		// Sheared high clouds catch dusk on the underside. A second
		// sample toward the light separates ridges from shaded interiors.
		vec2 upper=p.xy*vec2(0.63,1.41)-vec2(0.073*t,0.009*t);
		float curl=cloud(upper*0.62+vec2(0.023*t,4.7));
		upper+=vec2(0.51,0.84)*(curl-0.5);
		float high=billows(upper,px*1.4);
		vec2 toward=-lunar/max(0.1,d);
		float neighbour=billows(upper+vec2(0.0,-0.17)+toward*0.102,px*1.4);
		float deck=smoothstep(0.34,0.71,high+0.067*overcast);
		float gilded=clamp(0.14+3.7*(high-neighbour),0.0,1.0);
		vec3 shade=zenith*0.71+vec3(0.052,0.049,0.059);
		vec3 cloud_light=shade+sunset*(0.09+0.44*gilded)*horizon;
		cloud_light+=light_dye*(0.057+0.34*gilded)*diffuse;
		col=mix(col,cloud_light,deck*(0.68+0.13*overcast)*(1.0-0.39*disc));
		vec2 front=p.xy*vec2(0.95,2.68)-vec2(t*(0.226+0.044*siege),0.017*t);
		front.y+=0.42*noise_at(front*0.57)+0.16*p.x;
		float veil=billows(front,px*2.68);
		float density=smoothstep(0.48,0.75,veil+0.082*overcast);
		float silver=4.0*density*(1.0-density);
		vec3 lower=shade*0.78+sunset*horizon*(0.095+0.16*silver);
		lower+=light_dye*halo*(0.14+0.27*silver);
		col=mix(col,lower,density*(0.68+0.18*overcast)*(1.0-0.28*disc));
		col+=light_dye*(0.105*halo*silver+0.058*diffuse*deck);
		// A distant broken ridgeline beyond the roofs, lost in evening haze.
		float ridge=1.27+1.04*noise_at(vec2(p.x*0.43,12.8))+0.22*noise_at(vec2(1.7*p.x,9.3));
		float hills=1.0-smoothstep(-0.055-px,0.073+px,p.y-ridge);
		col=mix(col,0.21*sunset+0.63*shade,hills*0.54);
	}else if(mat<4.5){
		float light_side=abs(dot(normalize(n),vec3(-0.87,0.13,0.47)));
		float stone=0.72+0.21*noise_at(p.xy*6.0)+0.14*hash(floor(p.xy*14.0));
		float rim=pow(max(0.0,1.0-abs(dot(normalize(n),normalize(vec3(0,3.99,7.85)-p)))),2.4);
		col=vec3(0.029,0.063,0.111)*(0.48+0.79*light_side)*stone*seed;
		col+=mix(vec3(0.056,0.093,0.136),vec3(0.24,0.052,0.013),red)*rim*light_side;
		float lamp=route(t,false);
		if(district_id>1.5) lamp=2.0;
		float direction=south?1.0:-1.0;
		float watch_x=10.69+direction*((lamp-0.50)*5.46+lamp_offset(lamp,false));
		if(mat<3.5&&lamp<=1.0&&town_phase<3.5&&p.x>0.0&&p.z< -17.13){
			float scale_depth=(7.85-p.z)/24.68;
			float walk_beat=beat_at(lamp,false);
			float height=-0.615+0.16*(watch_x-9.0)+1.08*(0.73+body_rise(walk_beat,false)+wrist_delta(walk_beat,false).y);
			vec2 hot=vec2(p.x-watch_x*scale_depth,p.y-(3.99+(height-3.99)*scale_depth));
			col+=vec3(0.431,0.152,0.015)*glow*exp(-dot(hot,hot)*6.56);
		}
		if(mat>3.5&&lamp<=1.0&&town_phase<3.5){
			vec2 torch_delta=vec2((p.x-watch_x)*2.93,(p.y+0.67-0.16*(p.x-9.0))*4.21);
			col+=vec3(0.47,0.159,0.019)*glow*exp(-dot(torch_delta,torch_delta));
		}
		float flight=route(t,true);
		if(town_phase>2.5 && mat>3.5 && flight<1.0){
			float lane_x=10.69-(flight-0.5)*5.46-lamp_offset(flight,true);
			vec2 pool_uv=vec2(p.x-lane_x,p.y+0.67-0.16*(p.x-9.0))*vec2(3.7,4.6);
			col+=vec3(0.69,0.215,0.027)*glow*exp(-dot(pool_uv,pool_uv));
		}
		if(mat>3.5){
			float deck=p.y+0.67-0.16*(p.x-9.0);
			float u=fract(3.44*p.x+0.5*floor(deck*6.2));
			float joint=1.0-smoothstep(0.008,0.064,min(u,1.0-u));
			col*=1.0-0.34*joint;
			float lip=1.0-smoothstep(0.009,0.037,abs(deck-0.023));
			col+=mix(vec3(0.095,0.162,0.221),vec3(0.32,0.096,0.035),red)*lip*(1.0-0.68*joint);
			// Project the passing weight onto the sloped coping, independently
			// of the pool cast further ahead by each moving light.
			float guard_gap=p.x-(10.69+direction*(lamp-0.5)*5.46);
			float runner_gap=p.x-(10.69-(flight-0.5)*5.46);
			float shade=0.0;
			if(lamp<=1.0&&town_phase<3.5) shade=exp(-28.0*guard_gap*guard_gap);
			if(flight<=1.0&&town_phase>2.5) shade=max(shade,exp(-38.0*runner_gap*runner_gap));
			col*=1.0-0.82*shade*exp(-95.0*deck*deck);
		}
		col+=vec3(0.083,0.034,0.021)*red*light_side;
		float side_light=max(0.0,dot(normalize(n),normalize(vec3(-0.93,0.22,0.27))));
		float cloud_edge=0.7+0.3*fog;
		vec3 outline=mix(vec3(0.115,0.19,0.283),vec3(0.41,0.122,0.033),red);
		col+=outline*(0.32*side_light+0.49*rim)*cloud_edge;
		if(mat>1.5&&mat<2.5){
			// One staggered course pattern on the dominant roof plane.
			// Separate the large wet patches from the subpixel slate joints.
			vec2 roof=vec2(abs(n.x)>abs(n.z)?weave_pos.z:weave_pos.x,weave_pos.y);
			vec2 tiles=roof*vec2(13.6,14.2);
			float footprint=max(fwidth(tiles.x),fwidth(tiles.y));
			float resolve=1.0-smoothstep(0.39,1.01,footprint);
			float runoff=noise_at(roof*vec2(6.7,2.1));
			float wet=smoothstep(0.33,0.78,runoff+0.12*noise_at(roof*15.3));
			tiles.x+=0.5*mod(floor(tiles.y),2.0);
			float chip=hash(floor(tiles));
			vec2 bed=fract(tiles);
			float joint=1.0-smoothstep(0.014,0.113,min(bed.x,1.0-bed.x));
			float split=bed.y+0.12*(chip-0.5)+0.058*(bed.x-0.5);
			float lip=smoothstep(0.74,0.93,split)*(1.0-joint);
			float seam=1.0-smoothstep(0.043,0.23,split);
			vec3 reflected=mix(vec3(0.139,0.175,0.226),vec3(0.251,0.123,0.067),siege);
			col*=0.78+0.13*runoff+resolve*(0.43*(chip-0.5)-0.23*joint-0.32*seam);
			col+=reflected*(0.27+0.69*light_side)*(0.27*wet+0.055+resolve*lip*(0.17+0.39*chip));
		}
		// Cold rim on the crenels. Only the two near towers receive
		// reflected light from the gallery and the east rose.
		if(mat<1.5){
			float west=1.0-smoothstep(0.69,0.83,length(p.xz-vec2(-10.93+0.103*p.y,-15.68)));
			float east=1.0-smoothstep(0.73,0.99,length(p.xz-vec2(13.58-0.103*p.y,-21.41)));
			float crown=smoothstep(1.17,1.94,p.y);
			float moonward=clamp(0.23+0.65*abs(n.y)+0.61*max(0.0,n.x),0.0,1.0);
			col+=outline*moonward*(0.24+0.58*crown)*(west+0.60*east)*cloud_edge;
			float warm=exp(-5.4*(p.y-0.91)*(p.y-0.91))*west*(silent?0.0:1.0);
			warm+=east*exp(-4.3*(p.y-0.53)*(p.y-0.53))*0.63;
			col+=vec3(0.176,0.070,0.015)*warm*(0.43+0.57*light_side)*glow;
		}
		float pale=smoothstep(21.8,27.3,-p.z);
		float ward=1.0-smoothstep(18.9,21.8,-p.z);
		float breakwater=ward*(1.0-smoothstep(0.0,1.4,p.y));
		col=mix(col,haze,distant*(0.21+0.21*mist+0.49*pale)*(1.0-0.34*breakwater));
		if(finish_id>24.5){
			// Local UVs run lengthwise on the braces. Swap axes for rails.
			vec2 wood=finish_id>25.5?UV.yx:UV;
			float grain_width=fwidth(wood.x);
			float visible=1.0-smoothstep(0.062,0.48,grain_width);
			float knot=noise_at(wood*vec2(3.2,4.1)+seed*12.8);
			float grain=noise_at(vec2(wood.x*12.0+1.7*knot,wood.y*2.3));
			float bevel=smoothstep(0.33,0.49,abs(wood.x-0.5));
			vec3 oak=mix(vec3(0.049,0.029,0.023),vec3(0.167,0.101,0.058),knot);
			col=col*0.38+oak*(0.48+0.32*seed+visible*(0.52*grain-0.31));
			col+=vec3(0.078,0.057,0.034)*visible*bevel*(0.44+light_side);
		}else if(finish_id>23.5){
			// Rain exposes the rough brown coat through chalky limewash.
			vec2 wall=vec2(abs(n.x)>0.7?weave_pos.z:weave_pos.x,weave_pos.y);
			float patchy=cloud(wall*vec2(3.8,2.9)+seed*15.0);
			float streak=noise_at(wall*vec2(28.0,2.1));
			float lime=smoothstep(0.32,0.59,patchy+0.28*(streak-0.5));
			vec3 render=mix(vec3(0.089,0.058,0.036),vec3(0.251,0.202,0.145),lime);
			float eave=1.0-0.48*exp(-14.0*UV.y);
			col=col*0.81+render*(0.45+0.39*light_side)*eave;
		}else if(mat<1.5){
			// Project from the unsheared masonry so rain stains remain vertical.
			vec2 wall=vec2(abs(n.x)>0.71?weave_pos.z:weave_pos.x,weave_pos.y);
			vec2 masonry=wall*vec2(5.74,10.9);
			float course=floor(masonry.y);
			masonry.x*=0.81+0.34*hash(vec2(course,0.8));
			masonry.x+=0.37*hash(vec2(course,3.0));
			masonry.x+=0.5*mod(floor(masonry.y),2.0);
			vec2 bed=fract(masonry);
			float variation=hash(floor(masonry));
			float damp=noise_at(wall*vec2(7.3,1.84));
			float grit=noise_at(masonry*3.91);
			bed=fract(masonry+0.131*(grit-0.5));
			col*=0.57+0.46*damp+0.19*grit;
			col+=vec3(0.042,0.032,0.018)*smoothstep(0.45,0.84,damp)*light_side;
			float mortar=min(min(bed.x,1.0-bed.x)*1.9,min(bed.y,1.0-bed.y));
			float detail=1.0-smoothstep(0.38,1.08,max(fwidth(wall.x)*5.74,fwidth(wall.y)*10.9));
			float joint_shadow=1.0-smoothstep(0.03,0.136,mortar);
			float chalk=smoothstep(0.34,0.74,noise_at(wall*3.26)+0.29*(variation-0.5));
			float ledge=smoothstep(0.71,0.934,bed.y)*(1.0-joint_shadow);
			col*=1.0+detail*(0.38*(variation-0.5)-0.33*joint_shadow);
			col+=vec3(0.129,0.113,0.089)*(0.23+0.77*chalk)*(0.39+light_side)*(0.68+0.32*grit);
			col+=vec3(0.078,0.085,0.094)*detail*ledge*(0.16+variation)*(0.68+0.32*grit);
			col+=vec3(0.048,0.037,0.021)*detail*light_side*smoothstep(0.59,0.85,grit);
			// Reflected fire rolls up the lower courses. Keep the sky clear.
			float bounce=exp(-abs(p.y-0.26)*1.8)*siege*(0.42+0.58*cloud(p.xy*1.2-vec2(0.0,t*0.42)));
			col+=vec3(0.24,0.048,0.006)*bounce*(0.4+light_side);
			// Rain tracks cross mortar courses, darkening sheltered stone.
			float runoff=noise_at(wall*vec2(19.3,2.61));
			float soot=smoothstep(0.38,0.73,runoff+0.28*(damp-0.5));
			col*=1.0-0.25*soot*(0.66+0.34*detail);
			col+=vec3(0.056,0.065,0.076)*max(n.y,0.0)*(0.24+grit);
		}
		if(mat>2.5&&mat<3.5){
			float phase=t*(0.043+0.024*seed)+seed*119.4;
			float room_pulse=0.92+0.059*sin(t*(2.7+seed)+seed*83.0)+0.019*sin(9.3*t+seed*11.0);
			float burn=smoothstep(0.06,0.12,fract(phase))*(1.0-smoothstep(0.68,0.74,fract(phase)));
			if(seed>0.86) burn=1.0;
			if(silent && p.x<0.0 && p.z > -16.0) burn=0.0;
			vec2 pane=abs(UV-0.5)*2.0;
			float arch=1.0-smoothstep(0.68,1.05,length(vec2(pane.x,max(0.0,0.63-UV.y*2.0))));
			float slit=(1.0-smoothstep(0.63,1.0,pane.y))*arch;
			slit*=0.72+0.28*smoothstep(0.04,0.19,pane.x);
			slit*=0.69+0.31*smoothstep(0.03,0.24,abs(UV.y-0.42)*3.0);
			// One figure passes behind selected shutters. Anchor the body
			// in window UVs so the silhouette follows the camera parallax.
			float crossing=fract((0.052+0.017*seed)*t+seed*27.11);
			float hand=step(0.5,fract(seed*51.9));
			float pass=smoothstep(0.18,0.49,crossing);
			float pause=smoothstep(0.32,0.38,crossing)*(1.0-smoothstep(0.41,0.49,crossing));
			float traveller=mix(-0.51,1.51,pass);
			traveller=mix(traveller,0.58,0.51*pause);
			float offset_x=mix(UV.x,1.0-UV.x,hand)-traveller;
			float shoulder_y=UV.y+0.031*sin(37.0*traveller);
			float figure=passer(offset_x,shoulder_y,18.5*traveller);
			// A separate shutter crosses a few of the inhabited rooms.
			float shutter=fract(t*0.037+seed*12.61);
			float open_amount=smoothstep(0.21,0.29,shutter)*(1.0-smoothstep(0.49,0.54,shutter));
			float shade=step(0.77,fract(seed*7.51))*open_amount*smoothstep(0.00,0.19,UV.x-1.0+open_amount*0.87);
			float lead_x=smoothstep(0.014,0.088,abs(UV.x-0.5));
			float lead_y=smoothstep(0.012,0.07,abs(UV.y-0.39));
			float tracery=0.44+0.56*lead_x*lead_y;
			burn*=mix(1.0,tracery,1.0-smoothstep(0.09,0.33,fwidth(UV.x)));
			burn*=room_pulse*(1.0-0.90*figure*step(0.41,seed))*(1.0-0.91*shade);
			burn*=1.0-0.49*red*(1.0-step(0.79,seed));
			// Dark reveals, a reflected sill and different hearth temperatures.
			float recess=1.0-smoothstep(0.62,1.0,max(pane.x,pane.y));
			col*=0.32+0.54*(1.0-recess);
			float firebox=0.51+0.49*UV.y;
			vec3 window_dye=mix(vec3(0.86,0.309,0.072),vec3(1.22,0.81,0.45),fract(seed*17.23));
			col+=window_dye*burn*room_pulse*seed*slit*firebox;
			col+=window_dye*burn*0.15*smoothstep(0.79,0.97,UV.y);
			col+=vec3(0.16,0.071,0.023)*burn*glow*exp(-dot(pane,pane)*1.8);
			col+=vec3(0.086,0.034,0.005)*burn*exp(-dot(pane,pane));
		}
		// Soft bands between the rear ridge, the market and the bridge.
		float ridge_depth=smoothstep(18.75,26.25,-p.z);
		float vapour=cloud(vec2(p.x*0.31-t*0.046,p.y*2.17+p.z*0.09));
		float valley=1.0-smoothstep(-0.14,2.28,p.y-vapour*0.81);
		col=mix(col,haze*(0.97+0.36*vapour),ridge_depth*(0.17+0.36*valley));
		float density=low*(0.32+fog_amount*0.77)*(0.15+fog*0.69);
		density+=0.19*mist*ground;
		if(mat>2.5&&mat<3.5)density*=0.27;
		float wraith=cloud(vec2(p.x*0.97-drift*1.23,p.y*3.3+0.72*fog+p.z*0.14));
		float bank_height=p.y+0.42-0.67*vapour-0.34*fog;
		float ribbon=exp(-abs(bank_height)*1.72)*smoothstep(0.27,0.73,wraith);
		density+=0.47*ribbon*(0.63+0.37*overcast);
		density*=0.23+0.36*smoothstep(14.8,22.0,-p.z);
		// The smoke catches the first small fires, well before the whole sky turns red.
		float onset=step(1.5,town_phase)*(1.0-smoothstep(2.0,3.0,town_phase));
		vec2 ember=vec2((abs(p.x)-0.49*(7.85-p.z))*0.79,(p.y+0.86)*1.14);
		col+=onset*vec3(0.41,0.088,0.008)*exp(-dot(ember,ember))*glow;
		if(mat>3.5) density*=0.19;
		vec3 fog_light=haze*1.07+ribbon*(dawn*vec3(0.156,0.147,0.145)
			+siege*vec3(0.32,0.106,0.063)+eclipse*vec3(0.066,0.206,0.237));
		col=mix(col,fog_light,clamp(density,0.0,0.74));
		col+=vec3(0.11,0.052,0.019)*cinder*ground*mist;
		if(mat>3.5){
			float wear=noise_at(p.xy*vec2(29.0,18.0));
			float soot=noise_at(p.xy*vec2(6.8,1.5));
			col*=0.52+0.46*soot+0.34*wear;
			col+=vec3(0.031,0.029,0.023)*wear*max(n.y,0.0);
		}
	}else if(mat<6.5){
		bool messenger=seed>24.0;
		float item=messenger?seed-32.0:seed;
		vec3 normal=normalize(n);
		// Bronze glints on the fire side and cold top planes describe
		// the silhouette even when the breastplate is only three pixels.
		vec3 toward=carried-costume;
		float fire=glow*max(0.0,dot(normal,normalize(toward)))/(1.0+6.8*dot(toward,toward));
		float skyward=max(0.0,dot(normal,vec3(-0.47,0.84,0.27)));
		vec3 dye=messenger?vec3(0.049,0.136,0.128):vec3(0.21,0.032,0.044);
		float steel=0.0;
		if(mat>5.5){
			dye=vec3(0.071,0.044,0.046)*mix(0.72,1.64,step(1.5,item));
			if(rest_y>0.12&&rest_y<0.141) dye=vec3(0.29,0.149,0.063);
			if(!messenger&&((rest_y>0.054&&rest_y<0.119)||(rest_y>0.146&&rest_y<0.19))){
				dye=vec3(0.072,0.083,0.093);
				steel=0.57;
			}
			if(rest_y<0.011) dye*=0.47;
		}else if(abs(item-2.0)<0.1||abs(item-8.0)<0.1){
			dye=messenger?vec3(0.24,0.107,0.048):vec3(0.106,0.134,0.15);
			steel=messenger?0.0:1.0;
		}else if(abs(item-3.0)<0.1||abs(item-13.0)<0.1){
			dye=vec3(0.405,0.225,0.087);
			steel=0.73;
		}else if(abs(item-5.0)<0.1){
			dye=vec3(0.69,0.325,0.156);
		}else if(abs(item-6.0)<0.1){
			dye=vec3(0.016,0.012,0.023);
		}else if(abs(item-7.0)<0.1){
			dye=vec3(0.48,0.198,0.069);
		}else if(abs(item-11.0)<0.1){
			dye=vec3(0.275,0.046,0.028);
		}else if(abs(item-12.0)<0.1){
			dye=vec3(0.21,0.018,0.042);
		}else if(item>17.5){
			bool vambrace=abs(item-19.0)<0.1||abs(item-21.0)<0.1;
			if(vambrace){
				dye=messenger?vec3(0.106,0.048,0.024):vec3(0.112,0.129,0.147);
				steel=messenger?0.0:0.82;
			}
			if(item>21.5) dye=vec3(0.078,0.04,0.022);
		}else if(item>15.5){
			dye=(messenger?vec3(0.91,0.22,0.029):vec3(0.61,0.029,0.044))*mix(0.52,1.0,step(16.5,item));
		}else if(item>13.5){
			dye*=mix(0.49,0.97,step(14.5,item));
		}else if(item>3.5){
			dye=vec3(0.139,0.068,0.034);
		}
		// Broad worn facets and narrow broken highlights, locked to rest coordinates.
		vec2 cut=weave_pos.xy+weave_pos.z*vec2(0.67,-0.45);
		float wear=noise_at(cut*vec2(47.0,85.0));
		float fabric_fold=sin(weave_pos.y*96.0+weave_pos.x*21.0+2.2*sin(cut.x*35.0));
		float occlusion=1.0-0.43*exp(-abs(rest_y-0.481)*57.0)-0.25*exp(-abs(rest_y-0.337)*71.0);
		float cloth=1.0-steel;
		dye*=occlusion*(0.81+0.31*wear+cloth*0.13*fabric_fold);
		col=dye*(0.47+0.26*abs(normal.z)+0.48*skyward);
		col+=mix(vec3(0.041,0.069,0.102),vec3(0.121,0.044,0.024),red)*skyward*(0.37+steel);
		col+=vec3(0.65,0.278,0.089)*fire*(0.28+0.51*steel);
		float sheen=max(0.0,dot(normal,normalize(vec3(-0.42,0.61,0.69))));
		col+=steel*vec3(0.38,0.41,0.43)*pow(sheen,27.0)*(0.33+wear);
		col+=vec3(0.029,0.035,0.049)*mist;
	}else if(mat<7.5){
		if(seed>24.0){
			float wick=1.0-smoothstep(0.005,0.056,abs(rest_y-0.286));
			col=mix(vec3(0.69,0.213,0.031),vec3(1.0,0.84,0.42),wick*glow);
		}else{
			float h=clamp((rest_y-0.682)/0.184,0.0,1.0);
			float rim=1.0-abs(n.z);
			float convection=0.09*sin(32.0*h-13.0*t+seed);
			float heat=clamp(1.19-h-0.48*rim-0.13*(seed-1.0)+convection,0.0,1.0);
			col=mix(vec3(0.89,0.088,0.008),vec3(1.0,0.54,0.035),smoothstep(0.02,0.53,heat));
			col+=vec3(0.21,0.46,0.68)*smoothstep(0.58,0.91,heat);
		}
	}else if(mat<8.5){
		col=vec3(0.014,0.019,0.032);
	}else if(mat<9.5){
		if(town_phase<1.5 || (town_phase<2.5 && abs(seed-1.0)>0.1 && abs(seed-3.0)>0.1)) discard;
		float altitude=1.0-UV.y*1.42;
		if(seed>10.0) altitude=1.0-UV.y*1.31;
		float h=altitude/(0.365+0.19*(town_phase-2.0));
		float dist=abs((UV.x-0.5)*2.0+0.145*sin(7.1*h-t*2.64+seed));
		float smoke=cloud(vec2(p.x*4.91,h*3.2-1.07*t));
		float soft=cloud(vec2(p.x*2.51,h*1.84-0.53*t));
		float flame=smoke*0.84+soft*0.39-0.99*max(0.0,h)-0.73*dist;
		if(seed>10.0){
			flame+=0.158+0.092*sin(18.0*p.x+4.37*t+soft*6.0)-0.25*dist;
			if(altitude< -0.087+0.16*dist+0.07*soft) discard;
		}
		if(dist>0.94||flame<0.104) discard;
		vec3 smoke_light=mix(vec3(0.19,0.166,0.196),vec3(0.55,0.146,0.057),cinder);
		col=mix(smoke_light,vec3(0.981,0.251,0.039),smoothstep(0.09,0.45,flame));
		col+=vec3(0.15,0.55,0.17)*smoothstep(0.41,0.80,flame);
		col=mix(smoke_light*0.71,col,smoothstep(-0.176,0.055,altitude));
		if(seed>10.0){
			col=mix(vec3(0.33,0.084,0.067),vec3(1.0,0.23,0.032),smoothstep(0.12,0.49,flame));
			col+=vec3(0.1,0.56,0.22)*smoothstep(0.39,0.72,flame);
			col*=smoothstep(-0.105,0.085,altitude)*0.67+0.33;
		}
	}else if(mat<11.5){
		if(mat>10.5){
			float beam=1.0-smoothstep(0.18,0.73,abs(abs(p.x)-4.58-p.y*0.49));
			if(beam*visible_part<0.27) discard;
			col=vec3(0.25,0.32,0.43)*beam*visible_part;
		}else{
			col=mix(vec3(0.35,0.23,0.17),vec3(1.0,0.41,0.089),step(0.67,fract(seed*0.86)))*visible_part;
		}
	}else{
		if(mat>14.5){
			// A pointed opening with a narrow centre bar and deep sill.
			vec2 uv=abs(UV-0.5)*2.0;
			// Stonework.face maps the peak to v=0 and the sill to v=1.
			float span=clamp(UV.y*3.47,0.0,1.0);
			if(uv.x>span+0.08) discard;
			float lit_glass=1.0-smoothstep(0.67,1.03,uv.x+1.0-span);
			float lead=mix(0.58,1.0,smoothstep(0.02,0.23,uv.x));
			lead*=0.52+0.48*smoothstep(0.01,0.079,abs(UV.y-0.59));
			float hearth=1.02+0.13*sin(p.x*9.83+0.72*t+2.4*fog);
			// The west gallery is one corridor. A hand lamp precedes its owner
			// across neighbouring embrasures, including the pause by the middle bay.
			float bay=seed-4.0;
			float transit=mod(t+3.8,22.0);
			float lane=transit-0.83*smoothstep(4.1,5.52,transit);
			float walker=-3.84+0.91*lane;
			float gap=bay-walker;
			float crossing_x=gap*1.53+UV.x-0.5;
			float head_y=UV.y+0.027*sin(9.41*lane);
			float silhouette=passer(crossing_x*0.54,head_y,4.705*lane);
			float distance_lamp=length(vec2(crossing_x-0.49,(head_y-0.66)*2.56));
			float light_walk=exp(-2.75*distance_lamp*distance_lamp);
			float room=seed<1.0?seed:(1.0-0.12*abs(bay))*(0.54+0.46*smoothstep(0.0,1.01,abs(gap)));
			if(seed>1.0) room=room*(1.0-0.95*silhouette)+1.32*light_walk;
			float light=(silent?0.0:1.0)*room*lead*lit_glass*glow*hearth;
			col=mix(vec3(0.026,0.036,0.074),haze,0.11+0.29*low);
			col+=mix(vec3(1.04,0.408,0.086),vec3(1.24,0.726,0.285),UV.y)*light;
			if(!silent&&seed>1.0) col+=vec3(0.75,0.52,0.24)*lit_glass*exp(-26.0*distance_lamp*distance_lamp);
		}else if(mat>13.5){
			// Eight amber petals with lead separating the inner ruby glass.
			// Filter in pane space so spokes merge at the smaller resolution.
			vec2 rose=2.0*UV-1.0;
			float r=length(rose);
			float pane_width=clamp(fwidth(r),0.035,0.21);
			if(r>0.968) discard;
			float angle=atan(rose.y,rose.x+0.00001);
			float petals=0.5+0.5*cos(angle*8.0);
			float lobe=length(vec2((r-0.583)*2.91,sqrt(max(0.0,1.0-petals))*1.19));
			float glass=1.0-smoothstep(0.78-pane_width,0.92+pane_width,lobe);
			float ring=1.0-smoothstep(0.038,0.065+0.49*pane_width,abs(r-0.849));
			float heart=1.0-smoothstep(0.156,0.245+0.32*pane_width,r);
			vec3 amber=mix(vec3(0.76,0.214,0.047),vec3(1.0,0.718,0.31),smoothstep(0.33,0.72,r));
			col=vec3(0.037,0.043,0.076)+0.19*haze;
			// The belfry sits beyond the torch bearer, behind more haze.
			float uneven=0.61+0.21*cos(3.0*angle+0.78)+0.21*noise_at(rose*11.0);
			vec3 ruby=vec3(0.56,0.075,0.034);
			vec3 panes=mix(ruby,amber,0.63+0.31*cos(4.0*angle))*glass*uneven;
			panes+=vec3(0.39,0.146,0.037)*ring+vec3(0.92,0.521,0.138)*heart;
			col+=panes*(0.66+0.029*sin(t*2.0)-0.17*overcast)*(1.0-0.29*red);
			// Lead rings and a small trefoil of lights in each radial bay.
			float close_up=1.0-smoothstep(0.047,0.18,pane_width);
			float bay_angle=mod(angle+0.392699,0.785398)-0.392699;
			vec2 foil=vec2(r*cos(bay_angle),abs(r*sin(bay_angle)));
			float crown=length(foil-vec2(0.676,0.0))-0.117;
			float side_foil=length(foil-vec2(0.52,0.088))-0.079;
			float lead=min(abs(r-0.316),min(abs(crown),abs(side_foil)));
			float came=1.0-smoothstep(0.008,0.023+0.45*pane_width,lead);
			col*=1.0-close_up*came*0.85;
			col+=vec3(0.101,0.082,0.043)*close_up*smoothstep(0.83,0.94,r);
			col+=panes*glow*0.09;
			col=mix(col,haze,0.15+0.14*mist);
		}else if(mat>12.5){
			// Only one D416 mark by the hoist, clear of the two fly tips.
			vec2 stamp=(UV-vec2(0.32,0.50))/vec2(0.34,0.97)+0.5;
			vec2 margin=min(stamp,1.0-stamp);
			float panel_mask=smoothstep(0.0,0.10,min(margin.x,margin.y));
			vec3 ink=texture(standard_map,stamp).rgb;
			col=mix(vec3(0.29,0.018,0.036),ink*1.52,panel_mask);
			float border=min(UV.y,1.0-UV.y);
			float thread=1.0-smoothstep(0.012,0.039,abs(border-0.076));
			col=mix(col,vec3(0.66,0.341,0.1),0.71*thread);
			float pull=sin(13.9*UV.x+1.43*UV.y-2.37*t);
			float fold_shadow=0.69+0.17*pull+0.12*cos(6.4*UV.x-2.36*t);
			col*=fold_shadow*(0.78+0.36*noise_at(UV*vec2(27.0,20.0)));
			col=mix(col,haze,0.056+0.064*mist);
			float trim_width=clamp(fwidth(UV.y),0.016,0.16);
			float selvedge=1.0-smoothstep(0.012,0.046+trim_width,border);
			vec3 sunlit=dawn*vec3(1.0,0.65,0.29)+siege*vec3(1.0,0.39,0.116)+eclipse*vec3(0.23,0.76,0.83);
			col+=sunlit*selvedge*(0.11+0.24*(1.0-UV.y))*(0.86+0.14*cos(UV.x*6.4-t*2.36));
		}else col=vec3(0.93,0.49,0.123)*glow*(0.62+0.38*sin(3.14*UV.y));
	}
	if(mat>0.5&&mat<15.5){
		if(district<0.5){
			if(mat<4.5){
				col*=vec3(1.32,0.952,0.756);
				col+=vec3(0.215,0.094,0.034)*max(0.0,dot(n,vec3(0.73,0.5,0.31)))*smoothstep(-0.31,2.45,p.y);
			}
		}else if(district<1.5){
			if(mat<4.5) col*=vec3(0.84,0.69,0.94);
			if(mat>13.5) col*=vec3(1.18,0.51,0.31);
		}else{
			float fade=0.48+0.52*sin(p.x*1.87-2.28*t+p.y);
			float cold=col.r*(0.52+0.63*fade);
			vec3 eclipsed=col*vec3(0.41,0.56,0.88)+cold*vec3(0.073,0.87,0.72);
			// Preserve the heraldic dye on cloth, including its cold edge.
			col=(mat>12.5&&mat<13.5)?mix(col,eclipsed,0.27):eclipsed;
			if(mat<4.5) col+=vec3(0.018,0.106,0.088)*smoothstep(0.21,0.68,mist)*ground;
			if(mat>13.5) col*=1.2;
		}
	}
	// Keep the sky and lunar disc clean, and leave lamps and glass emissive.
	if(p.z< -17.45 && ((mat>0.5&&mat<2.5)||mat>20.5)){
		col=ward_light(col,p,t,dawn,siege,eclipse,overcast);
	}
	vec3 veil_color=mix(vec3(0.29,0.17,0.21),vec3(0.09,0.21,0.27),step(1.0,district_id));
	// Keep local firelight against cooler shadows, without washing the
	// whole district in the same colour. Leave the patrol and cloth alone.
	if(mat<4.5||mat>13.5){
		float luma=dot(col,vec3(0.299,0.587,0.114));
		col=mix(vec3(luma),col,0.77);
		col=max(vec3(0.0),col-vec3(0.015,0.012,0.009));
	}
	ALBEDO=mix(col,veil_color,bank*(0.87+0.12*mist));
}
"""
