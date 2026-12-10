extends Node2D
## Ranged feedback and isolated A/B melee previews. Never call combat rules or RNG.
## All positions arrive in the same 2D space used by authoritative attacks.

const AUDIO_PROFILE := preload("res://scripts/battle/combat_audio.gd")
const QA_NODE := "CombatReadabilityPreview"
const LIVE_NODE := "CombatRangedFeedback"
const FLOOR_Y := 36.0
const CHEST_Y := -18.0
const WINDUP := 0.22
const CONTACT_POSE_TIME := 0.105
const GART_WINDUP := 0.36
const GART_CONTACT_HOLD := 0.155
const GART_RECOVERY := 0.235
const MAX_MARKS := 18
const CLEANUP_AFTER := 0.11
const STEEL := Color("efdbab")
const ARROW_SHAFT := Color("a67b53")
const ARROW_FEATHER := Color("ded0ab")
const ARROW_HEAD := Color("c3bba5")
const SPELL_ASH := Color("78558e")
const SPELL_SHARD := Color("bc91d5")
const SPELL_CORE := Color("e9c8f2")
const UNDEAD_MAGIC := [Color("adcbb3"), Color("81a497"), Color("486c65")]
const ALCHEMIST_MAGIC := [Color("e3d594"), Color("a5a361"), Color("6c6740")]
const INK := Color("34201c")
const BONE := Color("f4ddaa")

var enabled := true
# QC-19 opt-in: short primary Ranger contact follows only its true recipient.
var qa_ranger_contact_anchor := false
var windups: Dictionary = {}
var marks: Array[Dictionary] = []
var clock := 0.0
var _ranged_canvas: Node2D


static func supports(role: String, team: int) -> bool:
	return (team == 0 and role in ["knight", "ranger", "mage"]) or (team == 1 and role == "gart")


static func ranged_family(role: String) -> String:
	if role in AUDIO_PROFILE.RANGED_ROLES:
		return "arrow"
	if role in AUDIO_PROFILE.MAGIC_ROLES:
		return "spell"
	# Fire pots and authored encounter hazards keep their dedicated effects.
	return ""


static func windup_seconds(role: String) -> float:
	return GART_WINDUP if role == "gart" else WINDUP

func set_preview(value: bool) -> void:
	enabled = value
	clear_all()


func clear_all() -> void:
	windups.clear()
	marks.clear()
	set_process(false)
	_redraw()


func clear_windup(id: int) -> void:
	if windups.erase(id):
		_redraw()


func show_windup(id: int, role: String, source: Vector2, target: Vector2, remaining: float, radius: float) -> void:
	var duration := windup_seconds(role)
	if not enabled or remaining <= 0.0 or remaining > duration:
		clear_windup(id)
		return
	windups[id] = {
		"role": role, "source": to_local(source), "target": to_local(target), "radius": radius,
		"progress": clampf(1.0 - remaining / duration, 0.0, 1.0), "updated": clock,
	}
	set_process(true)
	_redraw()


func contact(role: String, source: Vector2, target: Vector2, mitigated: bool) -> void:
	if not enabled:
		return
	_add_mark({
		"role": role, "source": to_local(source), "target": to_local(target),
		"mitigated": mitigated, "age": 0.0, "lifetime": 0.19 if role == "knight" else 0.15,
	})


func ranged_contact(role: String, source: Vector2, release: Vector2, target: Vector2, hit: bool, secondary := false, victim: Node2D = null) -> void:
	var family := ranged_family(role)
	if not enabled or family.is_empty():
		return
	var mark := {
		"role": role, "family": family, "source": to_local(source), "release": to_local(release), "target": to_local(target),
		"hit": hit, "secondary": secondary, "age": 0.0, "lifetime": 0.24 if family == "spell" else 0.18,
	}
	if qa_ranger_contact_anchor and role == "ranger" and hit and not secondary and is_instance_valid(victim):
		mark["recipient_ref"] = weakref(victim)
		mark["recipient_start"] = to_local(victim.global_position)
	_add_mark(mark)


