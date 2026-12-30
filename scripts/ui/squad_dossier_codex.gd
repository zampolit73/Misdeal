extends RefCounted

# Selected open-book direction. Art contains no UI values or controls.
# All state and input remain in squad_status and the existing dossier helpers.
const HEALTH := preload("res://scripts/ui/health_display.gd")
const BOOK_PATH := "res://assets/pixel/ui/squad_dossier_codex/book.webp"
const BASE_DOSSIER := preload("res://scripts/ui/squad_dossier_v3.gd")
const ART := preload("res://scripts/ui/squad_dossier_d413.gd")
const REFERENCE := preload("res://scripts/ui/squad_dossier_d414.gd")
const GOLD := Color("e7c28a")
const INK := Color("ead0aa")
const MUTED := Color("bca78c")
const LINE := Color("a87947")
static var _book: Texture2D
static var _serif: SystemFont

static func _place(control: Control, x: float, y: float, w: float, h: float) -> void:
	control.position = Vector2(x, y)
	control.size = Vector2(w, h)

static func _label(label: Label, points: int, color: Color = INK, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> void:
	label.add_theme_font_override("font", _serif)
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.horizontal_alignment = align as HorizontalAlignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE

static func _plate(fill: Color, stroke: Color, width: int = 1, radius: int = 3) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = stroke
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	return style

static func _tab_style(active: bool) -> StyleBoxTexture:
	var style := ART._material(active)
	style.set_texture_margin(SIDE_LEFT, 24)
	style.set_texture_margin(SIDE_RIGHT, 24)
	style.set_texture_margin(SIDE_TOP, 17)
	style.set_texture_margin(SIDE_BOTTOM, 17)
	style.modulate_color = Color(1.55, 1.18, 0.94) if active else Color(1.0, 0.92, 0.82)
	return style

static func _rule(parent: Control, name: String, x: float, y: float, width: float, opacity: float = 0.65) -> void:
	var rule := ColorRect.new()
	rule.name = name
	rule.color = Color(LINE, opacity)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(rule, x, y, width, 1)
	parent.add_child(rule)

static func _new_label(parent: Control, name: String, content: String, x: float, y: float, w: float, h: float, points: int) -> Label:
	var label := Label.new()
	label.name = name
	label.text = content
	_label(label, points, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	parent.add_child(label)
	_place(label, x, y, w, h)
	return label

static func apply(scene: Control) -> bool:
	if _book == null:
		var image := Image.new()
		if FileAccess.file_exists(BOOK_PATH) and image.load_webp_from_buffer(FileAccess.get_file_as_bytes(BOOK_PATH)) == OK:
			_book = ImageTexture.create_from_image(image)
		elif ResourceLoader.exists(BOOK_PATH):
			_book = load(BOOK_PATH) as Texture2D
		if _book == null:
			push_warning("Codex book unavailable; retaining prior squad dossier.")
			return false
	if _serif == null:
		_serif = SystemFont.new()
		_serif.font_names = PackedStringArray(["Georgia", "Liberation Serif", "DejaVu Serif", "Times New Roman"])
	var frame := scene.get_node("Frame") as Panel
	_place(frame, 0, 0, 1280, 720)
	frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	# The book and authored frames supply their own border ornament. The
	# legacy high-z HUD chrome otherwise crosses the compressed section titles.
	for host_path in ["Frame", "Frame/PortraitFrame", "Frame/BuildPanel", "Frame/RelicsPanel", "Frame/CommonPanel"]:
		var chrome := scene.get_node_or_null(host_path + "/_MisdealChrome") as Control
		if chrome != null:
			chrome.hide()
	var book := TextureRect.new()
	book.name = "CodexBook"
	book.texture = _book
	book.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	book.stretch_mode = TextureRect.STRETCH_SCALE
	book.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(book)
	frame.move_child(book, 0)
	_place(book, 0, 0, 1280, 720)
	for name in ["PortraitRubyCrest", "PartyCaption", "HeroInfoRule"]:
		frame.get_node(name).hide()
	for name in ["BuildPanel", "RelicsPanel"]:
		var panel := frame.get_node(name) as Panel
		panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		for child in panel.get_children():
			if "Rule" in str(child.name) or "Relief" in str(child.name):
				child.hide()
	var title := frame.get_node("Title") as Label
	_label(title, 36, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_place(title, 330, 15, 620, 46)
	_new_label(frame, "CodexSubtitle", "Судьбы, развитие и снаряжение", 380, 59, 520, 25, 17)
	_rule(frame, "CodexHeaderLeft", 240, 45, 165, 0.8)
	_rule(frame, "CodexHeaderRight", 875, 45, 165, 0.8)
	var close := frame.get_node("CloseButton") as Button
	_place(close, 1121, 32, 40, 37)
	close.text = "X"
	close.tooltip_text = "Закрыть · Tab / Esc"
	var hint := frame.get_node("Hint") as Label
	_label(hint, 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_place(hint, 365, 626, 550, 18)

	# Broad horizontal hero tabs, retaining the original signal targets.
	for i in 3:
		var role: String = ["Knight", "Ranger", "Mage"][i]
		var button := frame.get_node(role + "Button") as Button
		_place(button, 129 + 347 * i, 92, 326, 64)
		button.add_theme_stylebox_override("hover", _tab_style(true))
		button.add_theme_stylebox_override("pressed", _tab_style(true))
		var highlight := ColorRect.new()
		highlight.name = "CodexSelectedInk"
		highlight.color = Color(0.51, 0.24, 0.08, 0.19)
		highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(highlight)
		button.move_child(highlight, 0)
		_place(highlight, 6, 5, 314, 54)
		button.get_node("D414SelectedBar").hide()
		var mini := button.get_node("MiniPortrait") as TextureRect
		_place(mini, 5, 4, 88, 56)
		var name := button.get_node("RoleTitle") as Label
		_label(name, 20, GOLD)
		_place(name, 106, 6, 210, 27)
		var status := button.get_node("RoleStatus") as Label
		_label(status, 15)
		_place(status, 106, 32, 210, 23)
	var portrait := frame.get_node("PortraitFrame") as Panel
	_place(portrait, 107, 170, 242, 380)
	portrait.add_theme_stylebox_override("panel", _plate(Color("141114"), GOLD, 2, 4))
	_place(portrait.get_node("Portrait"), 5, 5, 232, 370)
	var name := frame.get_node("HeroName") as Label
	_label(name, 32, GOLD)
	_place(name, 366, 173, 264, 42)
	var specialization := frame.get_node("Specialization") as Label
	specialization.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	_label(specialization, 16, GOLD)
	specialization.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_place(specialization, 366, 215, 264, 28)
	var description := frame.get_node("RoleDescription") as Label
	_label(description, 16, MUTED)
	_place(description, 366, 244, 263, 62)
	var stats_title := frame.get_node("StatsTitle") as Label
	_label(stats_title, 18, GOLD)
	_place(stats_title, 366, 308, 264, 24)
	var base := frame.get_node("StatBaseHint") as Label
	_label(base, 12, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	_place(base, 365, 332, 264, 17)
	_rule(frame, "CodexStatsRule", 366, 333, 261)
	var stats := frame.get_node("Stats") as RichTextLabel
	_place(stats, 366, 351, 263, 202)
	stats.scroll_active = true

	# Both right-page lists remain scrollable; the slots are real live nodes.
	for section in ["Build", "Relics"]:
		var panel := frame.get_node(section + "Panel") as Panel
		var y := 173 if section == "Build" else 368
		_place(panel, 680, y, 478, 30)
		var heading := panel.get_node(section + "Title") as Label
		_label(heading, 24, GOLD)
		_place(heading, 0, 0, 330, 30)
		_rule(frame, "Codex" + section + "Rule", 680, y + 35, 478, 0.85)
	var upgrade_count := frame.get_node("UpgradeCount") as Label
	_label(upgrade_count, 21, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	_place(upgrade_count, 1079, 175, 79, 30)
	var relic_count := frame.get_node("RelicCount") as Label
	_label(relic_count, 21, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	_place(relic_count, 1079, 370, 79, 30)
	for i in 3:
		var cx := 755.0 + 162.0 * i
		var gem := frame.get_node("UpgradeGem%d" % (i + 1)) as Panel
		_place(gem, cx - 23, 224, 46, 46)
		gem.pivot_offset = Vector2(23, 23)
		var marker := frame.get_node("UpgradeMarker%d" % (i + 1)) as Label
		_label(marker, 24, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		_place(marker, cx - 37, 224, 74, 46)
		var number := frame.get_node("UpgradeNumber%d" % (i + 1)) as Label
		_label(number, 15, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		_place(number, cx - 69, 274, 138, 25)
		if i < 2:
			var connector := frame.get_node("UpgradeConnector%d" % (i + 1)) as ColorRect
			_place(connector, cx + 33, 247, 96, 1)
			connector.color = LINE
		var slot := frame.get_node("RelicSlot%d" % (i + 1)) as Panel
		_place(slot, cx - 50, 407, 100, 77)
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		slot.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		for child in slot.get_children():
			if "Filigree" in str(child.name):
				child.hide()
		_place(slot.get_node("Medallion"), 15, 0, 70, 70)
		_place(slot.get_node("D414ArtifactImage"), 20, 5, 60, 60)
		var symbol := slot.get_node("Symbol") as Label
		_label(symbol, 25, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		_place(symbol, 15, 0, 70, 70)
		var relic_caption := _new_label(frame, "CodexRelicState%d" % (i + 1), "", cx - 68, 479, 136, 21, 15)
		relic_caption.clip_text = true
		relic_caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_place(frame.get_node("BuildList"), 685, 304, 471, 56)
	_place(frame.get_node("RelicsList"), 685, 502, 471, 58)
	for path in ["BuildList", "RelicsList"]:
		var list := frame.get_node(path) as RichTextLabel
		list.add_theme_font_override("normal_font", _serif)
		list.add_theme_font_size_override("normal_font_size", 16)
		list.add_theme_constant_override("line_separation", 3)
		list.scroll_active = true

	var footer := frame.get_node("CommonPanel") as Panel
	_place(footer, 105, 569, 1069, 55)
	footer.add_theme_stylebox_override("panel", _tab_style(false))
	for i in 4:
		var summary := footer.get_node("Summary%d" % i) as Label
		_label(summary, 16, GOLD)
		_place(summary, 45 + 261 * i, 3, 214, 24)
		_place(footer.get_node("D414FooterIcon%d" % i), 20 + 261 * i, 6, 18, 18)
		footer.get_node("ColumnRule%d" % [149, 294, 440, 589][i]).hide()
	var strength := footer.get_node("Strength") as Label
	_label(strength, 13, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_place(strength, 14, 27, 1041, 23)
	strength.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return true

static func refresh(scene: Control, role: String, available: bool) -> void:
	var frame := scene.get_node("Frame") as Panel
	if not frame.has_node("CodexBook"):
		return
	for candidate in ["knight", "ranger", "mage"]:
		var tab := frame.get_node(candidate.capitalize() + "Button") as Button
		var selected: bool = candidate == role
		tab.add_theme_stylebox_override("normal", _tab_style(selected))
		tab.get_node("CodexSelectedInk").visible = selected
		tab.get_node("D414SelectedBar").hide()
		var active: bool = RunState.is_role_in_party(candidate)
		var lost: bool = RunState.get_companion_fate(candidate) == RunState.FATE_LOST
		var title := tab.get_node("RoleTitle") as Label
		title.add_theme_color_override("font_color", GOLD if selected else INK)
		var status := tab.get_node("RoleStatus") as Label
		status.text = "В отряде · %d / 3" % RunState.get_role_upgrade_count(candidate) if active else ("Потерян" if lost else "Судьба не разыграна")
		status.add_theme_color_override("font_color", Color("d99381") if lost else MUTED)
		var mini := tab.get_node("MiniPortrait") as TextureRect
		mini.modulate = Color.WHITE if active else Color(0.72, 0.69, 0.66, 0.88)
	var specialization := frame.get_node("Specialization") as Label
	specialization.add_theme_color_override("font_color", GOLD if available else MUTED)
	var description := frame.get_node("RoleDescription") as Label
	description.add_theme_color_override("font_color", MUTED)
	var title := frame.get_node("StatsTitle") as Label
	title.text = "ХАРАКТЕРИСТИКИ" if available else "СУДЬБА"
	frame.get_node("StatBaseHint").visible = available
	var stats := frame.get_node("Stats") as RichTextLabel
	stats.add_theme_font_override("normal_font", _serif)
	stats.add_theme_font_size_override("normal_font_size", 17)
	stats.add_theme_constant_override("table_h_separation", 4)
	stats.add_theme_constant_override("table_v_separation", 5)
	stats.add_theme_constant_override("line_separation", 2)
	if available:
		stats.text = _stats(RunState.get_effective_hero_stats(role), RunState.get_hero_current_hp(role))
	else:
		description.text = str(BASE_DOSSIER.ROLE_NOTES.get(role, ""))
		stats.tooltip_text = ""
		specialization.tooltip_text = ""
	var count: int = RunState.get_role_upgrade_count(role) if available else 0
	var artifacts: Array = RunState.get_artifacts_for_role(role) if available else []
	for i in 3:
		var completed := i < count
		var gem := frame.get_node("UpgradeGem%d" % (i + 1)) as Panel
		gem.add_theme_stylebox_override("panel", _plate(Color("50311c") if completed else Color("211915"), GOLD if available else LINE.darkened(0.45), 1, 0))
		var marker := frame.get_node("UpgradeMarker%d" % (i + 1)) as Label
		marker.text = ["I", "II", "III"][i]
		marker.add_theme_color_override("font_color", GOLD if available else MUTED.darkened(0.35))
		(frame.get_node("UpgradeNumber%d" % (i + 1)) as Label).text = ("Получено" if completed else "Пусто") if available else "Недоступно"
		var slot := frame.get_node("RelicSlot%d" % (i + 1)) as Panel
		var medal := slot.get_node("Medallion") as Panel
		medal.add_theme_stylebox_override("panel", _plate(Color("38251a") if i < artifacts.size() else Color("1f1915"), GOLD if i < artifacts.size() else LINE, 2, 35))
		var picture := slot.get_node("D414ArtifactImage") as TextureRect
		if i < artifacts.size() and picture.texture == null:
			picture.texture = REFERENCE.ARTIFACTS.get_reliquary_texture(artifacts[i].artifact_id)
		picture.visible = picture.texture != null
		var symbol := slot.get_node("Symbol") as Label
		symbol.visible = not picture.visible
		symbol.text = "◆" if i < artifacts.size() else "—"
		var state := frame.get_node("CodexRelicState%d" % (i + 1)) as Label
		var occupied := i < artifacts.size()
		state.text = str(artifacts[i].title) if occupied else ("Пусто" if available else "Недоступно")
		state.add_theme_color_override("font_color", GOLD if occupied else MUTED)
		state.add_theme_font_size_override("font_size", 15)
		if occupied:
			var font := state.get_theme_font("font")
			for points in range(15, 10, -1):
				state.add_theme_font_size_override("font_size", points)
				if font.get_string_size(state.text, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x <= state.size.x - 2.0:
					break
			slot.tooltip_text = str(artifacts[i].title) + "\n" + str(artifacts[i].description)
		else:
			slot.tooltip_text = "Нет реликвии" if available else "Недоступно"
	for path in ["BuildList", "RelicsList"]:
		var list := frame.get_node(path) as RichTextLabel
		list.text = list.text.replace("#756b68", "#bca78c").replace("#bcae9e", "#dfc6a6")
		list.scroll_to_line(0)

static func _number(value: float, decimals: int) -> String:
	return String.num(value, decimals).replace(".", ",")

static func _row(title: String, icon: String, current: String, base: String, color: String) -> String:
	return "[cell][img=15x15]%s%s.svg[/img] [color=#e7c9a0]%s[/color][/cell][cell][color=%s]%s[/color][/cell][cell][color=#b49b80](%s)[/color][/cell]" % [REFERENCE.ICON_DIR, icon, title, color, current, base]

static func _stats(data: Dictionary, health: float) -> String:
	if data.is_empty():
		return ""
	var hp := float(data.hp)
	var lines: Array[String] = ["[table=3]"]
	lines.append(_row("Здоровье", "heart", "%d/%d" % [HEALTH.points(health), HEALTH.points(hp)], _number(float(data.get("base_hp", hp)), 0), "#ec897c" if health < hp else "#f1dfbe"))
	var specs := [
		["Урон", "swords", "damage", 1],
		["Атак / сек", "cadence", "attack_rate", 2],
		["Дальность", "range", "attack_range", 0],
		["Скорость", "speed", "move_speed", 0],
		["Урон / сек", "burst", "dps", 1],
	]
	if float(data.get("minimum_range", 0.0)) > 0.01:
		specs.append(["Мин. дист.", "range", "minimum_range", 0])
	if float(data.get("splash_radius", 0.0)) > 0.01:
		specs.append(["Радиус", "range", "splash_radius", 0])
		specs.append(["Побочный %", "burst", "splash_damage", 0])
	for spec in specs:
		var key := str(spec[2])
		var factor := 100.0 if key == "splash_damage" else 1.0
		var value := float(data.get(key, 0.0)) * factor
		var base := float(data.get("base_" + key, 0.0)) * factor
		var color := "#b9dc8c" if value > base + 0.01 else ("#ec897c" if value < base - 0.01 else "#f1dfbe")
		lines.append(_row(spec[0], spec[1], _number(value, spec[3]), _number(base, spec[3]), color))
	lines.append("[/table]")
	return "".join(lines)
