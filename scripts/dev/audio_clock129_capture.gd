extends "res://scripts/dev/court_seal127_capture.gd"
# Diagnostic experiment only. Same real preparation and combat. A controlled
# wall-clock stall after the first accepted footstep at frame 137 tests a
# second real same-frame cue request. No synthetic attack, cue or damage.
var _stress := false
var _stalled := false

func _prepare_special_plan(b: Control, wave: int) -> bool:
	if not super._prepare_special_plan(b, wave):
		return false
	var mode := OS.get_environment("MISDEAL_QA_AUDIO_CLOCK129")
	var stress := OS.get_environment("MISDEAL_QA_AUDIO_STRESS129")
	if mode not in ["wall", "fixed"] or stress not in ["0", "1"]:
		return false
	_stress = stress == "1"
	# This only runs in the existing isolated 60 Hz native capture.
	var mixer: Node = b.combat_audio
	if not mixer._last_played_ms.is_empty():
		return false # Never switch a partially used clock domain.
	if mode == "fixed":
		mixer.set_meta("qa_audio_clock129_fps", 60)
	mixer.diagnostic_clock129.connect(_clock_probe)
	return true

func _clock_probe(event: String, role: String, family: String, sample: Dictionary) -> void:
	var row := sample.duplicate()
	row.merge({"type":"audio_clock129","event":event,"role":role,"family":family})
	_log(row)

func _cue(event: String, role: String, family: String, disposition: String, voice: int, displaced: int) -> void:
	super._cue(event, role, family, disposition, voice, displaced)
	if _stress and not _stalled and Engine.get_process_frames() == 137 and family == "enemy_step" and disposition == "played":
		_stalled = true
		var before := Time.get_ticks_msec()
		OS.delay_msec(220)
		_log({"type":"audio_clock129_stall","duration_wall_ms":Time.get_ticks_msec()-before})
