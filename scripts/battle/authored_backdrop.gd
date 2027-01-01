extends TextureRect

const AMBUSH_ROOST := preload("res://scripts/battle/ambush_roost.gd")
const VIGIL := preload("res://scripts/battle/ossuary_vigil.gd")
const IRON_WORKS := preload("res://scripts/battle/iron_wall_works.gd")
const THEATRE_LOFT := preload("res://scripts/battle/theatre_loft.gd")
const LIVING_PROFILE := preload("res://scripts/battle/living_arena_profile.gd")
const LABORATORY_SHADER := preload("res://shaders/laboratory_v2.gdshader")
const GUARD_SEAL := preload("res://shaders/crypt_seal.gdshader")
const PATROL_WATCH := preload("res://shaders/patrol_watch.gdshader")
const GALLOWS_WIND := preload("res://shaders/gallows_wind.gdshader")
const LIVING_SHADER := preload("res://shaders/living_arena.gdshader")
const SQUARE_SHADER := preload("res://shaders/firing_square.gdshader")
const COURT_SHADER := preload("res://shaders/court_of_the_mute.gdshader")
var _court: CourtVerdictController
var _laboratory: LaboratoryHazardController
const LAB_IDLE := Vector2(0.0, -1.0)
var living_enabled := true
var living_motion_v5 := false
var living_paused := false
var living_finished := false
var living_elapsed := 0.0
var living_material: ShaderMaterial
var iron_works: IRON_WORKS
var ossuary_vigil: VIGIL
var ambush_roost: AMBUSH_ROOST
var theatre_loft: THEATRE_LOFT
var living_profile_id := ""
var living_phase_mix := 0.0
var _living_phase_target := 0.0
var _living_reacts_to_phase := false
var _living_reacts_to_wave := false
var _living_wave_age := 3.0
const REACTION_DURATION := 1.5
var _reaction_age := REACTION_DURATION
var _reaction_cue: StringName = &""

const ARENA_CRYPT := "crypt"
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
const ARENA_COURT_OF_THE_MUTE := "court_of_the_mute"

# Approved Art Correction 8.0/8.4/8.5 plates. Keep the original arena IDs for
# mechanics, stage and audio; these are encounter-local static paintings.
const PATROL_ENCOUNTER := "bone_patrol"
const PATROL_PLATE_PATH := "res://assets/pixel/battle/arenas/bone_patrol_v3.webp"
const CRYPT_GUARD_ENCOUNTER := "crypt_guard"
const CRYPT_GUARD_PLATE_PATH := "res://assets/pixel/battle/arenas/crypt_guard_v4.webp"
const LABORATORY_ENCOUNTER := "defiled_laboratory"
const LABORATORY_PLATE_PATH := "res://assets/pixel/battle/arenas/scale_v3/laboratory.webp"
const AMBUSH_ENCOUNTER := "graveyard_ambush"
const AMBUSH_PLATE_PATH := "res://assets/pixel/battle/arenas/graveyard_ambush_v2.webp"
const SHEPHERD_ENCOUNTER := "bone_shepherd"
const SHEPHERD_PLATE_PATH := "res://assets/pixel/battle/arenas/bone_shepherd_v1.webp"
const GRAVE_BELL_ENCOUNTER := "grave_bell"
const GRAVE_BELL_PLATE_PATH := "res://assets/pixel/battle/arenas/grave_bell_v21.webp"
const GRAVE_BELL_ORIGINAL := "res://assets/pixel/battle/arenas/qa_art_correction_84/grave_bell_b.webp"
const BELL_SWING := preload("res://scripts/battle/grave_bell_swing.gd")
const PASTURE_MOTION := preload("res://scripts/battle/pasture_motion.gd")
const PROCESSION_MOTION := preload("res://scripts/battle/funeral_procession_motion.gd")
const FUNERAL_PROCESSION_ENCOUNTER := "funeral_procession"
const FUNERAL_PROCESSION_PLATE_PATH := "res://assets/pixel/battle/arenas/qa_art_correction_85/funeral_procession_b.webp"
const COURT_QA_LEGACY_PATH := "res://assets/pixel/battle/arenas/court_of_the_mute_d265_rich_qa.webp.b64"
const BACKDROP_SIZE := Vector2i(1280, 720)
const CROSSFIRE_PLATE_PATH := "res://assets/pixel/battle/arenas/grave_crossfire_v1.webp"
const GALLOWS_VOLLEY_ENCOUNTER := "gallows_volley"
const GALLOWS_VOLLEY_PLATE_PATH := "res://assets/pixel/battle/arenas/gallows_volley_v1.webp"
const THEATRE_PLATE_PATH := "res://assets/pixel/battle/arenas/threadbare_theatre_stage_v1.webp"
const FIRING_SQUARE_PLATE_PATH := "res://assets/pixel/battle/arenas/firing_square_v1.webp"
const TOWER := preload("res://scripts/battle/last_bell_motion.gd")
const LAST_BELL_PLATE_PATH := "res://assets/pixel/battle/arenas/last_bell_v1.webp"
const IRON_WALL_PLATE_PATH := "res://assets/pixel/battle/arenas/iron_wall_v1.webp"
const GATE_ENCOUNTER := "ossuary_gate"
const GATE_PLATE_PATH := "res://assets/pixel/battle/arenas/ossuary_gate_v2.webp"
const WAGER_MOTION := preload("res://scripts/battle/wager_motion.gd")
const WAGER_ENCOUNTER := "death_wager"
const WAGER_PLATE_PATH := "res://assets/pixel/battle/arenas/death_wager_v1.webp"
const OSSUARY_PARAPET_ENCOUNTERS := [GATE_ENCOUNTER, WAGER_ENCOUNTER]
# Exact pixel-space upper silhouette of the near parapet in the shared painting.
const OSSUARY_PARAPET := [
	Vector2(0, 462), Vector2(21, 455), Vector2(21, 444), Vector2(34, 430), Vector2(51, 446), Vector2(56, 466), Vector2(73, 477), Vector2(121, 487),
	Vector2(126, 483), Vector2(151, 470), Vector2(177, 485), Vector2(186, 504), Vector2(225, 518), Vector2(249, 513), Vector2(279, 521), Vector2(310, 543), Vector2(354, 552), Vector2(406, 555),
	Vector2(407, 530), Vector2(431, 505), Vector2(457, 527), Vector2(467, 548), Vector2(478, 570), Vector2(527, 577), Vector2(845, 578),
	Vector2(850, 545), Vector2(873, 504), Vector2(884, 513), Vector2(909, 529), Vector2(916, 550), Vector2(928, 560), Vector2(1008, 553), Vector2(1089, 532),
	Vector2(1105, 510), Vector2(1110, 493), Vector2(1126, 480), Vector2(1149, 491), Vector2(1159, 514), Vector2(1196, 514), Vector2(1234, 496), Vector2(1236, 449), Vector2(1259, 423), Vector2(1280, 439),
	Vector2(1280, 620), Vector2(0, 620),
]
const OSSUARY_PARAPET_Z := 1100
const WARDEN_THRONE_ORIGIN := Vector2i(487, 0)
const WARDEN_EMPTY_THRONE_PATCH := preload("res://assets/pixel/battle/arenas/arena_redraw_v2/warden_empty_throne_patch.png")

