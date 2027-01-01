extends RefCounted
## Lord of Fates. Recut the chest-bound backing and the articulated
## sleeve together in garment space, before the studio materials are set.
## Retain the original skin and the overlap of the first twelve sleeve rings.

static func _shape(p: Vector3, chest: bool, ease: float, keeper: bool) -> Vector3:
	var x := absf(p.x)
	var side := signf(p.x)
	if chest:
		# Roll the fixed shoulder inwards under the moving sleeve cap.
		var high := smoothstep(.47,1.29,p.y)
		var inset := maxf(x-.26,0.)*(.105+.25*high-.022*ease)
		var fitted := p-Vector3(side*inset,.058*high*smoothstep(.42,.91,x),0.)
		if keeper:
			# Keep the seated taper, but let out both front and lining from
			# the waist to the ribs. Fade into the old neck, seat and armhole.
			var torso := smoothstep(-.98,-.03,fitted.y)
			var dart := (1.-smoothstep(.40,1.17,fitted.y))*torso
			var ease_out := .145*torso*(1.-smoothstep(1.04,1.38,fitted.y))
			fitted.x *= (1.-.512*dart)*(1.+ease_out)
		return fitted
	# Complete the cap on the moving upper arm. Taper both ends of the
	# lift, leaving the deep chest seam and the low elbow in place.
	var crown := smoothstep(.60,1.02,x)*(1.-smoothstep(1.01,1.54,x))
	crown *= smoothstep(.71,1.32,p.y)
	var front := smoothstep(-.05,.34,p.z)*(1.-smoothstep(.42,.69,p.z))
	var roll := smoothstep(.45,.82,x)*(1.-smoothstep(.98,1.34,x))
	p.y += (.182+.016*ease)*crown
	p.z += (.068+.015*ease)*front*roll*smoothstep(.63,1.04,p.y)
	# Straight sleeve, dressed velvet, or full billow. The opening at
	# the hand and both sewn welt edges use the untouched 2.3 positions.
	var flare := smoothstep(.72,1.22,x)*smoothstep(.04,.55,p.z)*(1.-smoothstep(.82,1.045,p.z))
	var axis := 1.21+.45*p.z
	var lift := .82-.365*p.z
	p.x += side*(x-axis)*(.28*ease)*flare
	p.y += (p.y-lift)*(.27*ease)*flare*(.32+.68*smoothstep(.29,.64,p.y))
	return p

static func fit(part: MeshInstance3D, cut: String) -> void:
	var chest := part.name==&"Mantle"
	if not chest and part.name!=&"SleeveL" and part.name!=&"SleeveR":
		return
	if cut not in ["A","B","C"]:
		return
	var ease := -.52 if cut=="A" else (1. if cut=="C" else .11)
	var keeper := cut=="B"
	var source := part.mesh as ArrayMesh
	if source==null or source.get_blend_shape_count()!=0:
		return
	var shaped := ArrayMesh.new()
	const H := .001
	for surface in source.get_surface_count():
		var data := source.surface_get_arrays(surface)
		var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
		var tangents: PackedFloat32Array = data[Mesh.ARRAY_TANGENT]
		for i in points.size():
			var p := points[i]
			if not chest and p.z>=1.045:
				continue
			var q := _shape(p,chest,ease,keeper)
			var frame := Basis((_shape(p+Vector3.RIGHT*H,chest,ease,keeper)-q)/H,
				(_shape(p+Vector3.UP*H,chest,ease,keeper)-q)/H,
				(_shape(p+Vector3.BACK*H,chest,ease,keeper)-q)/H)
			if not frame.is_finite() or frame.determinant()<.15:
				push_error("Collapsed armhole on %s" % part.name)
				return
			points[i] = q
			normals[i] = (frame.inverse().transposed()*normals[i]).normalized()
			if not tangents.is_empty():
				var j := 4*i
				var t := frame*Vector3(tangents[j],tangents[j+1],tangents[j+2])
				t = t.slide(normals[i]).normalized()
				tangents[j] = t.x
				tangents[j+1] = t.y
				tangents[j+2] = t.z
		data[Mesh.ARRAY_VERTEX] = points
		data[Mesh.ARRAY_NORMAL] = normals
		if not tangents.is_empty():
			data[Mesh.ARRAY_TANGENT] = tangents
		shaped.add_surface_from_arrays(source.surface_get_primitive_type(surface),data)
		shaped.surface_set_material(surface,source.surface_get_material(surface))
		shaped.surface_set_name(surface,source.surface_get_name(surface))
	part.mesh = shaped