func gart_impact(center: Vector2, radius: float, actual_hits: Array[Vector2]) -> void:
	if not enabled:
		return
	var points := PackedVector2Array()
	for point in actual_hits:
		points.append(to_local(point))
	_add_mark({"role": "gart", "target": to_local(center), "radius": radius,
		"hits": points, "age": 0.0, "lifetime": 0.24})


func _add_mark(mark: Dictionary) -> void:
	if marks.size() >= MAX_MARKS:
		marks.pop_front()
	marks.append(mark)
	set_process(true)
	_redraw()


func _ready() -> void:
	# Crystal sparks and the arrow sit on the painted actor, below the
	# existing damage numbers. Floor marks keep their original layer.
	_ranged_canvas = Node2D.new()
	_ranged_canvas.name = "LocalRangedInk"
	_ranged_canvas.z_as_relative = false
	# Actor depth stays below this, scoped front parapets (1100) stay above.
	_ranged_canvas.z_index = 1050
	_ranged_canvas.draw.connect(_draw_ranged)
	add_child(_ranged_canvas)
	set_process(false)


func _redraw() -> void:
	queue_redraw()
	if is_instance_valid(_ranged_canvas):
		_ranged_canvas.queue_redraw()


func _process(delta: float) -> void:
	clock += delta
	for id in windups.keys():
		if clock - float(windups[id].updated) > CLEANUP_AFTER:
			windups.erase(id)
	for i in range(marks.size() - 1, -1, -1):
		marks[i].age += delta
		if float(marks[i].age) >= float(marks[i].lifetime):
			marks.remove_at(i)
	_redraw()
	if windups.is_empty() and marks.is_empty():
		set_process(false)


func _draw() -> void:
	for mark in marks:
		var progress := clampf(float(mark.age) / float(mark.lifetime), 0.0, 1.0)
		var fade := 1.0 - smoothstep(0.16, 1.0, progress)
		match mark.role:
			"knight":
				_slash(mark.source, mark.target, fade, mark.mitigated)
			"gart":
				for point in mark.hits:
					# These ticks are for actual recorded HP loss, never inferred
					# by a second pass over the combat roster.
					_aim(point + Vector2(0.0, FLOOR_Y), Color(BONE, fade))


func _draw_ranged() -> void:
	for mark in marks:
		if not mark.has("family"):
			continue
		var progress := clampf(float(mark.age) / float(mark.lifetime), 0.0, 1.0)
		var fade := 1.0 - smoothstep(0.16, 1.0, progress)
		if mark.family == "arrow":
			_wooden_arrow(mark, progress, fade)
		else:
			_arcane_cinders(mark, progress, fade)


func _aim(center: Vector2, tint: Color) -> void:
	for side: float in [-1.0, 1.0]:
		var a := center + Vector2(side * 18.0, -4.0)
		var b := center + Vector2(side * 22.0, 0.0)
		var c := center + Vector2(side * 18.0, 4.0)
		draw_polyline(PackedVector2Array([a, b, c]), Color(INK, tint.a), 3.8, true)
		draw_polyline(PackedVector2Array([a, b, c]), tint, 1.8, true)


func _slash(source: Vector2, target: Vector2, fade: float, mitigated: bool) -> void:
	var sign_x := -1.0 if target.x < source.x else 1.0
	var end := target + Vector2(-sign_x * 23.0, CHEST_Y)
	if mitigated:
		# An actual damage-reduction event: a small hard spark, not a claim
		# of immunity or a new blocking mechanic.
		draw_line(end + Vector2(-5, -9), end + Vector2(7, 7), Color(STEEL, fade), 2.0, true)
		draw_line(end + Vector2(-7, 5), end + Vector2(5, -5), Color(BONE, fade * 0.8), 1.5, true)
		return
	var points := PackedVector2Array([
		end + Vector2(-sign_x * 32.0, -18.0),
		end + Vector2(-sign_x * 19.0, -7.0),
		end + Vector2(-sign_x * 8.0, 0.0),
		end + Vector2(0.0, 3.0),
	])
	draw_polyline(points, Color(INK, fade * 0.84), 4.0, true)
	draw_polyline(points, Color(STEEL, fade * 0.92), 2.0, true)


