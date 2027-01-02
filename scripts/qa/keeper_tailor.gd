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
			points[idx] = q
	data[Mesh.ARRAY_VERTEX] = points
	_normals(data)


static func _ridge(x: float, width: float) -> float:
	var t := x/width
	return exp(-t*t)-0.57*exp(-pow((t+1.22)*1.14,2.0))


# Thin hood B. One half of the aperture in bind space, sampled every
# 0.2 units along the original warp. A short peak clears the brow, then
# the edge hangs almost vertically from the temple to the shoulder.
const OPENING := [
	Vector3(0.000,2.354,1.107), Vector3(0.098,2.299,1.078),
	Vector3(0.190,2.241,1.070), Vector3(0.266,2.182,1.028),
	Vector3(0.310,2.086,0.984), Vector3(0.326,1.975,0.945),
	Vector3(0.346,1.874,0.952), Vector3(0.385,1.777,0.978),
	Vector3(0.399,1.684,0.977), Vector3(0.376,1.601,0.954),
	Vector3(0.336,1.489,0.908), Vector3(0.312,1.384,0.886)
]


static func _opening(u: float) -> Vector3:
	var t := absf(u)*5.0
	var j := mini(floori(t),OPENING.size()-3)
	var edge: Vector3 = OPENING[j].cubic_interpolate(OPENING[j+1],
		OPENING[j-1] if j>0 else OPENING[1]*Vector3(-1,1,1),OPENING[j+2],clampf(t-j,0.0,1.0))
	edge.x *= signf(u)
	return edge


# Refit the shell, facing and shadow together before computing the bone
# weights. UV.x is arc length on every piece except the denser bias strip.
# Duplicated vertices of the two narrow joining strips share these positions.
static func thin_hood(pieces: Array[Array], source: ArrayMesh) -> void:
	var joins := {}
	var piping := -1
	for surface in pieces.size():
		var label := source.surface_get_material(surface).resource_name
		if label == "Burnished":
			piping = surface
			continue
		var data := pieces[surface]
		var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
		var p: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		for i in p.size():
			var u := uv[i].x*(1.82/5.25 if label == "Oxblood" else 1.0)
			var a := absf(u)
			if a >= 2.0:
				continue
			var v := uv[i].y
			var edge := _opening(u)
			var side := smoothstep(0.20,0.87,a)
			var out := Vector3(signf(u)*side,1.0-side,0.0).normalized()
			var old := p[i]
			var point := old
			if label == "Midnight":
				# Ease out the high dome. Keep the rear seam attached and
				# turn the last rows into the hanging edge without a rolled welt.
				var k := -v
				var loose := smoothstep(-0.76,-0.12,k)
				point.y -= 0.137*smoothstep(2.14,2.83,old.y)*loose
				point.x *= 1.0-0.112*loose
				# Soften the peak of the old central dart under the tuck.
				point.y += 0.010*(1.0-exp(-pow(a*23.0,2.0)))*exp(-pow(a*6.0,2.0))*loose
				var front := edge+out*(0.016+(1.0-k)*lerpf(0.59,0.39,side))
				front.z -= 0.006+0.77*(1.0-k)
				point = point.lerp(front,smoothstep(0.29,0.89,k))
				# A diagonal tuck turns down at the temple. Leave the small
				# central embroidered panel and the bound edge undisturbed.
				var bias := k-0.54+(0.26*u-0.094*a)*smoothstep(0.05,0.36,a)
				var fold := 0.040*_ridge(bias,0.088)+0.022*_ridge(bias+0.25,0.10)
				var fall := 0.039*_ridge(k-0.72+0.054*sin(a*3.0),0.11)
				var pleat := lerpf(fold,fall,smoothstep(0.46,1.02,a))*(1.0-smoothstep(0.82,1.0,k))
				point += (out+Vector3.BACK*0.39)*pleat
			elif label == "Oxblood":
				if v <= 1.0:
					point = edge+out*(0.013*v)+Vector3.BACK*(0.003*sin(PI*v)-0.003*v)
				else:
					point = edge-Vector3.BACK*(0.006+0.144*(3.0-v))-out*(0.004+0.014*(3.0-v))
			elif label == "Shadow" and v > 0.0:
				var inside := edge-Vector3.BACK*0.150-out*0.018
				point = old.lerp(inside,1.0 if v>0.9 else 0.36)
			p[i] = old.lerp(point,1.0-smoothstep(1.62,2.0,a))
			var on_seam := (label=="Midnight" and v == -1.0) or (label=="Shadow" and v==1.0)
			if on_seam or (label=="Oxblood" and v in [0.0,1.0,2.0,3.0]):
				# The two UV scales may differ by a fraction of a texel.
				# Weld the material boundary to a single rest position.
				if joins.has(old):
					p[i] = joins[old]
				else:
					joins[old] = p[i]
		data[Mesh.ARRAY_VERTEX] = p
		_normals(data,true)
	if piping >= 0:
		var trim := pieces[piping]
		var p: PackedVector3Array = trim[Mesh.ARRAY_VERTEX]
		for i in p.size():
			p[i] = joins.get(p[i],p[i])
		trim[Mesh.ARRAY_VERTEX] = p
		_normals(trim,true)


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


static func _normals(data: Array, follow_winding := false) -> void:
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
		# A recut fold can turn through more than 90 degrees relative to
		# the old bell. Follow Godot clockwise winding across that fold.
		if follow_winding or normal.dot(old[i])<0:
			normal = -normal
		old[i] = normal
	data[Mesh.ARRAY_NORMAL] = old
