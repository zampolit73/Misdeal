extends "res://scripts/dev/enemy_special123_capture.gd"
# QA only: reproduce the exact legal 12.3 placements and observe actual
# Line2D geometry after draw. Neither approach advances combat or timers.

func _prepare_special_plan(b: Control, wave: int) -> bool:
	var mode := OS.get_environment("MISDEAL_QA_FIREPOT_AREA125")
	if not route.begins_with("firepot_") or mode not in ["baseline", "candidate"]:
		return false
	var canvas := b.get_node_or_null("UnitsLayer") as Node2D
	if canvas == null:
		return false
	canvas.set_meta("qa_firepot_ground125", mode == "candidate")
	return super._prepare_special_plan(b, wave)


func _sample_special_details(b: Control) -> void:
	super._sample_special_details(b)
	var canvas := b.get_node("UnitsLayer") as Node2D
	var marks: Array[Dictionary] = []
	var actors_above := true
	for u: BattleUnit in b.units:
		if is_instance_valid(u) and u.alive and u.z_index <= 0:
			actors_above = false
	for child in canvas.get_children():
		if not child is Line2D or not child.has_meta("qa_firepot_boundary125"):
			continue
		var rim := child as Line2D
		var rmin := INF
		var rmax := 0.0
		for point: Vector2 in rim.points:
			var distance := rim.to_global(point).distance_to(rim.global_position)
			rmin = minf(rmin, distance)
			rmax = maxf(rmax, distance)
		var ember := rim.get_child(0) as Line2D
		marks.append({"center":[rim.global_position.x,rim.global_position.y],
			"rmin":rmin,"rmax":rmax,"points":rim.get_point_count(),"closed":rim.closed,
			"scale":[rim.scale.x,rim.scale.y],"z":rim.z_index,"relative":rim.z_as_relative,
			"inner_matches":ember.points == rim.points and ember.closed and ember.z_index == 0 and ember.z_as_relative,
			"alpha":rim.modulate.a,"actors_above":actors_above})
	_log({"type":"firepot_boundary_proof","marks":marks})
