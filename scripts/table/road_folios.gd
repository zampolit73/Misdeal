extends "res://scripts/qa/table_3d_folios.gd"
## Same bindings and relief field as the castle, resting flat on the road table.
const CENTER := Vector2(2.94, 0.87)
const SIZE := 1.24
const ANGLE := 0.12
const BASE := 1.086
var corners: Array[PackedVector3Array] = []
var emphasis := Vector2.ZERO
var paper := ShaderMaterial.new()


func build() -> void:
	name = "RoadFolios"
	begin()
	var leaves := SurfaceTool.new()
	leaves.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.0, 1.0]:
		var yaw := Basis(Vector3.UP, side * ANGLE)
		var turn := yaw * Basis(Vector3.RIGHT, -PI * 0.5)
		var center := Vector3(CENTER.x*side, BASE + 0.22*SIZE, CENTER.y)
		var mount := Transform3D(turn.scaled(Vector3.ONE*SIZE), center)
		mount.origin -= mount.basis * Vector3(-0.052, HEIGHT*0.5, 0)
		bind_book(side < 0, mount, _rest)
		# Two loose parchment corners caught under the closed board.
		# The picking hull and the tooled cover never move with the paper.
		for layer in 2:
			for row in 9:
				for col in 5:
					for corner: Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
						var uv := (Vector2(col,row)+corner)/Vector2(5,9)
						var u := uv.x-0.5
						var v := uv.y
						var length := 0.157+0.051*layer+0.034*side*u+0.009*sin(13.0*u)
						var point := Vector3(-0.175*side+0.213*u+side*v*0.048,0.026-length*v,-0.049-0.012*layer)
						point.z -= v*v*(0.021+layer*0.014)
						leaves.set_uv(uv)
						leaves.set_uv2(Vector2(side,layer))
						leaves.add_vertex(mount*point)
		var hull := PackedVector3Array()
		for u: float in [-0.452, 0.351]:
			for v: float in [0.0, HEIGHT]:
				for w: float in [-0.20, 0.045]:
					hull.append(mount * Vector3(u,v,w))
		corners.append(hull)
	seal(MATERIAL)
	var tabs := MeshInstance3D.new()
	tabs.name = "LooseLeaves"
	tabs.mesh = leaves.commit()
	tabs.extra_cull_margin = 0.18
	tabs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	paper.shader = Shader.new()
	paper.shader.code = """
shader_type spatial;
render_mode cull_disabled, unshaded;
uniform vec3 air;
varying float rise;
void vertex(){
	float u=UV.x-0.5;
	float side=UV2.x;
	float layer=UV2.y;
	float flex=smoothstep(0.16,1.0,UV.y);
	float twist=sin(air.y*9.4-UV.y*2.63+1.4*side+0.7*layer);
	rise=flex*(0.37+abs(air.x)*0.34+0.29*air.z)*(0.78+0.22*twist);
	float lift=rise*(0.141-0.046*layer)*(0.83+0.3*u*side);
	VERTEX.y+=lift;
	VERTEX.z-=lift*lift*2.14;
	VERTEX.x+=flex*air.x*0.021;
}
void fragment(){
	float rim=min(min(UV.x,1.0-UV.x),1.0-UV.y);
	float crease=abs(UV.x*0.68+UV.y-1.37);
	float ink=1.0-smoothstep(0.04,0.16,abs(fract(UV.y*6.0+UV.x*0.085)-0.5));
	ink*=smoothstep(0.05,0.16,rim)*(0.65+0.34*sin(UV.x*43.0));
	vec3 vellum=mix(vec3(0.28,0.121,0.047),vec3(0.84,0.62,0.35),smoothstep(0.0,0.075,rim));
	vellum*=0.43+0.38*rise+0.29*UV.y-0.14*UV2.y;
	ALBEDO=vellum*(1.0-ink*0.69+0.18*exp(-48.0*crease));
}
"""
	tabs.material_override = paper
	add_child(tabs)
	finish.set_shader_parameter("candle", Vector3(1.8,3.2,-1.1))


func _rest(p: Vector3) -> Vector3:
	# Lay just the free ribbon ends on the hide, past the lower board.
	if p.z > CENTER.y:
		var delta := Vector2(absf(p.x), p.z) - CENTER
		var beyond := delta.dot(Vector2(sin(ANGLE),cos(ANGLE))) / SIZE - HEIGHT*0.5
		p.y = lerpf(p.y, BASE+0.009, smoothstep(0.04,0.21,beyond))
	return p


func follow(camera: Camera3D, buttons: Array[Button], delta: float) -> void:
	var target := Vector2.ZERO
	for i in buttons.size():
		var bounds := Rect2(camera.unproject_position(corners[i][0]),Vector2.ZERO)
		for point in corners[i]:
			bounds = bounds.expand(camera.unproject_position(point))
		var button := buttons[i]
		button.position = bounds.position.floor()
		button.size = bounds.size.ceil()
		if button.has_focus() or button.is_hovered():
			target[i] = 1.0
	emphasis = emphasis.lerp(target,1.0-exp(-10.0*delta))
	finish.set_shader_parameter("focus",emphasis)
