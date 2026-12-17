extends "res://scripts/dev/act2_recovery_v31.gd"

func _ready() -> void:
	recovery_enabled = false
	super._ready()
	_ritual_stage = preload("res://scripts/dev/act2_retarget_stage_v32.gd").new()
	_ritual_stage.mount(self)

# Finish gameplay immediately. Only the isolated preview defers its modal
# so the killing frame is rendered and the player can see the contact.
func _finish_battle(player_won: bool) -> void:
	if battle_finished: return
	super._finish_battle(player_won)
	if not isolated_encounter_review or campaign_result_callback.is_valid(): return
	var modal := $ResultOverlay as CanvasLayer
	modal.hide()
	_hide_finished_readouts()
	RenderingServer.frame_pre_draw.connect(_hide_finished_readouts)
	var reveal := create_tween()
	reveal.tween_interval(1.0 / 3.0)
	reveal.tween_callback(func() -> void:
		RenderingServer.frame_pre_draw.disconnect(_hide_finished_readouts)
		modal.show()
	)

func _hide_finished_readouts() -> void:
	for actor: BattleUnit in units:
		if not is_instance_valid(actor): continue
		actor.name_label.hide()
		actor.health_bar.hide()
		var leader := actor.get_node_or_null("HealthLeader") as Line2D
		if leader != null: leader.hide()
