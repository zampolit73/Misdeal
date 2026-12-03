extends Node
## Art Correction 8.0 — reversible QA-only staging on the actual D152 battle.
## No EncounterData/actor/hazard/arena geometry mutation and no player route.
const CANDIDATE := "res://assets/pixel/battle/arenas/qa_art_correction_8/defiled_laboratory.webp"

var backdrop: TextureRect
var original: Texture2D
var candidate: Texture2D
var original_living_enabled: bool
var showing_candidate := false

func setup(battle: Node) -> bool:
	if battle.encounter == null or battle.encounter.encounter_id != "defiled_laboratory":
		return false
	backdrop = battle.battle_backdrop
	original = backdrop.texture
	if original == null:
		return false
	var image := Image.new()
	if image.load_webp_from_buffer(FileAccess.get_file_as_bytes(CANDIDATE)) != OK or image.get_size() != Vector2i(1280, 720):
		return false
	candidate = ImageTexture.create_from_image(image)
	original_living_enabled = backdrop.living_enabled
	set_candidate(true)
	return true

func set_candidate(enabled: bool) -> void:
	if not is_instance_valid(backdrop) or candidate == null:
		return
	showing_candidate = enabled
	backdrop.texture = candidate if enabled else original
	# Crypt's animated regions cannot be reused for a different painting.
	# Disable them only for this comparison and restore them on return to A.
	backdrop.set_living_enabled(false if enabled else original_living_enabled)
	print("LAB_ART_QA: ", "B / laboratory candidate" if enabled else "A / original crypt")

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_G:
		set_candidate(not showing_candidate)
		get_viewport().set_input_as_handled()
