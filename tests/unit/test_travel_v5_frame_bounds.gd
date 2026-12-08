extends GutTest

const VIS := preload("res://scripts/travel/travel_actor_visuals.gd")
const FORGE := preload("res://scripts/travel/cinematic_v5/forge_v5.gd")
const PARTY := ["knight", "ranger", "mage"]
const CASES := [
	["forge", "curse_forge", "allowed_actions"],
	["merchant", "candle_seller", "scene_actions"],
	["road", "lost_purse", "scene_actions"],
	["road", "whispering_well", "scene_actions"],
	["camp", "ash_rest", "camp_actions"],
	["relic", "wizard_tithe", "relic_actions"],
	["ritual", "echo_crypt", "ritual_actions"],
	["final", "unsent_letters", "final_actions"],
	["rescue", "black_altar", "scene_actions"],
]

func test_frame_identity_and_per_configuration_lifetime() -> void:
	var film := FORGE.new()
	add_child_autofree(film)
	var image := Image.create(96, 96, false, Image.FORMAT_RGBA8)
	image.fill_rect(Rect2i(10, 20, 30, 40), Color.WHITE)
	var first := ImageTexture.create_from_image(image)
	var second := ImageTexture.create_from_image(image)
	assert_eq(film._logical_frame_bounds(first), Rect2i(10, 20, 30, 40))
	assert_eq(film._logical_frame_bounds(first), Rect2i(10, 20, 30, 40))
	assert_eq(film._frame_bounds.size(), 1)
	assert_eq(film._logical_frame_bounds(second), Rect2i(10, 20, 30, 40))
	assert_eq(film._frame_bounds.size(), 2)
	assert_false(film.configure([], "leave"))
	assert_true(film._frame_bounds.is_empty(), "Even rejected reconfiguration drops old keys")
	image.fill(Color.TRANSPARENT)
	image.fill_rect(Rect2i(3, 5, 11, 15), Color.WHITE)
	var third := ImageTexture.create_from_image(image)
	assert_eq(film._logical_frame_bounds(third), Rect2i(3, 5, 11, 15), "New configuration measures anew")

func test_real_movie_cels_match_original_bounds_and_reseek_stays_bounded() -> void:
	for spec in CASES:
		var script: Script = load("res://scripts/travel/cinematic_v5/" + spec[0] + "_v5.gd")
		var film: Node2D = script.new()
		add_child_autofree(film)
		var actions: Array = script.call(spec[2], PARTY) if spec[0] == "forge" else script.call(spec[2], spec[1], PARTY)
		assert_false(actions.is_empty(), spec[1])
		if actions.is_empty(): continue
		var valid: bool = film.configure(PARTY, actions[0], true) if spec[0] == "forge" else film.configure_scene(spec[1], PARTY, actions[0], true)
		assert_true(valid, spec[1])
		if not valid: continue
		for i in 397: film.seek(i / 60.0)
		assert_true(film._frame_bounds.size() > 0, spec[1])
		# Verify every touched texture against the original uncached operation.
		for texture: Texture2D in film._frame_bounds:
			assert_eq(film._frame_bounds[texture], VIS.logical_image(texture).get_used_rect(), spec[1])
		var count: int = film._frame_bounds.size()
		for i in 397: film.seek(i / 60.0)
		assert_eq(film._frame_bounds.size(), count, spec[1] + " no extra keys on repeat")
		valid = film.configure([], "leave") if spec[0] == "forge" else film.configure_scene(spec[1], [], "invalid")
		assert_false(valid, spec[1] + " rejects invalid party/action")
		assert_true(film._frame_bounds.is_empty(), spec[1] + " releases old geometry")
		film.free()
