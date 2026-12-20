extends MeshInstance3D
## Batch the architecture into opaque, faceted surfaces. All positions are in
## room metres. UV2 identifies the material and local variation for each part.
var frame := Transform3D.IDENTITY
var brush := SurfaceTool.new()
var finish := ShaderMaterial.new()

func begin() -> void:
	brush.begin(Mesh.PRIMITIVE_TRIANGLES)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func seal(source: String) -> void:
	mesh = brush.commit()
	brush.clear()
	finish.shader = Shader.new()
	finish.shader.code = source
	material_override = finish

func point(p: Vector3, uv: Vector2) -> void:
	brush.set_uv(uv)
	brush.add_vertex(frame*p)

func face(a: Vector3,b: Vector3,c: Vector3,d: Vector3,kind: int,tone := 1.0,uvs := PackedVector2Array()) -> void:
	var norm := (b-a).cross(c-a)
	if norm.length_squared() < 0.00000000000001:
		return
	brush.set_normal((frame.basis*norm).normalized())
	brush.set_uv2(Vector2(kind,tone))
	var uv := uvs if not uvs.is_empty() else PackedVector2Array([Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2(0,0)])
	point(a,uv[0])
	point(b,uv[1])
	point(c,uv[2])
	if c != d and a != d:
		point(a,uv[0])
		point(c,uv[2])
		point(d,uv[3])

func block(p: Vector3, size: Vector3, kind: int,tone := 1.0) -> void:
	var x := Vector3.RIGHT*size.x*0.5
	var y := Vector3.UP*size.y*0.5
	var z := Vector3.BACK*size.z*0.5
	for s: float in [-1.0,1.0]:
		face(p-x-y+z*s,p+x-y+z*s,p+x+y+z*s,p-x+y+z*s,kind,tone)
		face(p+x*s-y-z,p+x*s-y+z,p+x*s+y+z,p+x*s+y-z,kind,tone*0.79)
		face(p-x+y*s+z,p+x+y*s+z,p+x+y*s-z,p-x+y*s-z,kind,tone*(1.20 if s>0 else 0.42))

func shaft(p: Vector3,low: float,high: float,h: float,kind: int,tone := 1.0,n := 12) -> void:
	var end := p+Vector3.UP*h
	for i: int in range(n):
		var a := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/n)
		var b := a.rotated(Vector3.UP,TAU/n)
		face(p+a*low,p+b*low,end+b*high,end+a*high,kind,tone)
		face(end+a*high,end+b*high,end,end,kind,tone*1.22)

func rod(a: Vector3,b: Vector3,r: float,kind: int,tone := 1.0) -> void:
	var dir := (b-a).normalized()
	var t := dir.cross(Vector3.BACK if absf(dir.z)<0.9 else Vector3.UP).normalized()*r
	for i: int in range(6):
		var next := t.rotated(dir,TAU/6)
		face(a+t,a+next,b+next,b+t,kind,tone)
		t = next

func hoop(p: Vector3,r: float,width: float,kind: int,tone := 1.0) -> void:
	var a := p+Vector3.RIGHT*r
	for i: int in range(1,21):
		var b := p+Vector3.RIGHT.rotated(Vector3.BACK,TAU*i/20.0)*r
		rod(a,b,width,kind,tone)
		a = b