# Keep the existing impact bearing and local ink; never launch a second projectile.
# A weak reference cannot extend an actor's lifecycle. Large discontinuities
# are bounded, and missing actors fall back to the original contact.
func _arrow_contact_offset(mark: Dictionary) -> Vector2:
	if not mark.has("recipient_ref"):
		return Vector2.ZERO
	var ref: WeakRef = mark.recipient_ref
	var actor := ref.get_ref() as Node2D
	if not is_instance_valid(actor) or not actor.is_inside_tree() or actor.is_queued_for_deletion():
		return Vector2.ZERO
	var start: Vector2 = mark.recipient_start
	return (to_local(actor.global_position) - start).limit_length(24.0)


func _wooden_arrow(mark: Dictionary, progress: float, fade: float) -> void:
	var source: Vector2 = mark.source
	var target: Vector2 = mark.target
	var release: Vector2 = mark.release
	var bearing := source.direction_to(target)
	if bearing.is_zero_approx():
		bearing = Vector2.RIGHT
	var normal := bearing.orthogonal()
	if mark.role == "ranger" and not mark.secondary and progress < 0.44:
		# Local bow release: two small flecks, no tracer leaving the bow.
		_fleck(release + normal * 5.0 - bearing * (3.0 + 8.0 * progress), ARROW_FEATHER, fade, 2.0)
		_fleck(release - normal * 5.0 - bearing * (6.0 + 8.0 * progress), ARROW_SHAFT, fade, 2.0)
	if not mark.hit:
		return
	var contact_point := target + Vector2(0.0, CHEST_Y) - bearing * 15.0 + _arrow_contact_offset(mark)
	if mark.secondary:
		# A relic's splash is not a second arrow.
		_fleck(contact_point + normal * 5.0 * progress, ARROW_SHAFT, fade, 3.0)
		return
	# The short shaft is already at contact on the damage frame. It flexes
	# there and fades; it never crosses space after the target has reacted.
	var tip := contact_point
	# The Act II crossbow leaves one shorter bolt, not a full-length arrow.
	var shaft_length := 17.0 if mark.role == "road_deserter_crossbow" else 23.0
	var tail := tip - bearing * shaft_length + normal * sin(progress * TAU * 2.0) * (1.0 - progress) * 2.0
	var joint := tail.lerp(tip, 0.28)
	_ranged_canvas.draw_line(tail.round(), tip.round(), Color(INK, fade), 4.0)
	_ranged_canvas.draw_line(tail.round(), (tip - bearing * 4.0).round(), Color(ARROW_SHAFT, fade), 2.0)
	_triangle(tail + normal * 4.0, tail - normal * 3.0, joint, ARROW_FEATHER, fade)
	_triangle(tip, tip - bearing * 7.0 + normal * 3.0, tip - bearing * 7.0 - normal * 3.0, ARROW_HEAD, fade)


func _arcane_cinders(mark: Dictionary, progress: float, fade: float) -> void:
	var release: Vector2 = mark.release
	var target: Vector2 = mark.target
	var source: Vector2 = mark.source
	var palette: Array[Color] = [SPELL_CORE, SPELL_SHARD, SPELL_ASH]
	if mark.role == "plague_alchemist":
		palette.assign(ALCHEMIST_MAGIC)
	elif mark.role != "mage":
		palette.assign(UNDEAD_MAGIC)
	if mark.role == "mage" and not mark.secondary and progress < 0.65:
		# Cinders break off the actual crystal pose; never connect two points.
		_cinder_cluster(release, progress * 1.36, fade * 0.78, 13.0, 4, palette)
	if mark.hit:
		var side := -1.0 if target.x < source.x else 1.0
		var center := target + Vector2(-side * 13.0, CHEST_Y)
		if mark.role == "mage" and not mark.secondary:
			var bearing := source.direction_to(target)
			if bearing.is_zero_approx(): bearing = Vector2.RIGHT
			for facet in _mage_crystal_facets(bearing, progress):
				var points := PackedVector2Array()
				for p: Vector2 in facet.points:
					points.append((center + p).round())
				_ranged_canvas.draw_colored_polygon(points, Color(facet.tint, fade * float(facet.alpha)))
		else:
			_cinder_cluster(center, progress, fade, 24.0 if not mark.secondary else 13.0, 7 if not mark.secondary else 4, palette)



