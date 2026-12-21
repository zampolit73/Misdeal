extends "res://scripts/qa/table_3d_folios.gd"
## Same bindings and relief field as the castle, resting flat on the road table.
const CENTER := Vector2(2.94, 0.87)
const SIZE := 1.24
const ANGLE := 0.12
const BASE := 1.086
var corners: Array[PackedVector3Array] = []
var emphasis := Vector2.ZERO


func build() -> void:
	name = "RoadFolios"
	begin()
	for side: float in [-1.0, 1.0]:
		var yaw := Basis(Vector3.UP, side * ANGLE)
		var turn := yaw * Basis(Vector3.RIGHT, -PI * 0.5)
		var center := Vector3(CENTER.x*side, BASE + 0.22*SIZE, CENTER.y)
		var mount := Transform3D(turn.scaled(Vector3.ONE*SIZE), center)
		mount.origin -= mount.basis * Vector3(-0.052, HEIGHT*0.5, 0)
		bind_book(side < 0, mount, _rest)
		var hull := PackedVector3Array()
		for u: float in [-0.452, 0.351]:
			for v: float in [0.0, HEIGHT]:
				for w: float in [-0.20, 0.045]:
					hull.append(mount * Vector3(u,v,w))
		corners.append(hull)
	seal(MATERIAL)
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
