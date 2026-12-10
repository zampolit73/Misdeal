extends GutTest

const AUDIO := preload("res://scripts/battle/combat_audio.gd")
const HOUND := preload("res://resources/units/kennels_hound.tres")


func test_hound_audio_identity_does_not_change_mechanical_role() -> void:
	assert_eq(HOUND.visual_role, "bone_thrall")
	assert_eq(HOUND.audio_profile, "kennels_hound")
	assert_eq(HOUND.max_hp, 93.0)
	assert_eq(HOUND.attack_interval, 0.72)
	assert_eq(UnitData.new().audio_profile, "")


func test_only_opt_in_hound_attack_is_routed_to_vocal() -> void:
	assert_eq(AUDIO._hound_vocal_family("enemy_attack", "kennels_hound", false), "enemy_attack")
	assert_eq(AUDIO._hound_vocal_family("enemy_attack", "kennels_hound", true), "hound_attack")
	assert_eq(AUDIO._hound_vocal_family("enemy_attack", "", true), "enemy_attack")
	assert_eq(AUDIO._hound_vocal_family("enemy_attack", "other", true), "enemy_attack")
	for cue in ["enemy_step", "enemy_death", "hit_arrow", "hit_magic", "whistle"]:
		assert_eq(AUDIO._hound_vocal_family(cue, "kennels_hound", true), cue)
	var mixer := AUDIO.new()
	add_child_autofree(mixer)
	assert_false(mixer.enable_qa_hound_vocal(null))
	assert_false(mixer._qa_hound_vocal)
