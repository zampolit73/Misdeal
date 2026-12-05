extends "res://scripts/dev/court_special126_capture.gd"
# Same four legal fixtures, no combat writes. Record actual draw-time seal
# geometry and final postdraw UI rectangles, not intended layout alone.

func _prepare_special_plan(b: Control, wave: int) -> bool:
	var mode := OS.get_environment("MISDEAL_QA_COURT_SEAL127")
	if wave != 1 or mode not in ["baseline", "candidate"] or not is_instance_valid(b.court_verdict_controller):
		return false
	var court: CourtVerdictController = b.court_verdict_controller
	court.set_meta("qa_court_seal127_mode", mode)
	return super._prepare_special_plan(b, wave)


func _rect_values(rect: Rect2) -> Array[float]:
	return [rect.position.x, rect.position.y, rect.size.x, rect.size.y]


func _sample_special_details(b: Control) -> void:
	super._sample_special_details(b)
	var court: CourtVerdictController = b.court_verdict_controller
	var readouts: Array[Dictionary] = []
	for u: BattleUnit in b.units:
		if not is_instance_valid(u) or not u.alive:
			continue
		if u.health_bar.is_visible_in_tree():
			var hp := u.health_bar.get_global_rect()
			var occupied := Rect2(hp.position - Vector2(15.0,5.0),hp.size + Vector2(15.0,10.0))
			readouts.append({"kind":"hp","id":u.get_instance_id(),"rect":_rect_values(occupied),
				"bar":_rect_values(hp)})
		if u.name_label.is_visible_in_tree():
			readouts.append({"kind":"name","id":u.get_instance_id(),"rect":_rect_values(u.name_label.get_global_rect())})
	for node in get_nodes_in_group("combat_float_readouts"):
		var label := node as Label
		if label == null or not label.is_visible_in_tree() or label.get_parent().get_parent() != b.units_layer:
			continue
		var anchor := label.get_parent() as Node2D
		if anchor.modulate.a <= 0.12:
			continue
		readouts.append({"kind":"float","rect":_rect_values(label.get_global_rect())})
	_log({"type":"court_seal_proof","drawn":court.qa127_drawn.duplicate(),"readouts":readouts})
