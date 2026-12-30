extends Node2D
## Separate unshaded silhouettes above the distant valley. No gameplay RNG.
const PATHS := [
	Vector4(0.08,0.80,0.72,0.0), Vector4(0.13,1.04,1.08,1.1),
	Vector4(0.29,0.92,0.89,3.8), Vector4(0.42,1.13,1.25,5.6),
	Vector4(0.60,0.86,0.97,0.8), Vector4(0.72,1.09,0.74,4.6),
	Vector4(0.95,0.98,1.05,2.8), Vector4(1.06,0.76,0.62,3.2)
]
var age := -1.0


func advance(value: float) -> void:
	age = value
	queue_redraw()


func _draw() -> void:
	if age < 0.0:
		return
	for v: Vector4 in PATHS:
		var t := (age - v.x) / 4.42
		if t <= 0.0 or t >= 1.0:
			continue
		var phase := v.w + t * (40.0 + v.z * 13.0)
		var lift := 1.0 - exp(-4.5 * t)
		var pos := Vector2(700.0 + 19.0 * v.w + 390.0 * t * v.y,
				242.0 - 133.0 * v.y * lift - 54.0 * t + 9.0 * sin(5.0 * t + v.w))
		pos.y += 1.4 * cos(phase)
		var opacity := smoothstep(0.0,0.06,t) * (1.0 - smoothstep(0.72,1.0,t))
		var ink := Color(0.052,0.043,0.075,opacity * 0.92)
		var span := v.z * (0.77 + 0.25 * lift)
		draw_set_transform(pos, -0.12 - 0.5 * (1.0 - lift), Vector2.ONE * span)
		draw_colored_polygon(PackedVector2Array([Vector2(-5,1),Vector2(2,-1.5),Vector2(5,-1),
				Vector2(2,0),Vector2(-1,1),Vector2(-4,2)]),ink)
		for side: float in [-1.0,1.0]:
			var elbow := Vector2(side * 4.1, -2.0 + 3.2 * sin(phase))
			var tip := Vector2(side * 9.4 - 2.4, 6.4 * sin(phase - 0.67))
			var high := elbow + Vector2(0,-1.4)
			var low := elbow + Vector2(0,1.0)
			draw_colored_polygon(PackedVector2Array([Vector2.ZERO, high, low]), ink)
			draw_colored_polygon(PackedVector2Array([high, tip, low]), ink)
	draw_set_transform(Vector2.ZERO,0.0)