const ARENA_PATHS := {
	ARENA_GOLDEN_HARVEST: "res://assets/pixel/battle/arenas/act2_golden_harvest/two_uniforms.webp",
	ARENA_CRYPT: "res://assets/pixel/battle/arenas/arena_redraw_v2/crypt.webp",
	ARENA_GRAVEYARD: "res://assets/pixel/battle/arenas/arena_redraw_v2/graveyard.webp",
	ARENA_GALLOWS: "res://assets/pixel/battle/arenas/arena_redraw_v2/gallows.webp",
	ARENA_OSSUARY: "res://assets/pixel/battle/arenas/arena_redraw_v2/ossuary.webp",
	ARENA_WARDEN: "res://assets/pixel/battle/arenas/arena_redraw_v2/warden.webp",
	ARENA_BONE_CRUSH: "res://assets/pixel/battle/arenas/arena_redraw_v2/bone_crush.webp",
	ARENA_BONE_SWARM: "res://assets/pixel/battle/arenas/arena_redraw_v2/bone_swarm.webp",
	ARENA_GRAVE_CROSSFIRE: "res://assets/pixel/battle/arenas/arena_redraw_v2/grave_crossfire.webp",
	ARENA_IRON_WALL: "res://assets/pixel/battle/arenas/arena_redraw_v2/iron_wall.webp",
	ARENA_LAST_BELL: "res://assets/pixel/battle/arenas/arena_redraw_v2/last_bell.webp",
	ARENA_FIRING_SQUARE: "res://assets/pixel/battle/arenas/approved_d283/firing_square.webp",
	ARENA_BONE_RITUAL: "res://assets/pixel/battle/arenas/approved_d283/bone_ritual.webp",
	ARENA_THREADBARE_THEATRE: "res://assets/pixel/battle/arenas/threadbare_theatre_approved_v1.webp.b64",
	ARENA_BLACK_CROSSING: "res://assets/pixel/battle/arenas/black_crossing_storm_pier_approved_v1.webp.b64",
	ARENA_BLACK_LANTERN_ROAD: "res://assets/pixel/battle/arenas/black_lantern_road_arena_selected_v1.webp.b64",
	# D271: the painted tribunal used by the released Court encounter.
	# Source input verified pixel-identical and encoded to real WebP SHA256
	# 1eb45164d9c7418fb9c459d18c0640935452266aeecbb04d1e9d7bd527af8784.
	# D270 rejected SVG and D265 prior QA WebP remain versioned for rollback.
	ARENA_COURT_OF_THE_MUTE: "res://assets/pixel/battle/arenas/court_of_the_mute_d271_painted_qa.webp.b64",
}

var arena_id := ARENA_CRYPT
var runtime_textures: Dictionary = {}
var wager_gallery: WAGER_MOTION
var _ossuary_parapet: Polygon2D
var last_tower: TOWER
var grave_bell: BELL_SWING
var pasture: PASTURE_MOTION
var procession: PROCESSION_MOTION
var _procession_rite: LastRiteController
var court_qa_show_legacy := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(_sync_ossuary_parapet_size)
	resized.connect(_size_grave_bell)
	set_arena_id(arena_id)

