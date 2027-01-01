extends RefCounted
## Small fittings for the fixed QA camera. Batch the stepped mouldings,
## pins and individual card edges so each object needs just one surface.
enum Finish { WALNUT, BRASS, VELVET, PAPER, EDGE, HORN }
const PILE_X := 2.415
const PILE_Z := 2.28
const PILE_YAW := 0.10
const PILE_SCALE := 0.745
const TRAY_SCALE := 0.75
const TRAY_RADIUS := 0.066
const TRAY := Vector2(0.904,1.324)
const LEATHER_Y := 1.086
const LINING := 0.063
var _stacks: Array[MeshInstance3D] = []
var _covers: Array[Node3D] = []
var shown := Vector2i(-1,-1)
var _tool := SurfaceTool.new()
var _finish := ShaderMaterial.new()
var _rim_finish: ShaderMaterial
var heights := Vector2.ZERO

func light(heat: float, pulse: float) -> void:
	var state := Vector2(heat,pulse)
	_finish.set_shader_parameter("lanterns",state)
	if _rim_finish != null:
		_rim_finish.set_shader_parameter("lanterns",state)

func _init() -> void:
	_finish.shader = Shader.new()
	_finish.shader.code = FINISH_SHADER

func _attach(parent: Node3D, label: String, origin: Vector3, yaw: float) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = label
	item.mesh = _tool.commit()
	_tool.clear()
	item.material_override = _finish
	item.position = origin
	item.rotation.y = yaw
	parent.add_child(item)
	return item