# A finite cluster of angular crystal facets, not a beam or another hit.
# The first few frames show a contrasting split core; then five fragments
# separate in the existing 0.24 s window. Local offsets only, no RNG.
static func _mage_crystal_facets(bearing: Vector2, progress: float) -> Array[Dictionary]:
	var facets: Array[Dictionary] = []
	var t := clampf(progress, 0.0, 1.0)
	var normal := bearing.orthogonal()
	var spread := 1.0 - pow(1.0 - t, 2.0)
	if t < 0.30:
		var core_scale := 1.0 - t * 1.8
		facets.append({"points": PackedVector2Array([-bearing * 10.0 * core_scale, -normal * 11.0 * core_scale, bearing * 12.0 * core_scale, normal * 10.0 * core_scale]), "tint": INK, "alpha": 0.84})
		facets.append({"points": PackedVector2Array([-bearing * 8.0 * core_scale, -normal * 8.0 * core_scale, bearing * 8.0 * core_scale, normal * 6.0 * core_scale]), "tint": SPELL_SHARD, "alpha": 0.95})
		facets.append({"points": PackedVector2Array([-bearing * 6.0 * core_scale, -normal * 7.0 * core_scale, bearing * 3.0 * core_scale, normal * 2.0 * core_scale]), "tint": SPELL_CORE, "alpha": 0.92})
	for i in range(5):
		var angle: float = [-1.30, -0.63, 0.22, 0.91, 2.27][i]
		var axis := bearing.rotated(angle)
		var cross := axis.orthogonal()
		var distance: float = [21.0, 25.0, 23.0, 20.0, 15.0][i]
		var at := axis * (5.0 + (distance - 5.0) * spread) - Vector2(0.0, 2.0 * t)
		var length := (8.0 if i % 2 == 0 else 6.0) * (1.0 - 0.62 * t)
		var width := (3.0 if i % 2 == 0 else 2.0) * (1.0 - 0.45 * t)
		facets.append({"points": PackedVector2Array([at - axis * length * 0.35 - cross * width, at + axis * length, at + cross * width * 0.7]), "tint": SPELL_CORE if i == 1 and t < 0.40 else (SPELL_ASH if i == 4 else SPELL_SHARD), "alpha": 0.92})
	return facets


func _cinder_cluster(center: Vector2, progress: float, fade: float, reach: float, count: int, palette: Array[Color]) -> void:
	var spread := 1.0 - pow(1.0 - progress, 2.0)
	if progress < 0.25:
		_fleck(center, palette[0], fade * 0.86, 6.0 * (1.0 - progress))
	for i in range(count):
		var angle := float(i) * TAU / float(count) + 0.25
		var axis := Vector2(cos(angle), sin(angle))
		var radius := (0.58 + 0.14 * float(i % 3)) * reach
		var point := center + axis * (4.0 + radius * spread) - Vector2(0.0, progress * 6.0)
		var tint := palette[1] if i % 3 != 1 else palette[2]
		_fleck(point, tint, fade, (5.0 if i % 2 == 0 else 3.0) * (1.0 - progress * 0.56))


func _fleck(center: Vector2, tint: Color, fade: float, size: float) -> void:
	var half := maxf(1.0, roundf(size * 0.5))
	var at := center.round()
	_ranged_canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(-half, 0), at + Vector2(0, -half),
		at + Vector2(half, 0), at + Vector2(0, half)]), Color(tint, fade))


func _triangle(a: Vector2, b: Vector2, c: Vector2, tint: Color, fade: float) -> void:
	_ranged_canvas.draw_colored_polygon(PackedVector2Array([a.round(), b.round(), c.round()]), Color(tint, fade))
