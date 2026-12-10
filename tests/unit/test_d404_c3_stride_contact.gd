extends GutTest

# D404: real BattleUnit Sprite2D rows, not a mock walk timer.
const UNIT_SCENE := preload("res://scenes/battle/unit.tscn")
const LIBRARY := preload("res://scripts/battle/unit_animation_library.gd")
const HEROES := ["knight", "ranger", "mage"]


func _actor(role: String, side: int = 0) -> BattleUnit:
	var arena := Node2D.new()
	add_child_autofree(arena)
	var unit := UNIT_SCENE.instantiate() as BattleUnit
	unit.visual_role = role
	unit.team = side
	unit.position = Vector2(260.0, 400.0)
	arena.add_child(unit)
	unit.set_process(false)
	unit.set_process_input(false)
	return unit


func test_walk_cels_advance_only_on_real_travel_for_each_live_c3_hero() -> void:
	for role in HEROES:
		var hero := _actor(role)
		assert_true(LIBRARY.is_live_c3_hero_frames(role, hero.sprite_frames))
		hero.combat_started = true
		hero.visual_moving = true
		hero._update_frame_animation(1.0 / 60.0)
		assert_eq(hero.frame_state, "walk")
		assert_eq(hero.art_sprite.texture, hero.sprite_frames.get_frame_texture("walk", 0),
			role + " initial walk pose starts planted, not time-skipped")

		hero.position.x += 13.0
		hero._update_frame_animation(1.0 / 60.0)
		assert_eq(hero.art_sprite.texture, hero.sprite_frames.get_frame_texture("walk", 1),
			role + " one authored footfall per roughly 12px of displacement")

		hero.visual_moving = false
		hero._update_frame_animation(0.05)
		assert_eq(hero.frame_state, "walk", "0.18s hysteresis keeps walk visible while stopping")
		assert_eq(hero.art_sprite.texture, hero.sprite_frames.get_frame_texture("walk", 1),
			role + " feet stop animating immediately if actual travel stops")
		hero._update_frame_animation(0.20)
		assert_eq(hero.frame_state, "idle", "walk hysteresis eventually returns to idle")


func test_c3_teleport_is_clamped_and_attack_one_shot_is_time_driven() -> void:
	var hero := _actor("knight")
	hero.combat_started = true
	hero.visual_moving = true
	hero._update_frame_animation(1.0 / 60.0)
	hero.position.x += 600.0
	hero._update_frame_animation(1.0 / 60.0)
	assert_eq(hero.frame_state, "walk")
	assert_eq(hero.art_sprite.texture, hero.sprite_frames.get_frame_texture("walk", 1),
		"One impossible displacement must never fast-forward all six walk cels")
	hero._play_frame_one_shot("attack")
	hero._update_frame_animation(0.10)
	assert_eq(hero.frame_state, "attack")
	assert_gt(hero.frame_time, 0.09, "Combat attack pose time is unchanged")
	assert_eq(hero.art_sprite.texture, hero.sprite_frames.get_frame_texture("attack", 1))


func test_non_c3_walk_is_still_wall_clock_driven() -> void:
	var skeleton := _actor("skeleton", 1)
	assert_false(LIBRARY.is_live_c3_hero_frames("skeleton", skeleton.sprite_frames))
	skeleton.combat_started = true
	skeleton.visual_moving = true
	skeleton._update_frame_animation(0.18)
	assert_eq(skeleton.frame_state, "walk")
	assert_eq(skeleton.art_sprite.texture, skeleton.sprite_frames.get_frame_texture("walk", 1),
		"All enemies and archived v2 sprites retain their old walk cadence")


# QC-16: live C3 display settles after genuine stationary dwell;
# the D404 logical walk clock remains unchanged.
func test_live_hero_stop_settles_only_extended_walk_pose() -> void:
	for role in HEROES:
		var hero := _actor(role)
		hero.combat_started = true
		hero.visual_moving = true
		hero._update_frame_animation(1.0 / 60.0)
		hero.position.x += 13.0
		hero._update_frame_animation(1.0 / 60.0)
		var extended := hero.sprite_frames.get_frame_texture("walk", 1)
		assert_eq(hero.art_sprite.texture, extended, role)
		hero.visual_moving = false
		var clock := hero.frame_time
		for i in range(2):
			hero._present_walk_settle(Vector2.ZERO, 1.0 / 60.0)
			assert_eq(hero.art_sprite.texture, extended, role + " no premature settle")
		hero._present_walk_settle(Vector2.ZERO, 1.0 / 60.0)
		assert_eq(hero.art_sprite.texture, hero.sprite_frames.get_frame_texture("idle", 0), role)
		assert_eq(hero.frame_state, "walk", role + " logical hysteresis remains")
		assert_eq(hero.frame_time, clock, role + " distance clock unchanged")
		hero.visual_moving = true
		hero.position.x += 2.0
		hero._update_frame_animation(1.0 / 60.0)
		hero._present_walk_settle(Vector2(2.0, 0.0), 1.0 / 60.0)
		assert_eq(hero.art_sprite.texture, extended, role + " resumed gait uses original clock")
		assert_eq(hero._walk_settle_elapsed, 0.0)
		hero.visual_moving = false
		hero._play_frame_one_shot("attack")
		var attack_pose := hero.art_sprite.texture
		hero._present_walk_settle(Vector2.ZERO, 0.2)
		assert_eq(hero.art_sprite.texture, attack_pose, role + " strike owns pose")
		hero._play_frame_one_shot("hit")
		var hit_pose := hero.art_sprite.texture
		hero._present_walk_settle(Vector2.ZERO, 0.2)
		assert_eq(hero.art_sprite.texture, hit_pose, role + " recoil owns pose")


