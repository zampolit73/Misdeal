class_name BattleUnit
extends Node2D

const TYPOGRAPHY := preload("res://scripts/ui/misdeal_typography.gd")
const COMBAT_SOUND := preload("res://scripts/battle/combat_audio.gd")
const HUMAN_ENEMY_ROLES := ["royal_deserter_shield", "road_deserter_crossbow", "gart", "road_scout", "road_field_medic", "road_trapper", "road_cleaver", "road_firepot", "road_banner", "road_spearman", "road_cutthroat"]
const CREATURE_AUDIO_ROLES := ["ossuary_lamb", "drowned_hand", "unstable_homunculus", "jack"]
const SKELETAL_STEP_ROLES := ["skeleton", "crypt_guard", "grave_bellkeeper", "road_sentinel",
	"lantern_bearer", "lantern_archer", "funeral_priest", "pallbearer", "mute_magistrate", "ash_scrivener"]
const BONE_STRIDE_DISTANCE := 27.0

const UNIT_TILE_SIZE: float = 96.0
const TACTICAL_ORDER_ASSAULT := "assault"
const TACTICAL_ORDER_HUNT := "hunt"
const TACTICAL_ORDER_FORMATION := "formation"
const TACTICAL_ORDER_SACRIFICE := "sacrifice"
const TACTICAL_ORDER_DEFIANCE := "defiance"
const ASSAULT_MOVE_MULTIPLIER := 1.15
# A melee hunter should clear a nearby frontline threat before crossing the field
# toward a distant healer/archer. Ranged hunters retain their full priority.
const HUNT_MELEE_THREAT_RADIUS := 165.0
# Individual battle-plan orders only. The classic party orders keep their own rules.
const PLAN_DEFENSE_DAMAGE_TAKEN := 0.70
const PLAN_HUNT_QUARRY_DAMAGE := 1.25
const PLAN_HUNT_MOVE_MULTIPLIER := 1.15
const PLAN_HUNT_STRIKE_PAUSE := 0.3
const QUARRY_MIN_RANGE := 100.0
const HUNT_MELEE_RANGE_CUTOFF := 100.0
const ART_BASE_POSITION := Vector2(0.0, -16.0)
const ANIM_CELL_HEIGHT := 96.0
const ANIM_SOLE_Y := 92.5
# D404: six C3 WALK poses advance with actual travelled distance, not idle
# wall-clock time. ~84px/s still plays at the authored 7fps cadence.
const C3_WALK_PIXELS_PER_FRAME := 12.0
const C3_WALK_MAX_PIXELS_PER_SAMPLE := 18.0
# Live visual-only recovery for twenty-one individually native-reviewed roles.
const HIT_RECOVERY_ROLES := ["bone_thrall","skeleton","road_cleaver","road_scout","road_firepot","road_cutthroat","royal_deserter_shield","road_deserter_crossbow","ash_scrivener","bone_marionette","bone_shepherd","bone_warden","crypt_guard","lantern_archer","oil_acolyte","ossuary_lamb","pallbearer","plague_alchemist","road_spearman","unstable_homunculus","road_field_medic"]
const HIT_RECOVERY_START := 0.185
var _marionette_closing_speed := 0.0
var _thrall_target_id := 0
var _thrall_pose := -1
var _thrall_gap := 0.0
var _bell_lift_target := 0
var _bell_lift_gap := 0.0
var _bell_lift_pose := -1
const RANGED_LIFT_TIME := 0.11
const MARIONETTE_PREP_TIME := 0.20
const MARIONETTE_CROUCH_TIME := 0.115
const MARIONETTE_REACH_TIME := 0.065
const WARDEN_RAISE_TIME := 0.22
const WARDEN_SWING_TIME := 0.09
const WARDEN_LAST_STEP_TIME := 0.06
var _hit_recovery_started := false
# Settle a stopped human enemy out of an extended walking pose.
const WALK_SETTLE_ROLES := ["road_deserter_crossbow","royal_deserter_shield","road_firepot"]
var _walk_settle_elapsed := 0.0
# Horizontal visual travel dead zone (pixels/sec), not a movement rule.
const WALK_FACING_SPEED := 18.0
const WALK_FACING_HORIZONTAL_RATIO := 0.55
const FLOOR_CONTACT_Y := 36.0
# Art-only, local pixel offsets: negative values raise boots above the ring.
# These are visual corrections, not unit position or movement modifiers.
# Keep the static v4 path as fallback when a frame atlas is missing or invalid.
# The redesigned blue Knight uses actual leg-readable SpriteFrames.
const STATIC_COMBAT_ART_ROLES: Array[String] = []
# D151 and approved D230 Road Sentinel atlases face LEFT at source.
# Remaining legacy and hero sprites face RIGHT; keep per-role source orientation.
const SOURCE_FACES_LEFT_ROLES: Array[String] = ["funeral_priest", "pallbearer", "road_sentinel"]
const ROLE_FLOOR_OFFSETS := {
	"knight": -8.0,
	"ranger": -6.0,
	"mage": -4.0,
	"skeleton": -7.0,
	"bone_archer": -7.0,
	# Pack 2 enemies still use v4 art; they otherwise remain sunk below
	# the same y=36 contact shadow because their center is kept at -16.
	"bone_thrall": -6.0,
	"grave_bellkeeper": -5.0,
	"crypt_guard": -6.0,
	"bone_warden": -6.0,
	"bone_shepherd": -5.0,
	"ossuary_lamb": -5.0,
}
const HERO_DISPLAY_SCALE := 1.40
# Art-only normalization of the three player silhouettes against Ranger.
# These factors never affect hitboxes, movement or enemy scale.
const HERO_ROLE_VISUAL_SCALES := {
	# D412: Mage/Ranger equal body scale; Knight only five percent larger.
	# Only art/rim, never physics, damage or animation cadence.
	"knight": 1.05,
	"ranger": 1.00,
	"mage": 1.00,
}
const ENEMY_DISPLAY_SCALE := 1.25
const ENEMY_ROLE_VISUAL_SCALES := {
	# Wider spear pose needs a smaller atlas scale, not a shorter human.
	"road_spearman": 1.16,
	"skeleton": 1.081,
	"bone_archer": 1.005,
	"bone_thrall": 1.049,
	"grave_bellkeeper": 1.033,
	"crypt_guard": 1.043,
	"bone_warden": 1.061,
	"bone_shepherd": 1.158,
	"ossuary_lamb": 1.057,
	"funeral_priest": 1.114,
	"pallbearer": 1.176,
	"plague_alchemist": 1.070,
	"unstable_homunculus": 1.136,
	"threadbare_puppeteer": 1.173,
	"bone_marionette": 0.972,
	"drowned_ferryman": 1.086,
	"drowned_hand": 1.159,
	"road_sentinel": 1.205,
	"lantern_bearer": 1.195,
	"extinguished_guide": 0.737,
	"oil_acolyte": 1.113,
	"lantern_archer": 1.120,
	"mute_magistrate": 1.180,
	"ash_scrivener": 1.143,
	"bone_bailiff": 1.259,
}
const BOSS_DISPLAY_SCALE := 1.24

const V4_UNIT_ATLAS_PATH := "res://assets/pixel/units/combat_units_v4/atlas.webp.b64"
const MALE_MAGE_TILE_PATH := "res://assets/pixel/units/combat_units_v4/mage_male.webp.b64"
const ANIMATION_LIBRARY := preload("res://scripts/battle/unit_animation_library.gd")
const ATTACK_VISUALS := preload("res://scripts/battle/unit_attack_visuals.gd")
const READABILITY := preload("res://scripts/battle/combat_readability_preview.gd")

# Kept for local fallback/rollback if the v4 atlas cannot be decoded.
const UNIT_SHEET_PARTS: Array[String] = [
	"res://assets/pixel/units/combat_units_v3/part_00.txt",
	"res://assets/pixel/units/combat_units_v3/part_01.txt",
	"res://assets/pixel/units/combat_units_v3/part_02.txt",
	"res://assets/pixel/units/combat_units_v3/part_03.txt",
	"res://assets/pixel/units/combat_units_v3/part_04.txt",
	"res://assets/pixel/units/combat_units_v3/part_05.txt",
	"res://assets/pixel/units/combat_units_v3/part_06.txt",
	"res://assets/pixel/units/combat_units_v3/part_07.txt",
	"res://assets/pixel/units/combat_units_v3/part_08.txt",
	"res://assets/pixel/units/combat_units_v3/part_09.txt",
]

signal died(unit: BattleUnit)
signal health_critical(unit: BattleUnit)
signal boss_enraged(unit: BattleUnit)
signal placement_rejected(unit: BattleUnit)
signal diagnostic_audio_requested(unit: BattleUnit, event_name: String)

# Optional in production; benchmarks observe actual attacks/damage/heals.
# The opt-in planning fixture also subscribes for personal event conditions.
signal diagnostic_attack(attacker: BattleUnit, victim: BattleUnit)
signal diagnostic_damage(attacker: BattleUnit, victim: BattleUnit, amount: float)
signal diagnostic_heal(healer: BattleUnit, recipient: BattleUnit, amount: float)
signal damage_received(victim: BattleUnit, amount: float)

@export var team: int = 0
@export var display_name: String = "Unit"
@export var visual_role: String = "unit"
var use_polished_enemy_art := false
var uses_polished_enemy_art := false
@export var max_hp: float = 100.0
@export var damage: float = 12.0
@export var attack_interval: float = 0.8
@export var attack_range: float = 54.0
@export var minimum_range: float = 0.0
@export var splash_radius: float = 0.0
@export var splash_damage_multiplier: float = 0.0
@export var move_speed: float = 90.0
@export var body_radius: float = 22.0
@export var separation_padding: float = 10.0
@export var separation_strength: float = 120.0
@export var visual_scale: float = 1.0
@export var show_enemy_name: bool = false
@export var support_heal_interval: float = 0.0
@export var support_heal_radius: float = 0.0
@export var support_heal_amount: float = 0.0
var road_medic_tracking := true
@export var is_boss: bool = false
# Optional enrage phase without giant boss presentation or Act I encounter flow.
@export var has_enrage_phase: bool = false
@export var enrage_threshold: float = 0.0
@export var enrage_damage_multiplier: float = 1.0
@export var enrage_attack_interval_multiplier: float = 1.0
@export var enrage_move_speed_multiplier: float = 1.0

var unit_data: UnitData
var hp: float
var combat_started := false
var alive := true
var relic_effects: Dictionary = {}
var can_receive_relic_cover := false
var starting_style := ""
var _hunt_strike_pause := 0.0
var _relic_guard_used := false
var _relic_spell_used := false
var _relic_kill_used := false
var _relic_ash_ready := false
var _relic_open_guard_used := false
var _relic_elapsed := 0.0
var target: BattleUnit
# Null in every production battle; only the isolated planning fixture attaches it.
var plan_executor: RefCounted
var attack_cooldown := 0.0
var _readability_fx: READABILITY
var _ranged_fx: READABILITY
const KNIGHT_CONTACT := preload("res://scripts/battle/knight_contact_vfx.gd")
var combat_step := -1
var knight_contact: KNIGHT_CONTACT
const RANGER_ARROW := preload("res://scripts/battle/ranger_arrow_vfx.gd")
var ranger_fx: RANGER_ARROW
const MAGE_SPELL := preload("res://scripts/battle/mage_spell_vfx.gd")
var mage_fx: MAGE_SPELL
var _gart_windup_presented := false
var _gart_contact_presented := false
var support_cooldown := 0.0
var enraged := false
var base_art_modulate := Color.WHITE
var tactical_order := TACTICAL_ORDER_ASSAULT
var target_refresh_cooldown := 0.0
var damage_taken_multiplier := 1.0
# D188: optional encounter-only storm surge slowdown (1.0 everywhere else).
var wave_move_speed_multiplier := 1.0
# Optional encounter cap includes crowd separation, which normally adds up to 35%.
var travel_speed_limit := INF

# Only used by the new Ossuary Lamb; old enemies and hero orders are unchanged.
var shepherd_rush_target: BattleUnit = null
var shepherd_rush_speed_multiplier := 1.0

var placement_enabled := false
var placement_bounds := Rect2()
var placement_regions: Array[Rect2] = []
var combat_bounds := Rect2()
var dragging := false
var drag_offset := Vector2.ZERO
var drag_origin := Vector2.ZERO

var hit_flash_time := 0.0
var hit_pulse_tween: Tween
var attack_tween: Tween
var death_tween: Tween
static var shared_unit_sheet_texture: Texture2D
static var shared_male_mage_texture: Texture2D
var base_sprite_scale := Vector2.ONE
var idle_phase := 0.0
var attack_animating := false
var ritual_ranged_poses := false
var ritual_knight_poses := false
var hit_kick_offset := Vector2.ZERO
var hit_stop_time := 0.0
var critical_announced := false
var arena_id := "crypt"
var arena_tint := Color.WHITE

# All supported roles use frame textures when available; v4 is the safe fallback.
var sprite_frames: SpriteFrames
# Per-instance QA opt-in only; no replacement in the production role cache.
var qa_contact_frames: SpriteFrames
var qa_contact_pose: Dictionary = {}
var qa_cell_height := ANIM_CELL_HEIGHT
var qa_sole_y := ANIM_SOLE_Y
var qa_walk_settle := false
var qa_attack_variant := "attack"
# Encounter-owned visual override only; native animation timer/RNG keeps running.
var qa_held_attack_cel := -1
var qa_command_texture: Texture2D
var qa_command_active := false
var frame_state := "idle"
var frame_time := 0.0
var frame_one_shot_time := 0.0
var visual_moving := false
var _bone_step_distance := 0.0
var walk_hold_timer := 0.0
var c3_walk_last_position := Vector2.ZERO
var c3_walk_has_sample := false

@onready var rim_sprite: Sprite2D = $RimSprite
@onready var art_sprite: Sprite2D = $ArtSprite
var name_label_anchor_y := 48.0
var health_bar_anchor := Vector2.ZERO
var _health_leader: Line2D
@onready var name_label: Label = $NameLabel
@onready var health_bar: ProgressBar = $HealthBar

func configure(data: UnitData, unit_team: int, spawn_position: Vector2, name_override: String = "") -> void:
	unit_data = data
	team = unit_team
	position = spawn_position
	display_name = data.unit_name if name_override.is_empty() else name_override
	visual_role = data.visual_role
	max_hp = data.max_hp
	damage = data.damage
	attack_interval = data.attack_interval
	attack_range = data.attack_range
	minimum_range = data.minimum_range
	splash_radius = data.splash_radius
	splash_damage_multiplier = data.splash_damage_multiplier
	move_speed = data.move_speed
	wave_move_speed_multiplier = 1.0
	body_radius = data.body_radius
	separation_padding = data.separation_padding
	separation_strength = data.separation_strength
	visual_scale = data.visual_scale
	show_enemy_name = data.show_enemy_name
	support_heal_interval = data.support_heal_interval
	support_heal_radius = data.support_heal_radius
	support_heal_amount = data.support_heal_amount
	is_boss = data.is_boss
	has_enrage_phase = data.has_enrage_phase
	enrage_threshold = data.enrage_threshold
	enrage_damage_multiplier = data.enrage_damage_multiplier
	enrage_attack_interval_multiplier = data.enrage_attack_interval_multiplier
	enrage_move_speed_multiplier = data.enrage_move_speed_multiplier

func set_arena_presentation(value: String) -> void:
	arena_id = value
	match arena_id:
		"graveyard", "gallows", "grave_crossfire", "last_bell", "firing_square":
			arena_tint = Color(0.92, 0.97, 1.0, 1.0)
		"ossuary", "bone_ritual":
			arena_tint = Color(1.0, 0.95, 0.85, 1.0)
		"warden":
			arena_tint = Color(1.0, 0.90, 0.82, 1.0)
		_:
			arena_tint = Color(1.0, 0.98, 0.94, 1.0)

	if is_node_ready():
		_apply_arena_presentation()

func set_tactical_order(order_id: String) -> void:
	match order_id:
		TACTICAL_ORDER_ASSAULT, TACTICAL_ORDER_HUNT, TACTICAL_ORDER_FORMATION, TACTICAL_ORDER_SACRIFICE, TACTICAL_ORDER_DEFIANCE:
			tactical_order = order_id
		_:
			tactical_order = TACTICAL_ORDER_ASSAULT

	target = null
	target_refresh_cooldown = 0.0


func get_preview_target() -> BattleUnit:
	if not alive or combat_started:
		return null
	return _find_preferred_enemy()

