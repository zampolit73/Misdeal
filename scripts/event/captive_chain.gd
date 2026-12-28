extends RefCounted
## One half of the restraint. All positions are local to the table prop.
const COUNT := 9
const PITCH := 0.177
const STEP := 1.0/120.0
const BED := 0.091
static var forging: Mesh
var links: Array[MeshInstance3D] = []
var x := PackedVector3Array()
var old := PackedVector3Array()
var ring := Node3D.new()
var side: float
var last_a: Vector3
var last_b: Vector3
var detached := false
var dropped := false
var remainder := 0.0
var longest := 0.0
var floor_gap := 1.0

# Two semicircular ends and straight rails, cross-section bevels on the bar.
static func _oblong() -> Mesh:
	if forging!=null: return forging
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 24:
		var a := PI*(i%12)/11.0-PI*0.5+(PI if i>=12 else 0.0)
		var n := Vector3(cos(a),sin(a),0)
		var center := n*0.066+Vector3.RIGHT*(0.046 if i<12 else -0.046)
		for j in 10:
			var b := j*TAU/10.0
			var outward := cos(b)*n+sin(b)*Vector3.BACK
			st.set_normal(outward)
			st.set_uv(Vector2(i/24.0,j/10.0))
			st.add_vertex(center+outward*(0.0225+0.001*cos(a*3.0)))
			var k := (i+1)%24
			var v := (j+1)%10
			for idx: int in [i*10+j,i*10+v,k*10+j,i*10+v,k*10+v,k*10+j]:
				st.add_index(idx)
	st.generate_tangents()
	forging = st.commit()
	return forging

func _init(host: Node3D, parent: Node3D, sign_x: float, iron: Material, steel: Material, bronze: Material) -> void:
	side = sign_x
	parent.add_child(ring)
	host._rim(ring,0.134,0.032,bronze,Vector3.ZERO).rotation.x = PI*0.5
	host._rim(ring,0.114,0.014,steel,Vector3.ZERO).rotation.x = PI*0.5
	host._disc(ring,0.048,0.091,iron,Vector3(side*0.117,0.0,0.0),10)
	for i in COUNT:
		var u := float(i)/(COUNT-1)
		var p := Vector3(side*(0.217+1.194*u),0.457-0.356*sin(u*PI),0.55-0.18*u+0.29*sin(u*PI))
		x.append(p)
		old.append(p)
		links.append(host._piece(parent,_oblong(),steel if i%3!=1 else iron,p))
	last_a = x[0]
	last_b = x[COUNT-1]
	# The first render can precede the first fixed step on high-refresh screens.
	last_b.y = 0.168
	_step(last_a,last_b)
	old = x.duplicate()

func _step(a: Vector3, b: Vector3) -> void:
	for i in COUNT:
		var pos := x[i]
		var v := (pos-old[i])*0.987
		old[i] = pos
		var y := 0.166 if i==COUNT-1 else BED
		if pos.y<=y+0.0002:
			v.x *= 0.86
			v.z *= 0.86
			if v.y<0.0: v.y *= -0.17
		x[i] = pos+v+Vector3.DOWN*(9.81*STEP*STEP)
	for iteration in 11:
		if not detached: x[0] = a
		if not dropped: x[COUNT-1] = b
		for j in COUNT-1:
			var i := j if iteration%2==0 else COUNT-2-j
			var d := x[i+1]-x[i]
			var diff := d*(1.0-PITCH/maxf(d.length(),0.00001))
			var fixed_a := i==0 and not detached
			var fixed_b := i==COUNT-2 and not dropped
			if not fixed_a: x[i] += diff*(1.0 if fixed_b else 0.5)
			if not fixed_b: x[i+1] -= diff*(1.0 if fixed_a else 0.5)
		for i in COUNT:
			var p := x[i]
			p.y = maxf(p.y,0.166 if i==COUNT-1 else BED)
			x[i] = p
	if not detached: x[0] = a
	if not dropped: x[COUNT-1] = b

func advance(a: Vector3, b: Vector3, open: bool, loose: bool, t: float, dt: float, snapped: bool) -> void:
	if open and not detached:
		detached = true
		# Elastic recoil at the broken end, attenuated along the strand.
		for i in COUNT:
			var f := 1.0-i/float(COUNT)
			var v := Vector3(side*2.56,0.84,0.72)*f if snapped else Vector3(side*0.68,0,0.22)*f
			old[i] = x[i]-v*STEP
	if loose: dropped = true
	remainder += minf(maxf(dt,0.0),0.15)
	var steps := int(remainder/STEP)
	for k in steps:
		var u := float(k+1)/steps
		_step(last_a.lerp(a,u),last_b.lerp(b,u))
	remainder -= steps*STEP
	if steps>0:
		last_a = a
		last_b = b
	for i in COUNT:
		var axis := x[mini(i+1,COUNT-1)]-x[maxi(0,i-1)]
		if axis.length_squared()<0.000001: axis = Vector3.RIGHT*side
		axis = axis.normalized()
		var z := axis.cross(Vector3.UP if absf(axis.y)<0.93 else Vector3.BACK).normalized()
		var frame := Basis(axis,z.cross(axis),z)
		var twist := (i%2)*PI*0.5+0.21+0.12*sin(i*1.37)
		if detached: twist += 0.62*sin(t*21.0-i*0.71)*exp(-3.5*t)
		links[i].transform = Transform3D(frame*Basis(Vector3.RIGHT,twist),x[i])
		if i>0: longest = maxf(longest,x[i].distance_to(x[i-1]))
		floor_gap = minf(floor_gap,x[i].y-BED)
	ring.position = x[COUNT-1]+Vector3.RIGHT*side*0.091
	ring.rotation.z = 0.21*side+(-0.19 if dropped else 0.0)
