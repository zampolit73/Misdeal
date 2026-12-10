extends GutTest

const AUDIO := preload("res://scripts/battle/combat_audio.gd")


func test_knight_armor_candidate_keeps_all_other_cue_spacing() -> void:
	for family: String in AUDIO.CUES:
		for role in ["knight", "crypt_guard", "bone_bailiff", "royal_deserter_shield", ""]:
			var old := int(AUDIO.CUES[family][1])
			assert_eq(AUDIO._cue_minimum_ms(family, role, false), old)
			assert_eq(AUDIO._cue_minimum_ms(family, role, true), 50 if family == "hit_armor" and role == "knight" else old)


func test_retained_armory_armor_request_timeline() -> void:
	# Actual Q04d cue rows from artifact 16377162116.
	var ticks := [270, 293, 304, 332, 358, 399, 420, 423, 485]
	var roles := ["crypt_guard", "knight", "knight", "crypt_guard", "knight", "crypt_guard", "knight", "knight", "bone_bailiff"]
	for enabled in [false, true]:
		var last := -100000
		var rejected: Array[int] = []
		for i in range(ticks.size()):
			var now := floori(float(ticks[i]) * 1000.0 / 60.0)
			if now - last < AUDIO._cue_minimum_ms("hit_armor", roles[i], enabled):
				rejected.append(ticks[i])
			else:
				last = now
		assert_eq(rejected, [] if enabled else [423])
	assert_true(49 < AUDIO._cue_minimum_ms("hit_armor", "knight", true))
	assert_false(50 < AUDIO._cue_minimum_ms("hit_armor", "knight", true))
	var mixer := AUDIO.new()
	add_child_autofree(mixer)
	assert_false(mixer.qa_knight_armor_spacing)
