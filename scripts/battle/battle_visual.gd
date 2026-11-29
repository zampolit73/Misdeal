extends Control

const ARENA_CRYPT := "crypt"
const LIVING_PROFILE := preload("res://scripts/battle/living_arena_profile.gd")
const ARENA_GRAVEYARD := "graveyard"
const ARENA_GALLOWS := "gallows"
const ARENA_OSSUARY := "ossuary"
const ARENA_WARDEN := "warden"
const ARENA_BONE_CRUSH := "bone_crush"
const ARENA_BONE_SWARM := "bone_swarm"
const ARENA_GRAVE_CROSSFIRE := "grave_crossfire"
const ARENA_IRON_WALL := "iron_wall"
const ARENA_LAST_BELL := "last_bell"
const ARENA_FIRING_SQUARE := "firing_square"
const ARENA_BONE_RITUAL := "bone_ritual"
const ARENA_THREADBARE_THEATRE := "threadbare_theatre"
const ARENA_BLACK_CROSSING := "black_crossing"
const ARENA_BLACK_LANTERN_ROAD := "black_lantern_road"
const ARENA_GOLDEN_HARVEST := "act2_golden_harvest"
const ARENA_COURT_OF_THE_MUTE := "court_of_the_mute" # D268: Court has its own plate; no crypt glow.

var pulse: float = 0.0
var redraw_cooldown: float = 0.0
var boss_mode: bool = false
var boss_phase_two: bool = false
var arena_id: String = ARENA_CRYPT
var _living_backdrop := false
# D269: encounter-local optional theatrical light. Only the Court actually draws it.
var court_ambience_enabled := true

func set_arena_id(value: String, encounter_id: String = "") -> void:
	match value:
		ARENA_GRAVEYARD, ARENA_GALLOWS, ARENA_OSSUARY, ARENA_WARDEN, ARENA_BONE_CRUSH, ARENA_BONE_SWARM, ARENA_GRAVE_CROSSFIRE, ARENA_IRON_WALL, ARENA_LAST_BELL, ARENA_FIRING_SQUARE, ARENA_BONE_RITUAL, ARENA_THREADBARE_THEATRE, ARENA_BLACK_CROSSING, ARENA_BLACK_LANTERN_ROAD, ARENA_COURT_OF_THE_MUTE, ARENA_GOLDEN_HARVEST:
			arena_id = value
		_:
			arena_id = ARENA_CRYPT
	_living_backdrop = not LIVING_PROFILE.for_encounter(arena_id, encounter_id).is_empty()
	queue_redraw()

func set_court_ambience_enabled(enabled: bool) -> void:
	# F6-only visual A/B switch; no effect on combat, other arenas or card art.
	court_ambience_enabled = enabled
	queue_redraw()


func set_boss_mode(enabled: bool) -> void:
	boss_mode = enabled
	queue_redraw()

func set_boss_phase_two(enabled: bool) -> void:
	boss_phase_two = enabled
	queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _process(delta: float) -> void:
	if _living_backdrop: return
	pulse += delta
	redraw_cooldown -= delta
	if redraw_cooldown <= 0.0:
		redraw_cooldown = 0.05
		queue_redraw()

func _draw() -> void:
	# Pilot atmosphere is now masked in the existing backdrop, behind all actors.
	# Avoid stacking the legacy fog discs/bird or free-floating theatre dust.
	if _living_backdrop: return
	match arena_id:
		ARENA_GRAVEYARD, ARENA_GALLOWS, ARENA_GRAVE_CROSSFIRE, ARENA_LAST_BELL, ARENA_FIRING_SQUARE:
			_draw_graveyard_atmosphere()
		ARENA_OSSUARY, ARENA_BONE_RITUAL:
			_draw_ossuary_atmosphere()
		ARENA_WARDEN:
			_draw_warden_atmosphere()
		ARENA_BONE_CRUSH, ARENA_BONE_SWARM:
			_draw_bone_crush_atmosphere()
		ARENA_THREADBARE_THEATRE:
			_draw_threadbare_theatre_atmosphere()
		ARENA_COURT_OF_THE_MUTE:
			if court_ambience_enabled:
				_draw_court_ambience()
		ARENA_GOLDEN_HARVEST:
			pass # Open-air dusk; no crypt atmosphere.
		ARENA_BLACK_CROSSING:
			# Approved storm artwork already contains rain and sea spray.
			# Reserve battle overlays for the future encounter-specific wave warning.
			pass
		_:
			_draw_crypt_atmosphere()

	if boss_mode:
		_draw_boss_runes()