# Clockwise faces with distinct normals along the breaks of the bevel.
func _face(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_tool.set_normal((c-a).cross(b-a).normalized())
	for p: Vector3 in [a,b,c,a,c,d]:
		_tool.add_vertex(p)

func _plate(frame: Transform3D, y: float, size: Vector2, height: float, radius: float, bevel: float, finish: int, tone := 1.0) -> void:
	_tool.set_uv2(Vector2(finish,tone))
	var edge := PackedVector3Array()
	var inset := PackedVector3Array()
	var bottom := Vector3.UP*y
	for corner: int in range(4):
		var center := Vector3(1 if corner in [0,3] else -1,0,1 if corner < 2 else -1)
		center *= Vector3(size.x*0.5-radius,0,size.y*0.5-radius)
		for j: int in range(4):
			var a := PI*0.5*(corner+j/3.0)
			var ray := Vector3(cos(a),0,sin(a))
			edge.append(center+ray*radius)
			inset.append(center+ray*(radius-bevel))
	var top := bottom+Vector3.UP*height
	for i: int in range(edge.size()):
		var j := (i+1)%edge.size()
		var a := frame*(bottom+edge[i])
		var b := frame*(bottom+edge[j])
		var c := frame*(top+edge[j]-Vector3.UP*bevel)
		var d := frame*(top+edge[i]-Vector3.UP*bevel)
		var e := frame*(top+inset[i])
		var f := frame*(top+inset[j])
		_face(a,b,c,d)
		_face(d,c,f,e)
		_tool.set_normal(frame.basis.y)
		for p: Vector3 in [frame*top,e,f]:
			_tool.add_vertex(p)
		_tool.set_normal(-frame.basis.y)
		for p: Vector3 in [frame*bottom,b,a]:
			_tool.add_vertex(p)

func _pin(frame: Transform3D, pos: Vector3, r: float) -> void:
	_tool.set_uv2(Vector2(Finish.BRASS,1.15))
	for i: int in range(10):
		var a := Vector3(cos(TAU*i/10),0,sin(TAU*i/10))*r
		var b := a.rotated(Vector3.UP,-TAU/10)
		var rise := Vector3.UP*r*0.55
		var ea := frame*(pos+a*0.64+rise)
		var eb := frame*(pos+b*0.64+rise)
		_face(frame*(pos+a),frame*(pos+b),eb,ea)
		_tool.set_normal(frame.basis.y)
		for p: Vector3 in [frame*(pos+rise),ea,eb]:
			_tool.add_vertex(p)

func lectern(parent: Node3D, side: float) -> void:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var west := side < 0
	var flat := Transform3D.IDENTITY
	# A flared saddle overlaps the table rim and carries a short pivot.
	var foot := flat.translated(Vector3(0,0,0.38))
	_plate(foot,0.977,Vector2(0.86,0.72),0.142,0.16,0.038,Finish.WALNUT)
	_plate(foot,1.119,Vector2(0.80,0.66),0.041,0.14,0.015,Finish.BRASS)
	_plate(foot,1.16,Vector2(0.67,0.56),0.083,0.12,0.032,Finish.WALNUT)
	_plate(flat.translated(Vector3(0,0,0.23)),1.218,Vector2(0.47,0.40),0.369,0.13,0.042,Finish.WALNUT)
	_plate(flat.translated(Vector3(0,0,0.23)),1.328,Vector2(0.50,0.43),0.061,0.14,0.019,Finish.BRASS)
	var desk := Transform3D(Basis(Vector3.RIGHT,0.47 if west else 0.49),Vector3.UP*(1.87 if west else 1.91))
	# The two books have different painted perspective and ribbon placement.
	_plate(desk,-0.193,Vector2(1.39,2.02),0.088,0.17,0.031,Finish.WALNUT)
	_plate(desk,-0.113,Vector2(1.47,2.105),0.034,0.15,0.011,Finish.BRASS)
	_plate(desk,-0.079,Vector2(1.495,2.13),0.080,0.15,0.027,Finish.WALNUT)
	_plate(desk,0.001,Vector2(1.402,2.037),0.018,0.11,0.007,Finish.BRASS,0.75)
	_plate(desk,0.019,Vector2(1.362,1.997),0.031,0.092,0.014,Finish.VELVET)
	for sign_x: float in [-1.0,1.0]:
		var stop := desk.translated_local(Vector3(sign_x*0.447,0,0.975))
		_plate(stop,0.022,Vector2(0.36,0.14),0.111,0.055,0.021,Finish.WALNUT)
		_plate(stop,0.129,Vector2(0.368,0.147),0.024,0.06,0.009,Finish.BRASS)
		_pin(stop.rotated_local(Vector3.RIGHT,PI/2),Vector3(0,0.073,-0.081),0.027)
		_pin(desk,Vector3(sign_x*0.674,0.003,0.892),0.029)
		_pin(desk,Vector3(sign_x*0.674,0.003,-0.892),0.029)
	_attach(parent,"SquadLectern" if west else "ArchiveLectern",Vector3(side*(4.72 if west else 4.61),0,-1.10),-side*(0.71 if west else 0.80))

func pile(parent: Node3D, side: float) -> Node3D:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var flat := Transform3D.IDENTITY
	# A shallow rebate and four pins replace the projecting square gold slab.
	_plate(flat,0.0,TRAY,0.036,TRAY_RADIUS,0.014,Finish.HORN)
	_plate(flat,0.036,TRAY-Vector2.ONE*0.018,0.019,0.056,0.008,Finish.BRASS,0.82)
	_plate(flat,0.055,TRAY-Vector2.ONE*0.046,LINING-0.055,0.047,0.004,Finish.VELVET)
	# A low, open brass rail leaves both ends clear for drawing a card.
	for x: float in [-1.0,1.0]:
		for z: float in [-1.0,1.0]:
			# A mitred L with one continuous bevel. Keep the centre open.
			var corner := PackedVector2Array([Vector2(0.438,0.381),Vector2(0.438,0.603),
				Vector2(0.398,0.648),Vector2(0.272,0.648),Vector2(0.272,0.603),
				Vector2(0.389,0.603),Vector2(0.389,0.381)])
			var inset := PackedVector2Array([Vector2(0.430,0.389),Vector2(0.430,0.600),
				Vector2(0.395,0.640),Vector2(0.280,0.640),Vector2(0.280,0.611),
				Vector2(0.397,0.611),Vector2(0.397,0.389)])
			var cap := PackedVector3Array()
			for k: int in range(7):
				var n := (k+1)%7
				var a := Vector3(corner[k].x*x,LINING,corner[k].y*z)
				var b := Vector3(corner[n].x*x,LINING,corner[n].y*z)
				var e := Vector3(inset[k].x*x,LINING+0.045,inset[k].y*z)
				var f := Vector3(inset[n].x*x,LINING+0.045,inset[n].y*z)
				cap.append(e)
				var raise := Vector3.UP*0.035
				_tool.set_uv2(Vector2(Finish.BRASS,0.69))
				if x*z>0: _face(a,b,b+raise,a+raise)
				else: _face(b,a,a+raise,b+raise)
				_tool.set_uv2(Vector2(Finish.BRASS,1.29))
				if x*z>0: _face(a+raise,b+raise,f,e)
				else: _face(b+raise,a+raise,e,f)
			_tool.set_uv2(Vector2(Finish.BRASS,0.92))
			_tool.set_normal(Vector3.UP)
			for k: int in [0,1,5,0,5,6,1,2,5,2,3,5,3,4,5]:
				_tool.add_vertex(cap[k])
			for offset: Vector2 in [Vector2(0.414,0.414),Vector2(0.413,0.591),Vector2(0.302,0.625)]:
				_pin(flat,Vector3(x*offset.x,LINING+0.045,z*offset.y),0.013)
	var tray := _attach(parent,"DrawPile" if side < 0 else "DiscardPile",Vector3(side*PILE_X,LEATHER_Y,PILE_Z),-side*PILE_YAW)
	# Scale from the point of contact with the leather. Leaves, stops,
	# liner and upper card all inherit the same transform.
	tray.scale = Vector3.ONE*TRAY_SCALE
	var stack := MeshInstance3D.new()
	stack.name = "Leaves"
	stack.material_override = _finish
	tray.add_child(stack)
	_stacks.append(stack)
	var back := Node3D.new()
	back.name = "UpperCard"
	stack.add_child(back)
	_covers.append(back)
	back.rotation.x = -PI/2.0
	back.scale = Vector3.ONE*PILE_SCALE
	return back

# Keep the two trays and their fittings. Only rebuild paper when Table
# publishes a new count. No duplicate offer, hold or rejection rules here.
func display(draw: int,discard: int) -> void:
	var counts := Vector2i(maxi(draw,0),maxi(discard,0))
	for i: int in range(2):
		if counts[i] == shown[i]:
			continue
		shown[i] = counts[i]
		var stack := _stacks[i]
		stack.visible = counts[i]>0
		heights[i] = LINING*TRAY_SCALE
		if not stack.visible:
			stack.mesh = null
			continue
		_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var limit := mini(counts[i],64)
		var height := LINING
		for leaf: int in range(limit):
			var phase := leaf+0.43*i
			# Keep the first few leaves inside the brass stops. A slight
			# shear and twist makes the upper signatures individually visible.
			var lift := smoothstep(0.102,0.173,height)
			var yaw := (0.003+0.017*lift)*sin(phase*1.81)
			var shear := (0.003+0.009*lift)*sin(phase*0.91)
			var layer := Transform3D(Basis(Vector3.UP,yaw),Vector3(shear,0,cos(phase*1.61)*(0.009+0.012*lift)))
			var top := leaf==limit-1
			if top:
				layer = Transform3D.IDENTITY
			var h := 0.010 if leaf<6 else 0.0043
			var stock := Finish.EDGE if leaf%6==3 or top else Finish.PAPER
			_plate(layer,height,Vector2(1.03,1.57)*PILE_SCALE,h,0.030,h*0.23,stock,0.95+0.11*sin(phase*1.94)+0.055*cos(phase*0.57))
			height += h
		stack.mesh = _tool.commit()
		_tool.clear()
		_covers[i].position.y = height+0.0018
		heights[i] = height*TRAY_SCALE

const FINISH_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform vec2 lanterns = vec2(0.0,1.0);
varying vec3 local_p;
varying vec2 finish;
varying vec3 axis;
float hash21(vec2 p){
	vec3 a=fract(p.xyx*vec3(0.1031,0.1030,0.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float grain(vec2 p){
	vec2 i=floor(p);
	vec2 w=smoothstep(vec2(0),vec2(1),fract(p));
	return mix(mix(hash21(i),hash21(i+vec2(1,0)),w.x),mix(hash21(i+vec2(0,1)),hash21(i+vec2(1)),w.x),w.y);
}
void vertex(){
	local_p=VERTEX;
	axis=MODEL_NORMAL_MATRIX*NORMAL;
	finish=UV2;
}
void fragment(){
	vec2 p=vec2(local_p.x+0.71*local_p.z,local_p.y-0.66*local_p.z);
	float wear=grain(p*18.0);
	float pits=grain(p*69.0);
	float lit=clamp(0.48+0.38*axis.y+0.17*axis.z,0.0,1.0);
	float rim=1.0-abs(dot(NORMAL,VIEW));
	float v=finish.y;
	vec3 color;
	float lustre=0.0;
	if(finish.x<0.5){
		float lines=grain(vec2(p.x*3.7,p.y*81.0+1.63*grain(p*3.04)));
		color=vec3(0.32,0.145,0.076)*(0.51+0.57*lines+0.27*wear);
	}else if(finish.x<1.5){
		lustre=0.68;
		color=mix(vec3(0.31,0.13,0.055),vec3(0.84,0.53,0.23),0.17+0.56*wear+0.19*pits);
		color+=vec3(0.28,0.17,0.085)*pow(lit,5.0);
	}else if(finish.x<2.5){
		// A pressed waning moon in the lining, visible only in an empty well.
		vec2 st=local_p.xz;
		float r=length(st);
		float aa=max(fwidth(r)*0.58,0.002);
		float crescent=max(r-0.179,0.153-length(st-vec2(0.071,-0.043)));
		float blind=1.0-smoothstep(-aa,aa,crescent);
		float foil=1.0-smoothstep(0.004,0.004+aa,abs(r-0.238));
		float a=atan(st.y,st.x+0.0001);
		float stars=abs(r-0.287)+0.162*abs(sin(a*6.0));
		foil+=1.0-smoothstep(0.018,0.018+aa,stars);
		float shade=1.0-smoothstep(0.29,0.441,max(abs(st.x),abs(st.y)-0.21));
		color=vec3(0.205,0.038,0.050)*(0.36+0.64*shade)*(0.69+0.33*wear+0.21*pits);
		vec2 hem=abs(st)-vec2(0.316,0.526);
		float welt=length(max(hem,vec2(0.0)))+min(max(hem.x,hem.y),0.0);
		float thread=1.0-smoothstep(0.003,0.004+aa,abs(welt-0.048));
		float pleat=grain(st*vec2(8.0,48.0)+wear*0.65);
		color*=0.82+0.36*pleat;
		color+=vec3(0.316,0.149,0.053)*thread*(0.46+0.47*wear);
		color+=vec3(0.41,0.238,0.093)*(0.74*blind+0.91*foil)*(0.55+0.45*wear);
		// A lunar calendar is visible in the vacant lining.
		float ray=abs(sin(a*12.0));
		float bevel=1.0-smoothstep(0.007,0.012+aa,abs(r-0.281));
		float hour=1.0-smoothstep(0.018,0.019+aa,abs(r-0.260)+0.084*ray);
		float pearl=1.0-smoothstep(0.018,0.024+aa,length(st-vec2(0.105,-0.052)));
		vec2 tuft=abs(st)-vec2(0.252,0.441);
		float corner=abs(tuft.x)+abs(tuft.y);
		float braid=1.0-smoothstep(0.005,0.009+aa,abs(corner-0.061));
		float spur=1.0-smoothstep(0.016,0.021+aa,abs(r-0.393)+abs(st.x)*0.66);
		color+=vec3(0.53,0.314,0.123)*(bevel*0.68+hour+pearl+braid+spur)*(0.58+0.46*wear);
		color+=vec3(0.24,0.022,0.014)*pleat*shade;
		lustre=0.16+0.29*blind;
	}else if(finish.x<3.5){
		// The paper stays matte. The worn leaf survives on the bevels
		// and at the two protected ends of the fore-edge.
		float run=local_p.x+local_p.z;
		float edge_age=grain(vec2(run*8.4+0.34*wear,local_p.y*16.0));
		float tips=smoothstep(0.21,0.38,abs(local_p.x));
		float laid=grain(vec2(run*3.9,local_p.y*104.0));
		float life=smoothstep(0.35,0.77,edge_age+0.18*tips);
		float gild=life*(0.11+0.35*tips+0.41*abs(axis.y));
		float foot=smoothstep(0.059,0.145,local_p.y);
		vec3 fibre=mix(vec3(0.455,0.296,0.173),vec3(0.925,0.763,0.49),laid);
		float bevel=smoothstep(0.15,0.8,abs(axis.y));
		fibre*=0.86+0.21*bevel+0.18*life;
		color=mix(fibre,vec3(0.69,0.382,0.114),gild);
		color*=(0.72+0.28*foot)*(0.84+0.19*wear+0.08*pits);
		lustre=0.39*gild;
	}else if(finish.x<4.5){
		color=vec3(0.36,0.155,0.059)*(0.67+0.62*wear);
	}else{
		color=vec3(0.103,0.066,0.059)*(0.79+0.46*wear);
	}
	if(finish.x>2.5&&finish.x<4.5){
		float w=local_p.x+0.21*local_p.y;
		float tip=1.0-smoothstep(0.051,0.093,abs(abs(w)-0.277));
		float bind=1.0-smoothstep(0.004,0.011,abs(abs(w)-0.215));
		float mark=abs(w)+0.89*abs(local_p.y-0.179);
		float lozenge=1.0-smoothstep(0.006,0.011,abs(mark-0.057));
		float accent=clamp(0.73*tip+bind+lozenge,0.0,1.0)*smoothstep(0.49,0.57,abs(local_p.z));
		color=mix(color,vec3(0.742,0.436,0.117)*(0.61+wear*0.49),accent);
		lustre+=0.32*accent;
	}
	color*=v;
	float paper=step(2.5,finish.x)*(1.0-step(4.5,finish.x));
	vec3 bay=mix(vec3(0.065,0.098,0.149),vec3(0.24,0.061,0.019)*lanterns.y,lanterns.x);
	vec3 reflected=bay*(0.23+0.77*abs(axis.x))*lustre*(0.37+0.63*wear);
	ALBEDO=color*mix(0.63,0.53,paper);
	EMISSION=color*(0.30+0.46*lit+0.28*rim*lustre)*(1.0-0.17*paper)+reflected;
	METALLIC=lustre;
	SPECULAR=0.16+0.22*lustre;
	ROUGHNESS=0.77-0.42*lustre+0.11*pits;
}
"""

# The round tabletop used to run through the dealer and the back of his
# chair. Shorten only the rear sector. All layers use the same radial
# ratio, including the raised leaves, stitches, skirt and solid core.
static func _rear(p: Vector3) -> Vector3:
	var radius := Vector2(p.x,p.z).length()
	if radius == 0.0:
		return p
	var scale_xz := 1.0 - 0.31*smoothstep(0.45,1.0,-p.z/radius)
	return Vector3(p.x*scale_xz,p.y,p.z*scale_xz)


# Fit once in rest space. Keep UVs, skinning, sharp edges and materials.
# The inverse transpose takes the normals through the same local bend.
static func fit_surface(source: Mesh, shape: Callable) -> ArrayMesh:
	var fitted := ArrayMesh.new()
	const H := 0.001
	for surface in source.get_surface_count():
		var data := source.surface_get_arrays(surface)
		var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
		var tangents: PackedFloat32Array = data[Mesh.ARRAY_TANGENT]
		for i in points.size():
			var p := points[i]
			var q: Vector3 = shape.call(p)
			if p == q:
				continue
			var frame := Basis((shape.call(p+Vector3.RIGHT*H)-q)/H,
				(shape.call(p+Vector3.UP*H)-q)/H,
				(shape.call(p+Vector3.BACK*H)-q)/H)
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
		fitted.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		fitted.surface_set_material(surface,source.surface_get_material(surface))
		if source is ArrayMesh:
			fitted.surface_set_name(surface,source.surface_get_name(surface))
	return fitted


static func fit_rear(part: MeshInstance3D) -> void:
	part.mesh = fit_surface(part.mesh,_rear)


# The radial profile is in world metres. UV2 records the finish and the
# value of each cut. The inset disk and the drape tuck under its returns.
# All flutes and leaves share the moulding surface. Cache only geometry,
# since the hall and the road have independent light and time.
static var _turned: Mesh

func rim(parent: Node3D) -> void:
	var lip := MeshInstance3D.new()
	lip.name = "TurnedRim"
	if _turned == null:
		_turned = fit_surface(_turn(),_rear)
	lip.mesh = _turned
	_rim_finish = edge_material(false)
	lip.material_override = _rim_finish
	parent.add_child(lip)

# Lenticular cut with a spine. A pair of dark slopes either side of the
# raised ridge lets the nearest light pick out one arris at a time.
func _leaf(theta: float, span: float, seat: float, bow: float, breadth: float, top: bool) -> void:
	var prev := PackedVector3Array()
	var radius := 4.18 if top else 4.317
	for i in 8:
		var u := i/7.0
		var swell := sin(PI*u)
		var phase := theta+span*u/radius
		var r := Vector3(cos(phase),0,sin(phase))
		var width := breadth*(0.08+0.92*swell)*(1.22-0.39*u)
		var row := PackedVector3Array()
		for k in 5:
			var offset := seat+bow*swell+width*(k-2)*0.5
			var cut: float = [-0.002,0.008,0.018,0.010,-0.002][k]
			cut *= (0.19+0.81*swell)*(0.68 if top else 1.0)
			if top:
				row.append(r*(radius+offset)+Vector3.UP*(1.1085+0.132*offset+cut))
			else:
				row.append(r*(radius+cut)+Vector3.UP*(0.87-offset))
			if i>0 and k>0:
				var tint: float = [0.0,0.37,1.46,0.97,0.49][k]
				_tool.set_uv2(Vector2(3,tint*(0.71+0.29*swell)))
				_face(prev[k-1],prev[k],row[k],row[k-1])
		prev = row

func _leaves() -> void:
	# Side panels terminate short of the peened metal rosettes. The
	# smaller pair on the horizontal lip flanks the brass witness line.
	for i in 32:
		var angle := (i+0.5)*TAU/32.0
		var ray := Vector3(cos(angle),0,sin(angle))
		var frame := Transform3D(Basis(Vector3.UP.cross(ray),PI*0.5),ray*4.316+Vector3.UP*0.87)
		_pin(frame,Vector3.ZERO,0.023)
		for sign_y: float in [-1.0,1.0]:
			_leaf(angle-0.312/4.317,0.624,0.0,0.040*sign_y,0.018,false)
			for x: float in [-0.182,0.027]:
				_leaf(angle+x/4.317,0.155,0.0,0.014*sign_y,0.012,false)
			for x: float in [-0.388,0.02]:
				_leaf(angle+x/4.18,0.368,0.0,0.020*sign_y,0.015,true)

func _turn() -> Mesh:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profile := PackedVector4Array([
		Vector4(4.069,1.054,0,0.42),Vector4(4.075,1.086,0,0.48),
		Vector4(4.086,1.097,1,0.96),Vector4(4.103,1.097,1,1.16),
		Vector4(4.113,1.085,1,0.47),Vector4(4.125,1.085,0,0.36),
		Vector4(4.146,1.104,0,1.07),Vector4(4.212,1.113,0,1.20),
		Vector4(4.223,1.105,0,0.65),Vector4(4.233,1.105,1,0.94),
		Vector4(4.247,1.117,1,1.29),Vector4(4.269,1.117,1,1.07),
		Vector4(4.284,1.103,1,0.68),Vector4(4.293,1.089,0,0.51),
		Vector4(4.328,1.084,0,1.34),Vector4(4.356,1.064,0,1.25),
		Vector4(4.368,1.036,0,1.14),Vector4(4.368,1.016,0,0.87),
		Vector4(4.347,0.995,0,0.54),Vector4(4.341,0.984,1,0.78),
		Vector4(4.353,0.967,1,1.24),Vector4(4.353,0.958,1,0.89),
		Vector4(4.317,0.938,0,0.47),Vector4(4.317,0.801,0,0.91),
		Vector4(4.343,0.779,0,0.61),Vector4(4.353,0.762,1,0.86),
		Vector4(4.347,0.749,1,1.09),Vector4(4.312,0.715,0,0.88),
		Vector4(4.027,0.715,0,0.45)])
	for j: int in range(240):
		var a := Vector3(cos(TAU*j/240),0,sin(TAU*j/240))
		var b := Vector3(cos(TAU*(j+1)/240),0,sin(TAU*(j+1)/240))
		for k: int in range(1,profile.size()):
			var start := profile[k-1]
			var end := profile[k]
			_tool.set_uv2(Vector2(end.z,end.w))
			_face(a*start.x+Vector3.UP*start.y,a*end.x+Vector3.UP*end.y,
				b*end.x+Vector3.UP*end.y,b*start.x+Vector3.UP*start.y)
	# A rosette washer, dark rebate and peened head at each joint.
	for j: int in range(32):
		var theta := TAU*j/32.0
		var radial := Vector3(cos(theta),0,sin(theta))
		var frame := Transform3D(Basis(Vector3.UP.cross(radial),PI*0.5),radial*4.314+Vector3.UP*0.871)
		for k: int in range(16):
			var a := Vector3.RIGHT.rotated(Vector3.UP,TAU*k/16)
			var b := Vector3.RIGHT.rotated(Vector3.UP,TAU*(k+1)/16)
			var ra := 0.077 if k%2==0 else 0.052
			var rb := 0.129-ra
			_tool.set_uv2(Vector2(1,0.64+0.38*(k%2)))
			_face(frame*(a*ra),frame*(a*0.035+Vector3.UP*0.017),
				frame*(b*0.035+Vector3.UP*0.017),frame*(b*rb))
		_pin(frame,Vector3.UP*0.013,0.037)
	_leaves()
	_binding()
	_tool.index()
	var cast := _tool.commit()
	_tool.clear()
	return cast

# Waxed thread sinks below the leather at both ends of each span.
# Its entire cross section lives inside the outer two tooling lines.
func _binding() -> void:
	const COUNT := 216
	for j: int in range(COUNT):
		var prev := PackedVector3Array()
		var variation := 0.86+0.11*sin(j*7.31)+0.07*cos(j*31.01)
		for step: int in range(5):
			var u := step*0.25
			var theta := TAU*(j+0.106+0.79*u)/COUNT
			var radial := Vector3(cos(theta),0,sin(theta))
			var crown := sin(PI*u)
			var anchor := radial*(4.296/1.078+0.012*(u-0.5))+Vector3.UP*(1.078+0.013*crown)
			var row := PackedVector3Array()
			for k: int in range(5):
				var angle := PI*k*0.25
				var point := anchor+radial*(0.010*cos(angle))+Vector3.UP*0.007*sin(angle)
				row.append(point)
				if step>0 and k>0:
					_tool.set_uv2(Vector2(2,variation*(0.70+0.30*crown)))
					_face(prev[k-1],row[k-1],point,prev[k])
			prev=row

const WOOD := """
// Shared world-space figure for the table, turned rim and hand-cut leaves.
// Store relative brightness in alpha so roughness follows open pores.
uniform vec3 firelight = vec3(0.0);
uniform vec4 omens;
// Small historical marks are fixed in table space. The upper player's
// edge is rubbed smooth while the far side is darkened with old oil.
vec3 scars(vec3 wood,vec3 pt,float a,float footprint,float fleck){
	float r=length(pt.xz);
	float front=smoothstep(-0.85,2.02,pt.z);
	wood*=mix(vec3(0.78,0.78,0.85),vec3(1.09,1.06,1.0),front);
	float width=min(0.015,footprint);
	// Knife tallies, with an oblique fifth stroke. Only a few sections.
	float run=fract(a*5.09295818)-0.50;
	float segment=mod(floor(a*5.09295818),32.0);
	float mark=step(0.62,fract(segment*0.3511+0.11));
	float v=(r>4.10?r-4.33:r-3.75)-max(0.0,1.04-pt.y)*0.75;
	float u=(run-0.211)*0.81+v*0.24;
	float slash=abs(fract(u*23.6)-0.5)*0.042;
	float tally=max(slash,max(abs(v)-0.044,abs(u)-0.083));
	tally=min(tally,max(abs(v+u*0.42),abs(u)-0.092));
	float cut=(1.0-smoothstep(0.002,0.006+width,tally))*mark;
	float scar=abs(tally-0.009);
	wood*=1.0-0.84*cut;
	wood+=vec3(0.18,0.105,0.035)*mark*(1.0-smoothstep(0.001,0.004+width,scar))*fleck;
	// Two displaced maker's marks, a crescent and a forked staff.
	// They belong to particular boards, never to a card or a future result.
	if(segment==8.0 || segment==30.0 || segment==16.0){
		vec2 sig=vec2(0.81*run+0.23,v+0.073);
		float moon=max(abs(length(sig)-0.062),sig.x+0.007);
		float hollow=max(abs(length(sig-vec2(0.038,0.0))-0.074),sig.x+0.007);
		float fork=min(max(abs(sig.x),abs(sig.y)-0.058),
			max(abs(sig.y-0.010-abs(sig.x)),abs(sig.x)-0.046));
		float rune=segment==8.0?fork:min(moon,hollow);
		wood*=1.0-0.82*(1.0-smoothstep(0.002,0.009+width,rune));
		wood+=vec3(0.17,0.086,0.037)*fleck*(1.0-smoothstep(0.0,0.005+width,abs(rune-0.012)));
	}
	// A broken, gold-filled repair wanders across the grain and down the lip.
	float vein=run*0.81+0.141+0.34*v+0.011*sin(v*97.0+segment)+0.007*sin(v*176.0+0.5*segment);
	float branch=vein-0.073+abs(v)*0.84;
	float crack=min(abs(vein),abs(branch)+max(abs(v)-0.081,0.0));
	float split=1.0-smoothstep(0.002,0.007+width,crack);
	float joint=1.0-smoothstep(0.0,0.004,abs(run)-0.44);
	float seam=step(0.72,fract(segment*0.736+0.42));
	wood*=1.0-0.71*seam*(1.0-smoothstep(0.004,0.013+width,crack));
	wood+=vec3(0.74,0.417,0.143)*seam*split*smoothstep(0.16,0.65,fleck);
	float trace=split*(0.32+0.68*joint)*smoothstep(0.04,0.46,fleck);
	wood+=vec3(0.81,0.018,0.003)*trace*omens.x*(0.31+1.36*omens.y);
	return wood;
}

float oak_noise(vec2 v){
	vec2 j=floor(v);
	vec2 t=fract(v);
	t=t*t*(3.0-2.0*t);
	vec4 n=vec4(j.x+j.y*91.0)+vec4(0.0,1.0,91.0,92.0);
	n=fract(n*0.1031);
	n*=n+33.33;
	n=fract(n*(n+n));
	return mix(mix(n.x,n.y,t.x),mix(n.z,n.w,t.x),t.y);
}
vec4 oak(vec3 pt,float angle,float footprint){
	float radius=length(pt.xz);
	float sector=angle*5.09295818;
	float idx=mod(floor(sector),32.0);
	float seed=fract(0.5747*idx+0.01*idx*idx+0.21);
	float u=fract(sector);
	float x=(u-0.5)*0.808;
	// Run the figure over the corner rather than stretching it vertically.
	float y=radius-3.82+max(0.0,1.06-pt.y)*0.88;
	float fine=1.0-smoothstep(0.003,0.014,footprint);
	float mid=1.0-smoothstep(0.009,0.028,footprint);
	vec2 knot=vec2((x+0.23-0.51*seed)*0.52,y-0.105+0.29*seed);
	float hole=length(knot);
	float knot_gain=smoothstep(0.27,0.59,seed);
	float knot_curve=exp(-hole*hole*66.0)*knot_gain;
	float bend=oak_noise(vec2(2.4*x+idx,3.5*y));
	float w=y+0.043*bend+0.046*x*(seed-0.4)+0.019*sin(x*6.8+idx)
		+0.085*knot_curve*clamp(knot.y*20.0,-1.0,1.0);
	float flow=oak_noise(vec2(5.25*x+idx*12.0,w*31.0));
	float section=w*25.0+0.29*flow+0.31*bend+seed;
	float ring=0.5+0.5*cos(6.283185*section);
	float late=pow(ring,5.0)*mid;
	float strand=oak_noise(vec2(11.0*x+idx*7.53,w*161.0+flow));
	float pores=oak_noise(vec2(43.0*x+idx,w*242.0+2.6*flow));
	float hair=fine*(0.35*(strand-0.5)-0.19*smoothstep(0.64,0.92,pores));
	float grade=0.23+0.22*seed+0.51*flow+0.28*(bend-0.5)+hair-0.34*late;
	grade-=knot_gain*(1.0-smoothstep(0.009,0.042,hole));
	vec3 body=mix(vec3(0.076,0.027,0.019),vec3(0.364,0.159,0.072),clamp(grade,0.0,1.0));
	float split=abs(y-0.53*seed+0.05+0.021*bend+0.005*flow);
	float check=(1.0-smoothstep(0.0008,0.0033+0.44*footprint,split))*mid;
	float seam=min(u,1.0-u);
	body*=1.0-0.67*check*smoothstep(0.04,0.31,abs(x));
	body*=0.41+0.59*smoothstep(0.0,0.011+footprint,seam);
	body+=vec3(0.092,0.051,0.021)*mid*(1.0-smoothstep(0.0,0.006,abs(u-0.013)));
	return vec4(body,grade);
}
// The three terms correspond to the tall, rear and front wicks. Only
// evaluate the moving reflection in the candle quadrant.
vec3 amber_pool(vec3 pos,vec3 normal,vec3 eye,float polish){
	vec3 result=vec3(0.0);
	vec3 v=pos-vec3(3.59,1.086,-0.41);
	float d2=dot(v,v);
	if(d2<3.24 && firelight.x>0.0){
		vec3 bounce=reflect(-eye,normal);
		vec3 light_pos[3]={vec3(-0.119,0.89,-0.104),vec3(0.179,0.64,-0.047),vec3(-0.05,0.45,0.183)};
		for(int i=0;i<3;i++){
			vec3 ray=light_pos[i]-v;
			ray.y-=omens.z*vec3(0.29,0.176,0.107)[i];
			vec3 dir=normalize(ray);
			float diffuse=max(0.0,dot(normal,dir));
			float glint=pow(max(0.0,dot(bounce,dir)),14.0+23.0*polish);
			float falloff=firelight[i]/(1.0+dot(ray,ray)*3.91);
			result+=falloff*(vec3(0.45,0.181,0.048)*diffuse+vec3(0.91,0.54,0.163)*glint*polish);
		}
		result*=1.0-smoothstep(1.15,3.24,d2);
	}
	return result;
}
"""

func edge_material(metal: bool) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = """
shader_type spatial;
""" + WOOD + """
uniform bool brass;
uniform vec2 lanterns = vec2(0.0,1.0);
varying vec2 cut;
varying vec3 p;
varying vec3 axis;
float hash_at(vec2 v){
	vec3 a=fract(v.xyx*vec3(0.1031,0.1030,0.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float mottling(vec2 p0){
	vec2 i=floor(p0);
	vec2 w=smoothstep(vec2(0),vec2(1),fract(p0));
	return mix(mix(hash_at(i),hash_at(i+vec2(1,0)),w.x),mix(hash_at(i+vec2(0,1)),hash_at(i+vec2(1)),w.x),w.y);
}
void vertex(){
	p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	axis=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	cut=UV2;
}
void fragment(){
	float a=atan(p.z,p.x+0.0001);
	vec2 q=vec2(4.55*a,p.y+0.21*length(p.xz));
	float stain=mottling(q*vec2(5.0,21.0));
	float chips=mottling(q*vec2(69.0,111.0));
	float polish=0.44+0.35*stain+0.26*chips;
	float coverage=max(fwidth(p.y),fwidth(length(p.xz)));
	float pool=0.64+0.25*cos(6.0*a+0.89)+0.13*cos(11.0*a-0.51);
	float band=pow(0.5+0.5*cos(5.0*a-0.53),14.0);
	float ridge=pow(0.5+0.5*cos(3.0*a+0.28),8.0);
	float high=clamp(0.5+0.5*axis.y,0.0,1.0);
	float weight=cut.y>0.0?cut.y:1.0;
	float radial=length(p.xz);
	vec3 view_dir=normalize(CAMERA_POSITION_WORLD-p);
	vec3 half_dir=normalize(view_dir+normalize(vec3(sign(p.x)*3.25,3.84,-1.25)-p));
	float sparkle=pow(max(dot(half_dir,axis),0.0),36.0);
	float incidence=pow(1.0-clamp(abs(dot(NORMAL,VIEW)),0.0,1.0),2.0);
	// Two narrow reflections from the windows break up the long brass lip.
	vec3 reflected=reflect(-view_dir,axis);
	vec3 opening=normalize(vec3(sign(p.x)*6.18,2.62,-5.95)-p);
	float bay=pow(max(0.0,dot(reflected,opening)),12.0);
	vec3 tint=mix(vec3(0.14,0.225,0.346),vec3(0.47,0.11,0.032)*lanterns.y,lanterns.x);
	if(cut.x>1.5 && cut.x<2.5){
		float twist=0.5+0.5*cos(216.0*a*2.0+1.6*axis.y);
		vec3 flax=vec3(0.52,0.284,0.132)*weight*(0.71+0.22*twist+0.14*stain);
		ALBEDO=flax*0.78;
		EMISSION=flax*(0.38+0.27*high)+tint*bay*0.16;
		METALLIC=0.0;
		ROUGHNESS=0.77;
	}else if(brass||(cut.x>0.5 && cut.x<1.5)){
		// Glancing warm light runs across the high spots of the rolled lip.
		float rim=pow(1.0-clamp(abs(dot(NORMAL,VIEW)),0.0,1.0),2.0);
		float bright=0.11+0.27*high+0.24*rim+0.35*pow(high,9.0)+0.93*band*(0.28+0.72*high);
		float age=smoothstep(0.47,0.81,stain+0.27*chips);
		vec3 amber=mix(vec3(0.46,0.185,0.064),vec3(0.90,0.562,0.246),age)*polish;
		float tarnish=0.74+0.22*age+0.062*chips;
		// Recesses keep green oxide while the lip is polished by hands.
		float oxide=clamp(1.03-polish,0.0,1.0)*smoothstep(0.22,0.63,stain+chips*0.17);
		// Polished witness line along the most handled brass arris.
		float rubbed=smoothstep(4.235,4.254,radial)*(1.0-smoothstep(4.264,4.279,radial));
		amber+=vec3(0.17,0.145,0.096)*rubbed*(0.55+0.45*chips);
		amber=mix(amber,vec3(0.062,0.099,0.073),0.69*oxide)*weight*tarnish;
		amber*=1.0-omens.z*(0.16+0.25*oxide);
		bright=bright/(1.0+0.46*bright);
		ALBEDO=amber*0.63;
		EMISSION=amber*bright*pool+vec3(0.25,0.135,0.073)*rim*chips+vec3(0.19,0.17,0.19)*ridge*polish*high;
		EMISSION+=vec3(0.37,0.214,0.091)*sparkle*polish*weight+tint*bay*polish;
		EMISSION*=0.74+0.081*lanterns.y-0.24*oxide;
		// A low reflection catches the rosette facets below the rolled lip.
		float boss=1.0-smoothstep(0.055,0.092,abs(p.y-0.87));
		float flank=0.5+0.5*dot(axis,normalize(vec3(-0.71,0.56,0.45)));
		EMISSION+=vec3(0.32,0.019,0.006)*omens.y*(0.35+0.61*high);
		EMISSION+=boss*amber*(0.11+0.64*flank*flank)*tarnish;
		METALLIC=0.71;
		ROUGHNESS=0.38+0.26*(1.0-polish)+0.11*oxide;
	}else{
		vec4 timber=oak(p,a,coverage);
		float leaf=step(2.5,cut.x);
		float field=(1.0-smoothstep(0.052,0.078,abs(p.y-0.87)))*smoothstep(4.29,4.31,radial);
		float bed=1.0-smoothstep(0.042,0.061,abs(radial-4.18));
		float dim=(1.0-leaf)*max(field,bed)*0.56;
		float wear=clamp(0.63*timber.a+0.27*stain+0.14*chips,0.0,1.0);
		vec3 walnut=timber.rgb*weight*(1.0-dim);
		float facet=leaf*(0.34+0.66*max(0.0,dot(axis,normalize(vec3(-0.4,1.0,0.37)))));
		walnut+=vec3(0.132,0.062,0.027)*facet*weight*(0.71+0.43*wear);
		walnut*=1.0-0.16*leaf;
		walnut=scars(walnut,p,a,coverage,stain);
		walnut+=vec3(0.51,0.014,0.004)*leaf*omens.x*(0.15+0.91*omens.y)*weight;
		ALBEDO=walnut*0.66;
		EMISSION=walnut*(0.58+0.33*pool+0.31*high+0.19*band);
		EMISSION+=tint*bay*(0.28+0.26*wear);
		EMISSION+=vec3(0.40,0.247,0.123)*(0.56*sparkle+0.15*incidence)*(0.34+0.69*wear)*weight;
		METALLIC=0.02;
		ROUGHNESS=0.57+0.11*stain-0.25*wear;
	}
	float glaze=clamp(1.06-ROUGHNESS+0.49*METALLIC,0.0,1.0);
	EMISSION+=amber_pool(p,axis,view_dir,glaze)*(0.55+0.52*glaze)*polish*weight;
}
"""
	mat.set_shader_parameter("brass",metal)
	return mat
