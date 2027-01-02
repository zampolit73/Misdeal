extends RefCounted
## WIZARD 4.1. Shape the four imported hair surfaces and the generated
## ribbons in the same bind space, once when the dealer mounts. UV2 stays
## on the uncombed head so the stage I speech masks still meet the skin.


static func fit(data: Array, head: int, beard: int, brows: Array[int], fine: bool) -> void:
	var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var joints: PackedInt32Array = data[Mesh.ARRAY_BONES]
	# The temple wisps and moustache share Head. The original generator
	# gives each strip a constant tone in UV.x. Identify the whole strip
	# by its root, never by a cut through overlapping tips on the cheek.
	var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
	var handles := {}
	if fine:
		for i in points.size():
			if joints[i*4]==head and points[i].y<1.89 and absf(points[i].x)<0.068:
				handles[uv[i].x] = true
	for i in points.size():
		var p := points[i]
		var bone := joints[i*4]
		if bone==beard:
			points[i] = fall(p)
			if fine and uv[i].x>0.88:
				points[i] += _loose_end(p,uv[i])
		elif bone==head and p.y<1.89 and (not fine or handles.has(uv[i].x)):
			points[i] = whisker(p)
		elif fine and bone==head and p.y<1.96 and uv[i].x>0.74:
			# A few of the pale temple hairs bridge the dark cheek edge.
			# The roots stay on Head and the ends tuck behind the beard.
			var t := uv[i].y
			var bow := sin(PI*t)
			var sweep := 0.023+0.012*sin(uv[i].x*137.0+4.7*t)
			points[i] += Vector3(-signf(p.x)*sweep,0.014,0.040)*bow
		elif bone in brows:
			points[i] = arch(p)
	data[Mesh.ARRAY_VERTEX] = points


# UV.x is constant across each tapered strip. Let each silver hair slip
# away from its own guide without widening it or moving the chin stubble.
static func _loose_end(p: Vector3, strand: Vector2) -> Vector3:
	var t := strand.y
	var free := smoothstep(0.36,0.92,t)*(1.0-smoothstep(1.42,1.61,p.y))
	var phase := strand.x*253.0
	var drift := sin(phase+6.3*t)
	var out := smoothstep(0.07,0.17,absf(p.x))*signf(p.x)
	return free*Vector3(0.023*drift+0.036*out, -0.013-0.027*sin(phase), 0.030+0.014*cos(phase+4.1*t))


# Rooted beneath the nostril. Roll out over the corner of the mouth,
# then turn the very end of the moustache back towards the cheek.
static func whisker(p: Vector3) -> Vector3:
	var a := absf(p.x)
	var turn := smoothstep(0.037,0.202,a)
	var tip := smoothstep(0.124,0.214,a)
	var roll := sin(PI*turn)
	var side := signf(p.x)
	# Leave the corners visible for the one-sided smile. The hair rolls
	# over the lip, then runs down the cheek instead of turning into a bar.
	var part := smoothstep(0.037,0.087,a)*(1.0-smoothstep(0.105,0.185,a))
	var lift := 0.008*roll+tip*0.014+part*(0.010+0.003*side)
	var crest := smoothstep(1.655,1.78,p.y)
	p.x += side*(0.029*turn+0.012*roll+0.009*tip*crest)+0.009*tip
	p.y += lift+0.006*turn*(1.0-crest)+tip*(0.010*side-0.010)
	p.z += 0.015*roll+0.037*turn-0.011*tip
	return p


# Separate the long central fall, an off-centre shorter curl and the
# sideburns. Vary both depth and length across the part. The upper edge
# belongs to the skin and remains in place.
static func fall(p: Vector3) -> Vector3:
	var t := smoothstep(0.0,0.57,1.675-p.y)
	var a := absf(p.x)
	var trailing := smoothstep(1.31,1.60,p.y)
	var outer := smoothstep(0.122,0.27,a)
	var cheek := outer*trailing*(1.0-smoothstep(1.60,1.86,p.y))
	# Use a continuous field for the cores and loose fibres. A different
	# cut for each vertex would expose the space between adjacent ribbons.
	var axis := p.x+0.021+0.014*sin(9.8*p.y-0.31)
	var wing := 2.0*smoothstep(-0.115,0.142,axis)-1.0
	var wave := sin(10.4*p.y+1.4*wing)
	var crest := sin(36.0*axis+1.24*wave)
	var curl := t*t
	var flare := sin(t*PI)
	var side := signf(p.x)
	# Pull the longest wave off centre. Keep the short return over the
	# raised shoulder clear of the mantle, including during a head turn.
	var fan := side*smoothstep(0.028,0.225,a)
	var length := 0.020*sin(48.0*axis-0.43)+0.010*sin(77.0*axis+1.6)
	p.x += fan*(0.019*flare+0.013*curl)+0.011*side*cheek
	p.x += t*(0.021*wave+0.009*crest)-0.039*curl
	p.y += curl*(0.038*wing+length+0.006+0.016*outer)
	p.y += 0.010*flare*crest-0.006*cheek
	p.z += 0.026*cheek+0.035*flare+0.014*t*(crest+0.68*wave)
	return p


static func arch(p: Vector3) -> Vector3:
	var a := absf(p.x)
	var tail := smoothstep(0.157,0.256,a)
	var crest := smoothstep(0.065,0.163,a)*(1.0-tail)
	var base := 2.079+0.031*sin((a-0.043)*12.74)
	var fringe := smoothstep(0.0,0.021,p.y-base)
	p.x += signf(p.x)*(0.016*tail+0.006*fringe)
	p.y += 0.009*crest-0.006*tail+0.006*fringe-0.004
	p.z += 0.005*crest+0.002*fringe
	return p
