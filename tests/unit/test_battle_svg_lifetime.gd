extends GutTest
const PASS := preload("res://scripts/battle/battle_ds3_pass.gd")
const SOURCE := "res://assets/pixel/ui/battle_ds3_d298/"
const FILES := ["battle_command_plate.svg", "battle_fight_plate.svg", "battle_filigree.svg"]

func test_imported_decor_is_pinned_and_reused_across_mounts() -> void:
	var ids := {}
	for asset: String in FILES:
		var texture: Texture2D = PASS.GOTHIC_ART[asset]
		assert_not_null(texture, asset)
		assert_eq(texture.resource_path, SOURCE+asset, "same approved source")
		assert_gt(texture.get_width(), 0, asset)
		assert_gt(texture.get_height(), 0, asset)
		ids[asset] = texture.get_instance_id()
	# Exercise real TextureRects and scene lifetimes, not reference-only loads.
	for mount in 30:
		var parent := Panel.new()
		add_child(parent)
		for asset: String in FILES:
			var node_name := "Decor"+str(FILES.find(asset))
			var art := PASS._svg_decor(parent, node_name, asset, Vector2(7, 9), Vector2(66, 37), Color(1,1,1,0.8))
			assert_eq(art.texture.get_instance_id(), ids[asset], "same pinned imported resource")
			assert_eq(art.mouse_filter, Control.MOUSE_FILTER_IGNORE)
			assert_eq(art.position, Vector2(7, 9))
			assert_eq(art.size, Vector2(66, 37))
			assert_eq(art.modulate, Color(1,1,1,0.8))
			assert_eq(PASS._svg_decor(parent, node_name, asset, Vector2.ZERO, Vector2.ZERO, Color.WHITE), art, "idempotent")
		parent.queue_free()
		await get_tree().process_frame
		assert_false(is_instance_valid(parent))
		for asset: String in FILES:
			assert_true(is_instance_id_valid(ids[asset]), "resource survives unmounted scene")

# Reproduce the actual default-crypt _ready -> living material attachment
# before the final encounter plate replaces it. No skip of native/headless
# rendering and no production repair assumed for the intermittent CI RID.
func test_default_crypt_living_backdrop_mount_switch_and_teardown() -> void:
	const BACKDROP := preload("res://scripts/battle/authored_backdrop.gd")
	const PROFILE := preload("res://scripts/battle/living_arena_profile.gd")
	var mask := PROFILE.mask_for("crypt")
	for index in 30:
		var node := BACKDROP.new()
		add_child(node)
		await get_tree().process_frame
		assert_eq(node.arena_id,"crypt")
		assert_not_null(node.texture)
		assert_eq(node.texture.get_size(),Vector2(1280,720))
		assert_same(node.material,node.living_material)
		assert_same(node.living_material.get_shader_parameter("source_plate"),node.texture)
		assert_same(node.living_material.get_shader_parameter("region_mask"),mask)
		node.set_arena_id("crypt","defiled_laboratory")
		assert_null(node.material)
		node.set_arena_id("graveyard")
		assert_not_null(node.material)
		await get_tree().process_frame
		node.queue_free()
		await get_tree().process_frame
		assert_false(is_instance_valid(node))
		assert_same(PROFILE.mask_for("crypt"),mask)
