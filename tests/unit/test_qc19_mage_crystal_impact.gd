extends GutTest

const FX := preload("res://scripts/battle/combat_readability_preview.gd")


func test_mage_crystal_facets_are_local_deterministic_and_bounded() -> void:
	for direction in [Vector2.RIGHT, Vector2.LEFT, Vector2(0.6, 0.8)]:
		for frame in range(15):
			var t := float(frame) / 14.0
			var facets := FX._mage_crystal_facets(direction, t)
			assert_eq(facets, FX._mage_crystal_facets(direction, t))
			assert_eq(facets.size(), 8 if t < 0.30 else 5)
			for facet: Dictionary in facets:
				for point: Vector2 in facet.points:
					assert_lte(point.length(), 34.0, "No long-range beam or large overlay")
					assert_true(is_finite(point.x) and is_finite(point.y))


func test_mage_crystal_impact_does_not_change_marks_or_cleanup() -> void:
	var a := FX.new()
	var b := FX.new()
	add_child_autofree(a)
	add_child_autofree(b)
	assert_false(a.qa_mage_crystal_impact)
	b.qa_mage_crystal_impact = true
	for fx in [a,b]:
		fx.ranged_contact("mage", Vector2.ZERO, Vector2(30, 10), Vector2(100, 20), true)
		fx.ranged_contact("mage", Vector2.ZERO, Vector2.ZERO, Vector2(110, 30), true, true)
		fx.ranged_contact("mage", Vector2.ZERO, Vector2(30, 10), Vector2(140, 20), false)
		fx.ranged_contact("ranger", Vector2.ZERO, Vector2(30, 10), Vector2(100, 20), true)
	assert_eq(a.marks, b.marks)
	assert_eq(a.marks.size(), 4)
	a._process(0.25)
	b._process(0.25)
	assert_true(a.marks.is_empty())
	assert_true(b.marks.is_empty())
	a.clear_all()
	b.clear_all()
	assert_false(a.is_processing())
	assert_false(b.is_processing())
