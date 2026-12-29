extends GutTest


func after_all() -> void:
	await _release_archive_feedback()


func _release_archive_feedback() -> void:
	# GUT frees the screens, but the UI player belongs to the autoload.
	# Keep the director usable by subsequent suites and wait for the mixer.
	var voice := SoundDirector._feedback
	if not is_instance_valid(voice) or not voice.has_stream_playback():
		return
	var playback: WeakRef = weakref(voice.get_stream_playback())
	voice.stop()
	voice.stream = null
	var deadline := Time.get_ticks_msec() + 1000
	while playback.get_ref() != null:
		if Time.get_ticks_msec() >= deadline:
			fail_test("Audio mixer retained the last Archive playback after stop")
			return
		await get_tree().process_frame
