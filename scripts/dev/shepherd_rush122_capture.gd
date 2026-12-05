extends "res://scripts/dev/enemy_special121_capture.gd"
# Same legal F6 fixtures and recorder as 12.1; only the view flag and
# post-draw eligibility diagnostics are new. No combat state is written.

func _prepare_special_plan(b: Control, wave: int) -> bool:
	if SPECIAL121[route]["kind"] != "whistle" or wave != 1:
		return false
	var marker_mode := OS.get_environment("MISDEAL_QA_LAMB_RUSH122")
	if marker_mode not in ["baseline", "candidate"] or not is_instance_valid(b.shepherd_whistle_controller):
		return false
	b.shepherd_whistle_controller.set_meta("qa_lamb_rush122", marker_mode == "candidate")
	return super._prepare_special_plan(b, wave)

func _sample_special_details(b: Control) -> void:
	super._sample_special_details(b)
	if is_instance_valid(b.shepherd_whistle_controller):
		var whistle: BoneShepherdWhistleController = b.shepherd_whistle_controller
		var marked_ids: Array[int] = []
		for lamb in whistle._qa_rush_marked_lambs():
			marked_ids.append(lamb.get_instance_id())
		_log({"type":"rush_marker_proof","marked_ids":marked_ids})
