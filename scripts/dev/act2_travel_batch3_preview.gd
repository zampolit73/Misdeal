extends "res://scripts/dev/act2_travel_batch2_motion_preview.gd"
const FOREST_FILM := preload("res://scripts/travel/act2_batch3_motion.gd")
const EVENT_IDS := ["act2_forest_share","act2_hunter_shelter","act2_no_banners_fire"]
var forest_story: Array = []

func _story() -> Array:
	if forest_story.is_empty():
		for id in EVENT_IDS:
			var data := _card(id)
			forest_story.append({"id": id,"number": data.number,"title": data.title,"branches": data.options})
	return forest_story

func _create_stage() -> Node2D:
	return FOREST_FILM.new()
