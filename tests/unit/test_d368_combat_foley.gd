extends GutTest

# The combat palette keeps the existing player pool.
const COMBAT_SCRIPT := preload("res://scripts/battle/combat_audio.gd")


func _new_audio() -> Node:
	var audio: Node = COMBAT_SCRIPT.new() as Node
	add_child_autofree(audio)
	return audio


func test_combat_palette_has_recorded_cues_and_rotates_stone_steps_at_native_pitch() -> void:
	var audio := _new_audio()
	var bank: Dictionary = audio.get("_streams")
	for family: String in COMBAT_SCRIPT.CUES:
		if family == "enemy_step":
			continue
		var stream := bank.get(family) as AudioStream
		assert_not_null(stream, "Missing live cue: " + family)
		if stream != null:
			assert_gt(stream.get_length(), 0.0)
	var last_played: Dictionary = audio.get("_last_played_ms")
	for index in COMBAT_SCRIPT.STEP_VARIANTS.size() + 1:
		last_played["enemy_step"] = -100000
		audio.call("play_event", "enemy_step", "skeleton")
		var voice := audio.get_child(index) as AudioStreamPlayer
		var filename: String = COMBAT_SCRIPT.STEP_VARIANTS[index % COMBAT_SCRIPT.STEP_VARIANTS.size()]
		assert_eq(voice.stream.resource_path, COMBAT_SCRIPT.HOTFIX_PALETTE + filename)
		assert_eq(voice.pitch_scale, 1.0)


func test_combat_pool_keeps_six_voices_on_the_existing_bus() -> void:
	var audio := _new_audio()
	assert_eq(audio.get_child_count(), 6)
	for index in range(audio.get_child_count()):
		var voice := audio.get_child(index) as AudioStreamPlayer
		assert_not_null(voice)
		if voice != null:
			assert_eq(voice.bus, "Combat")


func test_four_fast_archers_are_throttled_but_bow_uses_two_variants() -> void:
	var audio := _new_audio()
	audio.call("play_event", "attack", "bone_archer")
	var first_voice: AudioStreamPlayer = audio.get_child(0) as AudioStreamPlayer
	assert_same(first_voice.stream, load(COMBAT_SCRIPT.HOTFIX_PALETTE + "bow-release-a.wav"))
	var next_index := int(audio.get("_voice_index"))
	for _shot in range(3):
		audio.call("play_event", "attack", "bone_archer")
	assert_eq(int(audio.get("_voice_index")), next_index)
	assert_eq(int(audio.get("_ranged_accepted")), 1)
	var last_played: Dictionary = audio.get("_last_played_ms")
	last_played["attack_ranged"] = -100000
	audio.call("play_event", "attack", "ranger")
	assert_eq(int(audio.get("_ranged_accepted")), 2)
	var second_voice: AudioStreamPlayer = audio.get_child(1) as AudioStreamPlayer
	assert_same(second_voice.stream, load(COMBAT_SCRIPT.HOTFIX_PALETTE + "bow-release-b.wav"))
	audio.call("play_event", "hit_arrow", "skeleton")
	var impact := audio.get_child(2) as AudioStreamPlayer
	assert_same(impact.stream, load(COMBAT_SCRIPT.HOTFIX_PALETTE + "arrow-impact.wav"))


func test_healing_and_boss_have_higher_priority_than_attack_spam() -> void:
	var audio := _new_audio()
	var cues := COMBAT_SCRIPT.CUES
	assert_gt(int(cues["heal"][2]), int(cues["attack_ranged"][2]))
	assert_gt(int(cues["boss"][2]), int(cues["hit"][2]))
	assert_gte(int(cues["attack_ranged"][1]), 150)
	assert_gt(int(cues["heal"][1]), int(cues["hit"][1]))
	audio.call("play_event", "heal", "grave_bellkeeper")
	var voice: AudioStreamPlayer = audio.get_child(0) as AudioStreamPlayer
	assert_same(voice.stream, load(COMBAT_SCRIPT.PALETTE + "rite.wav"))
	assert_almost_eq(voice.pitch_scale, 1.0, 0.001)


func test_d368_audition_is_a_real_f6_scene() -> void:
	var packed := load("res://scenes/dev/d368_combat_audio_audition.tscn") as PackedScene
	assert_not_null(packed)
	if packed != null:
		var scene := packed.instantiate()
		add_child_autofree(scene)
		assert_true(scene.has_node("CombatAudio"))
		assert_true(scene.has_node("Background"))


