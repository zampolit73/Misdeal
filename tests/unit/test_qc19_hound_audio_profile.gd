extends GutTest

const AUDIO := preload("res://scripts/battle/combat_audio.gd")
const HOUND := preload("res://resources/units/kennels_hound.tres")


func test_hound_audio_identity_does_not_change_mechanical_role() -> void:
	assert_eq(HOUND.visual_role, "bone_thrall")
	assert_eq(HOUND.audio_profile, "kennels_hound")
	assert_eq(HOUND.max_hp, 93.0)
	assert_eq(HOUND.attack_interval, 0.72)
	assert_eq(UnitData.new().audio_profile, "")


func test_only_hound_attack_routes_to_dedicated_recording() -> void:
	assert_eq(AUDIO._hound_vocal_family("enemy_attack", "kennels_hound"), "hound_attack")
	assert_eq(AUDIO._hound_vocal_family("enemy_attack", ""), "enemy_attack")
	assert_eq(AUDIO._hound_vocal_family("enemy_attack", "other"), "enemy_attack")
	for cue in ["enemy_step", "enemy_death", "hit_arrow", "hit_magic", "whistle"]:
		assert_eq(AUDIO._hound_vocal_family(cue, "kennels_hound"), cue)
	var mixer := AUDIO.new()
	add_child_autofree(mixer)
	var stream: AudioStream = mixer._streams.get("hound_attack")
	assert_not_null(stream)
	if stream != null:
		assert_almost_eq(stream.get_length(), 14240.0 / 24000.0, 0.001)
		assert_eq(stream.resource_path, AUDIO.PALETTE + "hound-attack.wav")
	mixer.play_event("enemy_attack", "bone_thrall", "kennels_hound")
	assert_same(mixer.get_child(0).stream, stream)
