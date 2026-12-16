extends "res://scripts/dev/act2_deck_battle.gd"
## Presentation-only review in isolated battles. Never referenced by campaign scenes.
const INK := Color("160f0be6")
const LABEL_END := 0.12 # Keep the battle's existing lane release threshold.
const LABEL_HOLD := 0.55

func _process(delta: float) -> void:
	super._process(delta)
	if not get_tree().paused:
		set_study_visible(true)

func set_study_visible(enabled: bool) -> void:
	match road_card.id:
		"act2_snare_on_trail":
			if is_instance_valid(trap_marker) and trap_marker.visible:
				var rim := trap_marker.get_child(0) as Line2D
				_outline(rim, enabled, 6.0)
				if is_instance_valid(_trap_progress) and trap_armed:
					_trap_progress.default_color = Color("ffbc79") if enabled else Color("e8a16b")
			_outline(_snare_ring, enabled, 5.5)
		"act2_signal_horn":
			_outline(_scout_ring, enabled, 5.5)
			if is_instance_valid(_scout_ring):
				_scout_ring.default_color = Color("ffcf84") if enabled else Color("e4b17a")
		"act2_white_dust":
			for node in get_tree().get_nodes_in_group("combat_float_readouts"):
				var label := node as Label
				if label == null or not label.text.begins_with("-"): continue
				var anchor := label.get_parent() as Node2D
				if anchor == null or anchor.get_parent() != units_layer: continue
				# Shape only the painted alpha. Do not change the allocation anchor,
				# tween, lifetime, font, health readouts, healing or status words.
				var a := anchor.modulate.a
				var gain := 1.0
				if enabled and a > LABEL_END:
					var t := clampf(inverse_lerp(LABEL_END, LABEL_HOLD, a), 0.0, 1.0)
					gain = lerpf(LABEL_END, 1.0, t) / a
				label.self_modulate.a = gain
				var width := 4 if enabled else 3
				if label.get_theme_constant("outline_size") != width:
					label.add_theme_constant_override("outline_size", width)

func _outline(line: Line2D, enabled: bool, width: float) -> void:
	if not is_instance_valid(line) or not line.visible: return
	var edge := line.get_node_or_null("ContrastEdge") as Line2D
	if edge == null:
		if not enabled: return
		edge = Line2D.new()
		edge.name = "ContrastEdge"
		edge.default_color = INK
		edge.show_behind_parent = true
		edge.width = width
		line.add_child(edge)
	edge.visible = enabled
	if enabled: edge.points = line.points
