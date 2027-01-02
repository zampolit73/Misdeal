extends GutTest

const CHAPTERS := preload("res://scripts/memory/road_chapters.gd")
const ROAD := preload("res://scripts/core/act2_southern_road_run.gd")
const BREAD := CHAPTERS.BREAD
const RIVER := CHAPTERS.RIVER

class Outcomes extends Node:
	var choices := {}
	func get_event_outcome(id: String) -> String:
		return choices.get(id, "")

var state: Outcomes
var road: RefCounted

func before_each() -> void:
	state = Outcomes.new()
	autofree(state)
	road = ROAD.new()
	road.setup(713)

func test_chapters_follow_completed_cards_only() -> void:
	road.deal()
	var offered: Array = road.offered.duplicate(true)
	var rng_before: int = road.rng.state
	for expected in [1,1,1,1, 2,2,2,2, 3,3,3,3, 4]:
		assert_eq(CHAPTERS.chapters(state, road).size(), expected)
		if road.history.size() < 12:
			road.history.append({})
	assert_eq(road.rng.state, rng_before)
	assert_eq(road.offered, offered)
	assert_true(state.choices.is_empty())

func test_miller_witness_is_not_documentary_proof() -> void:
	road.history.resize(4)
	var original := CHAPTERS.chapters(state, road)
	assert_eq(original[0].note, "У мельницы")
	state.choices[BREAD.ID] = "leave"
	assert_eq(CHAPTERS.chapters(state, road)[0].note, "Мы прошли мимо")
	state.choices[BREAD.ID] = BREAD.FAMILY
	var paid := CHAPTERS.chapters(state, road)
	assert_string_contains(paid[0].fact, "5 золотых")
	assert_eq(paid[1], original[1])
	state.choices[RIVER.LEDGER] = RIVER.PROOF
	assert_string_contains(CHAPTERS.chapters(state, road)[1].fact, "5 золотых")
	state.choices[BREAD.ID] = BREAD.TAKE
	assert_string_contains(CHAPTERS.chapters(state, road)[1].fact, "14 золотых")

func test_gate_reads_both_existing_requirements_without_granting_either() -> void:
	road.history.resize(12)
	for keys in [[], ["transport"], ["grain_proof"], ["transport", "grain_proof"]]:
		road.facts.clear()
		for key in keys:
			road.facts[key] = true
		var before: Dictionary = road.facts.duplicate()
		var last: Dictionary = CHAPTERS.chapters(state, road).back()
		assert_eq(last.fact == "Есть ведомость и транспорт", keys.size() == 2)
		assert_eq(road.facts, before)