func set_arena_id(value: String, encounter_id: String = "") -> void:
	match value:
		ARENA_GRAVEYARD, ARENA_GALLOWS, ARENA_OSSUARY, ARENA_WARDEN, ARENA_BONE_CRUSH, ARENA_BONE_SWARM, ARENA_GRAVE_CROSSFIRE, ARENA_IRON_WALL, ARENA_LAST_BELL, ARENA_FIRING_SQUARE, ARENA_BONE_RITUAL, ARENA_THREADBARE_THEATRE, ARENA_BLACK_CROSSING, ARENA_BLACK_LANTERN_ROAD, ARENA_COURT_OF_THE_MUTE, ARENA_GOLDEN_HARVEST:
			arena_id = value
		_:
			arena_id = ARENA_CRYPT

	material = null
	var encounter_plate_path := ""
	if arena_id == ARENA_CRYPT and encounter_id == LABORATORY_ENCOUNTER:
		encounter_plate_path = LABORATORY_PLATE_PATH
	elif arena_id == ARENA_CRYPT and encounter_id == CRYPT_GUARD_ENCOUNTER:
		encounter_plate_path = CRYPT_GUARD_PLATE_PATH
	elif arena_id == ARENA_CRYPT and encounter_id == PATROL_ENCOUNTER:
		encounter_plate_path = PATROL_PLATE_PATH
	elif arena_id == ARENA_GRAVEYARD and encounter_id == AMBUSH_ENCOUNTER:
		encounter_plate_path = AMBUSH_PLATE_PATH
	elif arena_id == ARENA_GRAVEYARD and encounter_id == SHEPHERD_ENCOUNTER:
		encounter_plate_path = SHEPHERD_PLATE_PATH
	elif arena_id == ARENA_GRAVEYARD and encounter_id == GRAVE_BELL_ENCOUNTER:
		encounter_plate_path = GRAVE_BELL_PLATE_PATH
	elif arena_id == ARENA_GRAVEYARD and encounter_id == FUNERAL_PROCESSION_ENCOUNTER:
		encounter_plate_path = FUNERAL_PROCESSION_PLATE_PATH
	elif arena_id == ARENA_GRAVE_CROSSFIRE and encounter_id == ARENA_GRAVE_CROSSFIRE:
		encounter_plate_path = CROSSFIRE_PLATE_PATH
	elif arena_id == ARENA_GALLOWS and encounter_id == GALLOWS_VOLLEY_ENCOUNTER:
		encounter_plate_path = GALLOWS_VOLLEY_PLATE_PATH
	elif arena_id == ARENA_THREADBARE_THEATRE and encounter_id == ARENA_THREADBARE_THEATRE:
		encounter_plate_path = THEATRE_PLATE_PATH
	elif arena_id == ARENA_FIRING_SQUARE and encounter_id == ARENA_FIRING_SQUARE:
		encounter_plate_path = FIRING_SQUARE_PLATE_PATH
	elif arena_id == ARENA_LAST_BELL and encounter_id == ARENA_LAST_BELL:
		encounter_plate_path = LAST_BELL_PLATE_PATH
	elif arena_id == ARENA_IRON_WALL and encounter_id == ARENA_IRON_WALL:
		encounter_plate_path = IRON_WALL_PLATE_PATH
	elif arena_id == ARENA_OSSUARY and encounter_id == GATE_ENCOUNTER:
		encounter_plate_path = GATE_PLATE_PATH
	elif arena_id == ARENA_OSSUARY and encounter_id == WAGER_ENCOUNTER:
		encounter_plate_path = WAGER_PLATE_PATH
	var has_encounter_plate := false
	if not encounter_plate_path.is_empty():
		texture = _get_runtime_texture(arena_id, encounter_plate_path)
		has_encounter_plate = texture != null
	if not has_encounter_plate:
		texture = _get_runtime_texture(arena_id)
	if ambush_roost != null:
		ambush_roost.free()
		ambush_roost = null
	if has_encounter_plate and encounter_plate_path == AMBUSH_PLATE_PATH:
		ambush_roost = AMBUSH_ROOST.new()
		ambush_roost.name = "AmbushRoost"
		add_child(ambush_roost)
		ambush_roost.mount(self)
	if ossuary_vigil != null:
		ossuary_vigil.free()
		ossuary_vigil = null
	if has_encounter_plate and encounter_plate_path == GATE_PLATE_PATH:
		ossuary_vigil = VIGIL.new()
		ossuary_vigil.name = "OssuaryVigil"
		add_child(ossuary_vigil)
		ossuary_vigil.mount(self)
	if iron_works != null:
		iron_works.free()
		iron_works = null
	if has_encounter_plate and encounter_plate_path == IRON_WALL_PLATE_PATH:
		iron_works = IRON_WORKS.new()
		iron_works.name = "IronWallWorks"
		add_child(iron_works)
		iron_works.mount(self)
	if theatre_loft != null:
		theatre_loft.free()
		theatre_loft = null
	if has_encounter_plate and encounter_plate_path == THEATRE_PLATE_PATH:
		theatre_loft = THEATRE_LOFT.new()
		theatre_loft.name = "TheatreLoft"
		add_child(theatre_loft)
		theatre_loft.mount(self)
	_mount_gallery(has_encounter_plate and encounter_plate_path == WAGER_PLATE_PATH)
	# These floor replacements retain the original lighting anchors.
	var use_original_mask := not has_encounter_plate or encounter_plate_path in [
		AMBUSH_PLATE_PATH, GATE_PLATE_PATH, IRON_WALL_PLATE_PATH,
		LAST_BELL_PLATE_PATH, FIRING_SQUARE_PLATE_PATH, THEATRE_PLATE_PATH, CROSSFIRE_PLATE_PATH,
		GALLOWS_VOLLEY_PLATE_PATH,
	]
	living_profile_id = LIVING_PROFILE.for_encounter(arena_id, encounter_id) if use_original_mask else ""
	_configure_living_arena()
	# Gate V2 retains the original foreground silhouette. Wager only needs it on fallback.
	_configure_ossuary_parapet(encounter_id if use_original_mask else "")


