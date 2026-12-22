extends Node2D
## Hover-only, read-only projection of the opening order. No executor is
## instantiated and no target is committed until combat actually starts.
const POLICY := preload("res://scripts/battle/planning/battle_plan_executor.gd")
const PRESETS := preload("res://scripts/battle/planning/battle_plan_presets.gd")
const INK := Color("241611db")
const GOLD := Color("f4ca80")
const HUNT := Color("ff9569")
const GUARD := Color("9adbd2")
var mode := ""
var routes: Array[Dictionary] = []
var warning := ""

func clear() -> void:
	mode = ""
	routes.clear()
	warning = ""
	hide()

func inspect(units: Array, tactic: String) -> void:
	clear()
	mode = tactic
	var order := PRESETS.step(tactic, "support" if tactic == "hunt" else "nearest")
	var targets := 0
	var specialists := false
	for hero: BattleUnit in units:
		if not is_instance_valid(hero) or not hero.alive or hero.team != 0 or hero.visual_role == "jack": continue
		var enemy := POLICY.initial_target(hero, order, hero.global_position)
		var start := hero.get_global_transform_with_canvas() * Vector2(0, 31)
		var item := {"start":start, "role":hero.visual_role, "range":hero.attack_range + POLICY.HOLD_RADIUS}
		if is_instance_valid(enemy):
			item.end = enemy.get_global_transform_with_canvas() * Vector2(0, 31)
			targets += 1
			specialists = specialists or enemy.is_support_role() or enemy.minimum_range > 0 or enemy.attack_range >= 100
		routes.append(item)
	if tactic == "hunt" and not specialists:
		warning = "Нет поддержки · цель — ближайший"
	if tactic == "defense" and targets == 0:
		warning = "Враги пока вне досягаемости"
	show()
	queue_redraw()

func _draw() -> void:
	var tint := HUNT if mode == "hunt" else (GUARD if mode == "defense" else GOLD)
	var marked := {}
	for item in routes:
		var a: Vector2 = item.start
		if mode == "defense":
			# Movement limit and potential reach in actual battle coordinates.
			draw_arc(a, POLICY.HOLD_RADIUS, 0, TAU, 72, Color(INK, 0.8), 4, true)
			draw_arc(a, POLICY.HOLD_RADIUS, 0, TAU, 72, Color(tint, 0.9), 1.6, true)
			for j in 48:
				draw_arc(a, item.range, j*TAU/48, (j+0.55)*TAU/48, 3, Color(tint, 0.55), 1.4, true)
		if not item.has("end"): continue
		var b: Vector2 = item.end
		var direction := a.direction_to(b)
		if a.distance_to(b) > 85:
			var origin := a + direction * 31.0
			var end := b - direction * 41.0
			var wing := direction.orthogonal() * 5.0
			draw_line(origin, end, INK, 4.0, true)
			draw_dashed_line(origin, end, tint, 1.8, 9.0, true, true)
			draw_colored_polygon(PackedVector2Array([end + direction * 10.0, end - direction * 5.0 + wing, end - direction * 5.0 - wing]), tint)
		if not marked.has(b):
			marked[b] = true
			for side in [-1, 1]:
				var tip := b + Vector2(32 * side, 0)
				var points := PackedVector2Array([tip + Vector2(-7 * side,-8),tip,tip + Vector2(-7 * side,8)])
				draw_polyline(points, INK, 5.0, true)
				draw_polyline(points, tint, 2.5, true)
