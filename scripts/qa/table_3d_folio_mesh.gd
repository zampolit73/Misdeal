extends "res://scripts/qa/table_3d_stonework.gd"
## Both folios use one opaque surface. Model the fittings in binding space,
## then fit them to the same stone return as their rests and pick hulls.
enum { LEATHER, SPINE, FORE_EDGE, BRASS, GOLD, STEEL, ENAMEL, RUBY, BERYL, WAX, SILK, STRAP }
const HEIGHT := 1.009
const ARMS := Vector2(-0.035,0.642)
const POLE := Vector2(-0.025,0.550)
const STAMP := Vector2(0.324,0.237)
var _local := Transform3D.IDENTITY
var _squad: bool
var _fit: Callable

func point(p: Vector3, _uv: Vector2) -> void:
	# Tooling, patina and contact shadows stay registered across every face.
	var q := _local*p
	brush.set_uv(Vector2(q.x+(2.0 if _squad else 0.0),q.y))
	brush.add_vertex(_fit.call(frame*p))

# A die profile is a sequence of (scale, relief) pairs. A zero radius
# closes a face. Leave the last radius positive for openwork and bezels.
func _die(origin: Vector2, outline: PackedVector2Array, profile: PackedVector2Array,
		kind: int, tone := 1.0) -> void:
	for layer: int in range(1,profile.size()):
		var lo := profile[layer-1]
		var hi := profile[layer]
		for i: int in range(outline.size()):
			var a := outline[i-1]
			var b := outline[i]
			if lo.x==0.0:
				var center := _raise(origin,lo.y)
				face(center,_raise(origin+hi.x*a,hi.y),_raise(origin+hi.x*b,hi.y),center,kind,tone)
				continue
			face(_raise(origin+lo.x*a,lo.y),_raise(origin+lo.x*b,lo.y),
				_raise(origin+hi.x*b,hi.y),_raise(origin+hi.x*a,hi.y),kind,tone)

func _raise(v: Vector2,z: float) -> Vector3:
	return Vector3(v.x,v.y,z)

func _circle(count: int) -> PackedVector2Array:
	var path := PackedVector2Array()
	for i: int in range(count):
		path.append(Vector2.from_angle(TAU*i/count))
	return path


# Normals run across the section and around the circumference. Keep hard
# shoulders only at the boundaries of separate castings.
func _band(a: PackedVector3Array,b: PackedVector3Array,na: PackedVector3Array,
		nb: PackedVector3Array,kind: int,tone: float,closed := true) -> void:
	brush.set_uv2(Vector2(kind,tone))
	var size := a.size()
	for i: int in range(size if closed else size-1):
		var j := (i+1)%size
		if not a[i].is_equal_approx(a[j]):
			brush.set_normal(na[i])
			point(a[i],Vector2.ZERO)
			brush.set_normal(na[j])
			point(a[j],Vector2.ZERO)
			brush.set_normal(nb[j])
			point(b[j],Vector2.ZERO)
		if not b[i].is_equal_approx(b[j]):
			brush.set_normal(na[i])
			point(a[i],Vector2.ZERO)
			brush.set_normal(nb[j])
			point(b[j],Vector2.ZERO)
			brush.set_normal(nb[i])
			point(b[i],Vector2.ZERO)

func _turn(center: Vector2,section: PackedVector2Array,kind: int,tone := 1.0,steps := 32) -> void:
	var ring := _circle(steps)
	var last := PackedVector3Array()
	var prev := PackedVector3Array()
	for i: int in range(section.size()):
		var delta := (section[i]-section[maxi(i-1,0)]).normalized()
		delta += (section[mini(i+1,section.size()-1)]-section[i]).normalized()
		var slope := delta.normalized()
		var line := PackedVector3Array()
		var norms := PackedVector3Array()
		for ray: Vector2 in ring:
			line.append(_raise(center+ray*section[i].x,section[i].y))
			norms.append(frame.basis*_raise(ray*slope.y,-slope.x))
		if i>0: _band(last,line,prev,norms,kind,tone)
		last = line
		prev = norms

func _pin(center: Vector2,r: float,z: float,kind := GOLD,tone := 1.0) -> void:
	_turn(center,PackedVector2Array([Vector2(r,z),Vector2(r*0.9,z+0.43*r),
		Vector2(r*0.51,z+r*0.7),Vector2(0,z+r*0.77)]),kind,tone,10 if r>0.014 else 6)

# Sweep a wire or a chased leaf over a ridge. Width and relief are
# independent so the metal folds to a sharp point at the tip of the leaf.
func _vine(a: Vector2,b: Vector2,c: Vector2,d: Vector2,z: float,r: float,kind: int,
		tone: float,leaf := false,steps := 9) -> void:
	var last := PackedVector3Array()
	var prev := PackedVector3Array()
	var cross_section := _circle(6)
	for i: int in range(steps+1):
		var f := float(i)/steps
		var across := a.bezier_derivative(b,c,d,f).normalized().orthogonal()
		var center := a.bezier_interpolate(b,c,d,f)
		var width := r
		var h := r
		if leaf:
			width *= 0.045+sin(PI*f)*(1.42-0.82*f)
			h = width*0.66
		var line := PackedVector3Array()
		var norms := PackedVector3Array()
		for v: Vector2 in cross_section:
			line.append(_raise(center+across*v.y*width,z+v.x*h))
			norms.append(frame.basis*_raise(across*v.y,v.x))
		if i>0: _band(last,line,prev,norms,kind,tone)
		last = line
		prev = norms

func _leaf(a: Vector2,d: Vector2,curl: float,z: float,r: float,kind: int,tone: float) -> void:
	var bend := (d-a).orthogonal()*curl
	_vine(a,a.lerp(d,0.36)+bend,a.lerp(d,0.74)+bend,d,z,r,kind,tone,true,6)

# The returning light catches the raised girdle before reaching the cut
# stone. A four-claw gallery overlaps the stone and its recessed bezel.
func _jewel(center: Vector2,r: float,z: float,kind: int,count: int) -> void:
	_turn(center,PackedVector2Array([Vector2(1.14*r,z-0.008),Vector2(1.13*r,z+0.004),
		Vector2(r,z+0.011),Vector2(0.92*r,z+0.014),Vector2(0.81*r,z+0.006),
		Vector2(0,z+0.006)]),BRASS,1.28,24)
	var facets := _circle(count)
	for i: int in range(count):
		var u := facets[i-1]
		var v := facets[i]
		var p := _raise(center+r*u*0.84,z+0.009)
		var q := _raise(center+r*v*0.84,z+0.009)
		var top := z+0.012+0.39*r
		var a := _raise(center+u.rotated(PI/count)*r*0.5,top)
		var b := _raise(center+v.rotated(PI/count)*r*0.5,top)
		face(p,q,a,a,kind,1.21)
		face(q,b,a,a,kind,0.76)
		face(a,b,_raise(center,top),_raise(center,top),kind)
	for i: int in range(4):
		_pin(center+Vector2.from_angle(i*PI*0.5+PI*0.25)*r*0.81,r*0.168,z+0.011,GOLD)
