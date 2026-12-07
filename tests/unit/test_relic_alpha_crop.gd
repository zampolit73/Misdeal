extends GutTest
const ART := preload("res://scripts/ui/artifact_art_catalog.gd")

func _source_image(path: String) -> Image:
	# Test source bytes on CPU, not renderer output or imported texture readback.
	var image := Image.new()
	assert_eq(image.load_webp_from_buffer(FileAccess.get_file_as_bytes(path)), OK, path)
	return image

func test_all_25_trimmed_views_match_approved_source_alpha_bounds() -> void:
	assert_eq(ART.TRIM_V2.size(), RunState.ARTIFACT_PATHS.size())
	for id: String in RunState.ARTIFACT_PATHS:
		var source := ART.get_reliquary_texture(id)
		var trimmed := ART.get_trimmed_reliquary_texture(id) as AtlasTexture
		var image := _source_image(ART.RELIC_V2_ROOT+id+".webp")
		assert_not_null(source,id)
		assert_not_null(trimmed,id)
		assert_not_null(image,id)
		if trimmed==null or image==null:
			continue
		assert_eq(trimmed.atlas,source,id+" same imported texture, no new RID")
		assert_eq(Rect2i(trimmed.region),image.get_used_rect(),id+" exact visible crop")
		assert_eq(trimmed.get_size(),Vector2(image.get_used_rect().size),id+" identical icon aspect")
		assert_true(trimmed.filter_clip,id)
	assert_null(ART.get_trimmed_reliquary_texture("not_a_relic"))

func test_all_legacy_alpha_bounds_match_original_cells() -> void:
	var regular := _source_image("res://assets/pixel/ui/wizard_archive/relics.webp")
	var legacy := _source_image("res://assets/pixel/ui/wizard_archive/legacy_relics.webp")
	assert_eq(ART.TRIM_LEGACY.size(),13)
	for id: String in ART.RELIQUARY_IDS:
		var index: int=ART.RELIQUARY_IDS.find(id)
		var cell:=Rect2i(index%3*ART.RELIQUARY_CELL,(index/3)*ART.RELIQUARY_CELL,ART.RELIQUARY_CELL,ART.RELIQUARY_CELL)
		assert_eq(ART.TRIM_LEGACY[id],regular.get_region(cell).get_used_rect(),id)
	for id: String in ART.ARTIFACT_INDEX:
		var cell:=Rect2i(ART.ARTIFACT_INDEX[id]*ART.RELIQUARY_CELL,0,ART.RELIQUARY_CELL,ART.RELIQUARY_CELL)
		assert_eq(ART.TRIM_LEGACY[id],legacy.get_region(cell).get_used_rect(),id)
