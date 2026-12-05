extends "res://scripts/dev/natural_combat_av_capture.gd"
# Test only: use the real recorder's explicit clock API, then introduce a wall
# stall on one actual played step or attack. Do not synthesize events.
var _stress := false
var _stalled := false
var _checked_late := false
var _mixer: Node

func _configure_recording_clock(b: Control) -> bool:
	_mixer = b.combat_audio
	var stress := OS.get_environment("MISDEAL_QA_CLOCK130_STRESS")
	if stress not in ["0", "1"] or (stress == "1" and recording_audio_mode != "fixed"):
		return false
	_stress = stress == "1"
	if _mixer.get_qa_recording_clock_fps() != 0 or _mixer.enable_qa_recording_clock(59):
		return false
	if not super._configure_recording_clock(b):
		return false
	var fps: int = _mixer.get_qa_recording_clock_fps()
	if fps != (60 if recording_audio_mode == "fixed" else 0):
		return false
	_mixer.diagnostic_recording_clock.connect(_clock_probe)
	_log({"type":"audio_clock130_config","fps":fps,"stress":_stress,"invalid_rate_rejected":true})
	return true

func _clock_probe(event: String, role: String, family: String, sample: Dictionary) -> void:
	var row := sample.duplicate()
	row.merge({"type":"audio_clock130","event":event,"role":role,"family":family})
	_log(row)

func _cue(event: String, role: String, family: String, disposition: String, voice: int, displaced: int) -> void:
	super._cue(event, role, family, disposition, voice, displaced)
	if disposition != "played":
		return
	if not _checked_late:
		_checked_late = true
		# A previously played cue means changing time domains is invalid,
		# including a wall-clock recorder with valid native movie settings.
		_log({"type":"audio_clock130_guard","late_rejected":not _mixer.enable_qa_recording_clock(60),
			"fps":_mixer.get_qa_recording_clock_fps()})
	if _stress and not _stalled and (family == "enemy_step" or event == "attack"):
		_stalled = true
		var before := Time.get_ticks_msec()
		var frame := Engine.get_process_frames()
		OS.delay_msec(220)
		_log({"type":"audio_clock130_stall","duration_wall_ms":Time.get_ticks_msec()-before,
			"frame_before":frame,"event":event,"family":family})
