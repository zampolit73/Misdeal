extends RefCounted
## Hand cut voussoirs. One indexed surface, no use of the run RNG.
static var cached: ArrayMesh

static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color, outside: Vector3) -> void:
	var n := (c-a).cross(b-a).normalized()
	var flip := n.dot(outside)<0.0
	st.set_normal(-n if flip else n)
	st.set_color(tint)
	for v: Vector3 in ([a,c,b,a,d,c] if flip else [a,b,c,a,c,d]):
		st.add_vertex(v)

static func _block(st: SurfaceTool, lo: float, hi: float, row: int, seed_value: int) -> void:
	var cap := row==2
	var r := 0.18 if cap else 0.155
	var y := 0.146*row
	var height := 0.143+0.011*sin(seed_value*4.18) if cap else 0.143
	var value := (0.84 if cap else 0.64)+0.12*sin(3.71*seed_value)
	var tint := Color(value,value*0.963,value*0.9)
	var previous: Array[Vector3] = []
	# Five cross sections per block. Each top edge has a different worn bevel.
	for i in 5:
		var u := i*0.25
		var a := lerpf(lo,hi,u)
		var n := Vector3(cos(a),0,sin(a))
		var center := Vector3(1.375*n.x,y,0.968*n.z)
		var edge := 0.013 if i==0 or i==4 else 0.0
		var chip := 0.018+0.042*pow(maxf(0.0,sin(seed_value*18.2+i*2.33)),5.0)
		var out_r := r-edge+0.009*sin(seed_value*3.2+i*1.7)
		var top := height-edge*0.5
		var ring: Array[Vector3] = []
		for p: Vector2 in [Vector2(-r+0.022,0),Vector2(r-0.02,0),Vector2(out_r,0.017),Vector2(out_r,top-chip),Vector2(out_r-chip,top),Vector2(-r+0.019,top),Vector2(-r+edge,top-0.022),Vector2(-r+edge,0.016)]:
			ring.append(center+n*p.x+Vector3.UP*p.y)
		var axis := center+Vector3.UP*0.07
		if i in [0,4]:
			var side := Vector3(-n.z,0,n.x)*(-1 if i==0 else 1)
			for k in 3:
				_quad(st,ring[k],ring[k+1],ring[6-k],ring[7-k],tint*Color(0.55,0.51,0.5),side)
		if i>0:
			for j in 8:
				var next := (j+1)%8
				var shade := 0.54 if j in [0,1,6,7] else (1.12 if j==3 else 1.0)
				var stain := 0.47*maxf(0.0,sin(7.91*seed_value+u*2.4)) if j in [1,2,3] else 0.0
				var color := tint.lerp(Color(0.23,0.32,0.14),stain)*Color(shade,shade,shade)
				_quad(st,previous[j],ring[j],ring[next],previous[next],color,(ring[j]+ring[next])*0.5-axis)
		previous = ring

static func build() -> ArrayMesh:
	if cached!=null: return cached
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 3:
		var count := 22 if row==2 else 28
		var step := TAU/count
		for i in count:
			var offset := 0.43*row
			var lo := (i+offset+0.11*sin(TAU*i*7/count))*step
			var hi := (i+1+offset+0.11*sin(TAU*(i+1)*7/count))*step
			_block(st,lo+0.0015,hi-0.0015,row,row*31+i)
	st.index()
	cached = st.commit()
	return cached
