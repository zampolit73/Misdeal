extends "res://scripts/dev/combat_diversity_kennels_art_battle.gd"
## Real isolated B/C mechanics with original role candidate atlases. No
## gameplay identity, body size, resource, global animation cache or RNG change.
const CANDIDATE := preload("res://scripts/dev/kennels_hound_animation_preview.gd")
const CONTACT := {"prep":[1,2],"contact":3,"recovery":[[0.085,3],[0.16,4],[0.23,5]]}
var pair_art_ready := false

func _ready() -> void:
	super._ready()
	if not is_instance_valid(kennels_tactics):
		return
	var hound_frames := CANDIDATE.load_candidate()
	var handler_frames := CANDIDATE.load_candidate(true)
	if hound_frames == null or handler_frames == null or kennels_tactics.hounds.size() != 2 or not is_instance_valid(kennels_tactics.handler):
		push_error("KENNELS_PAIR_ART_FAIL: missing strict atlas or roster")
		return
	var handler: BattleUnit = kennels_tactics.handler
	var command := handler_frames.get_frame_texture("idle", 3)
	var hound_top := _idle_top(hound_frames)
	var handler_top := _idle_top(handler_frames)
	# The raised chain is not repeated in the normal idle cycle.
	handler_frames.remove_frame("idle", 3)
	var ok := handler.install_qa_enemy_frames(handler_frames, CONTACT, "Псарь", handler_top)
	handler.qa_command_texture = command
	for i in range(kennels_tactics.hounds.size()):
		var hound: BattleUnit = kennels_tactics.hounds[i]
		ok = hound.install_qa_enemy_frames(hound_frames, CONTACT, "Гончая %d" % (i+1), hound_top) and ok
	pair_art_ready = ok
	if not ok:
		push_error("KENNELS_PAIR_ART_FAIL: candidate install rejected")
	deal_label.text = "АКТ I · QA · ПСАРНЯ " + ("C" if individual_rest else "B") + " · НОВЫЕ РОЛИ"
	HUD.fit_battle_progress(deal_label)

static func _idle_top(frames: SpriteFrames) -> float:
	var top := 96.0
	for index in range(frames.get_frame_count("idle")):
		var image := frames.get_frame_texture("idle", index).get_image()
		top = minf(top, float(image.get_used_rect().position.y))
	return top

func _process(delta: float) -> void:
	super._process(delta)
	if not pair_art_ready or not is_instance_valid(kennels_tactics):
		return
	var handler: BattleUnit = kennels_tactics.handler
	if is_instance_valid(handler):
		handler.qa_command_active = combat_live and not battle_finished and handler.alive and kennels_tactics.running and kennels_tactics.phase == TACTICS.WARN
		if not handler.qa_command_active and handler.art_sprite.texture == handler.qa_command_texture:
			handler.art_sprite.texture = handler.sprite_frames.get_frame_texture("idle", 0)
			handler._sync_rim_visual()

func _finish_battle(player_won: bool) -> void:
	super._finish_battle(player_won)
	result_subtitle.text = "QA: новые гончие и псарь · фон B · без изменения механики."