func _ready() -> void:
	hp = max_hp
	add_to_group("combat_units")
	name_label.text = display_name
	name_label.add_theme_font_override("font", TYPOGRAPHY.face(true))
	name_label.visible = team == 0 or is_boss or show_enemy_name
	# The redesigned blue Knight atlas is loaded through the animation library.
	# Retain static v4 fallback for a missing or unreadable file.
	sprite_frames = null if STATIC_COMBAT_ART_ROLES.has(visual_role) else ANIMATION_LIBRARY.get_frames(visual_role, true, team == 1 and use_polished_enemy_art)
	uses_polished_enemy_art = team == 1 and ANIMATION_LIBRARY.is_polished_enemy_frames(visual_role, sprite_frames)
	if sprite_frames != null:
		# Give each miniature its own quiet idle phase: no synchronized snap.
		frame_time = randf_range(0.0, 0.70)
		var idle_index: int = int(frame_time * sprite_frames.get_animation_speed("idle")) % sprite_frames.get_frame_count("idle")
		art_sprite.texture = sprite_frames.get_frame_texture("idle", idle_index)
	else:
		art_sprite.texture = _get_art_texture()
	rim_sprite.texture = art_sprite.texture
	# Preserve default team-facing even for D151 art authored toward screen-left.
	_set_facing_left(team == 1)
	rim_sprite.flip_h = art_sprite.flip_h
	# Preserve pixel silhouettes; scale only the art, not physics or hitboxes.
	var sprite_scale: float = BOSS_DISPLAY_SCALE if is_boss else (HERO_DISPLAY_SCALE if team == 0 else ENEMY_DISPLAY_SCALE)
	var role_art_scale: float = float(HERO_ROLE_VISUAL_SCALES.get(visual_role, 1.0)) if team == 0 else 1.0
	if uses_polished_enemy_art:
		role_art_scale = ENEMY_ROLE_VISUAL_SCALES.get(visual_role, 1.0)
	# Match the exact accepted D412 preview body proportions, including
	# Mage's lower source head relative to the staff tip.
	if team == 0 and visual_role == "mage" and ANIMATION_LIBRARY.is_approved_hero_frames(visual_role, sprite_frames):
		role_art_scale *= 1.05
	art_sprite.scale = Vector2.ONE * (sprite_scale * visual_scale * role_art_scale)
	if not is_boss:
		health_bar.offset_left = -29.0
		health_bar.offset_right = 29.0
		health_bar.offset_top = -90.0
		health_bar.offset_bottom = -83.0
		# D411: align Knight HP with his moderated silhouette without
		# covering the helmet. Other heroes/enemies retain their original bars.
		if team == 0 and visual_role == "knight":
			health_bar.offset_top = -112.0
			health_bar.offset_bottom = -105.0
		if visual_role == "jack":
			health_bar.offset_top = -46.0
			health_bar.offset_bottom = -40.0
		name_label.offset_top = 48.0
		name_label.offset_bottom = 70.0
	base_sprite_scale = art_sprite.scale
	# Apply the same per-role visual baseline to animated and static v4 art.
	art_sprite.position = _art_rest_position()
	idle_phase = fmod(float(get_instance_id()) * 0.731, TAU)
	_apply_role_presentation()
	_apply_arena_presentation()
	_apply_health_bar_style()
	_apply_boss_layout()
	name_label_anchor_y = name_label.position.y
	if uses_polished_enemy_art:
		var idle_top := ANIMATION_LIBRARY.polished_enemy_idle_top(visual_role)
		var painted_top := art_sprite.position.y + (idle_top - ANIM_CELL_HEIGHT*0.5)*base_sprite_scale.y
		var bar_bottom := minf(health_bar.offset_bottom, painted_top-6.0)
		health_bar.offset_top += bar_bottom-health_bar.offset_bottom
		health_bar.offset_bottom = bar_bottom
	health_bar_anchor = health_bar.position
	_mount_health_identity()
	health_bar.max_value = max_hp
	health_bar.value = hp
	queue_redraw()

func _get_art_texture() -> Texture2D:
	if visual_role == "bone_shepherd" or visual_role == "ossuary_lamb":
		return ANIMATION_LIBRARY.get_static_texture(visual_role)
	if visual_role == "mage":
		var male_mage := _get_male_mage_texture()
		if male_mage != null:
			return male_mage

	var tile := Vector2i(-1, -1)
	match visual_role:
		"knight":
			tile = Vector2i(0, 0)
		"ranger":
			tile = Vector2i(1, 0)
		"mage":
			tile = Vector2i(2, 0)
		"skeleton":
			tile = Vector2i(0, 1)
		"bone_archer":
			tile = Vector2i(1, 1)
		"grave_bellkeeper":
			tile = Vector2i(2, 1)
		"bone_thrall":
			tile = Vector2i(0, 2)
		"crypt_guard":
			tile = Vector2i(1, 2)
		"bone_warden":
			tile = Vector2i(2, 2)
		_:
			return null

	var sheet: Texture2D = _get_unit_sheet_texture()
	if sheet == null:
		return null

	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(
		Vector2(float(tile.x) * UNIT_TILE_SIZE, float(tile.y) * UNIT_TILE_SIZE),
		Vector2(UNIT_TILE_SIZE, UNIT_TILE_SIZE)
	)
	return atlas

func _get_male_mage_texture() -> Texture2D:
	if shared_male_mage_texture != null:
		return shared_male_mage_texture
	if not FileAccess.file_exists(MALE_MAGE_TILE_PATH):
		push_warning("Male mage tile not found, falling back to the v4 atlas.")
		return null

	var encoded := FileAccess.get_file_as_string(MALE_MAGE_TILE_PATH).strip_edges()
	var bytes := Marshalls.base64_to_raw(encoded)
	if bytes.is_empty():
		push_warning("Male mage tile Base64 decoding failed, falling back to v4.")
		return null

	var mage_image := Image.new()
	if mage_image.load_webp_from_buffer(bytes) != OK or mage_image.get_width() != 96 or mage_image.get_height() != 96:
		push_warning("Male mage tile WebP invalid, falling back to v4.")
		return null

	shared_male_mage_texture = ImageTexture.create_from_image(mage_image)
	return shared_male_mage_texture


func _get_unit_sheet_texture() -> Texture2D:
	if shared_unit_sheet_texture != null:
		return shared_unit_sheet_texture

	# The approved nine-role 3x3 atlas replaces v3 in all battles. The old
	# PNG parts remain available for safe rollback if this WebP is invalid.
	if FileAccess.file_exists(V4_UNIT_ATLAS_PATH):
		var encoded: String = FileAccess.get_file_as_string(V4_UNIT_ATLAS_PATH).strip_edges()
		var bytes: PackedByteArray = Marshalls.base64_to_raw(encoded)
		if not bytes.is_empty():
			var image := Image.new()
			var err := image.load_webp_from_buffer(bytes)
			if err == OK and image.get_width() == 288 and image.get_height() == 288:
				shared_unit_sheet_texture = ImageTexture.create_from_image(image)
				return shared_unit_sheet_texture
		push_warning("Combat unit v4 atlas failed to decode; using the archived v3 atlas.")
	else:
		push_warning("Combat unit v4 atlas not found; using the archived v3 atlas.")

	var legacy_encoded: String = ""
	for part_path in UNIT_SHEET_PARTS:
		if not FileAccess.file_exists(part_path):
			push_error("Missing legacy combat unit atlas part: %s" % part_path)
			return null
		legacy_encoded += FileAccess.get_file_as_string(part_path).strip_edges()

	var legacy_bytes: PackedByteArray = Marshalls.base64_to_raw(legacy_encoded)
	if legacy_bytes.is_empty():
		push_error("Legacy combat unit atlas base64 decode failed.")
		return null

	var legacy_image := Image.new()
	var legacy_err := legacy_image.load_png_from_buffer(legacy_bytes)
	if legacy_err != OK or legacy_image.get_width() != 288 or legacy_image.get_height() != 288:
		push_error("Legacy combat unit atlas PNG decode/dimension validation failed.")
		return null

	shared_unit_sheet_texture = ImageTexture.create_from_image(legacy_image)
	return shared_unit_sheet_texture


func _apply_role_presentation() -> void:
	match visual_role:
		"grave_bellkeeper":
			base_art_modulate = Color.WHITE
			health_bar.offset_left = -29.0
			health_bar.offset_right = 29.0
			name_label.add_theme_color_override("font_color", Color(0.62, 0.90, 0.74, 1.0))
		"bone_thrall":
			base_art_modulate = Color.WHITE
		"crypt_guard":
			base_art_modulate = Color.WHITE
			health_bar.offset_left = -33.0
			health_bar.offset_right = 33.0
			name_label.offset_left = -72.0
			name_label.offset_right = 72.0
			name_label.add_theme_color_override("font_color", Color(0.94, 0.72, 0.46, 1.0))
		"bone_warden":
			base_art_modulate = Color.WHITE
			name_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.38, 1.0))
		_:
			base_art_modulate = Color.WHITE

	art_sprite.modulate = base_art_modulate

func _apply_arena_presentation() -> void:
	base_art_modulate = Color(
		base_art_modulate.r * arena_tint.r,
		base_art_modulate.g * arena_tint.g,
		base_art_modulate.b * arena_tint.b,
		1.0
	)
	art_sprite.modulate = base_art_modulate

	var rim_color := Color(0.64, 0.82, 1.0, 0.57) if team == 0 else Color(1.0, 0.69, 0.48, 0.54)
	if is_boss:
		rim_color = Color(1.0, 0.77, 0.49, 0.61)
	rim_sprite.modulate = Color(
		rim_color.r * arena_tint.r,
		rim_color.g * arena_tint.g,
		rim_color.b * arena_tint.b,
		rim_color.a
	)
	_sync_rim_visual()

func _apply_boss_layout() -> void:
	if has_enrage_phase and not is_boss:
		# Gart remains a human-sized opponent. Give his true boss readout
		# the same material language as XIII, not giant-boss body scaling.
		health_bar.offset_left = -44.0
		health_bar.offset_right = 44.0
		health_bar.offset_top = health_bar.offset_bottom - 9.0
		name_label.add_theme_font_size_override("font_size", 16)
		name_label.add_theme_color_override("font_color", Color(0.96, 0.72, 0.42, 1.0))
		return
	if not is_boss:
		return

	health_bar.offset_left = -57.0
	health_bar.offset_top = -108.0
	health_bar.offset_right = 57.0
	health_bar.offset_bottom = -99.0
	name_label.offset_left = -112.0
	name_label.offset_top = 65.0
	name_label.offset_right = 112.0
	name_label.offset_bottom = 89.0
	name_label.add_theme_font_size_override("font_size", 16)
	name_label.add_theme_color_override("font_color", Color(0.96, 0.72, 0.42, 1.0))

func _apply_health_bar_style() -> void:
	# Dark inset tracks sit above the miniatures without reading as UI banners.
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.055, 0.043, 0.052, 0.94)
	background.set_border_width_all(1)
	background.border_color = Color(0.48, 0.39, 0.31, 0.88) if team == 0 else Color(0.44, 0.31, 0.30, 0.88)
	if is_boss or has_enrage_phase:
		background.border_color = Color(0.73, 0.53, 0.31, 0.95)

	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.33, 0.63, 0.48, 1.0) if team == 0 else Color(0.69, 0.29, 0.26, 1.0)
	fill.content_margin_left = 1.0
	fill.content_margin_right = 1.0
	fill.content_margin_top = 1.0
	fill.content_margin_bottom = 1.0

	health_bar.add_theme_stylebox_override("background", background)
	health_bar.add_theme_stylebox_override("fill", fill)

# Drawing-only identity: a diamond for our party, a square for opponents.
# The original sprite/HP data/faction colour stay intact, including D412 Knight.
func _mount_health_identity() -> void:
	health_bar.z_as_relative = false
	health_bar.z_index = 2201
	name_label.z_index = 2200
	var badge := Polygon2D.new()
	badge.name = "TeamBadge"
	badge.position = Vector2(-7.0, health_bar.size.y * 0.5)
	badge.polygon = PackedVector2Array([Vector2(0,-6),Vector2(6,0),Vector2(0,6),Vector2(-6,0)]) if team == 0 else PackedVector2Array([Vector2(-5,-5),Vector2(5,-5),Vector2(5,5),Vector2(-5,5)])
	badge.color = Color("91c7ed") if team == 0 else Color("db896e")
	var border := Polygon2D.new()
	border.polygon = badge.polygon
	border.scale = Vector2.ONE * 1.27
	border.color = Color("1a1615")
	badge.add_child(border)
	border.show_behind_parent = true
	health_bar.add_child(badge)
	if (is_boss or has_enrage_phase) and enrage_threshold > 0.0 and enrage_threshold < 1.0:
		# The small notch marks the actual data-driven threshold, not an
		# independently guessed second phase. It follows the displaced bar.
		var notch := Line2D.new()
		notch.name = "PhaseThreshold"
		notch.width = 2.0
		notch.default_color = Color("d3aa70")
		var x := lerpf(1.0, health_bar.size.x - 1.0, enrage_threshold)
		notch.points = PackedVector2Array([Vector2(x, -1.0), Vector2(x, health_bar.size.y + 1.0)])
		health_bar.add_child(notch)
	_health_leader = Line2D.new()
	_health_leader.name = "HealthLeader"
	_health_leader.width = 1.5
	_health_leader.default_color = Color("91c7edb0") if team == 0 else Color("db896eb0")
	_health_leader.z_as_relative = false
	_health_leader.z_index = 2199
	_health_leader.hide()
	add_child(_health_leader)


func place_health_readout(at: Vector2, leader_offset := Vector2.ZERO) -> void:
	# 'at' and the original authored anchor use the same canvas coordinate
	# space. Neither changes the unit, collision, weapon or target.
	health_bar.global_position = at
	var delta := health_bar.position - health_bar_anchor
	if not is_instance_valid(_health_leader):
		return
	_health_leader.visible = alive and health_bar.visible and delta.length_squared() > 16.0
	if _health_leader.visible:
		var center := Vector2(health_bar.size.x * 0.5, health_bar.size.y * 0.5)
		_health_leader.points = PackedVector2Array([health_bar_anchor + center + leader_offset, health_bar.position + center])


func set_combat_bounds(bounds: Rect2) -> void:
	combat_bounds = bounds
	# Spawn data and future movement share the same floor contract.
	# Clamp immediately so a unit can never spend the preparation/intro phase
	# outside the authored walkable floor and then appear to "slide in" later.
	_clamp_to_combat_bounds()


func enable_placement(bounds: Rect2) -> void:
	var regions: Array[Rect2] = [bounds]
	enable_placement_regions(regions)

func enable_placement_regions(regions: Array[Rect2]) -> void:
	if team != 0:
		return

	placement_regions = regions.duplicate()
	if placement_regions.is_empty():
		placement_regions.append(Rect2(Vector2.ZERO, Vector2(1.0, 1.0)))
	placement_bounds = placement_regions[0]
	# Imported spawn depths must also obey the actual draggable region.
	position = _clamp_to_placement_regions(position)
	placement_enabled = true
	queue_redraw()

func _clamp_to_placement_regions(desired_position: Vector2) -> Vector2:
	if placement_regions.is_empty():
		return desired_position

	var best_position: Vector2 = desired_position
	var best_distance: float = INF
	for region in placement_regions:
		var min_position: Vector2 = region.position + Vector2(body_radius, body_radius)
		var max_position: Vector2 = region.position + region.size - Vector2(body_radius, body_radius)
		var candidate := Vector2(
			clampf(desired_position.x, min_position.x, max_position.x),
			clampf(desired_position.y, min_position.y, max_position.y)
		)
		var distance: float = desired_position.distance_squared_to(candidate)
		if distance < best_distance:
			best_distance = distance
			best_position = candidate
	return best_position

func disable_placement() -> void:
	placement_enabled = false
	dragging = false
	z_index = int(position.y)
	queue_redraw()

func start_combat() -> void:
	var combat_parent := get_parent()
	if combat_parent != null:
		var qa_fx := combat_parent.get_node_or_null(READABILITY.QA_NODE) as READABILITY
		if READABILITY.supports(visual_role, team):
			_readability_fx = qa_fx
		if not READABILITY.ranged_family(visual_role).is_empty():
			_ranged_fx = qa_fx if qa_fx != null else combat_parent.get_node_or_null(READABILITY.LIVE_NODE) as READABILITY
	disable_placement()
	combat_started = true
	_relic_guard_used = false
	_relic_spell_used = false
	_relic_kill_used = false
	_relic_ash_ready = false
	_relic_open_guard_used = false
	_relic_elapsed = 0.0
	_hunt_strike_pause = 0.0
	if team != 0 and not is_boss and not show_enemy_name:
		name_label.visible = false
	attack_cooldown = randf_range(0.0, 0.25)
	target_refresh_cooldown = 0.0
	if support_heal_interval > 0.0:
		support_cooldown = support_heal_interval * 0.65

func _input(event: InputEvent) -> void:
	if not placement_enabled or combat_started or not alive or team != 0:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			# Use the visible miniature silhouette for picking; physics radius is
			# smaller and made clicking enlarged pixel art feel unreliable.
			var local_click := to_local(get_global_mouse_position())
			var sprite_pick_rect := Rect2(Vector2(-42.0, -72.0), Vector2(84.0, 116.0))
			if sprite_pick_rect.has_point(local_click) or local_click.length() <= body_radius + 10.0:
				dragging = true
				drag_origin = position
				drag_offset = position - _mouse_position_in_parent()
				z_index = 1000
				queue_redraw()
				get_viewport().set_input_as_handled()
		elif dragging:
			dragging = false

			if _overlaps_friendly_unit():
				position = drag_origin
				placement_rejected.emit(self)

			z_index = int(position.y)
			queue_redraw()
			get_viewport().set_input_as_handled()

	if event is InputEventMouseMotion and dragging:
		var desired_position := _mouse_position_in_parent() + drag_offset
		position = _clamp_to_placement_regions(desired_position)

		queue_redraw()
		get_viewport().set_input_as_handled()

func _mouse_position_in_parent() -> Vector2:
	return get_parent().to_local(get_global_mouse_position())

func _overlaps_friendly_unit() -> bool:
	for node in get_tree().get_nodes_in_group("combat_units"):
		if not node is BattleUnit:
			continue

		var unit := node as BattleUnit
		if unit == self or not unit.alive or unit.team != team:
			continue

		var minimum_distance := body_radius + unit.body_radius + 10.0
		if position.distance_to(unit.position) < minimum_distance:
			return true

	return false

