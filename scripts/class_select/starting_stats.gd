extends "res://scripts/ui/system_dialog.gd"

const CHARTER := preload("res://scripts/core/run_charter.gd")
const FIELDS := {
	"hp": "Здоровье",
	"damage": "Урон за удар",
	"attack_rate": "Атак в секунду",
	"move_speed": "Скорость",
	"attack_range": "Дальность",
	"splash_radius": "Радиус взрыва",
}


static func preview(role: String, style: String) -> Dictionary:
	# Detached state uses real combat math without entering the tree, rolling
	# a deck, touching the archive or calling choose_protagonist (which saves).
	var start: Node = RunState.get_script().new()
	start.protagonist_role = role
	start.party_roles.append(role)
	start.starting_style = style
	var stats: Dictionary = start.get_effective_hero_stats(role)
	start.free()
	return stats


static func number(value: float) -> String:
	return String.num(value, 1).trim_suffix(".0").replace(".", ",")


func present(stats: Dictionary, style: String, alternate: bool, rank: int) -> void:
	z_index = 200
	_build_panel("%s в одиночку" % stats.unit_name, Vector2(880, 642))
	var panel := get_node("Panel") as Panel
	_label(panel, "Charter", style + "   ·   " + CHARTER.OATHS[rank][0], Rect2(40, 76, 800, 28), 21, COPY)
	_label(panel, "Base", "База", Rect2(418, 116, 148, 30), 20, BONE)
	_label(panel, "Start", "На старте", Rect2(604, 116, 200, 30), 20, BONE)
	var y := 150
	for field: String in FIELDS:
		if field == "splash_radius" and stats.role != "mage":
			continue
		var caption := _label(panel, field, FIELDS[field], Rect2(80, y, 310, 32), 22, COPY)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_label(panel, "Base_" + field, number(stats["base_" + field]), Rect2(418, y, 148, 32), 22, COPY)
		_label(panel, "Start_" + field, number(stats[field]), Rect2(604, y, 200, 32), 23, Color("ffda8c"))
		y += 33
	var notes := PackedStringArray()
	if alternate:
		notes.append(CHARTER.STYLES[stats.role][2])
	if rank == CHARTER.OATHS.size() - 1:
		for i in range(1, rank):
			notes.append(CHARTER.OATHS[i][1])
	else:
		notes.append(CHARTER.OATHS[rank][1])
	var body := _label(panel, "Terms", "", Rect2(36, 348, 808, 174), 18, COPY)
	body.add_theme_constant_override("line_spacing", -1)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.text = "\n".join(notes)
	_label(panel, "Solo", "Бонус одиночки изменится при найме спутника.", Rect2(36, 536, 808, 25), 17, BONE)
	var back := _button(panel, "Back", "К ВЫБОРУ  [ESC]", Rect2(267, 566, 346, 52), SECONDARY, Callable())
	_link_focus([back])
