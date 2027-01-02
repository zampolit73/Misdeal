extends GutTest
const INTENT := preload("res://scripts/battle/planning/tactical_intent.gd")
const POLICY := preload("res://scripts/battle/planning/battle_plan_executor.gd")
const PLAN := preload("res://scripts/battle/planning/hero_battle_plan.gd")
const PRESET := preload("res://scripts/battle/planning/battle_plan_presets.gd")
const THREAD := preload("res://scripts/table/journey_thread.gd")
const OFFERS := preload("res://scripts/table/table_offer_skin.gd")
const PACE := preload("res://scripts/travel/travel_chrome.gd")
const UNIT := preload("res://scenes/battle/unit.tscn")
const KNIGHT := preload("res://resources/units/knight.tres")

func _spawn(arena: Node2D, team: int, at: Vector2) -> BattleUnit:
	var actor: BattleUnit = UNIT.instantiate()
	actor.configure(KNIGHT,team,at)
	arena.add_child(actor)
	actor.set_process(false)
	return actor

func test_aim_is_read_only_and_uses_real_opening_resolution() -> void:
	var arena := Node2D.new()
	add_child_autofree(arena)
	var hero := _spawn(arena, 0, Vector2(100, 280))
	var near := _spawn(arena, 1, Vector2(410, 275))
	var healer := _spawn(arena, 1, Vector2(690, 330))
	healer.support_heal_interval = 3
	var projection := INTENT.new()
	arena.add_child(projection)
	for tactic in ["assault","hunt","defense"]:
		var plan := PLAN.new()
		PRESET.apply({"knight":plan},tactic)
		var original := plan.orders.duplicate(true)
		projection.inspect([hero,near,healer],tactic)
		assert_eq(plan.orders,original)
		assert_null(hero.target)
		assert_null(hero.plan_executor)
		var policy := POLICY.new(hero,plan)
		policy.index = 0
		policy.anchor = hero.global_position
		var actual := policy.choose_target(null)
		if tactic == "defense":
			assert_null(actual)
			assert_false(projection.warning.is_empty())
			assert_false(projection.routes[0].has("end"))
		else:
			assert_same(actual, healer if tactic == "hunt" else near)
			assert_eq(projection.routes[0].end, actual.get_global_transform_with_canvas()*Vector2(0,31))
		policy.disconnect_unit()
	healer.alive = false
	projection.inspect([hero,near,healer],"hunt")
	assert_false(projection.warning.is_empty())
	projection.clear()
	assert_true(projection.routes.is_empty())
	assert_false(projection.visible)

func test_replays_are_scoped_to_a_non_story_choice() -> void:
	var prior := PACE.full_capture
	PACE.full_capture = false
	var key := PACE.repeat_key({"resolved_card_id":"lost_purse","visual_action":"safe"})
	assert_false(key.is_empty())
	assert_ne(key, PACE.repeat_key({"resolved_card_id":"lost_purse","visual_action":"greedy"}))
	for id in ["jack","black_altar","chained_prisoner","whispering_well","bone_tax","moon_seal","act2_gart_last_offer"]:
		assert_eq(PACE.repeat_key({"resolved_card_id":id,"visual_action":"safe"}),"")
	PACE.full_capture = true
	assert_eq(PACE.pace(key),1.0)
	assert_true(PACE.should_show("ash_rest","knight"))
	PACE.full_capture = prior

func test_choice_centers_the_dealt_card_without_enlarging_it_or_copying_its_art() -> void:
	var state := Node.new()
	add_child_autofree(state)
	for factor in [1.0, OFFERS.HALL_SCALE]:
		var card := Button.new()
		add_child_autofree(card)
		card.size = Vector2(185, 338)
		card.position = OFFERS.offer_origin(OFFERS.LEFT_CARD_POSITION, card.size.x)
		card.scale = Vector2.ONE * factor
		var art := TextureRect.new()
		art.name = "Art"
		art.texture = GradientTexture2D.new()
		card.add_child(art)
		var start := card.position
		var scale_at_deal := card.scale
		THREAD.enter(state, card, {"id": "ash_rest"})
		assert_eq(state.get_meta(THREAD.KEY).art, art.texture)
		var motion := card.create_tween().set_parallel(true)
		motion.pause()
		OFFERS.animate_choice(card, motion, true)
		for i in range(12):
			if not motion.is_valid():
				break
			motion.custom_step(1.0 / 30.0)
			assert_eq(card.scale, scale_at_deal)
			assert_eq(card.position.y, start.y)
			assert_eq(card.get_child_count(), 1)
		assert_almost_eq(card.position.x + card.size.x * 0.5, 640.0, 0.01)


func test_progress_is_read_only_at_every_position_and_does_not_add_a_control() -> void:
	var table := Control.new()
	add_child_autofree(table)
	var fate := Button.new()
	fate.name = "FateSpreadButton"
	table.add_child(fate)
	var state := Node.new()
	add_child_autofree(state)
	var history := []
	for count in 13:
		var marker := THREAD.new()
		marker.present(table,state,2,history)
		assert_eq(marker.count,count)
		assert_eq(history.size(),count)
		assert_eq(marker.get_child_count(),0)
		assert_true(fate.tooltip_text.contains("Гарт"))
		marker.free()
		history.append({"id":str(count),"title":"Глава %s"%count})
	state.set_meta(&"ux21_selected",{"session":{},"id":"0","act":2,"slot":1})
	var after_load := THREAD.new()
	after_load.present(table,state,2,history.slice(0,1))
	assert_false(after_load.returning)
	assert_false(state.has_meta(&"ux21_selected"))


func test_maneuver_uses_real_per_role_orders_and_never_commands_jack() -> void:
	var arena := Node2D.new()
	add_child_autofree(arena)
	var actors: Array = []
	var plans := {}
	for role in ["knight","mage","ranger","jack"]:
		var actor := _spawn(arena,0,Vector2(100,240+actors.size()*45))
		actor.visual_role = role
		actors.append(actor)
		if role != "jack": plans[role] = PLAN.new()
	actors.append(_spawn(arena,1,Vector2(520,260)))
	var projection := INTENT.new()
	arena.add_child(projection)
	projection.inspect(actors,"staged")
	assert_eq(projection.routes.size(),3)
	PRESET.apply(plans,"staged")
	for item in projection.routes:
		assert_eq(item.opening,plans[item.role].orders[0].tactic)
		assert_eq(plans[item.role].orders.size(),2 if item.role=="mage" else 3)
	assert_null(actors[3].plan_executor)

func test_party_lines_follow_the_actual_party() -> void:
	var journey := preload("res://scripts/battle/victory_journey.gd")
	assert_true(journey.party_line(["mage"],[],false,1,"").is_empty())
	assert_true(journey.party_line(["ranger"],["ranger"],true,2,"").contains("Джек"))
	assert_true(journey.party_line(["mage","knight"],["mage"],false,2,"mage").contains("Рыцарь"))
	assert_false(journey.party_line(["ranger"],[],false,2,"").contains("Джек"))
