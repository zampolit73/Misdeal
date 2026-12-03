extends Node
## Art Correction 8.1 — approved B is the live plate; real F6 rollback comparison.
## No EncounterData/actor/hazard/arena geometry mutation.
const LABORATORY_ENCOUNTER := "defiled_laboratory"

var backdrop: TextureRect
var original: Texture2D
var candidate: Texture2D
var original_living_enabled: bool
var showing_candidate := false

func setup(battle: Node) -> bool:
	if battle.encounter == null or battle.encounter.encounter_id != LABORATORY_ENCOUNTER:
		return false
	backdrop = battle.battle_backdrop
	candidate = backdrop.texture
	if candidate == null or not backdrop.living_profile_id.is_empty():
		return false
	original_living_enabled = backdrop.living_enabled
	var was_paused: bool = backdrop.living_paused
	var was_finished: bool = backdrop.living_finished
	backdrop.set_arena_id("crypt", "")
	backdrop.living_paused = was_paused
	backdrop.living_finished = was_finished
	backdrop.set_living_enabled(original_living_enabled)
	original = backdrop.texture
	if original == null or original == candidate:
		backdrop.set_arena_id("crypt", LABORATORY_ENCOUNTER)
		backdrop.living_paused = was_paused
		backdrop.living_finished = was_finished
		backdrop.set_living_enabled(original_living_enabled)
		return false
	set_candidate(true)
	return true

func set_candidate(enabled: bool) -> void:
	if not is_instance_valid(backdrop) or candidate == null:
		return
	var was_paused: bool = backdrop.living_paused
	var was_finished: bool = backdrop.living_finished
	showing_candidate = enabled
	backdrop.set_arena_id("crypt", LABORATORY_ENCOUNTER if enabled else "")
	# Reconfiguration resets only the backdrop's visual clock. Keep the
	# pause/end flags and original QA setting, not the old crypt mask on B.
	backdrop.living_paused = was_paused
	backdrop.living_finished = was_finished
	backdrop.set_living_enabled(original_living_enabled)
	print("LAB_ART_QA: ", "B / approved laboratory" if enabled else "A / original crypt")

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_G:
		set_candidate(not showing_candidate)
		get_viewport().set_input_as_handled()