func _mount_gallery(active: bool) -> void:
	if wager_gallery != null:
		wager_gallery.free()
		wager_gallery = null
	if active:
		wager_gallery = WAGER_MOTION.new()
		wager_gallery.name = "WagerGallery"
		add_child(wager_gallery)
		wager_gallery.mount(self)


func _configure_ossuary_parapet(encounter_id: String) -> void:
	if arena_id != ARENA_OSSUARY or encounter_id not in OSSUARY_PARAPET_ENCOUNTERS or texture == null:
		if is_instance_valid(_ossuary_parapet):
			_ossuary_parapet.hide()
		return
	if not is_instance_valid(_ossuary_parapet):
		_ossuary_parapet = Polygon2D.new()
		_ossuary_parapet.name = "OssuaryForegroundParapet"
		_ossuary_parapet.polygon = PackedVector2Array(OSSUARY_PARAPET)
		_ossuary_parapet.uv = _ossuary_parapet.polygon
		_ossuary_parapet.z_as_relative = false
		_ossuary_parapet.z_index = OSSUARY_PARAPET_Z
		_ossuary_parapet.use_parent_material = true
		add_child(_ossuary_parapet)
	# This is the same authored image and the same shader sampling, drawn
	# above feet at the near edge; the UI and unit labels stay above it.
	_ossuary_parapet.texture = texture
	_sync_ossuary_parapet_size()
	_ossuary_parapet.show()


func _sync_ossuary_parapet_size() -> void:
	if is_instance_valid(_ossuary_parapet):
		_ossuary_parapet.scale = size / Vector2(BACKDROP_SIZE)


func reveal_empty_warden_throne() -> void:
	if arena_id != ARENA_WARDEN:
		return
	const CACHE_KEY := "warden_empty_throne"
	if not runtime_textures.has(CACHE_KEY):
		var plate := _get_runtime_texture(ARENA_WARDEN).get_image()
		plate.convert(Image.FORMAT_RGBA8)
		var patch := WARDEN_EMPTY_THRONE_PATCH.get_image()
		patch.convert(Image.FORMAT_RGBA8)
		plate.blit_rect(patch, Rect2i(Vector2i.ZERO, patch.get_size()), WARDEN_THRONE_ORIGIN)
		runtime_textures[CACHE_KEY] = ImageTexture.create_from_image(plate)
	texture = runtime_textures[CACHE_KEY]
	if living_material != null:
		living_material.set_shader_parameter("source_plate", texture)

func _size_grave_bell() -> void:
	if grave_bell != null:
		grave_bell.scale = size / Vector2(BACKDROP_SIZE)
		grave_bell.position = BELL_SWING.HINGE * grave_bell.scale


func _mount_last_tower() -> void:
	if last_tower != null:
		last_tower.free()
		last_tower = null
	if arena_id != ARENA_LAST_BELL or texture == null or texture != runtime_textures.get(LAST_BELL_PLATE_PATH):
		return
	last_tower = TOWER.new()
	last_tower.name = "LastBellTower"
	add_child(last_tower)
	last_tower.mount(self)


func on_ossuary_heal(_source: BattleUnit, _recipient: BattleUnit, amount: float) -> void:
	if ossuary_vigil != null and amount > 0.0 and living_enabled and not living_paused and not living_finished:
		ossuary_vigil.answer()


func on_last_bell_heal(_source: BattleUnit, _recipient: BattleUnit, amount: float) -> void:
	if last_tower != null and amount > 0.0:
		last_tower.strike()


func _mount_grave_bell() -> void:
	# The historical comparison can switch paintings within the same battle.
	if grave_bell != null:
		grave_bell.free()
		grave_bell = null
	if arena_id != ARENA_GRAVEYARD or texture == null or texture != runtime_textures.get(GRAVE_BELL_PLATE_PATH):
		return
	var original := _get_runtime_texture(ARENA_GRAVEYARD, GRAVE_BELL_ORIGINAL)
	if original == null:
		return
	grave_bell = BELL_SWING.new()
	grave_bell.name = "GraveBell"
	add_child(grave_bell)
	grave_bell.mount(original)
	_size_grave_bell()


