extends RefCounted
## WIZARD 2.0 II. Shape the four imported hair surfaces and the generated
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
		elif bone==head and p.y<1.89 and (not fine or handles.has(uv[i].x)):
			points[i] = whisker(p)
		elif bone in brows:
			points[i] = arch(p)
	data[Mesh.ARRAY_VERTEX] = points


# Rooted beneath the nostril. Roll out over the corner of the mouth,
# then turn the very end of the moustache back towards the cheek.
static func whisker(p: Vector3) -> Vector3:
	var a := absf(p.x)
	var turn := smoothstep(0.037,0.202,a)
	var tip := smoothstep(0.124,0.214,a)
	var roll := sin(PI*turn)
	var side := signf(p.x)
	var lift := 0.021*roll+tip*(0.078-0.012*side)
	var crest := smoothstep(1.655,1.78,p.y)
	p.x += side*(0.041*turn+0.009*roll+0.013*tip*crest)
	p.y += lift+0.013*turn*(1.0-crest)
	p.z += 0.012*roll+0.048*turn-0.022*tip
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
	var axis := p.x+0.021+0.017*sin(10.1*p.y-0.31)
	var wing := 2.0*smoothstep(-0.072,0.072,axis)-1.0
	var wave := sin(10.9*p.y+1.2*wing)
	var crest := sin(38.0*axis+1.23*wave)
	var curl := t*t
	var flare := sin(t*PI)
	var side := signf(p.x)
	p.x += wing*(0.043*flare+0.022*curl)+0.016*side*cheek
	p.x += t*(0.018*wave+0.009*crest)-0.045*curl
	p.y += curl*(0.042*wing-0.017+0.095*(1.0-wing*wing)+0.058*outer)
	p.y += 0.016*flare*crest-0.011*cheek
	p.z += 0.031*cheek+0.022*flare+0.018*t*(crest+0.8*wave)
	return p


static func arch(p: Vector3) -> Vector3:
	var a := absf(p.x)
	var tail := smoothstep(0.10,0.245,a)
	var crest := smoothstep(0.042,0.143,a)*(1.0-tail)
	p.x += signf(p.x)*0.009*tail
	p.y += 0.012*crest-0.006*tail
	p.z += 0.004*crest
	return p
