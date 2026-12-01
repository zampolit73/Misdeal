extends "res://scripts/dev/act2_travel_batch2_motion_preview.gd"
const MARKET_FILM := preload("res://scripts/travel/act2_batch4_motion.gd")
const EVENT_IDS := ["act2_debt_board","act2_marked_contractor","act2_salt_for_flour"]
var market_story: Array = []

func _story() -> Array:
	if market_story.is_empty():
		for id in EVENT_IDS:
			var data := _card(id)
			market_story.append({"id": id,"number": data.number,"title": data.title,"branches": data.options})
	return market_story

func _create_stage() -> Node2D:
	return MARKET_FILM.new()
