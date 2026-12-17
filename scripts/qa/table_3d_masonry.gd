extends "res://scripts/qa/table_3d_stonework.gd"
## Carved surrounds in the room's existing opaque batch. The courses use
## local axes so the same tools work on the west and east returns.
enum { ASHLAR, TILE, CUT, OAK, BRASS, VOLUME, LEAF, TAPER, FLAME, LIGHT, SILK, GLASS, INK }

func _paving() -> void:
	# Recess the bedding below the bevels. Lay the visible aisles in offset
	# courses. Inset corners vary independently, but neighbouring joints agree.
	block(Vector3(0,-0.165,-0.4),Vector3(20,0.26,15),TILE,0.18)
	var rng := RandomNumberGenerator.new()
	rng.seed = 49177
	for row: int in range(11):
		var z := -6.18+row*0.937
		var stagger := (row%2)*0.69+rng.randf_range(-0.11,0.11)
		for index: int in range(-6,6):
			var x := index*1.38+stagger
			if absf(x)<2.25 and z> -3.4: continue
			var origin := Vector3(x,0,z)
			var top := rng.randf_range(-0.0045,0.0)
			var value := rng.randf_range(0.83,1.09)
			var rim := PackedVector3Array()
			for corner: int in range(4):
				var a := Vector3.RIGHT.rotated(Vector3.UP,corner*PI/2.0)
				var b := a.rotated(Vector3.UP,PI/2.0)
				var tip := (a+b)*Vector3(0.685,0,0.464)
				var split := rng.randf_range(0.018,0.085)
				rim.append(tip-b*split)
				rim.append(tip-a*split*rng.randf_range(0.62,1.47))
				rim.append(tip.lerp((b-a)*Vector3(0.685,0,0.464),rng.randf_range(0.28,0.72))-b*rng.randf_range(0.0,0.009))
			var inner := PackedVector3Array()
			for p: Vector3 in rim:
				inner.append(origin+p*Vector3(0.972,0,0.959)+Vector3.UP*top)
			for k: int in range(rim.size()):
				var a := origin+rim[k-1]-Vector3.UP*0.032
				var b := origin+rim[k]-Vector3.UP*0.032
				face(inner[k-1],inner[k],origin+Vector3.UP*top,origin+Vector3.UP*top,TILE,value)
				face(a,b,inner[k],inner[k-1],TILE,value*0.81)
				face(a-Vector3.UP*0.009,b-Vector3.UP*0.009,b,a,TILE,0.22)

# Three ridges across a rolled stone leaf. The two pointed shoulders turn
# towards the tip. A pinched base fits the narrow neck of a capital.
func _acanthus(base: Vector3, up: Vector3, front: Vector3, width: float, kind: int, value: float) -> void:
	var across := up.cross(front).normalized()*width
	var path := PackedVector3Array()
	var profile := [Vector3(0,0.14,0),Vector3(0.26,0.63,0.22),Vector3(0.52,1,0.65),
		Vector3(0.69,0.56,0.83),Vector3(0.82,0.81,1),Vector3(1,0.03,0.72)]
	for i: int in range(profile.size()):
		var k: Vector3 = profile[i]
		var root := base+up*k.x+front*k.z
		var row := PackedVector3Array()
		for j: int in range(-2,3):
			var v := j*0.5
			var notch := 0.11 if i==2 or i==4 else -0.054
			var lift := 0.35 if j==0 else (-0.14 if absi(j)==1 else -0.02)
			row.append(root+(across*v+up*absf(v)*notch+front*lift)*k.y)
			if i>0 and j> -2:
				face(path[j+1],path[j+2],row[j+2],row[j+1],kind,value*[0.86,1.38,0.70,1.12][j+1])
		path=row

