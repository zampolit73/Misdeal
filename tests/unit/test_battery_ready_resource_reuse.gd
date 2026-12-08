extends GutTest
const RIBBON := preload("res://scripts/battle/planning/battle_plan_skin.gd")
const BATTLE_PASS := preload("res://scripts/battle/battle_ds3_pass.gd")
const MEMORY := preload("res://scripts/memory/memory_table.gd")
const CANDIDATE := preload("res://scripts/dev/battery_operator_animation_preview.gd")

func test_shared_fonts_keep_exact_authored_configuration_and_metrics() -> void:
	var normal := RIBBON.serif()
	var bold := RIBBON.serif(true)
	assert_same(normal, RIBBON.serif())
	assert_same(bold, RIBBON.serif(true))
	assert_ne(normal, bold)
	var italic := RIBBON.serif(false,true)
	assert_same(italic,RIBBON.serif(false,true))
	assert_ne(normal,italic)
	assert_false(normal.font_italic)
	assert_true(italic.font_italic)
	assert_false(bold.font_italic)
	for weight in [400,700]:
		var fresh := SystemFont.new()
		fresh.font_names = PackedStringArray(["Georgia", "Cambria", "Noto Serif", "DejaVu Serif"])
		fresh.font_weight = weight
		var shared := RIBBON.serif(weight==700)
		assert_eq(shared.font_names, fresh.font_names)
		assert_eq(shared.font_weight, fresh.font_weight)
		assert_false(shared.font_italic)
		for phrase in ["БОЕВОЙ ПЛАН", "НАЧАТЬ БОЙ", "Рыцарь · До конца боя"]:
			for point in [13,16,22]:
				assert_eq(shared.get_string_size(phrase,HORIZONTAL_ALIGNMENT_LEFT,-1,point),fresh.get_string_size(phrase,HORIZONTAL_ALIGNMENT_LEFT,-1,point))

func test_wizard_labels_use_separate_italic_variant() -> void:
	var panel := Panel.new()
	add_child_autofree(panel)
	var plain := BATTLE_PASS._wizard_text(panel,"Plain",14,Color.WHITE,false)
	var italic := BATTLE_PASS._wizard_text(panel,"Italic",14,Color.WHITE,true)
	assert_same(plain.get_theme_font("font"),RIBBON.serif())
	assert_same(italic.get_theme_font("font"),RIBBON.serif(false,true))
	assert_false(RIBBON.serif().font_italic)
	assert_true(RIBBON.serif(false,true).font_italic)

func test_table_glint_reuses_exact_imported_texture() -> void:
	var texture := MEMORY.glint_texture()
	assert_not_null(texture)
	assert_same(texture,MEMORY.glint_texture())
	assert_eq(texture.resource_path,MEMORY.GLINT_PATH)
	assert_eq(texture.get_size(),Vector2(1122,1402))

func test_battery_role_packs_are_reused_with_exact_pixels_bounds_and_clock() -> void:
	for role in ["operator","sentry"]:
		var path: String = CANDIDATE.OPERATOR_ATLAS if role=="operator" else CANDIDATE.SENTRY_ATLAS
		var shared: SpriteFrames = CANDIDATE.load_operator_candidate() if role=="operator" else CANDIDATE.load_sentry_candidate()
		var again: SpriteFrames = CANDIDATE.load_operator_candidate() if role=="operator" else CANDIDATE.load_sentry_candidate()
		var fresh: SpriteFrames = CANDIDATE._load_strict_candidate(path)
		assert_not_null(shared,role)
		assert_not_null(fresh,role)
		assert_same(shared,again,role)
		assert_ne(shared,fresh,role)
		assert_eq(shared.get_animation_names(),fresh.get_animation_names(),role)
		var count := 0
		for state: String in CANDIDATE.STATES:
			assert_eq(shared.get_frame_count(state),fresh.get_frame_count(state),role+" "+state)
			assert_eq(shared.get_animation_speed(state),fresh.get_animation_speed(state))
			assert_eq(shared.get_animation_loop(state),fresh.get_animation_loop(state))
			for i in shared.get_frame_count(state):
				var tile := shared.get_frame_texture(state,i)
				var fresh_tile := fresh.get_frame_texture(state,i)
				var pixels := tile.get_image()
				assert_eq(pixels.get_data(),fresh_tile.get_image().get_data(),role+" "+state+" "+str(i))
				assert_true(tile.has_meta(CANDIDATE.VALIDATED_CEL_BOUNDS))
				assert_eq(tile.get_meta(CANDIDATE.VALIDATED_CEL_BOUNDS),pixels.get_used_rect(),role+" exact CPU/GPU-readback bounds")
				assert_eq(tile.get_size(), Vector2(CANDIDATE.CELL))
				count+=1
		assert_eq(count,25)

func test_digest_mismatch_falls_back_to_full_cel_validation() -> void:
	var invalid: Dictionary = CANDIDATE.VALIDATED_ATLASES.data.operator.duplicate(true)
	invalid.sha256 = "0".repeat(64)
	invalid.bounds[0] = [0,0,0,0]
	var recovered := CANDIDATE._load_strict_candidate(CANDIDATE.OPERATOR_ATLAS,invalid)
	assert_not_null(recovered)
	var tile := recovered.get_frame_texture("idle",0)
	assert_eq(tile.get_meta(CANDIDATE.VALIDATED_CEL_BOUNDS),tile.get_image().get_used_rect())
	assert_null(CANDIDATE._load_strict_candidate("res://missing.webp.b64",invalid))
	invalid.sha256 = CANDIDATE.VALIDATED_ATLASES.data.operator.sha256
	# A matching digest cannot bypass malformed receipt geometry.
	var fallback := CANDIDATE._load_strict_candidate(CANDIDATE.OPERATOR_ATLAS,invalid)
	assert_not_null(fallback)
	assert_eq(fallback.get_frame_texture("idle",0).get_meta(CANDIDATE.VALIDATED_CEL_BOUNDS),tile.get_image().get_used_rect())

func test_exact_receipt_against_strict_loader_wall_observations() -> void:
	for role in ["operator","sentry"]:
		var path: String = CANDIDATE.OPERATOR_ATLAS if role=="operator" else CANDIDATE.SENTRY_ATLAS
		var receipt: Dictionary = CANDIDATE.VALIDATED_ATLASES.data[role]
		var strict_us: Array[int] = []
		var pinned_us: Array[int] = []
		for i in range(5):
			var start := Time.get_ticks_usec()
			var full := CANDIDATE._load_strict_candidate(path)
			strict_us.append(Time.get_ticks_usec()-start)
			start=Time.get_ticks_usec()
			var fast := CANDIDATE._load_strict_candidate(path,receipt)
			pinned_us.append(Time.get_ticks_usec()-start)
			assert_not_null(full)
			assert_not_null(fast)
		print("ATLAS_REUSE_PROFILE ",JSON.stringify({"role":role,"strict_us":strict_us,"pinned_us":pinned_us}))