func on_grave_bell_heal(_source: BattleUnit, _recipient: BattleUnit, amount: float) -> void:
	if grave_bell != null and not living_finished and not living_paused and amount > 0.0:
		grave_bell.strike()


func bind_laboratory(controller: LaboratoryHazardController) -> void:
	# Sample the new hazard state on the frame it is drawn, including after F6 art swaps.
	_laboratory = controller
	process_priority = controller.process_priority + 1


func _sync_laboratory() -> void:
	# No visual cooldown. Only a real cast zone opens the pressure valve.
	var reaction := LAB_IDLE
	if is_instance_valid(_laboratory) and _laboratory.running:
		if _laboratory.phase == LaboratoryHazardController.WARNING and is_instance_valid(_laboratory.alchemist) and _laboratory.alchemist.alive:
			reaction.x = clampf(1.0 - _laboratory.remaining / LaboratoryHazardController.WARNING_SECONDS, 0.0, 1.0)
		for zone in _laboratory.zones:
			if not zone.spill:
				reaction.y = LaboratoryHazardController.ACTIVE_SECONDS - float(zone.remaining)
				break
	living_material.set_shader_parameter("reaction", reaction)


func bind_court(controller: CourtVerdictController) -> void:
	_court = controller


# Read the same mark and clock as the combat seal. No second verdict timer.
func _sync_court() -> void:
	var scales := Vector3.ZERO
	if is_instance_valid(_court) and _court.running and is_instance_valid(_court.marked_hero) and _court.marked_hero.alive:
		if _court.phase == "warning":
			scales.x = clampf(_court.elapsed_in_phase / CourtVerdictController.WARNING_SECONDS, 0.0, 1.0)
		elif _court.phase == "active":
			scales = Vector3(1.0, _court.elapsed_in_phase, 1.0 - smoothstep(0.0, 0.42, _court.remaining))
	living_material.set_shader_parameter("scales", scales)


func bind_shepherd(controller: BoneShepherdWhistleController) -> void:
	if pasture != null:
		pasture.bind_whistle(controller)


func _mount_pasture() -> void:
	if pasture != null:
		pasture.free()
		pasture = null
	if arena_id != ARENA_GRAVEYARD or texture == null or texture != runtime_textures.get(SHEPHERD_PLATE_PATH):
		return
	pasture = PASTURE_MOTION.new()
	pasture.name = "PastureMotion"
	add_child(pasture)
	pasture.mount(self)


func bind_procession(rite: LastRiteController) -> void:
	_procession_rite = rite
	if procession != null:
		procession.bind_rite(rite)


func _mount_procession() -> void:
	if procession != null:
		procession.free()
		procession = null
	if arena_id != ARENA_GRAVEYARD or texture == null or texture != runtime_textures.get(FUNERAL_PROCESSION_PLATE_PATH):
		return
	procession = PROCESSION_MOTION.new()
	procession.name = "FuneralProcession"
	add_child(procession)
	procession.mount(self, _procession_rite)