func _process(delta: float) -> void:
	# Rebuild only when this frame's actual candidate is still in reach.
	if is_instance_valid(ranger_fx):
		ranger_fx.withdraw()
	if is_instance_valid(mage_fx):
		mage_fx.withdraw()
	# A unit can retain a dead ObjectID when a diagnostic fight ends, or an
	# encounter despawns an enemy. Never pass a freed BattleUnit to ANY typed
	# target API or read its properties in this frame.
	if not is_instance_valid(target):
		target = null
	_clear_gart_prep()
	if _gart_contact_presented and not _readability_active():
		_clear_gart_contact()
	_update_unit_facing()
	_update_frame_animation(delta)
	_update_idle_visual(delta)
	_apply_qa_held_attack()
	_sync_rim_visual()

	if hit_flash_time > 0.0:
		hit_flash_time = maxf(0.0, hit_flash_time - delta)
		queue_redraw()

	if plan_executor!=null and combat_started and alive:
		if not plan_executor.active: plan_executor.begin()
		plan_executor.tick(delta)

	if hit_stop_time > 0.0:
		hit_stop_time = maxf(0.0, hit_stop_time - delta)
		if visual_role == "bone_warden":
			_present_warden_windup(Vector2.ZERO, delta, false)
			_sync_rim_visual()
		elif visual_role == "bone_thrall":
			_present_thrall_windup(Vector2.ZERO, 0.0, false)
			_sync_rim_visual()
		elif visual_role == "bone_marionette":
			_present_marionette_windup(Vector2.ZERO, 0.0, false)
			_sync_rim_visual()
		elif visual_role in ["funeral_priest", "grave_bellkeeper"]:
			_present_ranged_lift(Vector2.ZERO, 0.0, false)
			_sync_rim_visual()
		# A QA original already stationary when hit-stop begins should not
		# hold an extended walk cel for the rest of the stop. This can only
		# replace a WALK image, not actual attack/hit/held poses or clocks.
		if qa_walk_settle:
			_present_walk_settle(Vector2.ZERO,delta)
			_sync_rim_visual()
		return

	if not combat_started or not alive:
		if is_instance_valid(_readability_fx):
			_readability_fx.clear_windup(get_instance_id())
		return
	_relic_elapsed += delta

	_process_support(delta)

	target_refresh_cooldown = maxf(0.0, target_refresh_cooldown - delta)
	var should_refresh_target := not _is_valid_target(target)
	if plan_executor==null and team == 0 and tactical_order != TACTICAL_ORDER_ASSAULT and target_refresh_cooldown <= 0.0:
		should_refresh_target = true
	if team == 1 and visual_role == "road_cutthroat" and target_refresh_cooldown <= 0.0:
		should_refresh_target = true

	if should_refresh_target:
		target = plan_executor.choose_target(target) if plan_executor!=null else _find_preferred_enemy()
		target_refresh_cooldown = 0.35
		# Idle stance may face the new target. Actual movement and contact
		# choose their own direction below, including non-hero atlases.
		_update_unit_facing()

	var movement_speed := _get_current_move_speed()
	var velocity := _get_separation_velocity()
	var pilot_candidate: BattleUnit

	if target != null:
		var distance := global_position.distance_to(target.global_position)
		var desired_max_range := attack_range + target.body_radius
		var desired_min_range := minimum_range + target.body_radius

		# A defender can touch a retreating enemy exactly at its minimum
		# range. Both sides must agree on contact despite Vector2 rounding.
		var shared_edge := _holds_at_retreat_edge(target)
		if shared_edge and is_equal_approx(distance, desired_max_range):
			distance = desired_max_range
		elif minimum_range > 0.0 and target._holds_at_retreat_edge(self) and is_equal_approx(distance, desired_min_range):
			distance = desired_min_range

		if minimum_range > 0.0 and distance < desired_min_range:
			var retreat_direction := target.global_position.direction_to(global_position)

			if _can_move_in_direction(retreat_direction, delta):
				velocity += retreat_direction * movement_speed
			else:
				attack_cooldown -= delta
				if attack_cooldown <= 0.0:
					_attack_target()
				else:
					pilot_candidate = target
		elif distance > desired_max_range:
			var direction := global_position.direction_to(target.global_position)
			# Stop at contact instead of forcing another retreat every tick.
			var approach_speed := movement_speed
			if shared_edge and delta > 0.0:
				approach_speed = minf(movement_speed, (distance - desired_max_range) / delta)
			velocity += direction * approach_speed
			if _plan_tactic() == "hunt":
				_strike_blocker(delta)
		else:
			attack_cooldown -= delta
			if attack_cooldown <= 0.0:
				_attack_target()
			else:
				pilot_candidate = target

	if plan_executor!=null:
		# Defense also invalidates a target that has left its reachable hold area.
		target=plan_executor.choose_target(target)
		velocity=plan_executor.constrain_velocity(velocity,delta)
	if _hunt_strike_pause > 0.0:
		# Plant the feet for a passing blow instead of sliding through it.
		_hunt_strike_pause = maxf(0.0, _hunt_strike_pause - delta)
		velocity = Vector2.ZERO
	var prior_position := position
	position += velocity.limit_length(minf(movement_speed * 1.35, travel_speed_limit)) * delta
	_clamp_to_combat_bounds()
	# Do not play walking frames while pinned against the arena boundary.
	visual_moving = position.distance_squared_to(prior_position) > 0.20
	# Face the displacement AFTER avoidance, plan constraints and arena
	# clamping; a retreating archer must not reuse the forward walk backwards.
	_face_walk_displacement(position - prior_position, delta)
	z_index = int(position.y)
	_readability_windup(pilot_candidate)
	if ritual_knight_poses and visual_moving:
		_ritual_closing_pose(position - prior_position)
	_present_hit_recovery(position - prior_position, delta)
	if visual_role == "bone_warden":
		_present_warden_windup(position - prior_position, delta, pilot_candidate != null)
	elif visual_role == "bone_marionette":
		_present_marionette_windup(position - prior_position, delta, pilot_candidate != null)
	elif visual_role == "funeral_priest":
		_present_ranged_lift(position - prior_position, delta, pilot_candidate != null)
	_present_walk_settle(position - prior_position, delta)
	_update_skeletal_footfall(position.distance_to(prior_position), delta)
	# The bell starts rising during a real stride. Let the existing walking
	# sample trigger its footstep before swapping the upper-body pose.
	if visual_role == "grave_bellkeeper":
		_present_ranged_lift(position - prior_position, delta, pilot_candidate != null)
	elif visual_role == "bone_thrall":
		_present_thrall_windup(position - prior_position, delta, pilot_candidate != null)
	# Only an actual idle drawing may be replaced by the kennel command.
	# Windup, hit, travel and real attack keep ownership of the image.
	if qa_command_active and qa_command_texture != null and frame_state == "idle" and not visual_moving and not _facing_pose_locked():
		for index in range(sprite_frames.get_frame_count("idle")):
			if art_sprite.texture == sprite_frames.get_frame_texture("idle", index):
				art_sprite.texture = qa_command_texture
				break
	_sync_rim_visual()
	queue_redraw()


# Keep the already-approved four stone samples and distance cadence.
# A separation push or an active strike is not a painted footfall.
func _update_skeletal_footfall(distance: float, delta: float) -> void:
	if team != 1 or is_boss or not (visual_role.begins_with("bone_") or visual_role in SKELETAL_STEP_ROLES):
		return
	var walking := not _facing_pose_locked() and visual_moving and distance >= delta * 18.0
	if sprite_frames != null:
		walking = walking and frame_state == "walk"
		if walking:
			# A revocable ranged preparation can replace a walk cel on
			# this tick. Match the actually displayed texture, not just state.
			var painted_walk := false
			for i in range(sprite_frames.get_frame_count("walk")):
				if art_sprite.texture == sprite_frames.get_frame_texture("walk", i):
					painted_walk = true
					break
			walking = painted_walk
	if not walking:
		_bone_step_distance = 0.0
		return
	_bone_step_distance += distance
	if _bone_step_distance >= BONE_STRIDE_DISTANCE:
		_bone_step_distance = fposmod(_bone_step_distance, BONE_STRIDE_DISTANCE)
		_play_combat_audio("enemy_step")


func _set_gart_lean(angle: float) -> void:
	# Rotate the painted body around the sole, not the unit origin or HUD.
	var sole := Vector2(0.0, (get_animation_sole_y() - ANIM_CELL_HEIGHT * 0.5) * base_sprite_scale.y)
	art_sprite.rotation = angle
	art_sprite.position = _art_rest_position() + sole - sole.rotated(angle)


func _clear_gart_prep() -> void:
	if _gart_windup_presented:
		_gart_windup_presented = false
		_set_gart_lean(0.0)


func _clear_gart_contact() -> void:
	if _gart_contact_presented:
		if attack_tween != null and attack_tween.is_valid():
			attack_tween.kill()
		_finish_attack_feedback()
		_set_gart_lean(0.0)


func _readability_active() -> bool:
	return is_instance_valid(_readability_fx) and _readability_fx.enabled


func _readability_ranged() -> bool:
	return is_instance_valid(_ranged_fx) and _ranged_fx.enabled


# Approved 96 px C3 columns. Pose sampling never advances the attack clock.
func _ritual_pose(preparing: bool, seconds: float) -> int:
	if preparing:
		var first := 0 if visual_role == "mage" else 1
		return first + (0 if seconds > 0.15 else (1 if seconds > 0.07 else 2))
	if visual_role == "mage":
		return 3 if seconds < 0.067 else (4 if seconds < 0.175 else 5)
	return 4 if seconds < 0.10 else 5


func _ritual_focus() -> Vector2:
	var tip := Vector2(17, -30) if attack_cooldown > 0.07 else Vector2(20, -31)
	if art_sprite.flip_h:
		tip.x = -tip.x
	return art_sprite.to_global(tip)


# Parent-space displacement of the rendered unit, for effects drawn outside
# its canvas item. Never used for movement, targeting or damage.
var combat_art_shift := Vector2.ZERO
# A staged crowd supplies a single confirmed contact in projected space.
var staged_contact := false
var _turn_travel := 0.0

func _effect_origin() -> Vector2:
	if combat_art_shift == Vector2.ZERO:
		return global_position
	return (get_parent() as Node2D).to_global(position + combat_art_shift)

func _readability_release_origin() -> Vector2:
	if ANIMATION_LIBRARY.is_live_c3_hero_frames(visual_role, sprite_frames):
		# From the approved 96px release cels: crystal tip / bow grip.
		var anchor := Vector2(24, -32) if visual_role == "mage" else Vector2(32, 0)
		if ritual_ranged_poses:
			anchor = Vector2(18, -35) if visual_role == "mage" else Vector2(25, -4)
		if art_sprite.flip_h:
			anchor.x = -anchor.x
		return art_sprite.to_global(anchor)
	return global_position + Vector2(0, -38 if visual_role == "mage" else -18)


func _readability_can_pose() -> bool:
	var approved_ranged_pose := _readability_ranged() and team == 0 and visual_role in ["mage", "ranger"] \
		and ANIMATION_LIBRARY.is_live_c3_hero_frames(visual_role, sprite_frames)
	return (_readability_active() or approved_ranged_pose) and sprite_frames != null and sprite_frames.has_animation("attack") \
		and sprite_frames.get_frame_count("attack") == 6


# Ordinary battle contact correction for the exact approved D412 Knight.
# Keep the existing optional F6 melee A/B renderer and legacy art unchanged.
# A ready Knight often reaches contact before any stationary cooldown tick.
# Sample only the actual closing step. Never change facing, target or timers.
func _ritual_closing_pose(displacement: Vector2) -> void:
	if attack_cooldown > 0.085 or _facing_pose_locked() or not _is_valid_target(target) or not _live_knight_contact_sync():
		return
	var toward := target.position - position
	var gap := toward.length() - attack_range - target.body_radius
	if gap > 24.0 or displacement.dot(toward) <= 0.0 or (toward.x < 0.0) != art_sprite.flip_h:
		return
	art_sprite.texture = sprite_frames.get_frame_texture("attack", 1 if gap > 13.0 else 2)
	_sync_rim_visual()


func _live_knight_contact_sync() -> bool:
	if team != 0 or visual_role != "knight" or not ANIMATION_LIBRARY.is_approved_hero_frames(visual_role, sprite_frames):
		return false
	if sprite_frames == null or not sprite_frames.has_animation("attack") or sprite_frames.get_frame_count("attack") != 6:
		return false
	var parent := get_parent()
	if parent == null:
		return false
	var live := parent.get_node_or_null(READABILITY.LIVE_NODE) as READABILITY
	return is_instance_valid(live) and live.enabled

# Ordinary live presentation only, for the two inspected source packs.
# The separate F6 experimental renderer and unvalidated fallback stay intact.
func _live_pet_crossbow_contact_sync() -> bool:
	if visual_role not in ["jack", "road_deserter_crossbow"]:
		return false
	if sprite_frames == null or not sprite_frames.has_animation("attack") or sprite_frames.get_frame_count("attack") != 6:
		return false
	var parent := get_parent()
	if parent == null:
		return false
	var live := parent.get_node_or_null(READABILITY.LIVE_NODE) as READABILITY
	if not is_instance_valid(live) or not live.enabled:
		return false
	if visual_role == "jack":
		return team == 0 and ANIMATION_LIBRARY.get_frames("jack") == sprite_frames
	return team == 1 and ANIMATION_LIBRARY.is_polished_enemy_frames(visual_role, sprite_frames)

# Ordinary live presentation of the two reviewed polished boss packs.
# Do not enable the older optional melee effects or change the strike window.
func _live_boss_contact_sync() -> bool:
	if visual_role not in ["bone_warden", "gart"] or team != 1:
		return false
	if sprite_frames == null or not ANIMATION_LIBRARY.is_polished_enemy_frames(visual_role, sprite_frames) \
			or not sprite_frames.has_animation("attack") or sprite_frames.get_frame_count("attack") != 6:
		return false
	var parent := get_parent()
	if parent == null:
		return false
	var live := parent.get_node_or_null(READABILITY.LIVE_NODE) as READABILITY
	return is_instance_valid(live) and live.enabled

# Source-reviewed enemy attack presentation. Each row identifies
# preparation, authoritative contact and visual recovery.
# Keep gameplay timers and every unreviewed atlas unchanged.
# The special ability controllers retain their own authority.
const ENEMY_CONTACT_POSES := {
	"road_scout": {"prep":[1,2],"contact":3,"recovery":[[0.075,3],[0.16,4],[0.23,5]]},
	"road_trapper": {"prep":[1,2],"contact":3,"recovery":[[0.08,3],[0.17,4],[0.24,5]]},
	"road_firepot": {"prep":[1,2],"contact":3,"recovery":[[0.085,3],[0.17,4],[0.25,5]]},
	"road_banner": {"prep":[1,2],"contact":3,"recovery":[[0.09,3],[0.18,4],[0.25,5]]},
	"road_cutthroat": {"prep":[1,2],"contact":4,"recovery":[[0.085,4],[0.19,5]]},
	"drowned_ferryman": {"prep":[1,2],"contact":3,"recovery":[[0.085,3],[0.17,4],[0.25,5]]},
	"drowned_hand": {"prep":[1,2],"contact":3,"recovery":[[0.07,3],[0.15,4],[0.23,5]]},
	"extinguished_guide": {"prep":[0,1],"contact":2,"recovery":[[0.085,2],[0.16,3],[0.23,4]]},
	"lantern_bearer": {"prep":[1,2],"contact":3,"recovery":[[0.085,3],[0.17,4],[0.24,5]]},
	"road_sentinel": {"prep":[0,1],"contact":3,"recovery":[[0.075,3],[0.15,4],[0.23,5]]},
	"oil_acolyte": {"prep":[0,1],"contact":2,"recovery":[[0.085,2],[0.19,5]]},
	"lantern_archer": {"prep":[1,2],"contact":3,"recovery":[[0.075,3],[0.155,4],[0.23,5]]},
	"mute_magistrate": {"prep":[1,3],"contact":4,"recovery":[[0.095,4],[0.21,5]]},
	"ash_scrivener": {"prep":[1,2],"contact":4,"recovery":[[0.085,4],[0.19,5]]},
	"bone_bailiff": {"prep":[1,2],"contact":3,"recovery":[[0.09,3],[0.22,5]]},
	"unstable_homunculus": {"prep":[1,2],"contact":3,"recovery":[[0.06,3],[0.145,4],[0.24,5]]},
	"bone_shepherd": {"prep":[1,2],"contact":3,"recovery":[[0.10,3],[0.21,5]]},
	"ossuary_lamb": {"prep":[0,1],"contact":3,"recovery":[[0.065,3],[0.145,4],[0.22,5]]},
	"plague_alchemist": {"prep":[1,2],"contact":4,"recovery":[[0.095,4],[0.22,5]]},
	"threadbare_puppeteer": {"prep":[2,3],"contact":5,"recovery":[[0.12,5],[0.22,4]]},
	"bone_marionette": {"prep":[1,2,4],"contact":5,"recovery":[[0.10,5],[0.185,3]]},
	"road_field_medic": {"prep":[1,2],"contact":3,"recovery":[[0.08,3],[0.16,4],[0.23,5]]},
	"crypt_guard": {"prep":[1,2],"contact":3,"recovery":[[0.11,3],[0.21,0]]},
	"pallbearer": {"prep":[1,2],"contact":3,"recovery":[[0.10,3],[0.22,4]]},
	"funeral_priest": {"prep":[1,2],"contact":3,"recovery":[[0.09,3],[0.18,4]]},
	"road_cleaver": {"prep":[1,2],"contact":3,"recovery":[[0.09,3],[0.18,4],[0.27,5]]},
	"road_spearman": {"prep":[1,2],"contact":3,"recovery":[[0.075,3],[0.15,4],[0.23,5]]},
	"skeleton": {"prep":[0,1],"contact":3,"recovery":[[0.07,3],[0.15,4],[0.25,5]]},
	"bone_thrall": {"prep":[1,2,3],"contact":4,"recovery":[[0.08,4],[0.18,5]]},
	"grave_bellkeeper": {"prep":[1,2],"contact":3,"recovery":[[0.08,3],[0.16,4],[0.25,5]]},
	"bone_archer": {"prep":[1,2],"contact":4,"recovery":[[0.075,4],[0.18,5]]},
	"royal_deserter_shield": {"prep":[1,2],"contact":3,"recovery":[[0.11,3],[0.19,0]]},
}

# Called only by an isolated F6 battle before combat starts. Frame pack
# identity is checked every time; old roles retain their original mapping.
func install_qa_enemy_frames(frames: SpriteFrames, contact: Dictionary, label_text: String, painted_idle_top: float, cell_height: float = ANIM_CELL_HEIGHT, sole_y: float = ANIM_SOLE_Y, settle_walk: bool = false) -> bool:
	if team != 1 or combat_started or not uses_polished_enemy_art or frames == null or not ENEMY_CONTACT_POSES.has(visual_role):
		return false
	if cell_height <= 0.0 or sole_y < 0.0 or sole_y >= cell_height or frames.get_frame_count("idle") == 0 or frames.get_frame_texture("idle",0).get_size().y != cell_height:
		return false
	qa_contact_frames = frames
	qa_contact_pose = contact.duplicate(true)
	qa_cell_height = cell_height
	qa_sole_y = sole_y
	qa_walk_settle = settle_walk
	sprite_frames = frames
	art_sprite.texture = frames.get_frame_texture("idle", 0)
	art_sprite.position = _art_rest_position()
	_set_facing_left(true)
	var painted_top := art_sprite.position.y + (painted_idle_top - get_animation_cell_height()*0.5)*base_sprite_scale.y
	var bar_height := health_bar.size.y
	health_bar.offset_bottom = painted_top - 6.0
	health_bar.offset_top = health_bar.offset_bottom - bar_height
	health_bar_anchor = health_bar.position
	name_label.text = label_text
	_sync_rim_visual()
	return true

