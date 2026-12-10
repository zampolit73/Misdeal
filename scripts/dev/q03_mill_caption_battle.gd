extends "res://scripts/dev/act2_deck_battle.gd"
## Isolated Mill comparison, never referenced from an actual campaign scene.
## Reuse the same obstacle policy as the registered Armory and Kennels.
var qa_reserve_silhouettes := false
var _paint_cache: Dictionary = {}
var _idle_cache: Dictionary = {}

func _painted(texture: Texture2D) -> Rect2:
	var id := texture.get_instance_id()
	if not _paint_cache.has(id):
		var image := texture.get_image()
		_paint_cache[id] = Rect2(image.get_used_rect()) if image != null else Rect2(Vector2.ZERO,texture.get_size())
	return _paint_cache[id]

func _idle_envelope(actor: BattleUnit) -> Rect2:
	var frames := actor.sprite_frames
	if frames == null or not frames.has_animation("idle") or frames.get_frame_count("idle")==0:
		return _painted(actor.art_sprite.texture)
	var id := frames.get_instance_id()
	if not _idle_cache.has(id):
		var envelope := Rect2()
		for cel in range(frames.get_frame_count("idle")):
			var painted := _painted(frames.get_frame_texture("idle",cel))
			if painted.has_area():
				envelope = envelope.merge(painted) if envelope.has_area() else painted
		_idle_cache[id] = envelope
	return _idle_cache[id]

func _caption_obstacles() -> Array[Rect2]:
	var result: Array[Rect2] = super._caption_obstacles()
	if not qa_reserve_silhouettes or not isolated_encounter_review or road_card.get("id","") != "act2_mill_channel":
		return result
	for actor: BattleUnit in units:
		if not is_instance_valid(actor) or not actor.alive:
			continue
		var sprite := actor.art_sprite
		if not sprite.is_visible_in_tree() or sprite.texture == null:
			continue
		var tex := sprite.texture
		var painted := _painted(tex) if combat_live else _idle_envelope(actor)
		if not painted.has_area():
			continue
		if sprite.flip_h:
			painted.position.x = tex.get_size().x-painted.end.x
		if sprite.flip_v:
			painted.position.y = tex.get_size().y-painted.end.y
		painted.position += sprite.get_rect().position
		result.append(sprite.global_transform*painted)
	return result