func _configure_living_arena() -> void:
	_court = null
	_mount_grave_bell()
	_mount_last_tower()
	_mount_pasture()
	_mount_procession()
	living_motion_v5 = false
	_reaction_age = REACTION_DURATION
	_reaction_cue = &""
	living_elapsed = 0.0
	living_finished = false
	living_paused = false
	living_material = null
	living_phase_mix = 0.0
	_living_phase_target = 0.0
	_living_reacts_to_phase = false
	_living_reacts_to_wave = false
	_living_wave_age = 3.0
	# The painted gallery has its own anchors, unrelated to the crypt mask.
	if arena_id == ARENA_CRYPT and texture != null and texture == runtime_textures.get(PATROL_PLATE_PATH):
		living_material = ShaderMaterial.new()
		living_material.shader = PATROL_WATCH
		living_material.set_shader_parameter("source_plate", texture)
		living_material.set_shader_parameter("signal_start", -1.0)
	elif arena_id == ARENA_CRYPT and texture != null and texture == runtime_textures.get(CRYPT_GUARD_PLATE_PATH):
		living_material = ShaderMaterial.new()
		living_material.shader = GUARD_SEAL
		living_material.set_shader_parameter("source_plate", texture)
		living_material.set_shader_parameter("strike_at", -10.0)
	elif arena_id == ARENA_CRYPT and texture != null and texture == runtime_textures.get(LABORATORY_PLATE_PATH):
		living_material = ShaderMaterial.new()
		living_material.shader = LABORATORY_SHADER
		living_material.set_shader_parameter("source_plate", texture)
		living_material.set_shader_parameter("reaction", LAB_IDLE)
	elif not living_profile_id.is_empty():
		var profile: Dictionary = LIVING_PROFILE.PROFILES[living_profile_id]
		living_material = ShaderMaterial.new()
		living_material.shader = LIVING_SHADER
		if living_profile_id == ARENA_FIRING_SQUARE and texture != null and texture == runtime_textures.get(FIRING_SQUARE_PLATE_PATH):
			living_material.shader = SQUARE_SHADER
		elif living_profile_id == ARENA_GALLOWS and texture != null and texture == runtime_textures.get(GALLOWS_VOLLEY_PLATE_PATH):
			living_material.shader = GALLOWS_WIND
			living_material.set_shader_parameter("volley_at", -10.0)
		elif living_profile_id == ARENA_COURT_OF_THE_MUTE and not court_qa_show_legacy and texture != null:
			living_material.shader = COURT_SHADER
		living_material.set_shader_parameter("reaction_strength", 0.0)
		living_material.set_shader_parameter("source_plate", texture)
		living_material.set_shader_parameter("region_mask", LIVING_PROFILE.mask_for(living_profile_id))
		living_material.set_shader_parameter("arena_mode", profile.mode)
		if LIVING_PROFILE.VISIBLE_MOTION.has(living_profile_id):
			var motion: Array = LIVING_PROFILE.VISIBLE_MOTION[living_profile_id]
			living_material.set_shader_parameter("visible_area", motion[0])
			living_material.set_shader_parameter("visible_motion", motion[1])
		var reaction: Dictionary = LIVING_PROFILE.BATTLE_REACTIONS.get(living_profile_id, {})
		if not reaction.is_empty():
			_reaction_cue = reaction.cue
			living_material.set_shader_parameter("reaction_area", reaction.area)
			living_material.set_shader_parameter("reaction_gain", reaction.gain)
		if profile.has("haze"):
			living_material.set_shader_parameter("haze_style", profile.haze)
			living_material.set_shader_parameter("mote_area", profile.motes)
			living_material.set_shader_parameter("mote_strength", profile.dust_strength)
		_living_reacts_to_phase = profile.get("phase_response", false)
		_living_reacts_to_wave = profile.get("wave_response", false)
		if profile.has("cycle_seconds"):
			living_material.set_shader_parameter("cycle_seconds", profile.cycle_seconds)
			living_material.set_shader_parameter("local_motion", profile.motion)
	set_living_enabled(living_enabled)

# QA-only reversible comparison; no campaign or persistence setting.
# Exact Burning Hay plate only; use existing pause/result/clock lifecycle.
func configure_burning_hay_living(enabled: bool) -> void:
	if texture == null or texture.resource_path != "res://assets/pixel/battle/arenas/act2_southern_road/burning_hay.webp":
		return
	living_profile_id = ""
	_configure_living_arena()
	if enabled:
		living_material = ShaderMaterial.new()
		living_material.shader = preload("res://shaders/burning_hay_living.gdshader")
		living_material.set_shader_parameter("visible_motion_v2", true)
	set_living_enabled(living_enabled)

# Source-registered water only. No motion on the wheel, bridge or floor.
func configure_mill_water_living(enabled: bool) -> void:
	if texture == null or texture.resource_path != "res://assets/pixel/battle/arenas/act2_southern_road/mill_channel_scale_v2.webp":
		return
	living_profile_id = ""
	_configure_living_arena()
	if enabled:
		living_material = ShaderMaterial.new()
		living_material.shader = preload("res://shaders/mill_water_living.gdshader")
		living_material.set_shader_parameter("visible_motion_v2", true)
	set_living_enabled(living_enabled)

# Exact Water Gate plate only; use the established living arena clock.
# Source-registered production current; exact A/B-tested shader.
func configure_water_gate_living(enabled: bool) -> void:
	if texture == null or texture.resource_path != "res://assets/pixel/battle/arenas/act2_southern_road/water_gate_scale_v2.webp":
		return
	living_profile_id = ""
	_configure_living_arena()
	if enabled:
		living_material = ShaderMaterial.new()
		living_material.shader = preload("res://shaders/water_gate_living.gdshader")
		living_material.set_shader_parameter("visible_motion_v2", true)
	set_living_enabled(living_enabled)

# Exact rain-painted Watchtower plate; native A/B-verified local motion.
func configure_watchtower_rain_living(enabled: bool) -> void:
	if texture == null or texture.resource_path != "res://assets/pixel/battle/arenas/act2_southern_road/watchtower_whistle.webp":
		return
	living_profile_id = ""
	_configure_living_arena()
	if enabled:
		living_material = ShaderMaterial.new()
		living_material.shader = preload("res://shaders/watchtower_rain_living.gdshader")
		living_material.set_shader_parameter("visible_motion_v2", true)
	set_living_enabled(living_enabled)

# Exact Night Collectors plate; native A/B-verified local lighting.
func configure_night_collectors_living(enabled: bool) -> void:
	if texture == null or texture.resource_path != "res://assets/pixel/battle/arenas/act2_southern_road/night_collectors.webp":
		return
	living_profile_id = ""
	_configure_living_arena()
	if enabled:
		living_material = ShaderMaterial.new()
		living_material.shader = preload("res://shaders/night_collectors_living.gdshader")
		living_material.set_shader_parameter("visible_motion_v2", true)
	set_living_enabled(living_enabled)

