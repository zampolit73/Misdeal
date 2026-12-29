extends RefCounted
## Each half is a single surface. Coordinates run from the split at the
## brow to the nape. UV.x identifies the inlay, UV.y is the hammer bevel.
const IRON := 0
const GOLD := 1
const GARNET := 2
const NIELLO := 3
const STEP := PI/4.
var tool := SurfaceTool.new()
var side: float

func _point(a: float, y: float, depth: float) -> Vector3:
	var r := .923+depth+.11*y*y
	var tooth := .045*sin(y*35.)+.016*cos(y*68.)
	return Vector3(side*r*sin(a)+tooth*pow(absf(cos(a)),65.),y,r*cos(a))

func _tri(a: Vector3,b: Vector3,c: Vector3,metal: int,edge: float) -> void:
	var n := (c-a).cross(b-a).normalized()
	if n.is_zero_approx(): return
	for v: Vector3 in [a,b,c]:
		tool.set_normal(n)
		tool.set_uv(Vector2(metal,edge))
		tool.add_vertex(v)

func _strip(a: Vector3,b: Vector3,c: Vector3,d: Vector3,metal: int,edge:=0.) -> void:
	_tri(a,b,c,metal,edge)
	_tri(c,d,a,metal,edge)

func _hoop(y: float,width: float,r: float,metal: int) -> void:
	for j in 64:
		var a := PI*j/64
		var b := PI*(j+1)/64
		for k in 3:
			var p := y+width*(k-1.5)/3.
			var q := p+width/3.
			var u := r-(.024 if k==0 else 0.)
			var v := r-(.024 if k==2 else 0.)
			_strip(_point(a,p,u),_point(a,q,v),_point(b,q,v),_point(b,p,u),metal,.12 if k==1 else .89)

func _jewel(a: float,y: float,w: float,h: float,d: float,metal: int) -> void:
	for i in 8:
		var p := i*PI*.25
		var q := p+PI*.25
		var left := _point(a+w*cos(p),y+h*sin(p),d)
		var right := _point(a+w*cos(q),y+h*sin(q),d)
		var top := _point(a,y,d+.078)
		_tri(left,right,top,metal,.35+.29*sin(p))
		_strip(left,_point(a+1.28*w*cos(p),y+1.22*h*sin(p),d-.035),
			_point(a+1.28*w*cos(q),y+1.22*h*sin(q),d-.035),right,GOLD,.76)

func _blade(i: int) -> void:
	var center := i*STEP
	var heights := [1.23,.87,1.04,.77,1.13]
	var top := float(heights[i])
	for wing: int in [-1,1]:
		if (i==0 and wing<0) or (i==4 and wing>0): continue
		# Fluted spear with a raised central arris. The right tip has
		# snapped off, leaving the two lips at different heights.
		for j in 12:
			var row := []
			for t: float in [j/12.,(j+1)/12.]:
				var cut := side>0. and i==0
				var u := t*(.69 if cut else 1.)
				var y := lerpf(.292,top,u)
				var width := STEP*.5*pow(1.-u,.64)*(1.-.59*sin(PI*u))
				var lip := wing*width
				var peak := y+(.045*t if cut else 0.)
				var foot := y-(.014*t if cut else 0.)
				row.append([_point(center,peak,.105),_point(center+lip*.68,foot,.055),
					_point(center+lip*.82,foot,.079),_point(center+lip,foot,.042),
					_point(center+lip,foot,-.039),_point(center,peak,-.039)])
			for k in 5:
				_strip(row[0][k],row[1][k],row[1][k+1],row[0][k+1],
					[IRON,GOLD,GOLD,GOLD,IRON][k],[.1,.95,.47,.2,.09][k])
			if j==11 and side>0 and i==0:
				for k in 4: _tri(row[1][k],row[1][k+1],row[1][5],GOLD,.86)
		var base := center+wing*.176
		_jewel(base,.224,.055,.075,.091,GARNET)
	if i>0 and i<4:
		_jewel(center,.447,.103,.156,.133,GARNET)
		_jewel(center,top*.79,.027,.041,.113,GOLD)

func cast(direction: float) -> ArrayMesh:
	side = direction
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_hoop(.178,.353,.023,IRON)
	_hoop(.178,.353,-.039,IRON)
	_hoop(.052,.097,.073,GOLD)
	_hoop(.19,.146,.036,NIELLO)
	_hoop(.317,.064,.064,GOLD)
	for i in 5: _blade(i)
	for i in 16:
		_jewel((i+.5)*PI/16.,.052,.014,.019,.083,GOLD)
	for i in 4:
		_jewel((i+.5)*STEP,.193,.068,.091,.078,GOLD)
	for end: float in [0.,PI]:
		for i in 14:
			var y := .025*i
			_strip(_point(end,y,-.039),_point(end,y,.069),_point(end,y+.025,.069),_point(end,y+.025,-.039),GOLD,.65)
	_jewel(.079,.526,.06,.185,.125,GARNET)
	tool.index()
	return tool.commit()