# Called synchronously by a held encounter action, before authoritative
# damage. It chooses only a picture; the controller owns all phase timing.
func present_qa_held_attack(cel: int, face_left: bool) -> void:
	if qa_contact_frames == null or sprite_frames != qa_contact_frames:
		return
	qa_held_attack_cel = cel
	if cel >= 0 and alive and not combat_started:
		_set_facing_left(face_left)
		_apply_qa_held_attack()
		_sync_rim_visual()

func _apply_qa_held_attack() -> void:
	if qa_held_attack_cel < 0 or not alive or combat_started or qa_contact_frames == null or sprite_frames != qa_contact_frames:
		return
	if qa_held_attack_cel < sprite_frames.get_frame_count("attack"):
		art_sprite.texture = sprite_frames.get_frame_texture("attack", qa_held_attack_cel)

func _enemy_contact_pose() -> Dictionary:
	return qa_contact_pose if qa_contact_frames != null and sprite_frames == qa_contact_frames else ENEMY_CONTACT_POSES[visual_role]

# QA art-only direction selected before the real strike by its isolated
# scene. A new strike always chooses again; clocks/targets stay native.
func select_qa_attack_variant(clip: String) -> void:
	if qa_contact_frames != null and sprite_frames == qa_contact_frames and sprite_frames.has_animation(clip) and sprite_frames.get_frame_count(clip) == 6:
		qa_attack_variant = clip
	else:
		qa_attack_variant = "attack"

func _enemy_attack_texture(cel: int) -> Texture2D:
	if qa_contact_frames != null and sprite_frames == qa_contact_frames and sprite_frames.has_animation(qa_attack_variant):
		return sprite_frames.get_frame_texture(qa_attack_variant,cel)
	return sprite_frames.get_frame_texture("attack",cel)

func _live_enemy_contact_sync() -> bool:
	if team != 1 or not ENEMY_CONTACT_POSES.has(visual_role):
		return false
	if sprite_frames == null or not (ANIMATION_LIBRARY.is_polished_enemy_frames(visual_role, sprite_frames) or (qa_contact_frames != null and sprite_frames == qa_contact_frames and not qa_contact_pose.is_empty())) \
			or not sprite_frames.has_animation("attack") or sprite_frames.get_frame_count("attack") != 6:
		return false
	var parent := get_parent()
	if parent == null:
		return false
	var live := parent.get_node_or_null(READABILITY.LIVE_NODE) as READABILITY
	return is_instance_valid(live) and live.enabled

# Pose only. A late recoil or a separation step used to mask the entire
# lead-in. Keep hit flash, kick, hit-stop and the actual one-shot clocks.
func _present_warden_windup(displacement: Vector2, delta: float, ticking: bool) -> void:
	if not alive or not combat_started or attack_animating or frame_state == "attack" \
			or attack_cooldown <= 0.0 or attack_cooldown > WARDEN_RAISE_TIME \
			or not _is_valid_target(target) or not _live_boss_contact_sync():
		return
	var gap := global_position.distance_to(target.global_position) - attack_range - target.body_radius
	# The range check precedes separation. Preserve that decision across
	# subpixel movement instead of flickering at the edge of reach.
	var in_reach := ticking or gap <= 0.0
	if not in_reach:
		# Cooldown pauses outside reach. Only raise the staff during a real
		# final step towards this target. Never swing until inside reach.
		var closing := displacement.dot(global_position.direction_to(target.global_position))
		if delta <= 0.0 or closing <= 0.0 or attack_cooldown > WARDEN_SWING_TIME \
				or gap > closing * WARDEN_LAST_STEP_TIME / delta:
			return
		if frame_state == "hit" and frame_time < 0.067:
			return
	_face_contact_target(target)
	# Both V3 cels are clear of the red arc. Cel 2 already paints it.
	var pose := 1 if in_reach and attack_cooldown <= WARDEN_SWING_TIME else 0
	# A walking recoil caches the displayed image. Never cache a windup
	# as its recovery pose after the target dies or escapes.
	_hit_recovery_started = false
	art_sprite.texture = sprite_frames.get_frame_texture("attack", pose)


# V3 pulls the claw back, lifts it, then reaches forward. The full
# extension (cel 4) still belongs exclusively to the real attack.
func _present_thrall_windup(displacement: Vector2, delta: float, ticking: bool) -> void:
	var previous := _thrall_pose
	_thrall_pose = -1
	if not alive or not combat_started or attack_animating or frame_state == "attack" \
			or attack_cooldown < 0.0 or attack_cooldown > READABILITY.WINDUP \
			or not _is_valid_target(target) or qa_contact_frames != null or not _live_enemy_contact_sync():
		return
	var toward := target.global_position - global_position
	var gap := toward.length() - attack_range - target.body_radius
	var same_target := target.get_instance_id() == _thrall_target_id
	if delta <= 0.0:
		# A frozen tick is not a new step. Never start a swing in hit-stop.
		if not same_target or previous < 0 or gap > maxf(_thrall_gap, 0.0) + 0.5:
			return
		_thrall_pose = previous
	else:
		var remaining := attack_cooldown
		# Reach is decided before ally separation, so a nudge must not
		# turn the raised arm into a backwards walk for a single tick.
		if not ticking and gap > 0.0:
			var closing := displacement.dot(toward.normalized())
			if closing <= 0.0:
				return
			var approach := gap * delta / closing
			remaining += approach
			if approach > 0.14 or remaining > READABILITY.WINDUP:
				return
		var prep: Array = ENEMY_CONTACT_POSES["bone_thrall"]["prep"]
		var phase := 0 if remaining > 0.11 else (1 if remaining > 0.045 or gap > 0.5 else 2)
		_thrall_pose = int(prep[phase])
		_thrall_target_id = target.get_instance_id()
		_thrall_gap = gap
	_face_contact_target(target)
	_hit_recovery_started = false
	art_sprite.texture = sprite_frames.get_frame_texture("attack", _thrall_pose)


# The two puppets tend to arrive under fire. A stationary-only windup
# misses their last step, and an incoming hit can hide every remaining cel.
func _present_marionette_windup(displacement: Vector2, motion_delta: float, in_reach: bool) -> void:
	if not alive or not combat_started or attack_animating or frame_state == "attack" \
			or attack_cooldown > MARIONETTE_PREP_TIME or not _is_valid_target(target) \
			or qa_contact_frames != null or not _live_enemy_contact_sync():
		_marionette_closing_speed = 0.0
		return
	var toward := target.global_position - global_position
	var gap := toward.length() - attack_range - target.body_radius
	var remaining := maxf(0.0, attack_cooldown)
	# A hit-stop freezes the previous movement sample. Zero movement on
	# an ordinary tick must instead cancel a projected approach immediately.
	if motion_delta > 0.0:
		_marionette_closing_speed = displacement.dot(toward.normalized()) / motion_delta
	# The attack clock uses range before separation, including small pushes
	# back out of reach. Only add travel time when the clock did not tick.
	if gap > 0.0 and not in_reach:
		if _marionette_closing_speed <= 0.0 or remaining > MARIONETTE_REACH_TIME:
			return
		remaining += gap / _marionette_closing_speed
		if remaining > MARIONETTE_PREP_TIME:
			return
	if absf(toward.x) > 0.5 and art_sprite.flip_h != (toward.x < 0.0):
		return
	var prep: Array = ENEMY_CONTACT_POSES["bone_marionette"]["prep"]
	var phase := 0 if remaining > MARIONETTE_CROUCH_TIME else (1 if remaining > MARIONETTE_REACH_TIME else 2)
	# Do not latch the lunge as the walking recovery on a cancelled attack.
	_hit_recovery_started = false
	art_sprite.texture = sprite_frames.get_frame_texture("attack", int(prep[phase]))


# The censer and bell both rise on cels 1/2 before contact on 3. A hit
# may freeze the actor mid-lift. Keep the kick and the actual hit state.
func _present_ranged_lift(displacement: Vector2, delta: float, ticking: bool) -> void:
	if not alive or not combat_started or attack_animating or frame_state == "attack" \
			or attack_cooldown <= 0.0 or attack_cooldown > READABILITY.WINDUP \
			or not _is_valid_target(target) or qa_contact_frames != null or not _live_enemy_contact_sync():
		_bell_lift_target = 0
		_bell_lift_pose = -1
		return
	var toward := target.global_position - global_position
	var distance := toward.length() - target.body_radius
	var remaining := attack_cooldown
	var closing := displacement.dot(toward.normalized())
	var raised := false
	if visual_role == "grave_bellkeeper":
		var gap := distance - attack_range
		var same_target := _bell_lift_target == target.get_instance_id()
		if delta == 0.0:
			# Hold only an actual pose through hit-stop, even when the
			# caster was pinned too close to retreat. A lost target cancels it.
			if same_target and _bell_lift_pose >= 0 and gap <= maxf(_bell_lift_gap, 0.0) + 0.5:
				art_sprite.texture = sprite_frames.get_frame_texture("attack", _bell_lift_pose)
			return
		if same_target and closing > 0.0:
			# A hero advancing towards the bell can halve time to contact.
			closing = maxf(closing, minf(_bell_lift_gap - gap, closing * 2.5))
		# If the hero stops advancing, do not play the lift backwards.
		raised = same_target and _bell_lift_pose == 2 and gap <= _bell_lift_gap + 0.5
		_bell_lift_target = target.get_instance_id()
		_bell_lift_gap = gap
		_bell_lift_pose = -1
	if not ticking:
		# Both roles have a minimum range. A retreat must never signal a cast.
		if distance < minimum_range:
			return
		if delta > 0.0:
			# Outside range the cooldown pauses until the last step finishes.
			if closing <= 0.0:
				return
			remaining += maxf(0.0, distance - attack_range) * delta / closing
			if remaining > READABILITY.WINDUP:
				return
		elif distance > attack_range:
			return
	# A ranged unit may still be facing away after a backwards step.
	if ticking and not visual_moving and not _facing_pose_locked():
		_face_contact_target(target)
	if absf(toward.x) > 0.5 and art_sprite.flip_h != (toward.x < 0.0):
		return
	var prep: Array = ENEMY_CONTACT_POSES[visual_role]["prep"]
	var pose := int(prep[1 if raised or remaining <= RANGED_LIFT_TIME else 0])
	if visual_role == "grave_bellkeeper":
		_bell_lift_pose = pose
	art_sprite.texture = sprite_frames.get_frame_texture("attack", pose)


func _readability_windup(candidate: BattleUnit) -> void:
	if (visual_role not in ["bone_marionette", "bone_thrall", "funeral_priest", "grave_bellkeeper"] or qa_contact_frames != null) and _live_enemy_contact_sync() and not _facing_pose_locked() and not visual_moving \
			and is_instance_valid(candidate) and candidate == target and _is_valid_target(candidate) \
			and attack_cooldown > 0.0 and attack_cooldown <= READABILITY.WINDUP:
		_face_contact_target(candidate)
		var prep: Array = _enemy_contact_pose()["prep"]
		art_sprite.texture = sprite_frames.get_frame_texture("attack", int(prep[0 if attack_cooldown > 0.11 else 1]))
		_sync_rim_visual()
	# Gart cels 1/2 are the overhead axe anticipation.
	if visual_role == "gart" and _live_boss_contact_sync() and not _facing_pose_locked() and not visual_moving \
			and is_instance_valid(candidate) and candidate == target and _is_valid_target(candidate) \
			and attack_cooldown > 0.0 and attack_cooldown <= READABILITY.GART_WINDUP:
		_face_contact_target(candidate)
		art_sprite.texture = sprite_frames.get_frame_texture("attack", 1 if attack_cooldown > 0.16 else 2)
		_sync_rim_visual()
	# A real cooldown and valid stationary target can show anticipation.
	# Do not borrow the dog's airborne frames before the actual hit.
	if _live_pet_crossbow_contact_sync() and not _facing_pose_locked() and not visual_moving \
			and is_instance_valid(candidate) and candidate == target and _is_valid_target(candidate) \
			and attack_cooldown > 0.0 and attack_cooldown <= READABILITY.WINDUP:
		_face_contact_target(candidate)
		var prep := 0 if attack_cooldown > 0.11 else 1
		if visual_role == "road_deserter_crossbow":
			prep = 1 if attack_cooldown > 0.11 else 2
		art_sprite.texture = sprite_frames.get_frame_texture("attack", prep)
		_sync_rim_visual()
	# The actual cooldown/target still owns the strike. Pose-only, revocable
	# anticipation, using D412 source cels 1/2 (zero-based), not 3/4.
	if _live_knight_contact_sync() and not _facing_pose_locked() and not visual_moving \
			and is_instance_valid(candidate) and candidate == target and _is_valid_target(candidate) \
			and attack_cooldown > 0.0 and attack_cooldown <= READABILITY.WINDUP:
		_face_contact_target(candidate)
		var raise_at := 0.145 if ritual_knight_poses else 0.11
		art_sprite.texture = sprite_frames.get_frame_texture("attack", 1 if attack_cooldown > raise_at else 2)
		_sync_rim_visual()
	var qa_active := _readability_active()
	if not qa_active and not _readability_can_pose():
		return
	var id := get_instance_id()
	# Only show intent while the original logic is ticking this attack's
	# cooldown. This is revocable if the AI changes target or loses range.
	if not is_instance_valid(candidate) or candidate != target or not _is_valid_target(candidate) \
			or attack_cooldown > READABILITY.windup_seconds(visual_role) or attack_cooldown <= 0.0:
		if qa_active:
			_readability_fx.clear_windup(id)
		_clear_gart_prep()
		return
	if qa_active:
		_readability_fx.show_windup(id, visual_role, _effect_origin(), candidate._effect_origin(), attack_cooldown, splash_radius)
	if _readability_can_pose() and not _facing_pose_locked():
		# A genuine preparation pose aims at the committed candidate, not
		# the previous travel direction. The strike also faces its own victim.
		_face_contact_target(candidate)
		var frame := 3 if attack_cooldown > 0.11 else 4
		if visual_role == "gart":
			if attack_animating:
				return
			var progress := 1.0 - attack_cooldown / READABILITY.GART_WINDUP
			frame = 0 if progress < 0.15 else (1 if progress < 0.53 else 2)
			var side := -1.0 if candidate.global_position.x < global_position.x else 1.0
			_set_gart_lean(-side * deg_to_rad(17.0) * smoothstep(0.0, 0.57, progress))
			_gart_windup_presented = true
		elif visual_role == "mage":
			frame = 0 if attack_cooldown > 0.11 else 1
			if is_instance_valid(mage_fx):
				frame = mage_fx.prepare(art_sprite, _effect_origin() - global_position, candidate,
						candidate._effect_origin(), attack_cooldown)
		elif visual_role == "ranger":
			frame = 2 if attack_cooldown > 0.11 else 3
			if is_instance_valid(ranger_fx):
				frame = ranger_fx.aim(art_sprite, _effect_origin() - global_position, candidate,
						candidate._effect_origin(), attack_cooldown)
		if ritual_ranged_poses:
			frame = _ritual_pose(true, attack_cooldown)
		art_sprite.texture = sprite_frames.get_frame_texture("attack", frame)
		_sync_rim_visual()


func _process_support(delta: float) -> void:
	if support_heal_interval <= 0.0 or support_heal_amount <= 0.0:
		return

	support_cooldown -= delta
	if support_cooldown > 0.0:
		return

	support_cooldown = support_heal_interval
	var healed_any := false

	for node in get_tree().get_nodes_in_group("combat_units"):
		if not node is BattleUnit:
			continue

		var unit := node as BattleUnit
		if unit == self or not unit.alive or unit.team != team:
			continue
		if unit.hp >= unit.max_hp:
			continue
		if global_position.distance_to(unit.global_position) > support_heal_radius:
			continue

		var before_heal: float = unit.hp
		unit.heal(support_heal_amount)
		var real_healing: float = unit.hp - before_heal
		if real_healing > 0.0:
			if diagnostic_heal.has_connections():
				diagnostic_heal.emit(self, unit, real_healing)
			# D364: the healer/recipient relationship is now visible to the player.
			# It does not affect the actual healing or its cooldown.
			_show_support_link(unit)
			healed_any = true

	if healed_any:
		_show_status_text("ЛЕЧЕНИЕ" if visual_role == "road_field_medic" else "ЗВОН!", Color(0.52, 1.0, 0.68, 1.0))
		_play_combat_audio("heal")

func _show_support_link(recipient: BattleUnit) -> void:
	if get_parent() == null or recipient == null or not is_instance_valid(recipient):
		return
	# Deliberately restrained bronze-green thread and a ring at the recipient's
	# boots. The existing +HP number remains the exact healing value.
	var link := Line2D.new()
	link.width = 1.8
	link.default_color = Color(0.58, 0.86, 0.62, 0.74)
	link.points = PackedVector2Array([
		position + Vector2(0.0, -18.0),
		recipient.position + Vector2(0.0, -18.0),
	])
	link.z_index = 1900
	get_parent().add_child(link)
	var link_tween := ATTACK_VISUALS.effect_tween(link, get_parent())
	var tracking := road_medic_tracking and visual_role == "road_field_medic"
	if tracking:
		link.set_meta("medic_source", weakref(self))
		link.set_meta("medic_recipient", weakref(recipient))
		link_tween.set_parallel(true)
		link_tween.tween_method(_track_medic_link.bind(link, weakref(recipient)), 0.0, 1.0, 0.40)
	link_tween.tween_property(link, "modulate:a", 0.0, 0.40)
	if tracking:
		link_tween.chain()
	link_tween.tween_callback(link.queue_free)

	var halo := Line2D.new()
	halo.width = 1.8
	halo.default_color = Color(0.70, 0.91, 0.59, 0.80)
	halo.position = recipient.position + Vector2(0.0, 36.0)
	halo.z_index = 1900
	var points := PackedVector2Array()
	for step in range(33):
		var angle := TAU * float(step) / 32.0
		points.append(Vector2(cos(angle) * 26.0, sin(angle) * 9.0))
	halo.points = points
	get_parent().add_child(halo)
	var ring_tween := ATTACK_VISUALS.effect_tween(halo, get_parent())
	ring_tween.set_parallel(true)
	if tracking:
		halo.set_meta("medic_source", weakref(self))
		halo.set_meta("medic_recipient", weakref(recipient))
		halo.set_meta("medic_ring", true)
		ring_tween.tween_method(_track_medic_ring.bind(halo, weakref(recipient)), 0.0, 1.0, 0.42)
	ring_tween.tween_property(halo, "scale", Vector2(1.25, 1.25), 0.42)
	ring_tween.tween_property(halo, "modulate:a", 0.0, 0.42)
	ring_tween.chain().tween_callback(halo.queue_free)


