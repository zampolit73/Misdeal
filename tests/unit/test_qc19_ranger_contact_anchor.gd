extends GutTest

const FX := preload("res://scripts/battle/combat_readability_preview.gd")


func test_primary_arrow_follows_only_actual_recipient_and_keeps_original_bearing() -> void:
	var fx := FX.new()
	add_child_autofree(fx)
	var victim := Node2D.new()
	add_child_autofree(victim)
	var other := Node2D.new()
	add_child_autofree(other)
	victim.position = Vector2(100, 20)
	other.position = Vector2(100, 20)
	assert_false(fx.qa_ranger_contact_anchor)
	fx.ranged_contact("ranger", Vector2.ZERO, Vector2(20, 0), victim.global_position, true, false, victim)
	fx.qa_ranger_contact_anchor = true
	fx.ranged_contact("ranger", Vector2.ZERO, Vector2(20, 0), victim.global_position, true, false, victim)
	other.position += Vector2(20, 0)
	assert_eq(fx._arrow_contact_offset(fx.marks[1]), Vector2.ZERO)
	victim.position += Vector2(9, 3)
	assert_eq(fx._arrow_contact_offset(fx.marks[0]), Vector2.ZERO)
	assert_eq(fx._arrow_contact_offset(fx.marks[1]), Vector2(9, 3))
	assert_eq(fx.marks[0].target, fx.marks[1].target)
	assert_eq(fx.marks[0].source, fx.marks[1].source)
	victim.position += Vector2(100, 0)
	assert_almost_eq(fx._arrow_contact_offset(fx.marks[1]).length(), 24.0, 0.001)
	victim.queue_free()
	assert_eq(fx._arrow_contact_offset(fx.marks[1]), Vector2.ZERO)
	fx._process(0.19)
	assert_true(fx.marks.is_empty())
	assert_false(fx.is_processing())


func test_non_primary_and_other_role_marks_remain_original() -> void:
	var fx := FX.new()
	add_child_autofree(fx)
	var victim := Node2D.new()
	add_child_autofree(victim)
	fx.qa_ranger_contact_anchor = true
	fx.ranged_contact("ranger", Vector2.ZERO, Vector2(20, 0), Vector2(100, 20), false, false, victim)
	fx.ranged_contact("ranger", Vector2.ZERO, Vector2.ZERO, Vector2(100, 20), true, true, victim)
	fx.ranged_contact("road_deserter_crossbow", Vector2.ZERO, Vector2.ZERO, Vector2(100, 20), true, false, victim)
	fx.ranged_contact("mage", Vector2.ZERO, Vector2.ZERO, Vector2(100, 20), true, false, victim)
	assert_eq(fx.marks.size(), 4)
	for mark in fx.marks:
		assert_false(mark.has("recipient_ref"))
	fx.clear_all()
	assert_true(fx.marks.is_empty())
