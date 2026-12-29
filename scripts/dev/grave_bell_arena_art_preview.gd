extends Node
## F6-only, reversible comparison in the actual Grave Bell encounter.
## A is the shared graveyard original; B is the user-approved production plate.
## Never alters the encounter resource or player persistence.
const ENCOUNTER := "grave_bell"
const ARENA := "graveyard"
const VARIANTS := ["a", "b", "c"]
const PLATES := {
	"b": "res://assets/pixel/battle/arenas/grave_bell_v2.webp",
	"c": "res://assets/pixel/battle/arenas/qa_art_correction_84/grave_bell_c.webp",
}
const NAMES := {"a": "A / исходное кладбище", "b": "B / кладбищенская колокольня", "c": "C / разрушенное аббатство"}
var backdrop: TextureRect
var original: Texture2D
var candidates: Dictionary = {}
var current_variant := ""

func setup(battle: Node, initial: String = "b") -> bool:
	if battle.encounter == null or battle.encounter.encounter_id != ENCOUNTER or battle.encounter.arena_id != ARENA:
		return false
	backdrop = battle.battle_backdrop
	var production_plate: Texture2D = backdrop.texture
	if production_plate == null or not backdrop.living_profile_id.is_empty() or initial not in VARIANTS:
		return false
	# Fail before changing production B if either candidate is missing or malformed.
	for variant: String in PLATES:
		var image := Image.new()
		if image.load_webp_from_buffer(FileAccess.get_file_as_bytes(PLATES[variant])) != OK or image.get_size() != Vector2i(1280, 720):
			return false
		candidates[variant] = ImageTexture.create_from_image(image)
	var approved_b := candidates["b"] as Texture2D
	if production_plate.get_image().get_data() != approved_b.get_image().get_data():
		return false
	# Keep the same texture identity as the live rig when returning to B.
	candidates["b"] = production_plate
	# Load shared A separately; set_arena_id(ARENA, ENCOUNTER) now resolves to B.
	original = backdrop._get_runtime_texture(ARENA)
	if original == null:
		return false
	return set_variant(initial)

func set_variant(variant: String) -> bool:
	if not is_instance_valid(backdrop) or candidates.size() != PLATES.size() or variant not in VARIANTS:
		return false
	if variant == current_variant:
		return true
	var was_enabled: bool = backdrop.living_enabled
	var was_paused: bool = backdrop.living_paused
	var was_finished: bool = backdrop.living_finished
	if variant == "a":
		# Restore the shared original painting and its own living motion mask.
		backdrop.set_arena_id(ARENA)
	else:
		# The old mask belongs to A. B mounts its own bell and C is static.
		backdrop.texture = candidates[variant]
		backdrop.living_profile_id = ""
		backdrop._configure_living_arena()
	backdrop.living_paused = was_paused
	backdrop.living_finished = was_finished
	backdrop.set_living_enabled(was_enabled)
	current_variant = variant
	print("GRAVE_BELL_ART_QA: ", NAMES[variant])
	return true

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_G:
		if set_variant(VARIANTS[(VARIANTS.find(current_variant) + 1) % VARIANTS.size()]):
			get_viewport().set_input_as_handled()
