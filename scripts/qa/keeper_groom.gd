extends RefCounted
## WIZARD 3.0. Shape the four imported hair surfaces and the generated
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
	# Leave the corners visible for the one-sided smile. The hair rolls
	# over the lip, then runs down the cheek instead of turning into a bar.
	var part := smoothstep(0.037,0.087,a)*(1.0-smoothstep(0.105,0.185,a))
	var lift := 0.008*roll+tip*0.014+part*(0.010+0.003*side)
	var crest := smoothstep(1.655,1.78,p.y)
	p.x += side*(0.029*turn+0.012*roll+0.009*tip*crest)
	p.y += lift+0.006*turn*(1.0-crest)
	p.z += 0.015*roll+0.037*turn-0.017*tip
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
	var axis := p.x+0.013+0.011*sin(8.1*p.y-0.31)
	var wing := 2.0*smoothstep(-0.124,0.124,axis)-1.0
	var wave := sin(9.1*p.y+1.1*wing)
	var crest := sin(41.0*axis+0.93*wave)
	var curl := t*t
	var flare := sin(t*PI)
	var side := signf(p.x)
	# Widen the lower sides; stagger the ends into long and short locks
	# while keeping the tips clear of the moving shoulder wrap.
	var fan := side*smoothstep(0.028,0.225,a)
	var length := 0.026*sin(54.0*axis-0.7)+0.012*sin(89.0*axis+0.4)
	p.x += fan*(0.034*flare+0.039*curl)+0.022*side*cheek
	p.x += t*(0.014*wave+0.009*crest)-0.014*curl
	p.y += curl*(0.021*wing+length-0.012+0.018*outer)
	p.y += 0.012*flare*crest-0.015*cheek
	p.z += 0.023*cheek+0.026*flare+0.013*t*(crest+0.76*wave)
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