func test_noncanonical_hero_frames_and_jack_do_not_use_live_settle() -> void:
	for role in ["knight", "jack"]:
		var actor := _actor(role)
		if role == "knight":
			actor.sprite_frames = actor.sprite_frames.duplicate() as SpriteFrames
		assert_false(LIBRARY.is_live_c3_hero_frames(role, actor.sprite_frames))
		actor.combat_started = true
		actor.frame_state = "walk"
		actor.visual_moving = false
		var extended := actor.sprite_frames.get_frame_texture("walk", 1)
		actor.art_sprite.texture = extended
		actor._present_walk_settle(Vector2.ZERO, 0.2)
		assert_eq(actor.art_sprite.texture, extended, role + " remains on original renderer")


# QC-16 live recovery preserves original one-shot clock and facing.
func test_live_hero_hit_recovery_keeps_one_shot_clock_and_facing() -> void:
	for role in ["knight", "mage"]:
		var hero := _actor(role)
		hero.combat_started = true
		hero.visual_moving = true
		hero._set_facing_left(false)
		hero._play_frame_one_shot("hit")
		hero.frame_time = 0.18
		hero.art_sprite.texture = hero.sprite_frames.get_frame_texture("hit", 2)
		var recoil := hero.art_sprite.texture
		var timer := hero.frame_one_shot_time
		hero._present_hit_recovery(Vector2(1.3, 0.0), 1.0 / 60.0)
		assert_eq(hero.art_sprite.texture, recoil, role + " early recoil retained")
		hero.frame_time = 0.20
		hero._present_hit_recovery(Vector2(-1.3, 0.0), 1.0 / 60.0)
		assert_eq(hero.art_sprite.texture, recoil, role + " backwards displacement not a gait")
		hero._present_hit_recovery(Vector2(1.3, 0.0), 1.0 / 60.0)
		assert_eq(hero.art_sprite.texture, hero.sprite_frames.get_frame_texture("walk", 0), role)
		assert_eq(hero.frame_state, "hit")
		assert_eq(hero.frame_time, 0.20)
		assert_eq(hero.frame_one_shot_time, timer)
		assert_true(hero._hit_recovery_started)
		hero.visual_moving = false
		hero._present_hit_recovery(Vector2.ZERO, 1.0 / 60.0)
		assert_eq(hero.art_sprite.texture, hero.sprite_frames.get_frame_texture("idle", 0))
		hero._update_frame_animation(1.0 / 60.0)
		assert_eq(hero.art_sprite.texture, hero.sprite_frames.get_frame_texture("idle", 0), role + " no replay")
		hero._play_frame_one_shot("hit")
		assert_false(hero._hit_recovery_started)
		assert_eq(hero.art_sprite.texture, hero.sprite_frames.get_frame_texture("hit", 0))


func test_hero_hit_recovery_excludes_unreviewed_and_noncanonical_roles() -> void:
	for role in ["knight", "ranger"]:
		var hero := _actor(role)
		if role == "knight":
			hero.sprite_frames = hero.sprite_frames.duplicate() as SpriteFrames
			assert_false(LIBRARY.is_live_c3_hero_frames(role, hero.sprite_frames))
		hero.combat_started = true
		hero.visual_moving = true
		hero._set_facing_left(false)
		hero._play_frame_one_shot("hit")
		hero.frame_time = 0.22
		hero.art_sprite.texture = hero.sprite_frames.get_frame_texture("hit", 2)
		hero._present_hit_recovery(Vector2(1.3, 0.0), 1.0 / 60.0)
		assert_eq(hero.art_sprite.texture, hero.sprite_frames.get_frame_texture("hit", 2))
		assert_false(hero._hit_recovery_started)
