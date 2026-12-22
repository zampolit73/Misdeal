extends Node2D
## Hover-only, read-only projection of the opening order. No executor is
## instantiated and no target is committed until combat actually starts.
const POLICY := preload("res://scripts/battle/planning/battle_plan_executor.gd")
const PRESETS := preload("res://scripts/battle/planning/battle_plan_presets.gd")
const INK := Color("241611db")
const GOLD := Color("f4ca80")
const HUNT := Color("ff9569")
const GUARD := Color("9adbd2")
var silhouettes: Array[Rect2] = []
var mode := ""
var routes: Array[Dictionary] = []
var warning := ""

func clear() -> void:
	mode = ""
	routes.clear()
	silhouettes.clear()
	warning = ""
	hide()

func inspect(units: Array, tactic: String) -> void:
	clear()
	mode = tactic
	var targets := 0
	var specialists := false
	for hero: BattleUnit in units:
		if not is_instance_valid(hero) or not hero.alive: continue
		var center := hero.get_global_transform_with_canvas() * Vector2.ZERO
		silhouettes.append(Rect2(center - Vector2(43,87),Vector2(86,147)))
		if hero.team != 0 or hero.visual_role == "jack": continue
		var order := PRESETS.step(tactic, "support" if tactic == "hunt" else "nearest")
		if tactic == "staged":
			order = PRESETS.staged_orders(hero.visual_role)[0]
		var enemy := POLICY.initial_target(hero, order, hero.global_position)
		var start := hero.get_global_transform_with_canvas() * Vector2(0, 31)
		var item := {"opening":order.tactic, "start":start, "role":hero.visual_role, "range":hero.attack_range + POLICY.HOLD_RADIUS}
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
	var marked := {}
	for item in routes:
		var a: Vector2 = item.start
		var tint := HUNT if item.opening == "hunt" else (GUARD if item.opening == "defense" else GOLD)
		if item.opening == "defense":
			# Movement limit and potential reach in actual battle coordinates.
			_circle(a, POLICY.HOLD_RADIUS, tint, false)
			_circle(a, item.range, tint, true)
		if not item.has("end"): continue
		var b: Vector2 = item.end
		var direction := a.direction_to(b)
		if a.distance_to(b) > 85:
			var origin := a + direction * 31.0
			var end := b - direction * 41.0
			var wing := direction.orthogonal() * 5.0
			for n in range(0, int(origin.distance_to(end)), 17):
				var first := origin + direction * n
				var last := first.move_toward(end, 10)
				if _clear(first) and _clear(last):
					draw_line(first, last, INK, 4.0, true)
					draw_line(first, last, tint, 1.8, true)
			draw_colored_polygon(PackedVector2Array([end + direction * 10.0, end - direction * 5.0 + wing, end - direction * 5.0 - wing]), tint)
		if not marked.has(b):
			marked[b] = true
			for side in [-1, 1]:
				var tip := b + Vector2(32 * side, 0)
				var points := PackedVector2Array([tip + Vector2(-7 * side,-8),tip,tip + Vector2(-7 * side,8)])
				draw_polyline(points, INK, 5.0, true)
				draw_polyline(points, tint, 2.5, true)

func _clear(point: Vector2) -> bool:
	if point.y < 124 or point.y > 656 or point.x < 8 or point.x > 1272: return false
	for box in silhouettes:
		if box.has_point(point): return false
	return true

func _circle(center: Vector2, radius: float, tint: Color, dashed: bool) -> void:
	for n in 128:
		if dashed and n%2 == 1: continue
		var a := center + Vector2.from_angle(TAU*n/128.0)*radius
		var b := center + Vector2.from_angle(TAU*(n+1)/128.0)*radius
		if not _clear(a) or not _clear(b): continue
		draw_line(a,b,INK,3,true)
		draw_line(a,b,Color(tint, 0.62 if dashed else 0.92),1.5,true)
