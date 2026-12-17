extends "res://scripts/dev/act2_light_v21.gd"
## Final paint only. The allocator stops reserving the lane at LABEL_END.
var damage_enabled := true

func _ready() -> void:
	super._ready()
	if damage_enabled and road_card.id == DUST:
		RenderingServer.frame_pre_draw.connect(_paint_damage)
		tree_exiting.connect(_detach_damage,CONNECT_ONE_SHOT)

func _detach_damage() -> void:
	if RenderingServer.frame_pre_draw.is_connected(_paint_damage):
		RenderingServer.frame_pre_draw.disconnect(_paint_damage)

func _paint_damage() -> void:
	for node in get_tree().get_nodes_in_group("combat_float_readouts"):
		var label := node as Label
		if label == null or not label.text.begins_with("-"): continue
		var anchor := label.get_parent() as Node2D
		if anchor == null or anchor.get_parent() != units_layer: continue
		var opacity := anchor.modulate.a
		# Read the final tween value after movement and the far-lane pass.
		# Return to the original tail when the next caption can take its lane.
		var visible_alpha := opacity
		if opacity > LABEL_END:
			var u := smoothstep(LABEL_END,0.36,opacity)
			visible_alpha = lerpf(LABEL_END,1.0,u)
			visible_alpha = maxf(visible_alpha,lerpf(LABEL_END,1.0,clampf(inverse_lerp(LABEL_END,LABEL_HOLD,opacity),0.0,1.0)))
		label.self_modulate.a = visible_alpha / opacity if opacity>0.0 else 1.0
