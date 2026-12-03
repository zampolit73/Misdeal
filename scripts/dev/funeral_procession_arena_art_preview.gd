extends Node
## F6-only comparison in the real D151 encounter. Production stays on A.
const ENCOUNTER := "funeral_procession"
const ARENA := "graveyard"
const VARIANTS := ["a", "b", "c"]
const PLATES := {
	"b": "res://assets/pixel/battle/arenas/qa_art_correction_85/funeral_procession_b.webp",
	"c": "res://assets/pixel/battle/arenas/qa_art_correction_85/funeral_procession_c.webp",
}
const NAMES := {"a": "A / исходное кладбище", "b": "B / соборные ворота", "c": "C / погребальная аркада"}
var backdrop: TextureRect
var original: Texture2D
var candidates: Dictionary = {}
var current_variant := ""


func setup(battle: Node, initial: String = "b") -> bool:
	if battle.encounter == null or battle.encounter.encounter_id != ENCOUNTER or battle.encounter.arena_id != ARENA:
		return false
	backdrop = battle.battle_backdrop
	if backdrop.texture == null or backdrop.living_profile_id != ARENA or initial not in VARIANTS:
		return false
	# Confirm that production still uses the exact shared painting before switching.
	original = backdrop._get_runtime_texture(ARENA)
	if original == null or backdrop.texture != original:
		return false
	for variant: String in PLATES:
		var image := Image.new()
		if image.load_webp_from_buffer(FileAccess.get_file_as_bytes(PLATES[variant])) != OK or image.get_size() != Vector2i(1280, 720):
			candidates.clear()
			return false
		candidates[variant] = ImageTexture.create_from_image(image)
	current_variant = "a"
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
		backdrop.set_arena_id(ARENA, ENCOUNTER)
	else:
		# Candidate paintings do not match the original tracing. No inherited motion.
		backdrop.texture = candidates[variant]
		backdrop.living_profile_id = ""
		backdrop._configure_living_arena()
	backdrop.living_paused = was_paused
	backdrop.living_finished = was_finished
	backdrop.set_living_enabled(was_enabled)
	current_variant = variant
	print("FUNERAL_PROCESSION_ART_QA: ", NAMES[variant])
	return true


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_G:
		if set_variant(VARIANTS[(VARIANTS.find(current_variant) + 1) % VARIANTS.size()]):
			get_viewport().set_input_as_handled()