func _basket(at: Vector3,r: float) -> void:
	for k: int in range(-3,4):
		var radial := Vector3.BACK.rotated(Vector3.UP,k*0.47)
		_acanthus(at+radial*r*1.04,Vector3.UP*0.205,radial*r*0.43,r*0.32,CUT,1.28)
	for lip: Vector4 in [Vector4(-0.047,1.16,1.24,0.027),Vector4(-0.02,1.24,1.14,0.018),
			Vector4(0.202,1.54,1.68,0.025),Vector4(0.227,1.68,1.61,0.018)]:
		shaft(at+Vector3.UP*lip.x,r*lip.y,r*lip.z,lip.w,CUT,1.31,16)

func _boss_stone(at: Vector3,r: float) -> void:
	# A carved pendant at the intersection of the two hood moulds.
	var top := at+Vector3.UP*r*0.68
	var bottom := at-Vector3.UP*r*0.5
	var cusp := at+Vector3.BACK*r*0.28
	for s: float in [-1,1]:
		var shoulder := at+Vector3(s*0.31,0.39,0)*r
		face(bottom,shoulder,cusp,cusp,CUT,0.94+s*0.29)
		face(shoulder,top,cusp,cusp,CUT,1.36)
		_acanthus(bottom+Vector3(0,0.025,0.014),Vector3(s*0.243,0.69,0.01)*r,Vector3.BACK*r*0.19,r*0.11,CUT,1.48)
	_acanthus(bottom+Vector3.BACK*0.022,Vector3.UP*r*0.947,Vector3.BACK*r*0.32,r*0.153,CUT,1.64)

func _sill_lamp(p: Vector3) -> void:
	# The chimney sits above a vented cap. Lancet bars leave the warm core open.
	for k: Vector4 in [Vector4(0,0.193,0.196,0.026),Vector4(0.026,0.19,0.154,0.044),
			Vector4(0.066,0.173,0.178,0.023),Vector4(0.39,0.163,0.19,0.022),
			Vector4(0.412,0.194,0.191,0.021),Vector4(0.433,0.177,0.114,0.073),
			Vector4(0.505,0.118,0.08,0.056),Vector4(0.558,0.086,0.031,0.036)]:
		shaft(p+Vector3.UP*k.x,k.y,k.z,k.w,BRASS,1.07 if k.w<0.03 else 0.54,8)
	shaft(p+Vector3.UP*0.086,0.139,0.136,0.304,LIGHT,1.0,8)
	for i: int in range(8):
		var radial := Vector3.BACK.rotated(Vector3.UP,(i+0.5)*PI/4)
		var a := p+radial*0.154
		shaft(a+Vector3.UP*0.08,0.013,0.012,0.324,BRASS,0.57,5)
		shaft(a+Vector3.UP*0.079,0.024,0.013,0.064,BRASS,1.21,5)
		rod(p+radial*0.181+Vector3.UP*0.435,p+radial*0.074+Vector3.UP*0.567,0.011,BRASS,1.34)
		for s: float in [-1,1]:
			var tip := p+radial.rotated(Vector3.UP,s*PI/8)*0.144+Vector3.UP*0.396
			rod(a+Vector3.UP*0.314,tip,0.008,BRASS,0.76)
	hoop(p+Vector3.UP*0.661,0.076,0.014,BRASS,1.06)

func _blind_arcade() -> void:
	# Recessed panels under the Memory sill. Matching fluted stops tie
	# the projecting candle shelf back into the chapel wall.
	for k: int in range(-2,3):
		var x := k*0.453
		var peak := Vector3(x,1.024,0.256)
		for s: float in [-1,1]:
			var toe := Vector3(x+s*0.184,0.405,0.269)
			var knee := toe+Vector3.UP*0.424
			var bend := knee+Vector3(-s*0.043,0.113,0.0)
			rod(toe,knee,0.024,CUT,1.39)
			rod(knee,bend,0.024,CUT,1.45)
			rod(bend,peak,0.023,CUT,1.41)
			shaft(toe,0.043,0.029,0.061,CUT,1.3,8)
			_acanthus(Vector3(x,0.53,0.23),Vector3(s*0.105,0.242,0),Vector3.BACK*0.041,0.054,CUT,1.21)
		_acanthus(Vector3(x,0.529,0.252),Vector3.UP*0.336,Vector3.BACK*0.047,0.061,CUT,1.48)
