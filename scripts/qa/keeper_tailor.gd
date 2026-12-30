extends RefCounted
## WIZARD 2.0 III. Alter only the cut pieces. All dimensions are in the
## existing skeleton's bind frame. Do not re-import the cast or change UVs.

const METAL := ["PatinatedBrassClasp", "GarnetClasp", "BlackSilver"]


# Work along the grain of the original 169 station hood. Relax the little
# corners at the temples without averaging across the opening or its facing.
static func shape_shell(data: Array) -> void:
	var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
	var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var rows := {}
	for i in points.size():
		var v := uv[i].y
		if not rows.has(v):
			rows[v] = []
		rows[v].append(i)
	var original := points.duplicate()
	for v: float in rows:
		var order: Array = rows[v]
		order.sort_custom(func(a: int,b: int) -> bool: return uv[a].x<uv[b].x)
		for j in range(2,order.size()-2):
			var idx: int = order[j]
			var u := uv[idx].x
			var a := absf(u)
			var p := original[idx]
			# The last row also belongs to the binding. No differential
			# displacement there, at the back join, or below the throat.
			var shell := smoothstep(-1.0,-0.77,v)*(1.0-smoothstep(0.22,0.80,v))
			shell *= 1.0-smoothstep(1.27,1.93,a)
			if shell<0.0001:
				continue
			var flank := smoothstep(0.41,1.14,a)
			var blend := shell*flank
			var across := 0.31*(original[order[j-1]]+original[order[j+1]])
			across += 0.19*(original[order[j-2]]+original[order[j+2]])
			var q := p.lerp(across,0.92*blend)
			# Balance opposing stations only on the upper shell. The rim
			# and the rear join stay welded to the other material strips.
			var other: Vector3 = original[order[order.size()-1-j]]
			other.x = -other.x
			var top := shell*(1.0-smoothstep(0.60,1.12,a))
			q = q.lerp(other,0.5*top)

			# Keep the dart upright. Ease the cloth out above the temples
			# so the crown has a continuous arch on both sides of the stitch.
			var span := shell*(1.0-smoothstep(0.55,1.09,a))
			var loft := span*smoothstep(-0.89,-0.49,v)*(1.0-smoothstep(0.01,0.56,v))
			var arc := smoothstep(0.0,0.49,a)
			q.y += loft*(0.066+0.044*arc)
			q.x += loft*0.036*sin(3.36*u)
			q.z += loft*0.021

			# Pleats still pull independently below the crown.
			var bias := v+0.43-0.125*u+0.10*sin(3.14*a+0.18)
			var tuck := _ridge(bias,0.123)
			var return_fold := _ridge(bias+0.28-0.06*u,0.107)
			var side := 2.0*smoothstep(-0.39,0.39,u)-1.0
			var radial := Vector3(side*flank,1.0-flank,0.42).normalized()
			var relief := (0.037*tuck+0.025*return_fold)*smoothstep(0.36,1.06,a)
			relief -= 0.024*flank*smoothstep(1.08,1.52,a)
			q += shell*radial*relief
			# WIZARD 2.1. Take in the free side panels, not the crown,
			# the embroidered dart, the neck seam or the rolled opening.
			var cheek := smoothstep(0.44,1.07,a)*(1.0-smoothstep(1.40,1.94,a))
			var cut := cheek*smoothstep(1.70,1.99,p.y)*(1.0-smoothstep(2.37,2.61,q.y))
			cut *= smoothstep(-0.95,-0.61,v)*(1.0-smoothstep(0.02,0.62,v))
			q.x -= signf(p.x)*0.040*cut
			points[idx] = q
	data[Mesh.ARRAY_VERTEX] = points
	_normals(data)


# The red facing and the gold piping have different UV scales but share
# exact positions along the turned edges. Work in bind space once, before
# assigning the cloth guides. Keep the outer rail and lining anchors fixed.
static func narrow_facing(face: Array, piping: Array) -> void:
	var uv: PackedVector2Array = face[Mesh.ARRAY_TEX_UV]
	var p: PackedVector3Array = face[Mesh.ARRAY_VERTEX]
	var rail := {}
	for i in p.size():
		if is_equal_approx(uv[i].y,1.0):
			rail[uv[i].x] = p[i]
	var seam := {}
	for i in p.size():
		if not rail.has(uv[i].x):
			push_warning("Missing station on the hood facing")
			return
		var anchor: Vector3 = rail[uv[i].x]
		var v := uv[i].y
		# Fade down into the untouched collar. On the folded underside
		# V runs back from 3 to 2 at the join to the dark lining.
		var cut := 0.23*smoothstep(1.49,1.86,anchor.y)
		if v>1.5:
			cut *= smoothstep(2.0,3.0,v)
		var before := p[i]
		p[i] = before.lerp(anchor,cut)
		seam[before] = p[i]
	var trim: PackedVector3Array = piping[Mesh.ARRAY_VERTEX]
	for i in trim.size():
		trim[i] = seam.get(trim[i],trim[i])
	face[Mesh.ARRAY_VERTEX] = p
	piping[Mesh.ARRAY_VERTEX] = trim
	# Retain the authored smoothing across the split material edges.
	# The two narrow rails change width, with almost no change of tilt.


