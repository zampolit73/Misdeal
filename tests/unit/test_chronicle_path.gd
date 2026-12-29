extends "res://tests/unit/archive_ui_case.gd"

const BOOK := preload("res://scripts/ui/wizard_chronicle.gd")
const PATH := preload("res://scripts/ui/chronicle_path.gd")


func _entry(day: int, card: int) -> Dictionary:
	return {"role": "ranger", "party": ["ranger", "mage", "knight"], "style": "shadow_hunter",
		"oath": 5, "last_deal": true, "relics": [], "date": "2026-12-%dT10:12:35" % day,
		"card": card, "won": card == 13}


func test_fast_switch_endpoints_and_read_only_pagination() -> void:
	var book := BOOK.new()
	add_child_autofree(book)
	var records := {"old": _entry(15, 1), "new": _entry(17, 13), "mid": _entry(16, 9)}
	records.new.echo = {"accepted": 1.0, "declined": 2}
	var snapshot := records.duplicate(true)
	book.set_history(records, "")
	assert_eq(book._path._result, PATH.Result.WON)
	assert_eq(book._path._stop, 12)
	assert_eq(book._path._party.size(), 3)
	assert_string_contains(book._wagers.text, "Отказов 2")
	book._path.finish()
	await get_tree().process_frame
	book._rows[1].pressed.emit()
	assert_eq(book._path._stop, 8)
	assert_eq(book._path._result, PATH.Result.LOST)
	assert_eq(book._path._elapsed, 0.0)
	assert_eq(book._wagers.text, "—")
	book._path.finish()
	await get_tree().process_frame
	book._step_page(1)
	assert_eq(book._path._stop, 0)
	assert_false(book._rows[1].visible)
	assert_true(book._next.disabled)
	book.hide()
	assert_false(book._path.is_processing())
	book.show()
	assert_true(book._path.is_processing())
	book._step_page(-1)
	assert_eq(book._path._stop, 12)
	assert_eq(records, snapshot)


func test_relic_pages_remain_accessible_and_clear_stale_details() -> void:
	var book := BOOK.new()
	add_child_autofree(book)
	var entry := _entry(20, 12)
	entry.relics = ["dead_mans_shield", "blind_quiver", "harvest_ring", "unknown", "blind_quiver", "scar_seal"]
	book.set_history({"full": entry, "empty": _entry(19, 7)}, "Архив открыт из резервной копии.")
	assert_eq(book._loot_label.text, "Реликвии (4)")
	assert_true(book._error.visible)
	book._relic_next.pressed.emit()
	assert_eq(book._relics[0].get_meta(&"item"), "scar_seal")
	assert_false(book._relics[1].visible)
	book._relics[0].pressed.emit()
	assert_true(book._tip.visible)
	assert_eq(book._tip_body.text, RunState.get_artifact("scar_seal").description)
	book._rows[1].pressed.emit()
	assert_false(book._tip.visible)
	assert_false(book._relic_next.visible)
	assert_false(book._relics[0].visible)
	book.set_history({}, "")
	assert_false(book._error.visible)
	assert_true(book._empty.visible)
	assert_eq(book._path._stop, -1)
	assert_true(book._path._party.is_empty())


func test_unfinished_road_has_no_defeat_or_victory_pose() -> void:
	var book := BOOK.new()
	add_child_autofree(book)
	var entry := _entry(20, 13)
	entry.act2 = {"cards": 12, "won": true, "finished": false, "ending": "",
		"relics": [], "date": entry.date, "last_deal": false}
	book.set_history({"road": entry}, "")
	book._path.finish()
	await get_tree().process_frame
	assert_eq(book._path._result, PATH.Result.PENDING)
	assert_eq(book._outcome.text, "II · У ВОРОТ")
	assert_lte(book._summary.get_combined_minimum_size().x, 359.0)
	assert_lte(book._outcome.get_combined_minimum_size().x, 216.0)
	assert_eq(book._path._stop, 12)
