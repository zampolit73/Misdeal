extends GutTest

const LIB := preload("res://scripts/battle/unit_animation_library.gd")
const UNIT := preload("res://scenes/battle/unit.tscn")

func test_every_enemy_walk_uses_distance_and_authored_hit_keeps_root_and_death_grounded() -> void:
	for role in LIB.ROLES.slice(3):
		var stage := Node2D.new()
		add_child_autofree(stage)
		var actor := UNIT.instantiate() as BattleUnit
		var data := load("res://resources/units/"+role+".tres") as UnitData
		actor.configure(data,1,Vector2.ZERO)
		actor.use_polished_enemy_art = true
		stage.add_child(actor)
		actor.set_process(false)
		var top := INF
		for i in range(actor.sprite_frames.get_frame_count("idle")):
			var bounds := actor.sprite_frames.get_frame_texture("idle",i).get_image().get_used_rect()
			top=minf(top,actor.art_sprite.position.y+(bounds.position.y-48.0)*actor.base_sprite_scale.y)
		assert_lte(actor.health_bar.offset_bottom,top-5.9,role+": HP must clear the painted silhouette")
		actor.frame_state="walk"
		actor.frame_time=0
		actor.frame_one_shot_time=100
		actor._update_frame_animation(0.1)
		actor._update_frame_animation(0.1)
		assert_eq(actor.frame_time,0.0,role+": blocked feet must not cycle")
		actor.position.x += 12
		actor._update_frame_animation(0.1)
		assert_almost_eq(actor.frame_time,1.0/7.0,0.001,role)
		assert_eq(actor.damage,data.damage)
		assert_eq(actor.move_speed,data.move_speed)
		var opponent := UNIT.instantiate() as BattleUnit
		opponent.visual_role="knight"
		opponent.team=0
		opponent.position=Vector2(-100,0)
		stage.add_child(opponent)
		opponent.set_process(false)
		actor._play_attack_feedback(opponent)
		assert_eq(actor.art_sprite.scale,actor.base_sprite_scale,role+": authored ATTACK must not stretch")
		assert_eq(actor.art_sprite.rotation,0.0,role+": source attack pose owns orientation")
		assert_eq(actor.art_sprite.modulate,actor.base_art_modulate,role+": preserve source attack colors")
		actor._play_hit_feedback(Vector2(-100,60),"knight",true)
		assert_eq(actor.scale,Vector2.ONE,role)
		assert_false(actor.attack_animating, role + ": hit interrupts old attack tween")
		assert_almost_eq(actor.art_sprite.position.y, actor._art_rest_position().y, 0.001, role)
		assert_eq(actor.hit_kick_offset.y, 0.0, role + ": hit stays on ground plane")
		actor.scale=Vector2(1.16,1.16)
		actor._die()
		assert_eq(actor.scale,Vector2.ONE,role)
		assert_eq(actor.art_sprite.position,actor._art_rest_position(),role)
		actor.death_tween.custom_step(0.45)
		assert_almost_eq(actor.modulate.a,1.0,0.001,role+": complete death poses precede fading")

func test_new_enemy_packs_are_complete_distinct_and_are_the_live_textures() -> void:
	assert_eq(LIB.ROLES.size()-LIB.C3_HERO_ROLES.size(),24)
	for role: String in LIB.ROLES.slice(3):
		var image := Image.new()
		var raw := Marshalls.base64_to_raw(FileAccess.get_file_as_string(LIB.POLISHED_ENEMY_DIR+role+".webp.b64").strip_edges())
		assert_eq(image.load_webp_from_buffer(raw),OK)
		image.convert(Image.FORMAT_RGBA8)
		assert_true(LIB._all_authored_deck_frames_visible(image),role)
		assert_true(LIB._all_authored_deck_frames_padded(image),role)
		assert_true(LIB._all_authored_deck_frames_distinct(image),role)
		assert_true(LIB._unused_deck_cells_clear(image),role)
		var frames := LIB.get_frames(role,true,true)
		var tile := frames.get_frame_texture("idle",0) as AtlasTexture
		assert_eq(tile.atlas.get_image().get_data(),image.get_data(),role+": no silent legacy fallback")
		var seen := {}
		for clip: StringName in frames.get_animation_names():
			for i in range(frames.get_frame_count(clip)):
				var pixels := frames.get_frame_texture(clip,i).get_image()
				var digest := hash(pixels.get_data())
				assert_false(seen.has(digest),role+" repeats a pose across its atlas")
				seen[digest] = true
				assert_eq(pixels.get_used_rect().end.y,93,role+" packed contact row")
		assert_eq(seen.size(),25,role)

func test_legacy_asset_fallback_retains_original_stature() -> void:
	var fallback := LIB.get_frames("skeleton",true,false)
	var approved := LIB.get_frames("skeleton",true,true)
	assert_ne(approved,fallback)
	assert_same(LIB.get_frames("skeleton",true,true),approved)
	assert_same(LIB.get_frames("skeleton",true,false),fallback)
	var stage := Node2D.new()
	add_child_autofree(stage)
	var actor := UNIT.instantiate() as BattleUnit
	actor.configure(load("res://resources/units/skeleton.tres"),1,Vector2.ZERO)
	stage.add_child(actor)
	actor.set_process(false)
	assert_eq(actor.sprite_frames,fallback)
	assert_false(LIB.is_polished_enemy_frames("skeleton",fallback))
	assert_eq(actor.base_sprite_scale,Vector2.ONE*1.25)