static func _ridge(x: float, width: float) -> float:
	var t := x/width
	return exp(-t*t)-0.57*exp(-pow((t+1.22)*1.14,2.0))


# Continuous fall across all four cape leaves, including the cord and
# turned edges. Leave the back seam and shoulder contact samples alone.
static func panel(p: Vector3) -> Vector3:
	var a := absf(p.x)
	var side := signf(p.x)
	var weight := smoothstep(0.31,0.74,a)*smoothstep(0.12,0.72,p.z)
	weight *= smoothstep(0.30,0.87,p.y)*(1.0-smoothstep(1.44,1.65,p.y))
	var sweep := a+0.46*(p.y-1.13)-0.87+0.024*side
	var t := smoothstep(0.63,1.08,a)
	var lobe := _ridge(sweep,0.116)+0.62*_ridge(sweep-0.235,0.102)
	var pin := exp(-pow((a-0.675)*6.8,2.0)-pow((p.y-1.295)*6.7,2.0))
	var drop := (0.044+0.077*t+side*0.019)*(1.0-0.82*pin)
	return p+weight*Vector3(side*0.041*t,-drop,0.043*lobe*(1.0-pin)+0.041*t+0.011*pin)


# Undo the original pin plane, then seat the complete casting as one
# rigid object. One translation per setting is supplied by dealer_drape.
static func pin_basis(side: float) -> Basis:
	var old_n := Vector3(side*0.32,0.29,1.0).normalized()
	var old_u := Vector3(1.0,0.0,-side*0.32).normalized()
	var old := Basis(old_u,old_n.cross(old_u),old_n)
	var n := Vector3(side*0.14,0.38,1.0).normalized()
	var u := Vector3(1.0,0.16*side,-0.2008*side).normalized()
	return Basis(1.39*u,1.12*n.cross(u),n)*old.transposed()


static func seat_pin(data: Array) -> void:
	var p: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	# The GLB has no second UV channel on the settings. The cabochon
	# material samples UV2 for the bevel, reflected window and inner cut.
	var uv := PackedVector2Array()
	uv.resize(p.size())
	for side: float in [-1.0,1.0]:
		var m := pin_basis(side)
		var nm := m.inverse().transposed()
		var base := Vector3(side*0.681,1.413,0.8991+0.00334*side)
		var stone_x := Vector3(1.0,0.0,-0.32*side).normalized()
		var stone_y := Vector3(0.32*side,0.29,1.0).normalized().cross(stone_x)
		var seat := Vector3(side*0.683,1.274-0.010*side,0.946+0.009*side)
		for i in p.size():
			if p[i].x*side>0.0:
				var d := p[i]-base
				uv[i] = Vector2(0.5+0.5*d.dot(stone_x)/0.0272,0.5+0.5*d.dot(stone_y)/0.0459)
				p[i] = seat+m*d
				n[i] = (nm*n[i]).normalized()
	data[Mesh.ARRAY_VERTEX] = p
	data[Mesh.ARRAY_NORMAL] = n
	data[Mesh.ARRAY_TEX_UV2] = uv


static func _normals(data: Array) -> void:
	var p: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var old: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = data[Mesh.ARRAY_INDEX]
	var n := PackedVector3Array()
	n.resize(p.size())
	for k in range(0,indices.size(),3):
		var a := indices[k]
		var b := indices[k+1]
		var c := indices[k+2]
		var face := (p[b]-p[a]).cross(p[c]-p[a])
		n[a] += face
		n[b] += face
		n[c] += face
	for i in p.size():
		if n[i].length_squared()<1e-15:
			continue
		var normal := n[i].normalized()
		if normal.dot(old[i])<0:
			normal = -normal
		old[i] = normal
	data[Mesh.ARRAY_NORMAL] = old
