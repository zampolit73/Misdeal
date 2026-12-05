extends SceneTree
const MIXER := preload("res://scripts/battle/combat_audio.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# No scene or fake voices needed: configuration must refuse outside Movie Maker.
	var mixer := MIXER.new()
	var good: bool = Engine.get_write_movie_path().is_empty() and mixer.get_qa_recording_clock_fps() == 0
	good = good and not mixer.enable_qa_recording_clock(60) and not mixer.enable_qa_recording_clock(30)
	good = good and mixer.get_qa_recording_clock_fps() == 0
	mixer.free()
	if not good:
		push_error("AUDIO_CLOCK130_GUARD_FAIL")
		quit(1)
		return
	print("AUDIO_CLOCK130_GUARD_PASS default=wall non_movie_rejected=true")
	quit()