# D269: very restrained local theatrical depth pass on the pre-approved D264
# *upper architecture only*. Arena origin is screen (20,96); the actual Court
# battle floor starts at screen Y=532 / local Y=436. Every primitive here
# stays ABOVE local Y=336, at least 100px from the first walkable foot pixel.
# No painted figures, attacks, target markers, VFX on the floor, or UI plates.
# The baked D265 backdrop is still a QA placeholder, not final painted art.
func _draw_court_ambience() -> void:
	var slow := pulse * 0.73
	var breathing := 0.5 + 0.5 * sin(slow)
	# Soft shafts framed by the two Court lancet windows. Their low alpha
	# allows bronze throne/scales to stay dominant instead of flattening art.
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(388, 25), Vector2(455, 25),
			Vector2(685, 330), Vector2(580, 330)
		]),
		Color(0.36, 0.48, 0.57, 0.012 + breathing * 0.009)
	)
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(829, 25), Vector2(895, 25),
			Vector2(716, 326), Vector2(645, 326)
		]),
		Color(0.40, 0.49, 0.56, 0.011 + (1.0 - breathing) * 0.008)
	)

	# The four *existing* wall braziers are lit in the D265 raster itself;
	# merely breathe with their light, do not place new floating fire sprites.
	var braziers: Array[Vector2] = [
		Vector2(194, 246), Vector2(1040, 246),
		Vector2(146, 314), Vector2(1086, 314)
	]
	for i in range(braziers.size()):
		var center: Vector2 = braziers[i]
		var flicker := 0.5 + 0.5 * sin(pulse * (4.3 + float(i) * 0.41) + float(i) * 1.7)
		draw_circle(center, 64.0, Color(0.69, 0.26, 0.10, 0.009 + flicker * 0.008))
		draw_circle(center, 32.0, Color(0.97, 0.42, 0.15, 0.012 + flicker * 0.012))

	# A few visible suspended grains ONLY inside the sconce/arch volumes.
	# Asymmetric placements and 0.05-second frame refresh avoid particle noise
	# or the random/generated-sparkle look that previously hurt visual fidelity.
	for i in range(13):
		var idx := float(i)
		var left_side := i < 7
		var region_x := 168.0 if left_side else 1010.0
		var scatter := sin(idx * 11.73) * 74.0
		var x := region_x + scatter + sin(slow * (0.7 + idx * 0.06) + idx) * 9.0
		var y := 134.0 + fmod(idx * 41.0 - pulse * (3.4 + fmod(idx, 4.0)), 190.0)
		if y < 58.0:
			y += 190.0
		var alpha := 0.035 + 0.025 * (0.5 + 0.5 * sin(slow * 1.3 + idx * 2.0))
		draw_circle(Vector2(x, y), 0.8 if i % 3 != 0 else 1.1, Color(0.82, 0.65, 0.43, alpha))

func _draw_crypt_atmosphere() -> void:
	var flicker := 0.5 + 0.5 * sin(pulse * 8.0)
	var glow := Color(1.0, 0.34, 0.08, 0.022 + flicker * 0.018)
	for point in [Vector2(90.0, 72.0), Vector2(332.0, 64.0), Vector2(904.0, 66.0), Vector2(1146.0, 76.0)]:
		draw_circle(point, 58.0 + flicker * 8.0, glow)
		draw_circle(point, 22.0 + flicker * 4.0, Color(1.0, 0.54, 0.16, 0.030 + flicker * 0.024))

func _draw_graveyard_atmosphere() -> void:
	var drift := fmod(pulse * 18.0, 220.0)
	var fog_color := Color(0.48, 0.62, 0.76, 0.035)
	for index in range(4):
		var x := -120.0 + drift + float(index) * 330.0
		var y := 268.0 + float(index % 2) * 72.0
		draw_circle(Vector2(x, y), 112.0, fog_color)
		draw_circle(Vector2(x + 94.0, y + 14.0), 78.0, Color(fog_color.r, fog_color.g, fog_color.b, fog_color.a * 0.72))

	var crow_x := fmod(pulse * 38.0, size.x + 120.0) - 60.0
	var crow_y := 42.0 + sin(pulse * 2.4) * 10.0
	draw_line(Vector2(crow_x - 8.0, crow_y + 3.0), Vector2(crow_x, crow_y), Color(0.02, 0.025, 0.04, 0.72), 2.0)
	draw_line(Vector2(crow_x, crow_y), Vector2(crow_x + 8.0, crow_y + 3.0), Color(0.02, 0.025, 0.04, 0.72), 2.0)

