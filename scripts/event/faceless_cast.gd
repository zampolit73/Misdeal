extends RefCounted
## The face is struck from a sheet, not a sprite. Coordinates in the mask
## shader are the same facial proportions. One immutable mesh per process.
const COLS := 72
const ROWS := 96
static var casting: ArrayMesh

static func _bell(x: float, y: float, w: float, h: float) -> float:
	return exp(-(x*x/(w*w)+y*y/(h*h)))

static func _depth(signed_x: float, y: float, rim: float) -> float:
	var x := absf(signed_x)
	var u := x-0.391
	var socket := y-0.141-0.133*u
	var depth := 0.137*pow(maxf(0.0,rim),0.45)
	# Frontal bone, orbit, upper and lower lid, zygomatic arch.
	depth += 0.021*_bell(x,y-0.486,0.63,0.29)
	depth -= 0.076*_bell(u,socket,0.302,0.16)
	depth += 0.034*_bell(u,socket-0.144+0.56*u*u,0.307,0.068)
	depth += 0.027*_bell(u,socket-0.052+0.75*u*u,0.228,0.036)
	depth += 0.018*_bell(u,socket+0.063-0.55*u*u,0.236,0.027)
	depth += 0.035*_bell(x-0.543,y+0.069-0.21*u,0.232,0.148)
	depth -= 0.015*_bell(x-0.597,y+0.302,0.135,0.175)
	# Nasal bridge, tip, wings, nostrils, philtrum and nasolabial fold.
	depth += 0.078*_bell(x,y-0.061,0.114,0.282)
	depth += 0.091*_bell(x,y+0.142,0.118,0.093)
	depth += 0.041*_bell(x-0.146,y+0.177,0.081,0.058)
	depth -= 0.035*_bell(x-0.131,y+0.211,0.062,0.031)
	depth -= 0.012*_bell(x+0.42*y-0.126,y+0.324,0.034,0.173)
	depth += 0.013*_bell(x-0.056,y+0.311,0.035,0.077)
	# The mouth has a double crest and a recessed line between the lips.
	var seam := y+0.443+0.081*x-0.017*cos(14.0*x)
	depth += 0.027*_bell(x,y+0.42,0.305,0.181)
	depth += 0.026*_bell(x-0.094,seam-0.033,0.149,0.036)
	depth += 0.033*_bell(x,seam+0.055,0.174,0.047)
	depth -= 0.023*_bell(x,seam,0.25,0.019)
	depth -= 0.024*_bell(x,y+0.591,0.184,0.057)
	depth += 0.038*_bell(x,y+0.748,0.256,0.148)
	return 0.008+depth*smoothstep(0.,0.052,rim)

static func mesh() -> ArrayMesh:
	if casting!=null: return casting
	var stride := COLS+1
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	for j in ROWS+1:
		var y := -0.999+1.998*j/ROWS
		var jaw := 1.-0.22*smoothstep(0.17,0.846,-y)
		var half_span := sqrt(1.-y*y)*jaw*(0.956+0.031*sin(y*6.3+2.))
		for i in COLS+1:
			var u := -1.+2.*i/COLS
			var x := u*half_span
			var z := _depth(x,y,(1.-u*u)*(1.-y*y))
			points.append(Vector3(x*0.393,y*0.572,z))
	for j in ROWS+1:
		for i in COLS+1:
			var k := j*stride+i
			var dx := points[k+int(i<COLS)]-points[k-int(i>0)]
			var dy := points[k+stride*int(j<ROWS)]-points[k-stride*int(j>0)]
			normals.append(dx.cross(dy).normalized())
			if i<COLS and j<ROWS:
				indices.append_array(PackedInt32Array([k,k+stride,k+1,k+1,k+stride,k+stride+1]))
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = points
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_INDEX] = indices
	casting = ArrayMesh.new()
	casting.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return casting