# Exact Captains Yard cloth; scoped living arena.
func configure_captains_yard_living(enabled: bool) -> void:
	if texture == null or texture.resource_path != "res://assets/pixel/battle/arenas/act2_southern_road/two_captains_yard.webp":
		return
	living_profile_id = ""
	_configure_living_arena()
	if enabled:
		living_material = ShaderMaterial.new()
		living_material.shader = preload("res://shaders/captains_yard_living.gdshader")
		living_material.set_shader_parameter("visible_motion_v2", true)
	set_living_enabled(living_enabled)

func set_living_motion_v5(enabled: bool) -> void:
	living_motion_v5 = enabled and living_profile_id in LIVING_PROFILE.V5_PREVIEW and living_material != null
	if living_material != null:
		living_material.set_shader_parameter("motion_v5", living_motion_v5)

func set_living_phase_two(active: bool) -> void:
	if _living_reacts_to_phase and not living_finished:
		_living_phase_target = 1.0 if active else 0.0

func on_guard_impact(_guard: BattleUnit, _victim: BattleUnit) -> void:
	if living_paused or living_finished or not living_enabled:
		return
	if living_material != null and living_material.shader == GUARD_SEAL:
		living_material.set_shader_parameter("strike_at", living_elapsed)


func on_ambush_shot(_archer: BattleUnit, _target: BattleUnit) -> void:
	if ambush_roost != null and not living_finished and not living_paused:
		ambush_roost.first_arrow()


func on_gallows_shot(_archer: BattleUnit, _target: BattleUnit) -> void:
	if not living_enabled or living_paused or living_finished or living_material == null or living_material.shader != GALLOWS_WIND:
		return
	# Two closely spaced releases make a single gust. Never restart the
	# pendulums while the previous impulse is still settling.
	var last: float = living_material.get_shader_parameter("volley_at")
	if living_elapsed - last >= 1.2:
		living_material.set_shader_parameter("volley_at", living_elapsed)


func on_square_release(archer: BattleUnit, _target: BattleUnit) -> void:
	if not living_enabled or living_finished or living_paused or living_material == null or living_material.shader != SQUARE_SHADER:
		return
	var side := &"left_shot" if archer.position.x < BACKDROP_SIZE.x * 0.5 else &"right_shot"
	living_material.set_shader_parameter(side, living_elapsed)


func start_living_wave_two() -> void:
	if iron_works != null and not living_finished and not living_paused:
		iron_works.release_gate()
	if not living_finished and living_material != null and living_material.shader == SQUARE_SHADER:
		living_material.set_shader_parameter("crossfire_start", living_elapsed)
	if _living_reacts_to_wave and not living_finished:
		_living_wave_age = 0.0

func set_living_enabled(enabled: bool) -> void:
	living_enabled = enabled
	if living_material != null and living_material.shader == LABORATORY_SHADER and not living_paused:
		if enabled and not living_finished:
			_sync_laboratory()
		else:
			living_material.set_shader_parameter("reaction", LAB_IDLE)
	if not enabled and living_material != null and living_material.shader == GALLOWS_WIND:
		living_material.set_shader_parameter("volley_at", -10.0)
	if not enabled and living_material != null and living_material.shader == GUARD_SEAL:
		living_material.set_shader_parameter("strike_at", -10.0)
	if iron_works != null:
		iron_works.enable_motion(enabled)
	if ossuary_vigil != null:
		ossuary_vigil.enable_motion(enabled)
	if ambush_roost != null:
		ambush_roost.enable_motion(enabled)
	if last_tower != null:
		last_tower.sync_motion(enabled, living_finished or living_paused)
	if pasture != null:
		pasture.sync_motion(enabled, living_finished or living_paused)
	if procession != null:
		procession.sync_motion(enabled, living_finished or living_paused)
	if grave_bell != null:
		grave_bell.sync_motion(enabled, living_finished or living_paused)
	if wager_gallery != null:
		wager_gallery.sync_motion(enabled, living_finished or living_paused)
	if theatre_loft != null:
		theatre_loft.visible = enabled
		if is_instance_valid(theatre_loft.controller):
			theatre_loft.controller.queue_redraw()
	var use_living := enabled and not (arena_id == ARENA_COURT_OF_THE_MUTE and court_qa_show_legacy)
	material = living_material if use_living else null
	set_process(material != null and not living_finished and not living_paused)

func set_living_paused(paused: bool) -> void:
	living_paused = paused
	set_living_enabled(living_enabled)

func cue_living_reaction(cue: StringName) -> void:
	if living_material != null and living_material.shader == PATROL_WATCH:
		if cue == &"start" and living_enabled and not living_paused and not living_finished:
			if living_material.get_shader_parameter("signal_start") < 0.0:
				living_material.set_shader_parameter("signal_start", living_elapsed)
		return
	if wager_gallery != null and cue == &"start" and not living_finished and not living_paused:
		wager_gallery.place_bet()
	if living_finished or living_material == null or cue != _reaction_cue:
		return
	_reaction_age = 0.0
	# The result freezes immediately. Use an already-dimmed final frame.
	living_material.set_shader_parameter("reaction_strength", 1.0 if cue == &"victory" else 0.0)