func _draw_ossuary_atmosphere() -> void:
	for index in range(16):
		var seed := float(index) * 73.0
		var x := fmod(seed * 7.0 + pulse * (5.0 + float(index % 4)), maxf(1.0, size.x))
		var y := fmod(seed * 3.0 + pulse * (12.0 + float(index % 5)), maxf(1.0, size.y))
		var alpha := 0.045 + float(index % 3) * 0.012
		draw_circle(Vector2(x, y), 1.2 + float(index % 2), Color(0.88, 0.76, 0.52, alpha))

	var breathe := 0.5 + 0.5 * sin(pulse * 2.0)
	draw_rect(Rect2(0.0, size.y - 110.0, size.x, 110.0), Color(0.30, 0.12, 0.035, 0.014 + breathe * 0.010))

func _draw_bone_crush_atmosphere() -> void:
	# Atmospheric shading only. Deployable chalk marks are drawn by the
	# live floor overlay from BattleUnit's actual legal placement regions.
	var breathe := 0.5 + 0.5 * sin(pulse * 1.7)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.015, 0.020, 0.028, 0.018 + breathe * 0.006))


func _draw_threadbare_theatre_atmosphere() -> void:
	# Subtle moonlit stage dust above the tactical floor: no artificial borders,
	# unit silhouettes or copied scene decorations. The approved authored WebP
	# supplies all architecture and candles.
	for index in range(7):
		var seed_value := float(index) * 173.0
		var drift_x := fmod(seed_value * 2.3 + pulse * (2.0 + float(index % 3)), maxf(1.0, size.x))
		var drift_y := 92.0 + fmod(seed_value * 1.1 + pulse * 2.0, 170.0)
		draw_circle(Vector2(drift_x, drift_y), 1.0, Color(0.65, 0.69, 0.75, 0.055))


func _draw_warden_atmosphere() -> void:
	var intensity := 0.5 + 0.5 * sin(pulse * 3.3)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.28, 0.0, 0.01, 0.018 + intensity * 0.012))

	for index in range(12):
		var seed := float(index) * 91.0
		var x := fmod(seed * 5.0 + pulse * (8.0 + float(index % 3)), maxf(1.0, size.x))
		var y := size.y - fmod(seed * 2.0 + pulse * (22.0 + float(index % 4) * 3.0), size.y + 40.0)
		draw_circle(Vector2(x, y), 1.5 + float(index % 2), Color(1.0, 0.20, 0.06, 0.10 + intensity * 0.04))

func _draw_boss_runes() -> void:
	var intensity: float = 0.5 + 0.5 * sin(pulse * 4.0)
	var center: Vector2 = Vector2(size.x * 0.76, 300.0)
	var rune_color: Color = Color(0.92, 0.12, 0.06, 0.26 + intensity * 0.08)

	if boss_phase_two:
		rune_color = Color(1.0, 0.18, 0.05, 0.42 + intensity * 0.13)

	draw_rect(
		Rect2(size.x * 0.52, 0.0, size.x * 0.48, size.y),
		Color(0.26, 0.01, 0.02, 0.035 + intensity * 0.018)
	)
	draw_arc(center, 124.0, 0.0, TAU, 56, rune_color, 3.0)
	draw_arc(
		center,
		92.0,
		0.0,
		TAU,
		48,
		Color(rune_color.r, rune_color.g, rune_color.b, rune_color.a * 0.72),
		2.0
	)

	if boss_phase_two:
		draw_circle(center, 130.0, Color(0.68, 0.02, 0.01, 0.035 + intensity * 0.02))
		draw_line(
			center + Vector2(-160.0, 0.0),
			center + Vector2(160.0, 0.0),
			Color(0.96, 0.14, 0.06, 0.24 + intensity * 0.08),
			2.0
		)
