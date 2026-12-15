extends RefCounted
## Small fittings for the fixed QA camera. Batch the stepped mouldings,
## pins and individual card edges so each object needs just one surface.
enum Finish { WALNUT, BRASS, VELVET, PAPER, EDGE, HORN }
const PILE_X := 2.39
const PILE_Z := 2.41
const PILE_YAW := 0.10
const PILE_SCALE := 0.745
const TRAY := Vector2(0.904,1.324)
const LEATHER_Y := 1.086
const BACK_Y := 0.247
const SHEETS := 18
var _tool := SurfaceTool.new()
var _finish := ShaderMaterial.new()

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

func pile(parent: Node3D, side: float) -> MeshInstance3D:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var flat := Transform3D.IDENTITY
	# A shallow rebate and four pins replace the projecting square gold slab.
	_plate(flat,0.0,TRAY,0.036,0.066,0.014,Finish.HORN)
	_plate(flat,0.036,TRAY-Vector2.ONE*0.018,0.019,0.056,0.008,Finish.BRASS,0.82)
	_plate(flat,0.055,TRAY-Vector2.ONE*0.046,0.012,0.047,0.005,Finish.HORN)
	for x: float in [-1.0,1.0]:
		for z: float in [-1.0,1.0]:
			_pin(flat,Vector3(x*0.398,0.067,z*0.607),0.019)
	# Fixed visual height, like the original presentation. Live counts stay in Table.
	var h := (BACK_Y-0.069)/SHEETS
	for i: int in range(SHEETS):
		var phase := i+side*0.43
		var sheet := Transform3D(Basis(Vector3.UP,sin(phase*1.81)*0.011),Vector3(sin(phase)*0.006,0,cos(phase*1.61)*0.008))
		if i == SHEETS-1:
			sheet = flat
		var stock := Finish.EDGE if i%5 == 1 or i == SHEETS-1 else Finish.PAPER
		_plate(sheet,0.067+i*h,Vector2(1.03,1.57)*PILE_SCALE,h+0.0003,0.029,0.0028,stock,0.70+0.24*sin(phase*1.94))
	return _attach(parent,"DrawPile" if side < 0 else "DiscardPile",Vector3(side*PILE_X,LEATHER_Y,PILE_Z),-side*PILE_YAW)

const FINISH_SHADER := """
shader_type spatial;
render_mode cull_disabled;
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
		float shade=smoothstep(0.44,0.69,abs(local_p.x));
		color=vec3(0.235,0.032,0.052)*(0.28+0.72*shade)*(0.63+0.32*wear+0.21*pits);
	}else if(finish.x<3.5){
		color=vec3(0.61,0.377,0.201)*(0.6+0.33*wear+0.26*pits);
	}else if(finish.x<4.5){
		color=vec3(0.185,0.079,0.047);
	}else{
		color=vec3(0.103,0.066,0.059)*(0.79+0.46*wear);
	}
	color*=v;
	ALBEDO=color*0.63;
	EMISSION=color*(0.34+0.50*lit+0.31*rim*lustre);
	METALLIC=lustre;
	SPECULAR=0.16+0.22*lustre;
	ROUGHNESS=0.77-0.42*lustre+0.11*pits;
}
"""

func edge_material(metal: bool) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = """
shader_type spatial;
uniform bool brass;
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
}
void fragment(){
	float a=atan(p.z,p.x+0.0001);
	vec2 q=vec2(4.55*a,p.y+0.21*length(p.xz));
	float stain=mottling(q*vec2(5.0,21.0));
	float chips=mottling(q*vec2(69.0,111.0));
	float polish=0.44+0.35*stain+0.26*chips;
	float pool=0.67+0.33*cos(6.0*a+0.89);
	float high=clamp(0.5+0.5*axis.y,0.0,1.0);
	if(brass){
		// Glancing warm light runs across the high spots of the rolled lip.
		float rim=pow(1.0-clamp(abs(dot(NORMAL,VIEW)),0.0,1.0),2.0);
		float bright=0.15+0.32*high+0.38*rim+0.42*pow(high,9.0);
		vec3 amber=vec3(0.74,0.41,0.155)*polish;
		ALBEDO=amber*0.63;
		EMISSION=amber*bright*pool+vec3(0.17,0.117,0.068)*rim*chips;
		METALLIC=0.71;
		ROUGHNESS=0.31+0.27*(1.0-polish);
	}else{
		float veins=mottling(q*vec2(2.7,104.0)+1.37*stain);
		vec3 walnut=vec3(0.273,0.122,0.062)*(0.58+0.61*veins)*polish;
		ALBEDO=walnut*0.71;
		EMISSION=walnut*(0.38+0.3*pool+0.33*high);
		METALLIC=0.03;
		ROUGHNESS=0.56+0.16*stain;
	}
}
"""
	mat.set_shader_parameter("brass",metal)
	return mat