func finish_living_arena(won: bool = false) -> void:
	if won:
		cue_living_reaction(&"victory")
	if living_material != null and (not won or _reaction_cue != &"victory"):
		living_material.set_shader_parameter("reaction_strength", 0.0)
	living_finished = true
	if last_tower != null:
		last_tower.sync_motion(living_enabled, true)
	if living_material != null and living_material.shader == COURT_SHADER:
		living_material.set_shader_parameter("scales", Vector3.ZERO)
	if living_material != null and living_material.shader == LABORATORY_SHADER:
		living_material.set_shader_parameter("reaction", LAB_IDLE)
	if pasture != null:
		pasture.sync_motion(living_enabled, true)
	if procession != null:
		procession.sync_motion(living_enabled, true)
	if grave_bell != null:
		grave_bell.sync_motion(living_enabled, true)
	if wager_gallery != null:
		wager_gallery.sync_motion(living_enabled, true)
	set_process(false)

func advance_living(delta: float) -> void:
	if not living_enabled or living_paused or living_finished or material == null: return
	if is_inside_tree() and get_tree().paused: return
	if iron_works != null:
		iron_works.advance(maxf(0.0,delta))
	if ossuary_vigil != null:
		ossuary_vigil.advance(maxf(0.0, delta))
	if ambush_roost != null:
		ambush_roost.advance(maxf(0.0, delta))
	if theatre_loft != null:
		theatre_loft.advance(maxf(0.0, delta))
	living_elapsed += maxf(0.0, delta)
	living_material.set_shader_parameter("elapsed", living_elapsed)
	if living_material.shader == COURT_SHADER:
		_sync_court()
	elif living_material.shader == LABORATORY_SHADER:
		_sync_laboratory()
	if _reaction_age < REACTION_DURATION:
		_reaction_age = minf(_reaction_age + delta, REACTION_DURATION)
		var envelope := smoothstep(0.0, 0.23, _reaction_age) * (1.0 - smoothstep(0.23, REACTION_DURATION, _reaction_age))
		living_material.set_shader_parameter("reaction_strength", envelope)
	if living_phase_mix != _living_phase_target:
		living_phase_mix = move_toward(living_phase_mix, _living_phase_target, maxf(delta, 0.0) / 1.2)
		living_material.set_shader_parameter("phase_strength", smoothstep(0.0, 1.0, living_phase_mix))
	if _living_wave_age < 3.0:
		_living_wave_age = minf(3.0, _living_wave_age + maxf(0.0, delta))
		var strength := smoothstep(0.0, 0.5, _living_wave_age) * (1.0 - smoothstep(0.5, 3.0, _living_wave_age))
		living_material.set_shader_parameter("wave_strength", strength)

func _process(delta: float) -> void:
	advance_living(delta)

# D271 QA-only visual comparison: switch between D265 rollback and the
# actual D271 painted tribunal in the exact same real Battle.
func set_court_qa_legacy_art(enabled: bool) -> void:
	if arena_id != ARENA_COURT_OF_THE_MUTE:
		return
	court_qa_show_legacy = enabled
	texture = _get_runtime_texture(ARENA_COURT_OF_THE_MUTE)
	set_living_enabled(living_enabled)


func _get_runtime_texture(value: String, path_override: String = "") -> Texture2D:
	var path := path_override if not path_override.is_empty() else str(ARENA_PATHS.get(value, ARENA_PATHS[ARENA_CRYPT]))
	if value == ARENA_COURT_OF_THE_MUTE and court_qa_show_legacy:
		path = COURT_QA_LEGACY_PATH
	if runtime_textures.has(path):
		return runtime_textures[path] as Texture2D
	var bytes := PackedByteArray()
	if path.ends_with(".webp.b64"):
		var encoded := FileAccess.get_file_as_string(path).strip_edges()
		if encoded.is_empty():
			push_error("Authored arena payload is empty: %s" % path)
			return null
		bytes = Marshalls.base64_to_raw(encoded)
	else:
		bytes = FileAccess.get_file_as_bytes(path)

	if bytes.is_empty():
		push_error("Could not read or decode authored arena WebP: %s" % path)
		return null

	var image := Image.new()
	# Old D270 SVG is retained for archival QA, whereas the new D271 final-size
	# painted raster is decoded from WebP b64; normal 1280×720 avoids resizing.
	var error := image.load_svg_from_buffer(bytes) if path.ends_with(".svg") else image.load_webp_from_buffer(bytes)
	if error != OK:
		push_error("Could not decode authored arena image '%s': %s" % [path, error_string(error)])
		return null

	if image.get_width() != BACKDROP_SIZE.x or image.get_height() != BACKDROP_SIZE.y:
		# These are pixel-art production plates. If a fallback asset ever has the
		# wrong dimensions, keep edges crisp instead of smearing them with Lanczos.
		image.resize(BACKDROP_SIZE.x, BACKDROP_SIZE.y, Image.INTERPOLATE_NEAREST)

	var rendered := ImageTexture.create_from_image(image)
	runtime_textures[path] = rendered
	return rendered
