extends GutTest

const AUDIO := preload("res://scripts/battle/combat_audio.gd")


func test_knight_armor_keeps_all_other_cue_spacing() -> void:
	for family: String in AUDIO.CUES:
		for role in ["knight", "crypt_guard", "bone_bailiff", "royal_deserter_shield", ""]:
			var expected := 50 if family == "hit_armor" and role == "knight" else int(AUDIO.CUES[family][1])
			assert_eq(AUDIO._cue_minimum_ms(family, role), expected)


func test_retained_armory_armor_request_timeline() -> void:
	var ticks := [270, 293, 304, 332, 358, 399, 420, 423, 485]
	var roles := ["crypt_guard", "knight", "knight", "crypt_guard", "knight", "crypt_guard", "knight", "knight", "bone_bailiff"]
	var last := -100000
	var rejected: Array[int] = []
	for i in range(ticks.size()):
		var now := floori(float(ticks[i]) * 1000.0 / 60.0)
		if now - last < AUDIO._cue_minimum_ms("hit_armor", roles[i]):
			rejected.append(ticks[i])
		else:
			last = now
	assert_eq(rejected, [])
	assert_eq(AUDIO._cue_minimum_ms("hit_armor", "knight"), 50)
	assert_eq(AUDIO._cue_minimum_ms("hit_armor", "crypt_guard"), 175)
