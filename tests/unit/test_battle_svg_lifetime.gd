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