# Presentation follows only the real healed recipient for the existing lifetime.
func _track_medic_link(_progress: float, link: Line2D, recipient_ref: WeakRef) -> void:
	var recipient := recipient_ref.get_ref() as BattleUnit
	if not alive or not combat_started or not is_instance_valid(recipient) or not recipient.alive or not recipient.combat_started:
		link.hide()
		return
	link.points = PackedVector2Array([position + Vector2(0, -18), recipient.position + Vector2(0, -18)])

func _track_medic_ring(_progress: float, halo: Line2D, recipient_ref: WeakRef) -> void:
	var recipient := recipient_ref.get_ref() as BattleUnit
	if not alive or not combat_started or not is_instance_valid(recipient) or not recipient.alive or not recipient.combat_started:
		halo.hide()
		return
	halo.position = recipient.position + Vector2(0, FLOOR_CONTACT_Y)


func heal(amount: float) -> void:
	if not alive or amount <= 0.0:
		return

	var previous_hp := hp
	hp = minf(max_hp, hp + amount)
	var healed := hp - previous_hp
	if healed <= 0.0:
		return

	health_bar.value = hp
	_show_heal_number(healed)
	queue_redraw()

func _show_heal_number(amount: float) -> void:
	var message := "+<1" if amount < 0.5 else "+%d" % int(round(amount))
	_show_float_readout(message, Color(0.52, 1.0, 0.68, 1.0), 14, 28.0, 0.42)


func _holds_at_retreat_edge(opponent: BattleUnit) -> bool:
	return plan_executor != null and tactical_order == TACTICAL_ORDER_FORMATION \
		and opponent.minimum_range > 0.0 \
		and is_equal_approx(attack_range + opponent.body_radius, opponent.minimum_range + body_radius)


func _can_move_in_direction(direction: Vector2, delta: float) -> bool:
	if combat_bounds.size == Vector2.ZERO:
		return true

	var step := direction.normalized() * _get_current_move_speed() * delta
	var candidate := position + step
	var clamped_candidate := _clamped_combat_position(candidate)

	return candidate.distance_to(clamped_candidate) < 0.5

func _clamp_to_combat_bounds() -> void:
	if combat_bounds.size == Vector2.ZERO:
		return

	position = _clamped_combat_position(position)

func _clamped_combat_position(candidate: Vector2) -> Vector2:
	var min_position := combat_bounds.position + Vector2(body_radius, body_radius)
	var max_position := combat_bounds.position + combat_bounds.size - Vector2(body_radius, body_radius)

	return Vector2(
		clampf(candidate.x, min_position.x, max_position.x),
		clampf(candidate.y, min_position.y, max_position.y)
	)

func _get_separation_velocity() -> Vector2:
	var separation := Vector2.ZERO

	for node in get_tree().get_nodes_in_group("combat_units"):
		if not node is BattleUnit:
			continue

		var unit := node as BattleUnit
		if unit == self or not unit.alive:
			continue

		var offset := position - unit.position
		var distance := offset.length()
		var minimum_distance := body_radius + unit.body_radius + separation_padding

		if distance >= minimum_distance:
			continue

		if distance < 0.001:
			offset = Vector2.LEFT if get_instance_id() < unit.get_instance_id() else Vector2.RIGHT
			distance = 0.001

		var overlap_ratio := (minimum_distance - distance) / minimum_distance
		separation += offset.normalized() * separation_strength * overlap_ratio

	return separation

# A previously freed target can remain referenced between diagnostic fights.
# Keep this argument as Variant: Godot rejects a stale Object reference when
# coercing it to BattleUnit *before* a typed function can check its validity.
func _is_valid_target(candidate: Variant) -> bool:
	if not is_instance_valid(candidate):
		return false
	if not candidate is BattleUnit:
		return false
	return candidate.alive and candidate.team != team

func _find_preferred_enemy() -> BattleUnit:
	if team == 1 and visual_role == "ossuary_lamb" and shepherd_rush_speed_multiplier > 1.0 and _is_valid_target(shepherd_rush_target):
		return shepherd_rush_target
	if team == 1 and visual_role == "road_cutthroat":
		return _find_cutthroat_target()
	if team != 0:
		return _find_nearest_enemy()

	match tactical_order:
		TACTICAL_ORDER_HUNT:
			return _find_hunt_enemy()
		TACTICAL_ORDER_FORMATION:
			return _find_formation_enemy()
		_:
			return _find_nearest_enemy()

# Cutthroat: pursue the nearest ranged hero, unless a Knight has actually
# closed to intercept. Uses native movement, collision and damage; no teleport.
func _find_cutthroat_target() -> BattleUnit:
	var ranged_hero: BattleUnit
	var guard: BattleUnit
	var ranged_distance := INF
	var guard_distance := 100.0 * 100.0
	for node in get_tree().get_nodes_in_group("combat_units"):
		var unit := node as BattleUnit
		if unit == null or not _is_valid_target(unit) or unit.team != 0:
			continue
		var distance := global_position.distance_squared_to(unit.global_position)
		if unit.visual_role == "knight" and distance <= guard_distance:
			guard = unit
			guard_distance = distance
		elif unit.visual_role in ["ranger", "mage"] and distance < ranged_distance:
			ranged_hero = unit
			ranged_distance = distance
	if is_instance_valid(guard):
		return guard
	if is_instance_valid(ranged_hero):
		return ranged_hero
	return _find_nearest_enemy()


