extends "res://scripts/dev/enemy_special121_capture.gd"
# Same legal F6 fixtures and recorder as 12.1; only the view flag and
# post-draw eligibility diagnostics are new. No combat state is written.

func _prepare_special_plan(b: Control, wave: int) -> bool:
	if SPECIAL121[route]["kind"] != "whistle" or wave != 1:
		return false
	var marker_mode := OS.get_environment("MISDEAL_QA_LAMB_RUSH124")
	if marker_mode not in ["baseline", "candidate"] or not is_instance_valid(b.shepherd_whistle_controller):
		return false
	for lamb: BattleUnit in b.shepherd_whistle_controller.lambs:
		if not is_instance_valid(lamb):
			return false
		lamb.set_meta("qa_lamb_floor_rush124", marker_mode == "candidate")
	return super._prepare_special_plan(b, wave)

func _sample_special_details(b: Control) -> void:
	super._sample_special_details(b)
	if is_instance_valid(b.shepherd_whistle_controller):
		var whistle: BoneShepherdWhistleController = b.shepherd_whistle_controller
		var marked_ids: Array[int] = []
		var depths: Array[Dictionary] = []
		for lamb: BattleUnit in whistle.lambs:
			if not is_instance_valid(lamb) or not lamb._qa_rush_floor_marker_visible():
				continue
			marked_ids.append(lamb.get_instance_id())
			depths.append({"id":lamb.get_instance_id(),"unit_z":lamb.z_index,"local_y":lamb.position.y,
				"art_z":lamb.art_sprite.z_index,"art_relative":lamb.art_sprite.z_as_relative})
		_log({"type":"rush_marker_proof","marked_ids":marked_ids,"depths":depths})