func test_busy_pool_steals_lowest_priority_then_oldest() -> void:
	var audio := _new_audio()
	var priorities: Array = audio.get("_voice_priorities")
	var started: Array = audio.get("_voice_started_ms")
	# Older phase/attack, newer low-priority steps, then two equal low
	# priority cues. With the old allocator, voice 0 was stolen.
	var fixture := [6, 4, 3, 1, 1, 2]
	for i in range(fixture.size()):
		var voice := audio.get_child(i) as AudioStreamPlayer
		voice.stream = load(COMBAT_SCRIPT.PALETTE + "warden-phase.wav")
		voice.play()
		priorities[i] = fixture[i]
		started[i] = 100 + i
	assert_eq(audio._choose_voice(6), 3, "Preserve older critical cues while a step is active")
	started[4] = 90
	assert_eq(audio._choose_voice(6), 4, "Age breaks ties within lowest priority")
	for i in range(fixture.size()):
		priorities[i] = 4
	assert_eq(audio._choose_voice(3), -1, "A routine cue cannot interrupt a boss/phase voice")
	assert_eq(audio._choose_voice(4), 4, "Equal eligible priority still uses oldest")


func _new_actor(role: String, team: int, at: Vector2) -> BattleUnit:
	var arena := Node2D.new()
	add_child_autofree(arena)
	var actor := load("res://scenes/battle/unit.tscn").instantiate() as BattleUnit
	actor.configure(load("res://resources/units/" + role + ".tres"), team, at)
	actor.use_polished_enemy_art = team == 1
	arena.add_child(actor)
	actor.set_process(false)
	actor.set_process_input(false)
	return actor


func test_real_gart_actions_use_human_boss_cues_not_warden_bones() -> void:
	var audio := _new_audio()
	var gart := _new_actor("gart", 1, Vector2(420, 350))
	var hero := _new_actor("knight", 0, Vector2(360, 350))
	var heard: Array[String] = []
	gart.diagnostic_audio_requested.connect(func(_u: BattleUnit, event: String): heard.append(event))
	gart.target = hero
	gart._attack_target()
	assert_has(heard, "gart_attack")
	assert_eq(audio._streams["gart_attack"].resource_path, COMBAT_SCRIPT.PALETTE + "blade.wav")
	gart.take_damage(gart.max_hp * (1.01 - gart.enrage_threshold))
	assert_true(gart.enraged)
	assert_has(heard, "gart_phase")
	assert_does_not_have(heard, "boss")
	assert_eq(audio._streams["gart_phase"].resource_path, COMBAT_SCRIPT.PALETTE + "engage.wav")
	gart.take_damage(100000.0)
	assert_has(heard, "gart_death")
	assert_eq(audio._streams["gart_death"].resource_path, COMBAT_SCRIPT.PALETTE + "body-fall.wav")
	assert_false(gart.alive)


func test_skeletal_steps_require_actual_walk_pose_and_distance() -> void:
	var skeleton := _new_actor("skeleton", 1, Vector2(420, 350))
	var cues: Array[String] = []
	skeleton.diagnostic_audio_requested.connect(func(_u: BattleUnit, event: String): cues.append(event))
	skeleton.visual_moving = true
	skeleton.frame_state = "hit"
	skeleton.art_sprite.texture = skeleton.sprite_frames.get_frame_texture("hit", 0)
	skeleton._update_skeletal_footfall(40.0, 0.1)
	assert_eq(cues.size(), 0, "A knockback or sliding strike is not a footfall")
	skeleton.frame_state = "walk"
	skeleton.art_sprite.texture = skeleton.sprite_frames.get_frame_texture("attack", 0)
	skeleton._update_skeletal_footfall(40.0, 0.1)
	assert_eq(cues.size(), 0, "State alone does not establish a painted walking pose")
	skeleton.art_sprite.texture = skeleton.sprite_frames.get_frame_texture("walk", 0)
	skeleton._update_skeletal_footfall(14.0, 0.1)
	skeleton._update_skeletal_footfall(14.0, 0.1)
	assert_eq(cues, ["enemy_step"])
	skeleton.visual_moving = false
	skeleton._update_skeletal_footfall(0.0, 0.1)
	assert_eq(skeleton._bone_step_distance, 0.0, "No stale partial step when stopped")