func _find_nearest_enemy() -> BattleUnit:
	var nearest: BattleUnit = null
	var nearest_distance := INF

	for node in get_tree().get_nodes_in_group("combat_units"):
		if not node is BattleUnit:
			continue

		var unit := node as BattleUnit
		if not unit.alive or unit.team == team:
			continue

		var distance: float = global_position.distance_squared_to(unit.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = unit

	return nearest

func is_support_role() -> bool:
	return support_heal_interval > 0.0 or visual_role == "road_banner"


# Healers and true ranged enemies: the targets a hunting hero is sent after.
func is_quarry() -> bool:
	return is_support_role() or (minimum_range > 0.0 and attack_range >= QUARRY_MIN_RANGE)


# Active individual order, or empty for enemies, Jack and classic orders.
func _plan_tactic() -> String:
	if team != 0 or plan_executor == null or not plan_executor.active or plan_executor.index < 0:
		return ""
	return str(plan_executor.orders[plan_executor.index].tactic)


# A hunter keeps its quarry, but strikes whoever is already in reach on the way.
func _strike_blocker(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	if attack_cooldown > 0.0:
		return
	var blocker := _find_nearest_enemy()
	if blocker == null or blocker == target:
		return
	var distance := global_position.distance_to(blocker.global_position)
	if distance > attack_range + blocker.body_radius:
		return
	if minimum_range > 0.0 and distance < minimum_range + blocker.body_radius:
		return
	var quarry := target
	var order_index: int = plan_executor.index
	target = blocker
	_attack_target()
	# A real hit may complete this order; the next one has already picked a target.
	if plan_executor != null and plan_executor.index == order_index:
		target = quarry
	_hunt_strike_pause = PLAN_HUNT_STRIKE_PAUSE


func _find_hunt_enemy() -> BattleUnit:
	# All hunters evaluate support from the same party center, rather than
	# separately choosing the closest of two bellkeepers and splitting damage.
	var party_center := Vector2.ZERO
	var party_count := 0
	for node in get_tree().get_nodes_in_group("combat_units"):
		if node is BattleUnit:
			var ally := node as BattleUnit
			if ally.alive and ally.team == team:
				party_center += ally.global_position
				party_count += 1
	if party_count > 0:
		party_center /= float(party_count)
	else:
		party_center = global_position

	var best_target: BattleUnit = null
	var best_rank: int = 999
	var best_health_ratio := INF
	var best_party_distance := INF

	for node in get_tree().get_nodes_in_group("combat_units"):
		if not node is BattleUnit:
			continue

		var unit := node as BattleUnit
		if not unit.alive or unit.team == team:
			continue

		var rank: int = 2
		if unit.is_support_role():
			rank = 0
		elif unit.minimum_range > 0.0:
			rank = 1

		# Share the wounded-healer/ranged focus, but preserve the original
		# nearest-target fallback when only melee enemies remain.
		var health_ratio: float = unit.hp / maxf(1.0, unit.max_hp) if rank < 2 else 1.0
		var party_distance: float = (party_center.distance_squared_to(unit.global_position)
			if rank < 2 else global_position.distance_squared_to(unit.global_position))
		if (rank < best_rank
				or (rank == best_rank and health_ratio < best_health_ratio - 0.001)
				or (rank == best_rank and absf(health_ratio - best_health_ratio) <= 0.001
					and party_distance < best_party_distance)):
			best_rank = rank
			best_health_ratio = health_ratio
			best_party_distance = party_distance
			best_target = unit

	# Keep D139's melee safety rule independent for each hero: a close
	# frontline threat is intercepted if the shared support target is distant.
	if team == 0 and attack_range < HUNT_MELEE_RANGE_CUTOFF and best_rank < 2:
		var nearby_threat: BattleUnit = _find_nearest_enemy()
		if nearby_threat != null and nearby_threat != best_target:
			var danger_sq: float = HUNT_MELEE_THREAT_RADIUS * HUNT_MELEE_THREAT_RADIUS
			if global_position.distance_squared_to(nearby_threat.global_position) <= danger_sq and global_position.distance_squared_to(best_target.global_position) > danger_sq:
				return nearby_threat

	return best_target

func _find_formation_enemy() -> BattleUnit:
	var protected_ally := _find_most_vulnerable_friendly()
	if protected_ally == null:
		return _find_nearest_enemy()

	var nearest_threat: BattleUnit = null
	var nearest_distance := INF

	for node in get_tree().get_nodes_in_group("combat_units"):
		if not node is BattleUnit:
			continue

		var unit := node as BattleUnit
		if not unit.alive or unit.team == team:
			continue

		var distance: float = protected_ally.global_position.distance_squared_to(unit.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_threat = unit

	return nearest_threat

func _find_most_vulnerable_friendly() -> BattleUnit:
	var weakest: BattleUnit = null
	var weakest_ratio := INF
	var weakest_max_hp := INF

	for node in get_tree().get_nodes_in_group("combat_units"):
		if not node is BattleUnit:
			continue

		var unit := node as BattleUnit
		if not unit.alive or unit.team != team:
			continue

		var hp_ratio: float = unit.hp / maxf(1.0, unit.max_hp)
		if hp_ratio < weakest_ratio - 0.001:
			weakest = unit
			weakest_ratio = hp_ratio
			weakest_max_hp = unit.max_hp
		elif absf(hp_ratio - weakest_ratio) <= 0.001 and unit.max_hp < weakest_max_hp:
			weakest = unit
			weakest_max_hp = unit.max_hp

	return weakest

func apply_hit_stop(duration: float) -> void:
	if not combat_started or not alive:
		return
	hit_stop_time = maxf(hit_stop_time, duration)

func begin_shepherd_rush(chosen_target: BattleUnit, speed_factor: float) -> void:
	if team != 1 or visual_role != "ossuary_lamb" or not alive:
		return
	shepherd_rush_target = chosen_target
	shepherd_rush_speed_multiplier = maxf(1.0, speed_factor)
	target = chosen_target
	target_refresh_cooldown = 0.0

func clear_shepherd_rush() -> void:
	if visual_role != "ossuary_lamb":
		return
	shepherd_rush_speed_multiplier = 1.0
	shepherd_rush_target = null
	target = null
	target_refresh_cooldown = 0.0

func _get_current_move_speed() -> float:
	var effective_speed := move_speed
	if team == 1 and visual_role == "ossuary_lamb" and shepherd_rush_speed_multiplier > 1.0:
		effective_speed *= shepherd_rush_speed_multiplier
	if team == 0 and tactical_order == TACTICAL_ORDER_ASSAULT:
		effective_speed *= ASSAULT_MOVE_MULTIPLIER
		var spurs := relic_effects.get("assault_speed") as ArtifactData
		if spurs != null:
			effective_speed *= spurs.effect_value
	elif _plan_tactic() == "hunt":
		effective_speed *= PLAN_HUNT_MOVE_MULTIPLIER
	return effective_speed * wave_move_speed_multiplier

# SpriteFrames provide the five painted states without changing the
# Sprite2D interface used by attack tweens, targeting and the rim silhouette.
# V2 cells have their actual boot/robe contact pixel at y=92.
# Match the existing floor ring at +36, including role visual_scale.
func _get_role_floor_offset() -> float:
	# D403: v2-specific negative offsets were lifting the new C3 heroes
	# above the combat ground shadow, unlike the grounded F6 C3 preview.
	# Never apply this to the legacy v2 fallback or other enemy sprites.
	if uses_polished_enemy_art or ANIMATION_LIBRARY.is_live_c3_hero_frames(visual_role, sprite_frames):
		return 0.0
	return float(ROLE_FLOOR_OFFSETS.get(visual_role, 0.0))


func get_animation_cell_height() -> float:
	return qa_cell_height if qa_contact_frames != null and sprite_frames == qa_contact_frames else ANIM_CELL_HEIGHT

func get_animation_sole_y() -> float:
	if qa_contact_frames != null and sprite_frames == qa_contact_frames:
		return qa_sole_y
	return 90.0 if visual_role == "jack" or ANIMATION_LIBRARY.is_approved_hero_frames(visual_role, sprite_frames) else ANIM_SOLE_Y

func _art_rest_position() -> Vector2:
	var correction := _get_role_floor_offset()
	if sprite_frames == null:
		# Preserve existing static v4 art positions apart from the chosen
		# visual correction; no scene coordinates or battle logic change.
		return ART_BASE_POSITION + Vector2(0.0, correction)
	var sole_y := get_animation_sole_y()
	var baseline: float = FLOOR_CONTACT_Y - (sole_y - get_animation_cell_height() * 0.5) * base_sprite_scale.y
	return Vector2(ART_BASE_POSITION.x, roundf(baseline + correction))


# These packs have complete painted attack/hit/death cels with a
# canonical ground plane. Jack's aerial bite/paw poses themselves stay
# untouched; do not add an extra rubber-body transform to those drawings.
func _uses_grounded_authored_motion() -> bool:
	return uses_polished_enemy_art or ANIMATION_LIBRARY.is_live_c3_hero_frames(visual_role, sprite_frames) \
		or (visual_role == "jack" and sprite_frames != null)


# Called after actual post-clamp movement. Once the visual recoil has ended,
# use the first authored WALK pose as a short grounded transition; normal
# gait takes over at its original clock and distance. No new root offset.
func _present_hit_recovery(displacement: Vector2, delta: float) -> void:
	var hero_candidate := team == 0 and visual_role in ["knight", "mage"] and ANIMATION_LIBRARY.is_live_c3_hero_frames(visual_role, sprite_frames)
	if not hero_candidate and (team != 1 or visual_role not in HIT_RECOVERY_ROLES):
		return
	# HIT may still be the state for one tick after its timer reaches zero.
	# Do not reintroduce the last recoil cel on that boundary.
	if not alive or frame_state != "hit" or attack_animating:
		return
	var crossbow_recovery := visual_role == "road_deserter_crossbow" and _live_pet_crossbow_contact_sync()
	var boss_recovery := visual_role == "bone_warden" and _live_boss_contact_sync()
	if not hero_candidate and (not uses_polished_enemy_art or not (_live_enemy_contact_sync() or crossbow_recovery or boss_recovery)):
		return
	if sprite_frames.get_frame_count("hit") != 3 or sprite_frames.get_frame_count("walk") != 6:
		return
	if frame_time < HIT_RECOVERY_START:
		return
	var forward := visual_moving and absf(displacement.x) > maxf(0.65, WALK_FACING_SPEED * delta) \
		and absf(displacement.x) > absf(displacement.y) * WALK_FACING_HORIZONTAL_RATIO \
		and art_sprite.flip_h == (displacement.x < 0.0)
	if forward:
		_hit_recovery_started = true
		art_sprite.texture = sprite_frames.get_frame_texture("walk", 0)
	elif _hit_recovery_started:
		art_sprite.texture = sprite_frames.get_frame_texture("idle", 0)


# Visual presentation only. The original distance-driven walk clock,
# hysteresis and idle RNG stay intact. Never replace wind-up or recoil.
func _present_walk_settle(displacement: Vector2, delta: float) -> void:
	var hero_candidate := team == 0 and ANIMATION_LIBRARY.is_live_c3_hero_frames(visual_role, sprite_frames)
	if not hero_candidate and (team != 1 or (visual_role not in WALK_SETTLE_ROLES and not (qa_walk_settle and qa_contact_frames != null and sprite_frames == qa_contact_frames))):
		return
	if not alive or not combat_started or frame_state != "walk" or attack_animating or visual_moving or displacement.length() >= 0.20:
		_walk_settle_elapsed = 0.0
		return
	if not hero_candidate and (not uses_polished_enemy_art or not (_live_enemy_contact_sync() or (visual_role == "road_deserter_crossbow" and _live_pet_crossbow_contact_sync()))):
		_walk_settle_elapsed = 0.0
		return
	if sprite_frames.get_frame_count("walk") != 6 or sprite_frames.get_frame_count("idle") < 1:
		_walk_settle_elapsed = 0.0
		return
	_walk_settle_elapsed += delta
	if _walk_settle_elapsed < 0.0499:
		return
	# Only an actual extended WALK drawing is eligible. A preparation
	# texture selected by the live windup renderer must retain ownership.
	for index in range(1, 6):
		if art_sprite.texture == sprite_frames.get_frame_texture("walk", index):
			art_sprite.texture = sprite_frames.get_frame_texture("idle", 0)
			break


func _play_frame_one_shot(name: String) -> void:
	_hit_recovery_started = false
	_walk_settle_elapsed = 0.0
	if sprite_frames == null or not sprite_frames.has_animation(name):
		return
	frame_state = name
	frame_time = 0.0
	# Show the authored impact frame at the real strike without retiming
	# damage or holding the simulation for the remainder of the pose.
	var pose := 0
	if name == "attack" and _live_enemy_contact_sync():
		pose = int(_enemy_contact_pose()["contact"])
	elif name == "attack" and (_live_knight_contact_sync() or _live_pet_crossbow_contact_sync() or _live_boss_contact_sync()):
		pose = 3
	elif name == "attack" and _readability_can_pose():
		match visual_role:
			"mage": pose = 3 if is_instance_valid(mage_fx) else 2
			"ranger": pose = 4
			"gart": pose = 3
			_: pose = 5
	art_sprite.texture = _enemy_attack_texture(pose) if name == "attack" and qa_attack_variant != "attack" else sprite_frames.get_frame_texture(name, pose)
	if name == "death":
		frame_one_shot_time = INF
	else:
		var count := sprite_frames.get_frame_count(name)
		frame_one_shot_time = float(count) / sprite_frames.get_animation_speed(name)
	if ANIMATION_LIBRARY.is_approved_hero_frames(visual_role, sprite_frames):
		_sync_rim_visual()


func _update_frame_animation(delta: float) -> void:
	if sprite_frames == null:
		return

	# The actor moves later in _process(), so sample the distance travelled
	# since the previous animation update. Sampling while idle/attacking also
	# prevents a first-step jump when WALK begins after a long stationary spell.
	var travel_pixels := 0.0
	if c3_walk_has_sample:
		travel_pixels = position.distance_to(c3_walk_last_position)
	c3_walk_last_position = position
	c3_walk_has_sample = true

	if alive and frame_one_shot_time > 0.0:
		frame_one_shot_time = maxf(0.0, frame_one_shot_time - delta)
	else:
		# Brief hysteresis stops walk/idle flipping at body-separation edges.
		if combat_started and visual_moving:
			walk_hold_timer = 0.18
		else:
			walk_hold_timer = maxf(0.0, walk_hold_timer - delta)
		var desired := "death" if not alive else ("walk" if combat_started and walk_hold_timer > 0.0 else "idle")
		if frame_state != desired:
			frame_state = desired
			# Stagger new idle loops, not the first few frames of each attack.
			frame_time = randf_range(0.0, 0.30) if desired == "idle" else 0.0

	if sprite_frames.get_frame_count(frame_state) == 0:
		return
	# D404: an authored walk footfall is a distance event. A C3 hero who
	# cannot actually move (body separation / arena boundary) should not
	# play running feet during the 0.18s walk hysteresis. No other animation
	# state or non-C3 actor changes its original timing.
	if frame_state == "walk" and (uses_polished_enemy_art or ANIMATION_LIBRARY.is_live_c3_hero_frames(visual_role, sprite_frames)):
		var sampled_pixels := minf(travel_pixels, C3_WALK_MAX_PIXELS_PER_SAMPLE)
		frame_time += sampled_pixels / (C3_WALK_PIXELS_PER_FRAME * sprite_frames.get_animation_speed("walk"))
	elif frame_state != "walk" or visual_moving or travel_pixels > 0.20:
		# Legacy and Jack loops keep their authored clock during real travel,
		# but do not cycle walking feet while held against a boundary.
		frame_time += delta
	var count: int = sprite_frames.get_frame_count(frame_state)
	var index: int = int(frame_time * sprite_frames.get_animation_speed(frame_state))
	# D405: source-art key poses get readable role-specific holds, not
	# a second tween, frame duplication or a change in attack cadence.
	# Only the existing live C3 ATTACK plays through this visual mapping.
	if frame_state == "attack" and ANIMATION_LIBRARY.is_live_c3_hero_frames(visual_role, sprite_frames):
		index = ANIMATION_LIBRARY.c3_attack_frame_index(
			visual_role, frame_time, sprite_frames.get_animation_speed("attack")
		)
	if sprite_frames.get_animation_loop(frame_state):
		index = index % count
	else:
		index = mini(index, count - 1)
	var frame_texture: Texture2D = sprite_frames.get_frame_texture(frame_state, index)
	if frame_state == "attack" and _readability_can_pose():
		# Visual sample only: leave frame state, timers, RNG calls and
		# simulation unchanged. Never replay the wind-up after a hit.
		if visual_role == "gart":
			# The approved Gart atlas: 1–2 are axe-up, 3–4 the cut, 5 recovery.
			if frame_time <= READABILITY.GART_CONTACT_HOLD:
				frame_texture = sprite_frames.get_frame_texture("attack", 3 if frame_time < 0.045 else 4)
			elif frame_time <= READABILITY.GART_RECOVERY:
				frame_texture = sprite_frames.get_frame_texture("attack", 5)
			else:
				frame_texture = sprite_frames.get_frame_texture("idle", 0)
		elif ritual_ranged_poses:
			frame_texture = sprite_frames.get_frame_texture("attack", _ritual_pose(false, frame_time))
		elif is_instance_valid(mage_fx):
			# Follow through with the two extension cels. No new animation clock.
			var cast_pose := 3 if frame_time < 0.056 else (4 if frame_time < 0.147 else 5)
			frame_texture = sprite_frames.get_frame_texture("attack", cast_pose)
		elif visual_role in ["ranger", "mage"]:
			var release_pose := 2 if visual_role == "mage" else 4
			var recovery_pose := 5 if visual_role == "mage" else 0
			frame_texture = sprite_frames.get_frame_texture("attack", release_pose if frame_time <= READABILITY.CONTACT_POSE_TIME else recovery_pose)
		else:
			frame_texture = sprite_frames.get_frame_texture("attack", 5) if frame_time <= READABILITY.CONTACT_POSE_TIME \
				else sprite_frames.get_frame_texture("idle", 0)
	if frame_state == "attack" and _live_knight_contact_sync():
		# Source D412: 3/4 extend the sword; 5 is recovery, not contact.
		# Keep the existing frame timer, cooldown, facing lock and damage tick.
		if frame_time <= (0.067 if ritual_knight_poses else 0.045):
			frame_texture = sprite_frames.get_frame_texture("attack", 3)
		elif frame_time <= (0.165 if ritual_knight_poses else 0.125):
			frame_texture = sprite_frames.get_frame_texture("attack", 4)
		elif frame_time <= (0.30 if ritual_knight_poses else 0.235):
			frame_texture = sprite_frames.get_frame_texture("attack", 5)
		else:
			frame_texture = sprite_frames.get_frame_texture("idle", 0)
	if frame_state == "attack" and _live_pet_crossbow_contact_sync():
		# Both inspected source atlases have a full extension at cel 3,
		# but their recovery drawings and holds are distinct. Never play
		# the anticipation cels after authoritative damage.
		if visual_role == "jack":
			var pose := 3 if frame_time < 0.067 else (4 if frame_time < 0.145 else 5)
			frame_texture = sprite_frames.get_frame_texture("attack", pose) if frame_time < 0.23 else sprite_frames.get_frame_texture("idle", 0)
		else:
			var pose := 3 if frame_time < 0.09 else (4 if frame_time < 0.17 else 5)
			frame_texture = sprite_frames.get_frame_texture("attack", pose) if frame_time < 0.26 else sprite_frames.get_frame_texture("idle", 0)
	if frame_state == "attack" and _live_boss_contact_sync():
		# Match the already-authored low staff sweep / axe downstroke to
		# actual damage. Follow only through the remaining source cels;
		# never replay the overhead preparation after the strike.
		if visual_role == "bone_warden":
			var boss_pose := 3 if frame_time < 0.067 else (4 if frame_time < 0.135 else 5)
			frame_texture = sprite_frames.get_frame_texture("attack", boss_pose) if frame_time < 0.20 else sprite_frames.get_frame_texture("idle", 0)
		else:
			var boss_pose := 3 if frame_time < 0.075 else (4 if frame_time < 0.17 else 5)
			frame_texture = sprite_frames.get_frame_texture("attack", boss_pose) if frame_time < 0.27 else sprite_frames.get_frame_texture("idle", 0)
	if frame_state == "attack" and _live_enemy_contact_sync():
		# Use source-specific follow-through. Shield/crypt guard must not
		# replay their overhead sword after the real strike.
		frame_texture = sprite_frames.get_frame_texture("idle", 0)
		for hold: Array in _enemy_contact_pose()["recovery"]:
			if frame_time < float(hold[0]):
				frame_texture = _enemy_attack_texture(int(hold[1]))
				break
	# A post-movement recovery has already replaced recoil. Keep its
	# displayed texture until the next movement sample, including early
	# return during hit-stop. A new one-shot clears this visual latch.
	if frame_state == "hit" and _hit_recovery_started:
		frame_texture = art_sprite.texture
	if art_sprite.texture != frame_texture:
		art_sprite.texture = frame_texture


func _update_idle_visual(delta: float) -> void:
	if not alive or attack_animating:
		return
	if sprite_frames != null:
		# The new hand-drawn walk/idle frames replace the former rubbery
		# stretch-and-squash animation. Only real hit displacement remains.
		art_sprite.position = _art_rest_position() + hit_kick_offset
		art_sprite.scale = base_sprite_scale
		return

	var idle_speed := 2.7 if combat_started else 1.65
	var bob_amount := 1.35 if combat_started else 0.8
	idle_phase = fmod(idle_phase + delta * idle_speed, TAU)

	var bob := sin(idle_phase) * bob_amount
	var breathe := 1.0 + sin(idle_phase * 0.72) * 0.012
	art_sprite.position = _art_rest_position() + Vector2(0.0, bob) + hit_kick_offset
	art_sprite.scale = Vector2(
		base_sprite_scale.x * (2.0 - breathe),
		base_sprite_scale.y * breathe
	)

func _set_facing_left(face_left: bool) -> void:
	_turn_travel = 0.0
	# Visual-only: most actors face right at source; D151 and D230 Sentinel face left.
	# XOR keeps combat targeting unchanged while honoring original atlas orientation.
	var source_left := not uses_polished_enemy_art and SOURCE_FACES_LEFT_ROLES.has(visual_role)
	art_sprite.flip_h = face_left != source_left
	if is_instance_valid(rim_sprite):
		rim_sprite.flip_h = art_sprite.flip_h

func _facing_pose_locked() -> bool:
	# Never mirror a painted strike/recoil halfway through it merely because
	# the live target moves or dies. The next actual attack explicitly aims.
	return attack_animating or (frame_one_shot_time > 0.0 and frame_state in ["attack", "hit"])

func _face_walk_displacement(displacement: Vector2, delta: float) -> void:
	if not alive or not combat_started or _facing_pose_locked():
		return
	# Meaningful horizontal movement only: tiny separation nudges and
	# almost-vertical travel keep the last side-on silhouette.
	if absf(displacement.x) > WALK_FACING_SPEED * maxf(0.0, delta) and absf(displacement.x) > absf(displacement.y) * WALK_FACING_HORIZONTAL_RATIO:
		# At a crowded melee boundary avoidance and approach can alternate
		# every tick. Require a few pixels of sustained reverse travel.
		# An actual swing or aimed windup still faces its target immediately.
		if staged_contact and attack_range < 100.0 and (displacement.x < 0.0) != art_sprite.flip_h:
			_turn_travel += absf(displacement.x)
			if _turn_travel < 3.0: return
		_set_facing_left(displacement.x < 0.0)
	else:
		_turn_travel = 0.0

func _face_contact_target(victim: BattleUnit) -> void:
	if not is_instance_valid(victim):
		return
	var dx := victim.global_position.x - global_position.x
	# A near-vertical contact has no reliable side; keep the silhouette.
	if absf(dx) > 0.5:
		_set_facing_left(dx < 0.0)

func _update_unit_facing() -> void:
	# Deployment keeps its team-facing composition. Idle combat actors aim
	# toward the target; moving actors keep their last actual travel facing.
	if not alive or not combat_started or visual_moving or _facing_pose_locked():
		return
	if is_instance_valid(target) and target.alive:
		var delta_x := target.global_position.x - global_position.x
		if absf(delta_x) > 12.0:
			_set_facing_left(delta_x < 0.0)


func _sync_rim_visual() -> void:
	if rim_sprite == null or art_sprite == null:
		return

	rim_sprite.position = art_sprite.position + Vector2(0.0, 1.0)
	if rim_sprite.texture != art_sprite.texture:
		rim_sprite.texture = art_sprite.texture
	rim_sprite.flip_h = art_sprite.flip_h
	rim_sprite.rotation = art_sprite.rotation
	rim_sprite.scale = art_sprite.scale * 1.06
	rim_sprite.visible = art_sprite.visible

func _attack_target() -> void:
	if not _is_valid_target(target):
		target = null
		return

	attack_cooldown = attack_interval
	var primary_target := target
	var strike_radius := splash_radius
	var grimoire := relic_effects.get("first_cast_radius") as ArtifactData
	if grimoire != null and not _relic_spell_used:
		strike_radius += grimoire.effect_value
		_relic_spell_used = true
	var chalice := relic_effects.get("kill_splash_radius") as ArtifactData
	if chalice != null and _relic_ash_ready:
		strike_radius += chalice.effect_value
		_relic_ash_ready = false
	var strike_damage := _get_relic_strike_damage(primary_target, strike_radius)
	# Lock the actual victim's side before any diagnostics, release anchor,
	# contact image or synchronous damage. No effect on target selection.
	_face_contact_target(primary_target)
	if diagnostic_attack.has_connections():
		diagnostic_attack.emit(self, primary_target)
	var impact_position := primary_target.global_position
	var effect_center := primary_target._effect_origin()
	var ranged_source := _effect_origin() if is_instance_valid(ranger_fx) or is_instance_valid(mage_fx) else Vector2.ZERO
	var pilot := _readability_active()
	var local_ranged := _readability_ranged()
	var gart_hits: Array[Vector2] = []
	if pilot:
		_readability_fx.clear_windup(get_instance_id())
	_play_attack_feedback(primary_target)
	var cue := "attack"
	if is_boss:
		cue = "boss_attack"
	elif visual_role == "gart" and has_enrage_phase:
		cue = "gart_attack"
	elif visual_role in CREATURE_AUDIO_ROLES:
		cue = "creature_attack"
	elif team == 1 and visual_role not in HUMAN_ENEMY_ROLES and visual_role not in COMBAT_SOUND.RANGED_ROLES and visual_role not in COMBAT_SOUND.MAGIC_ROLES:
		cue = "enemy_attack"
	elif visual_role == "mage" and unit_data != null and (splash_radius > unit_data.splash_radius
			or splash_damage_multiplier > unit_data.splash_damage_multiplier):
		cue = "strong_magic"
	_play_combat_audio(cue)
	_apply_combat_hit_stop()
	var before_damage: float = primary_target.hp
	var contact := knight_contact if knight_contact != null else primary_target.knight_contact
	var use_contact := is_instance_valid(contact) and contact.covers(visual_role, primary_target.visual_role)
	primary_target.take_damage(strike_damage, visual_role, global_position, self, local_ranged or use_contact or staged_contact)
	if diagnostic_damage.has_connections():
		diagnostic_damage.emit(self, primary_target, before_damage - primary_target.hp)
	var primary_loss := before_damage - primary_target.hp
	# Existing role accents describe confirmed contact, not a zero-loss hit.
	if primary_loss > 0.0 and use_contact:
		contact.impact(position + combat_art_shift, contact.to_local(effect_center), primary_target.visual_role, not primary_target.alive)
	elif primary_loss > 0.0 and not staged_contact:
		ATTACK_VISUALS.spawn(visual_role, get_parent(), primary_target.position + primary_target.combat_art_shift)
	if local_ranged and is_instance_valid(ranger_fx):
		ranger_fx.contact(ranged_source, effect_center, primary_target, primary_loss)
	elif local_ranged and is_instance_valid(mage_fx):
		mage_fx.impact(ranged_source, effect_center, primary_target, primary_loss, true)
	elif local_ranged:
		_ranged_fx.ranged_contact(visual_role, _effect_origin(), _readability_release_origin() + (_effect_origin() - global_position), effect_center, primary_loss > 0.0, false, primary_target)
	elif pilot:
		if visual_role == "gart":
			if primary_loss > 0.0:
				gart_hits.append(effect_center)
		else:
			var shield_roles := ["knight", "crypt_guard", "bone_bailiff", "royal_deserter_shield"]
			var mitigated := primary_target.visual_role in shield_roles \
				and primary_loss < minf(before_damage, strike_damage) - 0.001
			_readability_fx.contact(visual_role, _effect_origin(), effect_center, mitigated)

	if strike_radius <= 0.0 or splash_damage_multiplier <= 0.0:
		return

	var splash_damage := strike_damage * splash_damage_multiplier

	for node in get_tree().get_nodes_in_group("combat_units"):
		if not node is BattleUnit:
			continue

		var unit := node as BattleUnit
		if unit == primary_target or not unit.alive or unit.team == team:
			continue

		if unit.global_position.distance_to(impact_position) <= strike_radius:
			var before_splash: float = unit.hp
			var splash_position := unit._effect_origin()
			unit.take_damage(splash_damage, visual_role, global_position, self, local_ranged or staged_contact)
			if diagnostic_damage.has_connections():
				diagnostic_damage.emit(self, unit, before_splash - unit.hp)
			if before_splash > unit.hp:
				if pilot and visual_role == "gart":
					gart_hits.append(splash_position)
				elif local_ranged and is_instance_valid(mage_fx):
					mage_fx.impact(ranged_source, splash_position, unit, before_splash - unit.hp, false)
				elif local_ranged:
					_ranged_fx.ranged_contact(visual_role, _effect_origin(), Vector2.ZERO, splash_position, true, true)
	if pilot and visual_role == "gart":
		_readability_fx.gart_impact(effect_center, strike_radius, gart_hits)

func _apply_combat_hit_stop() -> void:
	var duration := 0.045
	match _get_attack_style():
		"ranged":
			duration = 0.026
		"magic":
			duration = 0.034
	get_tree().call_group("combat_units", "apply_hit_stop", duration)

func _play_attack_feedback(primary_target: BattleUnit) -> void:
	if attack_tween != null and attack_tween.is_valid():
		attack_tween.kill()

	if _uses_grounded_authored_motion():
		# A fresh actual strike owns the next visual pose; never allow a
		# stale previous hit recoil to reappear after its attack tween.
		if hit_pulse_tween != null and hit_pulse_tween.is_valid():
			hit_pulse_tween.kill()
		hit_kick_offset = Vector2.ZERO
	attack_animating = true
	_play_frame_one_shot("attack")
	var direction := global_position.direction_to(primary_target.global_position)
	var style := _get_attack_style()
	var rest_position := _art_rest_position()
	var authored_motion := _uses_grounded_authored_motion() or _readability_can_pose()

	var gart_motion := visual_role == "gart" and _readability_can_pose()
	if gart_motion:
		_gart_windup_presented = false
		_gart_contact_presented = true
		art_sprite.scale = base_sprite_scale
		var side := -1.0 if direction.x < 0.0 else 1.0
		_set_gart_lean(side * deg_to_rad(22.0))
		_sync_rim_visual()
	elif authored_motion:
		# D403: the C3 atlas already contains its own sword swing, bow draw
		# and full-body spell poses. Keep the feet planted and the source
		# costume intact instead of additionally rubber-scaling/rotating it.
		var recoil_x := 2.0 if style == "melee" else (-2.0 if style == "ranged" else -1.0)
		art_sprite.position = rest_position + Vector2(direction.x * recoil_x, 0.0)
		art_sprite.rotation = 0.0
		art_sprite.scale = base_sprite_scale
		# Keep the old traced attack only for the unchanged A version.
		if style == "magic" and not _readability_ranged():
			var trace_color := Color(0.50, 1.0, 0.70, 0.92) if uses_polished_enemy_art else Color(0.72, 0.44, 1.0, 0.95)
			_spawn_attack_trace(primary_target, trace_color, 3.4)
	else:
		# All archived v2 heroes and enemies retain established feedback.
		match style:
			"ranged":
				art_sprite.position = rest_position - direction * 5.0
				art_sprite.rotation = -direction.x * 0.055
				art_sprite.scale = Vector2(base_sprite_scale.x * 0.96, base_sprite_scale.y * 1.04)
				# D365: no across-arena projectile streak; existing hit response remains.
			"magic":
				art_sprite.position = rest_position - direction * 2.0
				art_sprite.rotation = direction.x * 0.035
				art_sprite.scale = base_sprite_scale * 1.12
				art_sprite.modulate = Color(0.90, 0.72, 1.0, 1.0) if visual_role == "mage" else Color(0.60, 1.0, 0.72, 1.0)
				var trace_color := Color(0.72, 0.44, 1.0, 0.95) if visual_role == "mage" else Color(0.50, 1.0, 0.70, 0.92)
				if not _readability_ranged():
					_spawn_attack_trace(primary_target, trace_color, 3.4)
			_:
				art_sprite.position = rest_position + direction * 9.0
				art_sprite.rotation = direction.x * 0.08
				art_sprite.scale = Vector2(base_sprite_scale.x * 1.06, base_sprite_scale.y * 0.96)

	attack_tween = ATTACK_VISUALS.effect_tween(self, get_parent())
	if gart_motion:
		attack_tween.tween_interval(0.085)
		attack_tween.tween_method(_set_gart_lean, art_sprite.rotation, 0.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		attack_tween.tween_callback(_finish_attack_feedback)
		return
	attack_tween.set_parallel(true)
	attack_tween.tween_property(art_sprite, "position", rest_position, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	attack_tween.tween_property(art_sprite, "rotation", 0.0, 0.14)
	attack_tween.tween_property(art_sprite, "scale", base_sprite_scale, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	attack_tween.tween_property(art_sprite, "modulate", base_art_modulate, 0.14)
	attack_tween.chain().tween_callback(_finish_attack_feedback)

func _finish_attack_feedback() -> void:
	_gart_contact_presented = false
	attack_animating = false

func _get_attack_style() -> String:
	match visual_role:
		"ranger", "bone_archer", "road_deserter_crossbow", "road_scout", "road_firepot":
			return "ranged"
		"mage", "grave_bellkeeper":
			return "magic"
		_:
			return "melee"

func _spawn_attack_trace(primary_target: BattleUnit, color: Color, width: float) -> void:
	# Original magic visual for F6 A/B and standalone unit diagnostics;
	# supported casters in real battles use local contact instead.
	if get_parent() == null or not is_instance_valid(primary_target):
		return

	var trace := Line2D.new()
	trace.width = width
	trace.default_color = color
	trace.points = PackedVector2Array([
		position + combat_art_shift + Vector2(0.0, -18.0),
		primary_target.position + primary_target.combat_art_shift + Vector2(0.0, -18.0),
	])
	trace.z_index = 1900
	get_parent().add_child(trace)

	var trace_tween := ATTACK_VISUALS.effect_tween(trace, get_parent())
	trace_tween.tween_property(trace, "modulate:a", 0.0, 0.14)
	trace_tween.tween_callback(trace.queue_free)

func take_attrition_damage(amount: float) -> void:
	if not alive or amount <= 0.0:
		return

	var before_hp := hp
	hp = maxf(0.0, hp - amount)
	health_bar.value = hp
	if damage_received.has_connections() and before_hp>hp: damage_received.emit(self,before_hp-hp)

	if team == 0 and not critical_announced and hp > 0.0 and hp / maxf(1.0, max_hp) <= 0.25:
		critical_announced = true
		health_critical.emit(self)

	queue_redraw()

	if hp <= 0.0:
		_die()


func take_damage(amount: float, source_role: String = "", source_position: Vector2 = Vector2.ZERO,
		attacker: BattleUnit = null, custom_contact_feedback := false) -> void:
	if not alive:
		return

	var before_hp := hp
	var applied_amount := maxf(0.0, amount * damage_taken_multiplier)
	if _plan_tactic() == "defense":
		applied_amount *= PLAN_DEFENSE_DAMAGE_TAKEN
	if team == 0 and combat_started and visual_role != "jack" and applied_amount > 0.0:
		applied_amount = _apply_relic_guard(applied_amount)
	var strong_hit := applied_amount >= maxf(18.0, max_hp * 0.18)
	if applied_amount > 0.0:
		# Readout reports HP actually lost; impact intensity still uses full strike.
		_show_damage_number(minf(before_hp, applied_amount), strong_hit)
		_play_hit_feedback(source_position, source_role, strong_hit)
		if not custom_contact_feedback:
			_spawn_impact_sparks(source_role, source_position, strong_hit)
		var armor := visual_role in ["knight", "bone_warden", "crypt_guard", "road_sentinel", "bone_bailiff", "royal_deserter_shield"]
		var cue := "hit_armor" if armor else ("hit_cloth" if team == 0 or visual_role in CREATURE_AUDIO_ROLES or visual_role in HUMAN_ENEMY_ROLES else "enemy_hit")
		if source_role in COMBAT_SOUND.RANGED_ROLES:
			cue = "hit_arrow"
		elif source_role in COMBAT_SOUND.MAGIC_ROLES:
			cue = "hit_magic"
		_play_combat_audio(cue)

	hp = maxf(0.0, hp - applied_amount)
	health_bar.value = hp
	if damage_received.has_connections() and before_hp>hp: damage_received.emit(self,before_hp-hp)

	if team == 0 and not critical_announced and hp > 0.0 and hp / maxf(1.0, max_hp) <= 0.25:
		critical_announced = true
		health_critical.emit(self)

	# An authored phase threshold is independent of giant-boss art/layout.
	if (is_boss or has_enrage_phase) and not enraged and enrage_threshold > 0.0 and hp > 0.0:
		if hp / max_hp <= enrage_threshold:
			_trigger_enrage()

	queue_redraw()

	if hp <= 0.0:
		if attacker != null and attacker.team != team:
			attacker._claim_relic_kill()
		_die()


func _get_relic_strike_damage(victim: BattleUnit, strike_radius: float = -1.0) -> float:
	var result := damage
	if _plan_tactic() == "hunt" and victim.is_quarry():
		result *= PLAN_HUNT_QUARRY_DAMAGE
	var whetstone := relic_effects.get("wounded_damage") as ArtifactData
	if whetstone != null and hp <= max_hp * whetstone.effect_threshold:
		result *= whetstone.effect_value
	var fletching := relic_effects.get("hunt_targets") as ArtifactData
	if fletching != null and tactical_order == TACTICAL_ORDER_HUNT:
		if victim.is_support_role() or victim.visual_role in COMBAT_SOUND.RANGED_ROLES or victim.visual_role == "road_firepot":
			result *= fletching.effect_value
	if starting_style == "shadow_hunter" and tactical_order == TACTICAL_ORDER_HUNT and victim.hp <= victim.max_hp * 0.50:
		result *= 1.12
	var blade := relic_effects.get("execution_damage") as ArtifactData
	if blade != null and victim.hp <= victim.max_hp * blade.effect_threshold:
		result *= blade.effect_value
	var eye := relic_effects.get("long_range_damage") as ArtifactData
	if eye != null and global_position.distance_squared_to(victim.global_position) >= eye.effect_threshold * eye.effect_threshold:
		result *= eye.effect_value
	var charm := relic_effects.get("elite_damage") as ArtifactData
	if charm != null and (victim.visual_role == "crypt_guard" or victim.is_boss or victim.has_enrage_phase):
		result *= charm.effect_value
	var eclipse := relic_effects.get("isolated_damage") as ArtifactData
	var radius := splash_radius if strike_radius < 0.0 else strike_radius
	if eclipse != null and not _has_secondary_relic_target(victim, radius):
		result *= eclipse.effect_value
	var hourglass := relic_effects.get("opening_damage") as ArtifactData
	if hourglass != null and _relic_elapsed < hourglass.effect_threshold:
		result *= hourglass.effect_value
	var banner := relic_effects.get("allied_strike") as ArtifactData
	if banner != null and _has_nearby_relic_ally(banner.effect_threshold):
		result *= banner.effect_value
	return result


func _has_secondary_relic_target(victim: BattleUnit, radius: float) -> bool:
	if not is_inside_tree() or radius <= 0.0 or splash_damage_multiplier <= 0.0:
		return false
	for node in get_tree().get_nodes_in_group("combat_units"):
		var other := node as BattleUnit
		if other != null and other != victim and other.alive and other.team != team:
			if victim.global_position.distance_squared_to(other.global_position) <= radius * radius:
				return true
	return false


func _has_nearby_relic_ally(radius: float) -> bool:
	if not is_inside_tree():
		return false
	for node in get_tree().get_nodes_in_group("combat_units"):
		var ally := node as BattleUnit
		if ally != null and ally != self and ally.team == team and ally.alive and ally.combat_started and ally.visual_role in ["knight", "ranger", "mage"]:
			if global_position.distance_squared_to(ally.global_position) <= radius * radius:
				return true
	return false


func _apply_relic_guard(amount: float) -> float:
	var result := amount
	if starting_style == "blood_oath" and tactical_order == TACTICAL_ORDER_FORMATION and hp <= max_hp * 0.50:
		result *= 0.88
	var rosary := relic_effects.get("opening_guard") as ArtifactData
	if rosary != null and not _relic_open_guard_used:
		_relic_open_guard_used = true
		if hp >= max_hp * rosary.effect_threshold:
			result *= rosary.effect_value
	var knot := relic_effects.get("wounded_guard") as ArtifactData
	if knot != null and not _relic_guard_used and hp <= max_hp * knot.effect_threshold:
		result *= knot.effect_value
		_relic_guard_used = true
	if not can_receive_relic_cover:
		return result
	for node in get_tree().get_nodes_in_group("combat_units"):
		var ally := node as BattleUnit
		if ally == null or ally == self or ally.team != team or not ally.alive or not ally.combat_started or ally.tactical_order != TACTICAL_ORDER_FORMATION:
			continue
		var bond := ally.relic_effects.get("cover_allies") as ArtifactData
		if bond != null and global_position.distance_squared_to(ally.global_position) <= bond.effect_threshold * bond.effect_threshold:
			return result * bond.effect_value
	return result


func _claim_relic_kill() -> void:
	if alive and combat_started and relic_effects.has("kill_splash_radius"):
		_relic_ash_ready = true
	var ring := relic_effects.get("first_kill_heal") as ArtifactData
	if ring != null and not _relic_kill_used and alive and combat_started:
		_relic_kill_used = true
		heal(ring.effect_value)

func _trigger_enrage() -> void:
	enraged = true
	var phase_notch := health_bar.get_node_or_null("PhaseThreshold") as Line2D
	if phase_notch != null:
		phase_notch.hide()
	damage *= enrage_damage_multiplier
	attack_interval = maxf(0.2, attack_interval * enrage_attack_interval_multiplier)
	move_speed *= enrage_move_speed_multiplier
	# Both live boss controllers present the phase persistently in the HUD;
	# avoid a duplicate floating label intersecting the HP bar.
	# Standalone sprite reviews still receive their original local cue.
	if not boss_enraged.has_connections():
		_show_status_text("ЯРОСТЬ!", Color(1.0, 0.42, 0.20, 1.0))
	_play_combat_audio("gart_phase" if visual_role == "gart" and has_enrage_phase else "boss")
	boss_enraged.emit(self)
	queue_redraw()

func _show_status_text(message: String, color: Color) -> void:
	_show_float_readout(message, color, 18, 26.0, 0.55)


# A detached motion anchor keeps the original event-local rise independent of
# the caption layout. The controller may offset only the label, never the actor.
# Preserve damage/healing/status colors and lifetimes; use measured text bounds.
func _show_float_readout(message: String, color: Color, font_size: int, rise: float, duration: float) -> void:
	if get_parent() == null:
		return
	var anchor := Node2D.new()
	anchor.name = "CombatFloat"
	var label := Label.new()
	label.name = "FloatLabel"
	label.text = message
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.z_as_relative = false
	label.z_index = 2101
	# Numeric feedback only: the existing allocator measures the actual Label.
	# Status words retain their original typography, geometry and timing.
	if message.begins_with("-") or message.begins_with("+"):
		label.add_theme_font_override("font", TYPOGRAPHY.face(true))
		font_size = 22 if font_size >= 17 else 18
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.025, 0.018, 0.015, 0.95))
	label.add_theme_constant_override("outline_size", 3)
	anchor.add_child(label)
	get_parent().add_child(anchor)
	label.size = label.get_combined_minimum_size() + Vector2(8.0, 4.0)
	label.position = Vector2(-label.size.x * 0.5, -label.size.y)
	label.add_to_group("combat_float_readouts")
	# Stay by the original subject, not a possibly displaced health bar
	# belonging to a dense cluster. Start above the authored health anchor.
	anchor.global_position = _effect_origin() + Vector2(0.0, health_bar_anchor.y - 5.0)

	var tween := ATTACK_VISUALS.effect_tween(anchor, get_parent())
	tween.set_parallel(true)
	tween.tween_property(anchor, "position", anchor.position + Vector2(0.0, -rise), duration)
	tween.tween_property(anchor, "modulate:a", 0.0, duration)
	tween.chain().tween_callback(anchor.queue_free)


func _play_hit_feedback(
	source_position: Vector2 = Vector2.ZERO,
	source_role: String = "",
	strong_hit: bool = false
) -> void:
	if is_instance_valid(ranger_fx):
		ranger_fx.withdraw()
	if is_instance_valid(mage_fx):
		mage_fx.withdraw()
	_clear_gart_prep()
	_clear_gart_contact()
	hit_flash_time = 0.15 if strong_hit else 0.12
	_play_frame_one_shot("hit")

	if hit_pulse_tween != null and hit_pulse_tween.is_valid():
		hit_pulse_tween.kill()

	var kick_direction := Vector2(-1.0 if int(get_instance_id()) % 2 == 0 else 1.0, -0.18)
	if source_position != Vector2.ZERO:
		kick_direction = source_position.direction_to(global_position)

	var hit_tint := Color(1.0, 0.62, 0.52, 1.0)
	if source_role == "mage" or source_role == "grave_bellkeeper":
		hit_tint = Color(0.86, 0.62, 1.0, 1.0)
	elif source_role in ["ranger", "bone_archer", "road_deserter_crossbow", "road_scout"]:
		hit_tint = Color(1.0, 0.84, 0.54, 1.0)

	var punch_scale := 1.16 if strong_hit else 1.10
	var kick_distance := 7.0 if strong_hit else 4.5
	var authored_hit := _uses_grounded_authored_motion()
	if authored_hit:
		# The HIT cel replaces the ATTACK cel immediately, so its root
		# must replace the old attack displacement on this same tick.
		# Only presentation tweens are interrupted, never combat timing.
		if attack_tween != null and attack_tween.is_valid():
			attack_tween.kill()
		_finish_attack_feedback()
		art_sprite.rotation = 0.0
	# D408: the new C3 HIT rows already contain full-body authored recoil.
	# Do not magnify the entire actor or recolour the approved clothes on
	# top of those poses. Retain only the small preexisting impact response.
	scale = Vector2.ONE if authored_hit else Vector2(punch_scale, punch_scale)
	# A screen-space diagonal is not a jump above the arena. Preserve
	# lateral recoil; the authored HIT cels already describe the body pose.
	hit_kick_offset = Vector2(kick_direction.normalized().x * kick_distance * 0.4, 0.0) if authored_hit \
		else kick_direction.normalized() * kick_distance + Vector2(0.0, -1.0)
	art_sprite.modulate = base_art_modulate if authored_hit else hit_tint
	if authored_hit:
		_update_idle_visual(0.0)
		_sync_rim_visual()

	hit_pulse_tween = ATTACK_VISUALS.effect_tween(self, get_parent())
	hit_pulse_tween.set_parallel(true)
	if not authored_hit:
		hit_pulse_tween.tween_property(self, "scale", Vector2.ONE, 0.16 if strong_hit else 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		hit_pulse_tween.tween_property(art_sprite, "modulate", base_art_modulate, 0.15)
	hit_pulse_tween.tween_property(self, "hit_kick_offset", Vector2.ZERO, 0.16 if strong_hit else 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _spawn_impact_sparks(source_role: String, source_position: Vector2, strong_hit: bool = false) -> void:
	if get_parent() == null:
		return

	var impact_position := position + combat_art_shift + Vector2(0.0, -18.0)
	var direction := Vector2.RIGHT
	if source_position != Vector2.ZERO:
		direction = source_position.direction_to(global_position)
	if direction.length_squared() < 0.01:
		direction = Vector2.RIGHT

	var spark_color := Color(1.0, 0.70, 0.34, 0.92)
	if source_role == "mage" or source_role == "grave_bellkeeper":
		spark_color = Color(0.74, 0.48, 1.0, 0.96)
	elif source_role in ["ranger", "bone_archer", "road_deserter_crossbow", "road_scout"]:
		spark_color = Color(1.0, 0.86, 0.52, 0.94)

	var spark_count := 5 if strong_hit else 3
	for index in range(spark_count):
		var spark := Line2D.new()
		spark.width = 2.2 if strong_hit else 1.7
		spark.default_color = spark_color
		var angle_step := 0.30 if strong_hit else 0.48
		var center_offset := float(spark_count - 1) * 0.5
		var angle := (float(index) - center_offset) * angle_step
		var ray := direction.rotated(angle) * (12.0 + float(index % 3) * (4.0 if strong_hit else 3.0))
		spark.points = PackedVector2Array([impact_position, impact_position + ray])
		spark.z_index = 2050
		get_parent().add_child(spark)

		var tween := ATTACK_VISUALS.effect_tween(spark, get_parent())
		tween.set_parallel(true)
		tween.tween_property(spark, "position", direction * (4.0 + float(index) * 2.0), 0.16)
		tween.tween_property(spark, "modulate:a", 0.0, 0.16)
		tween.chain().tween_callback(spark.queue_free)

func _show_damage_number(amount: float, strong_hit: bool = false) -> void:
	# D363: damage TO heroes is red, damage TO enemies bronze; green is
	# reserved for genuine healing. A positive fractional hit is not "-0".
	var number_color := (
		Color(1.0, 0.36, 0.31, 1.0) if strong_hit else Color(1.0, 0.61, 0.50, 1.0)
	) if team == 0 else (
		Color(1.0, 0.67, 0.34, 1.0) if strong_hit else Color(0.98, 0.82, 0.60, 1.0)
	)
	var message := "-<1" if amount < 0.5 else "-%d" % int(round(amount))
	_show_float_readout(message, number_color, 17 if strong_hit else 14,
		36.0 if strong_hit else 30.0, 0.48 if strong_hit else 0.42)

# D151 revision: only a newly authored pallbearer can be raised by Last Rite.
# The controller guarantees a single revival per encounter; this method only
# restores this individual Unit's state (including its interrupted death tween).
func revive_from_last_rite(hp_fraction: float) -> bool:
	if alive or team != 1 or visual_role != "pallbearer":
		return false
	if death_tween != null and death_tween.is_valid():
		death_tween.kill()
	if hit_pulse_tween != null and hit_pulse_tween.is_valid():
		hit_pulse_tween.kill()
	if attack_tween != null and attack_tween.is_valid():
		attack_tween.kill()
	attack_animating = false
	alive = true
	combat_started = true
	hp = maxf(1.0, max_hp * clampf(hp_fraction, 0.10, 1.0))
	health_bar.visible = true
	health_bar.value = hp
	name_label.visible = show_enemy_name
	modulate = Color.WHITE
	art_sprite.modulate = base_art_modulate
	art_sprite.rotation = 0.0
	art_sprite.scale = base_sprite_scale
	art_sprite.position = _art_rest_position()
	scale = Vector2.ONE
	frame_state = "idle"
	frame_time = 0.0
	frame_one_shot_time = 0.0
	walk_hold_timer = 0.0
	c3_walk_has_sample = false
	visual_moving = false
	hit_flash_time = 0.0
	hit_stop_time = 0.0
	hit_kick_offset = Vector2.ZERO
	target = null
	attack_cooldown = 0.45
	target_refresh_cooldown = 0.0
	if sprite_frames != null and sprite_frames.get_frame_count("idle") > 0:
		art_sprite.texture = sprite_frames.get_frame_texture("idle", 0)
	# Only a successfully revived pallbearer emits the established transient
	# status readout. Its lifetime is presentation-only, not a combat pause.
	_show_float_readout("ВОСКРЕШЁН", Color("e3ad87"), 16, 24.0, 0.85)
	queue_redraw()
	return true


func _die() -> void:
	_clear_gart_prep()
	_clear_gart_contact()
	alive = false
	_play_frame_one_shot("death")
	combat_started = false
	placement_enabled = false
	dragging = false
	target = null
	health_bar.value = 0.0
	health_bar.visible = false
	if is_instance_valid(_health_leader):
		_health_leader.hide()
	name_label.visible = false
	var cue := "enemy_death" if team == 1 else ("death_armor" if visual_role == "knight" else "death_cloth")
	if is_boss:
		cue = "boss_death"
	elif visual_role == "gart" and has_enrage_phase:
		cue = "gart_death"
	elif visual_role in CREATURE_AUDIO_ROLES or visual_role in HUMAN_ENEMY_ROLES:
		cue = "death_armor" if visual_role == "royal_deserter_shield" else "death_cloth"
	_play_combat_audio(cue)
	if team == 1 and visual_role not in HUMAN_ENEMY_ROLES:
		_spawn_death_fragments()

	if hit_pulse_tween != null and hit_pulse_tween.is_valid():
		hit_pulse_tween.kill()
	if attack_tween != null and attack_tween.is_valid():
		attack_tween.kill()
	attack_animating = false
	hit_kick_offset = Vector2.ZERO

	if sprite_frames != null:
		# D408: a lethal hit kills the hit tween before its restoration.
		# Reset the transient hit sprite coloration/size AND any interrupted
		# attack offset so the first hand-painted DEATH pose never jumps.
		if _uses_grounded_authored_motion():
			scale = Vector2.ONE
			art_sprite.position = _art_rest_position()
			art_sprite.rotation = 0.0
			art_sprite.scale = base_sprite_scale
			art_sprite.modulate = base_art_modulate
			hit_flash_time = 0.0
		# Frame-authored collapse replaces the static v4 shrink/tilt.
		death_tween = ATTACK_VISUALS.effect_tween(self, get_parent())
		# Finish all six painted death poses before reducing opacity.
		# Legacy fallbacks retain their original hold.
		var death_hold := float(sprite_frames.get_frame_count("death")) / sprite_frames.get_animation_speed("death") if _uses_grounded_authored_motion() else 0.30
		death_tween.tween_interval(death_hold)
		death_tween.tween_property(self, "modulate:a", 0.08 if team == 1 else 0.16, 0.30)
		queue_redraw()
		died.emit(self)
		return

	var death_tilt := -0.22 if int(get_instance_id()) % 2 == 0 else 0.22
	var death_duration := 0.26 if team == 1 else 0.42
	var death_scale := Vector2(0.58, 0.58) if team == 1 else Vector2(0.76, 0.76)
	death_tween = ATTACK_VISUALS.effect_tween(self, get_parent())
	death_tween.set_parallel(true)
	death_tween.tween_property(self, "scale", death_scale, death_duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	death_tween.tween_property(self, "modulate:a", 0.10 if team == 1 else 0.16, death_duration)
	death_tween.tween_property(art_sprite, "rotation", death_tilt, death_duration)
	death_tween.tween_property(art_sprite, "position", _art_rest_position() + Vector2(0.0, 12.0), death_duration)

	queue_redraw()
	died.emit(self)

func _spawn_death_fragments() -> void:
	if get_parent() == null:
		return

	var fragment_count := 8 if is_boss else 5
	for index in range(fragment_count):
		var fragment := Line2D.new()
		fragment.width = 2.6 if is_boss else 2.0
		fragment.default_color = Color(0.82, 0.72, 0.56, 0.90)
		fragment.points = PackedVector2Array([Vector2(-4.0, 0.0), Vector2(4.0, 0.0)])
		fragment.position = position + combat_art_shift + Vector2(0.0, -10.0)
		fragment.rotation = float(index) * 0.73
		fragment.z_index = 2040
		get_parent().add_child(fragment)

		var direction := Vector2.from_angle(-2.55 + float(index) * 0.72)
		var distance := 24.0 + float(index % 3) * 8.0
		var tween := ATTACK_VISUALS.effect_tween(fragment, get_parent())
		tween.set_parallel(true)
		tween.tween_property(fragment, "position", fragment.position + direction * distance + Vector2(0.0, 12.0), 0.34)
		tween.tween_property(fragment, "rotation", fragment.rotation + 1.6, 0.34)
		tween.tween_property(fragment, "modulate:a", 0.0, 0.34)
		tween.chain().tween_callback(fragment.queue_free)

func _play_combat_audio(event_name: String) -> void:
	if get_tree() == null:
		return
	if diagnostic_audio_requested.has_connections():
		diagnostic_audio_requested.emit(self, event_name)
	var profile := unit_data.audio_profile if unit_data != null else ""
	if profile.is_empty():
		get_tree().call_group("combat_audio", "play_event", event_name, visual_role)
	else:
		get_tree().call_group("combat_audio", "play_event", event_name, visual_role, profile)

func _draw() -> void:
	# A very soft localized value separation prevents detailed stonework from
	# swallowing the silhouette. No solid glow or UI-looking halo.
	if alive and art_sprite != null and art_sprite.texture != null:
		var silhouette_scale := 1.32 if is_boss else 1.0
		draw_set_transform(Vector2(0.0, -16.0), 0.0, Vector2(0.86, 1.10) * silhouette_scale)
		draw_circle(Vector2.ZERO, 72.0, Color(0.012, 0.016, 0.025, 0.025))
		draw_circle(Vector2.ZERO, 57.0, Color(0.012, 0.016, 0.025, 0.037))
		draw_circle(Vector2.ZERO, 43.0, Color(0.012, 0.016, 0.025, 0.040))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var team_color := Color(0.20, 0.58, 1.0, 0.95) if team == 0 else Color(0.95, 0.20, 0.16, 0.95)
	var target_color := Color(0.78, 0.90, 1.0, 0.7) if team == 0 else Color(1.0, 0.58, 0.44, 0.7)
	var ring_radius := maxf(22.0, body_radius * 1.05)

	# The 96px atlas sprite is centered above the unit origin. Its sole
	# should meet the floor at +36px; the previous +22px ring floated.
	draw_set_transform(Vector2(0.0, 36.0), 0.0, Vector2(1.0, 0.30))
	draw_circle(Vector2.ZERO, ring_radius + 10.0, Color(0.0, 0.0, 0.0, 0.21))
	draw_circle(Vector2.ZERO, ring_radius + 4.0, Color(0.0, 0.0, 0.0, 0.40))
	draw_circle(Vector2.ZERO, ring_radius * 0.66, Color(0.0, 0.0, 0.0, 0.24))
	# A corpse keeps its contact shadow until its authored fade, not
	# the live team/support/boss identity rings. Revival restores them.
	if alive:
		draw_arc(Vector2.ZERO, ring_radius, 0.0, TAU, 36, Color(team_color.r, team_color.g, team_color.b, 0.73), 2.0)
		if is_boss or has_enrage_phase:
			var pulse := 0.5 + 0.5 * sin(float(Time.get_ticks_msec()) / 120.0)
			var boss_color := Color(1.0, 0.20 + pulse * 0.08, 0.10, 0.98) if enraged else Color(0.95, 0.58 + pulse * 0.08, 0.16, 0.92)
			draw_circle(Vector2.ZERO, ring_radius + 11.0, Color(boss_color.r, boss_color.g, boss_color.b, 0.06 + pulse * 0.05))
			draw_arc(Vector2.ZERO, ring_radius + 6.0, 0.0, TAU, 40, boss_color, 3.0)
			draw_arc(Vector2.ZERO, ring_radius + 12.0, 0.0, TAU, 40, Color(boss_color.r, boss_color.g, boss_color.b, 0.34), 1.5)
		elif is_support_role():
			draw_arc(Vector2.ZERO, ring_radius + 5.0, 0.0, TAU, 36, Color(0.34, 0.90, 0.62, 0.82), 2.0)
		elif visual_role == "crypt_guard":
			draw_arc(Vector2.ZERO, ring_radius + 5.0, 0.0, TAU, 36, Color(0.92, 0.58, 0.20, 0.82), 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if placement_enabled and team == 0 and alive and dragging:
		# The placement marker follows the actively moved hero only.
		var placement_color := Color(0.93, 0.79, 0.56, 0.82)
		draw_set_transform(Vector2(0.0, 36.0), 0.0, Vector2(1.0, 0.35))
		draw_arc(Vector2.ZERO, 32.0, 0.0, TAU, 36, placement_color, 1.5)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if alive and target != null and is_instance_valid(target) and target.alive:
		var local_target := to_local(target.global_position)
		var direction := local_target.normalized()
		draw_line(direction * 22.0, direction * 29.0, target_color, 2.0)

func _draw_miniature(figure_color: Color, outline_color: Color) -> void:
	match visual_role:
		"knight":
			_draw_knight(figure_color, outline_color)
		"ranger":
			_draw_ranger(figure_color, outline_color)
		"mage":
			_draw_mage(figure_color, outline_color)
		"skeleton":
			_draw_skeleton(figure_color, outline_color, false)
		"bone_archer":
			_draw_skeleton(figure_color, outline_color, true)
		_:
			draw_circle(Vector2.ZERO, body_radius * 0.62, figure_color)
			draw_arc(Vector2.ZERO, body_radius * 0.62, 0.0, TAU, 24, outline_color, 2.0)

func _draw_knight(figure_color: Color, outline_color: Color) -> void:
	draw_circle(Vector2(0.0, -9.0), 7.0, figure_color)
	draw_rect(Rect2(-8.0, -3.0, 16.0, 19.0), figure_color)
	draw_arc(Vector2(0.0, -9.0), 7.0, 0.0, TAU, 18, outline_color, 2.0)

	var shield := PackedVector2Array([
		Vector2(-16.0, -3.0),
		Vector2(-7.0, -6.0),
		Vector2(-7.0, 10.0),
		Vector2(-12.0, 16.0),
		Vector2(-17.0, 9.0)
	])
	draw_colored_polygon(shield, Color(0.26, 0.42, 0.62, 1.0))
	draw_polyline(PackedVector2Array([shield[0], shield[1], shield[2], shield[3], shield[4], shield[0]]), outline_color, 1.5)

	draw_line(Vector2(10.0, -8.0), Vector2(17.0, 13.0), outline_color, 2.0)
	draw_line(Vector2(7.0, -2.0), Vector2(14.0, -4.0), outline_color, 2.0)

func _draw_ranger(figure_color: Color, outline_color: Color) -> void:
	var hood := PackedVector2Array([
		Vector2(0.0, -17.0),
		Vector2(-11.0, -3.0),
		Vector2(11.0, -3.0)
	])
	draw_colored_polygon(hood, figure_color)
	draw_polyline(PackedVector2Array([hood[0], hood[1], hood[2], hood[0]]), outline_color, 1.5)
	draw_circle(Vector2(0.0, -5.0), 5.0, Color(0.09, 0.10, 0.09, 1.0))
	draw_rect(Rect2(-6.0, 1.0, 12.0, 15.0), figure_color)

	draw_arc(Vector2(10.0, 2.0), 12.0, -PI * 0.45, PI * 0.45, 18, outline_color, 2.0)
	draw_line(Vector2(10.0, -9.0), Vector2(10.0, 13.0), outline_color, 1.2)
	draw_line(Vector2(5.0, 2.0), Vector2(19.0, 2.0), outline_color, 1.4)

func _draw_mage(figure_color: Color, outline_color: Color) -> void:
	var robe := PackedVector2Array([
		Vector2(0.0, -13.0),
		Vector2(-12.0, 15.0),
		Vector2(12.0, 15.0)
	])
	draw_colored_polygon(robe, figure_color)
	draw_polyline(PackedVector2Array([robe[0], robe[1], robe[2], robe[0]]), outline_color, 1.5)
	draw_circle(Vector2(0.0, -12.0), 6.0, Color(0.16, 0.08, 0.22, 1.0))

	draw_line(Vector2(13.0, -15.0), Vector2(13.0, 16.0), outline_color, 2.0)
	draw_circle(Vector2(13.0, -18.0), 4.0, Color(0.75, 0.42, 1.0, 1.0))
	draw_arc(Vector2(13.0, -18.0), 7.0, 0.0, TAU, 18, Color(0.55, 0.28, 0.9, 0.45), 2.0)

func _draw_skeleton(figure_color: Color, outline_color: Color, with_bow: bool) -> void:
	var bone := figure_color
	draw_circle(Vector2(0.0, -10.0), 7.0, bone)
	draw_circle(Vector2(-2.5, -11.0), 1.5, Color(0.08, 0.06, 0.05, 1.0))
	draw_circle(Vector2(2.5, -11.0), 1.5, Color(0.08, 0.06, 0.05, 1.0))
	draw_line(Vector2(0.0, -3.0), Vector2(0.0, 13.0), bone, 3.0)
	draw_line(Vector2(-8.0, 1.0), Vector2(8.0, 1.0), bone, 2.0)
	draw_line(Vector2(-7.0, 5.0), Vector2(7.0, 5.0), bone, 2.0)
	draw_line(Vector2(-6.0, 9.0), Vector2(6.0, 9.0), bone, 2.0)
	draw_line(Vector2(0.0, 13.0), Vector2(-7.0, 18.0), bone, 2.0)
	draw_line(Vector2(0.0, 13.0), Vector2(7.0, 18.0), bone, 2.0)
	draw_arc(Vector2(0.0, -10.0), 7.0, 0.0, TAU, 18, outline_color, 1.4)

	if with_bow:
		draw_arc(Vector2(11.0, 3.0), 12.0, -PI * 0.55, PI * 0.55, 18, outline_color, 2.0)
		draw_line(Vector2(11.0, -7.0), Vector2(11.0, 13.0), outline_color, 1.2)
		draw_line(Vector2(5.0, 3.0), Vector2(20.0, 3.0), outline_color, 1.4)
