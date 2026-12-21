extends RefCounted
## Perspective construction jig for the seated 1280x720 shot. Dimensions are
## measured on a plane normal to the camera. Relief is positive toward us.
const FOCAL := 360.0 / tan(PI / 8.0)
const CENTER := Vector2(640,360)
const TIMBER := 0
const VELVET := 1
const WING := 2
const BRAID := 3
const REED := 4
const METAL := 5
const LENS := 6
const TASSEL := 7
const WALL := 8
const ROPE := 9
var _st := SurfaceTool.new()
var _origin := CENTER


func begin(origin := CENTER) -> void:
	_origin = origin
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)


func finish(parent: Node3D, label: String, distance: float, material: Material) -> MeshInstance3D:
	_st.index()
	var model := MeshInstance3D.new()
	model.name = label
	model.mesh = _st.commit()
	model.material_override = material
	model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model.extra_cull_margin = 0.3
	var unit := distance/FOCAL
	model.scale = Vector3.ONE*unit
	model.position = Vector3((_origin.x-640.0)*unit,(360.0-_origin.y)*unit,-distance)
	parent.add_child(model)
	_st.clear()
	return model


func vertex(p: Vector3, kind: int, tint: Color, weight := 0.0) -> void:
	_st.set_color(tint)
	_st.set_uv(Vector2(p.x,p.y)/Vector2(1280,720))
	_st.set_uv2(Vector2(kind,weight))
	var uv := Vector2(p.x,p.y)-_origin
	# Project embroidered panels onto their pleats only once, at rest.
	if kind == VELVET or kind == WING or kind == ROPE:
		uv *= 1.0-p.z/FOCAL
	_st.add_vertex(Vector3(uv.x,-uv.y,p.z))


func quad(a: Vector3,b: Vector3,c: Vector3,d: Vector3,kind: int,tint: Color,
		wa := 0.0, wb := 0.0, wc := 0.0, wd := 0.0) -> void:
	vertex(a,kind,tint,wa)
	vertex(b,kind,tint,wb)
	vertex(c,kind,tint,wc)
	vertex(a,kind,tint,wa)
	vertex(c,kind,tint,wc)
	vertex(d,kind,tint,wd)


func rod(a: Vector3,b: Vector3,r: float,end_r: float,kind: int,tint: Color,
		sides := 7,start_weight := 0.0,end_weight := 0.0) -> void:
	var axis := (b-a).normalized()
	var u := axis.cross(Vector3.BACK if absf(axis.z)<0.92 else Vector3.RIGHT).normalized()
	var v := axis.cross(u)
	var last := u
	for i in range(1,sides+1):
		var theta := TAU*i/sides
		var radial := u*cos(theta)+v*sin(theta)
		var incidence := (last+radial).normalized().dot(Vector3(0.74,-0.48,0.48))
		var value := clampf(0.72+0.53*incidence,0.24,1.28)
		var face := Color(tint.r*value,tint.g*value,tint.b*value)
		quad(a+last*r,a+radial*r,b+radial*end_r,b+last*end_r,kind,face,
			start_weight,start_weight,end_weight,end_weight)
		last = radial


func post(p: Vector3, width: float, height: float, tint: Color, tilt := 0.0) -> void:
	# The hewn face, split crown and two dark bevels are a single extrusion.
	var a := p+Vector3(-0.50*width,0,0)
	var b := p+Vector3(0.24*width,-0.12*width,0)
	var c := p+Vector3(0.50*width,0.04*width,-0.32*width)
	var d := p+Vector3(-0.55*width,0.12*width,-0.21*width)
	var rise := Vector3(tilt,height,0)
	quad(a,b,b+rise,a+rise,TIMBER,tint)
	quad(b,c,c+rise,b+rise,TIMBER,tint.lightened(0.135))
	quad(d,a,a+rise,d+rise,TIMBER,tint.darkened(0.4))
	quad(a,d,c,b,TIMBER,tint.lightened(0.24))
	rod(a+Vector3(0.12*width,0,0.5),a+rise*0.35,0.045*width,0.02,TIMBER,Color("1e1011"),3)
