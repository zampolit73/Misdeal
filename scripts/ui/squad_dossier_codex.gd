extends RefCounted

# Selected open-book direction. Art contains no UI values or controls.
# All state and input remain in squad_status and the existing dossier helpers.
const BOOK_PATH := "res://assets/pixel/ui/squad_dossier_codex/living.webp"
const BASE_DOSSIER := preload("res://scripts/ui/squad_dossier_v3.gd")
const ART := preload("res://scripts/ui/squad_dossier_d413.gd")
const REFERENCE := preload("res://scripts/ui/squad_dossier_d414.gd")
const GOLD := Color("e7c28a")
const INK := Color("ead0aa")
const MUTED := Color("bca78c")
const LINE := Color("a87947")
static var _book: Texture2D
const TYPE := preload("res://scripts/ui/misdeal_typography.gd")
const PAGE := preload("res://scripts/ui/folio_leaf.gd")
const DETAIL := preload("res://scripts/ui/folio_detail.gd")
const UMBER := Color("382013")
const OX := Color("761d13")
static var _serif: Font

static func _place(control: Control, x: float, y: float, w: float, h: float) -> void:
	control.position = Vector2(x, y)
	control.size = Vector2(w, h)

static func _label(label: Label, points: int, color: Color = INK, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> void:
	label.add_theme_font_override("font", _serif)
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75) if color.r > 0.6 else Color.TRANSPARENT)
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
		_serif = TYPE.face()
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
	_label(title, 18, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_stylebox_override("normal", _plate(Color("200e0bd9"), Color("875428"), 1, 4))
	_place(title, 62, 20, 165, 34)
	var close := frame.get_node("CloseButton") as Button
	_place(close, 1169, 15, 45, 40)
	close.text = "X"
	close.tooltip_text = "Закрыть · Tab / Esc"
	var hint := frame.get_node("Hint") as Label
	_label(hint, 15, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_place(hint, 344, 582, 293, 26)
	hint.text = "1 / 2 / 3 — герой    ·    Tab / Esc — закрыть"
	for i in 3:
		var key: String = ["Knight", "Ranger", "Mage"][i]
		var button := frame.get_node(key + "Button") as Button
		_place(button, [243,530,815][i], 7, 232, 57)
		for state in ["hover","pressed"]:
			button.add_theme_stylebox_override(state,_plate(Color("f5cd8736"),GOLD,1,3))
		var hi := ColorRect.new()
		hi.name = "CodexSelectedInk"
		hi.color = GOLD
		hi.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(hi)
		_place(hi,14,52,204,3)
		var jewel := ColorRect.new()
		jewel.color = Color("ffe6ac")
		jewel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hi.add_child(jewel)
		_place(jewel,98,-3,8,8)
		jewel.pivot_offset = Vector2(4,4)
		jewel.rotation = PI*0.25
		button.get_node("D414SelectedBar").hide()
		var mini := button.get_node("MiniPortrait") as TextureRect
		_place(mini, 7, 6, 54, 43)
		var role_title := button.get_node("RoleTitle") as Label
		_label(role_title, 21, GOLD)
		_place(role_title, 71, 1, 159, 27)
		var status := button.get_node("RoleStatus") as Label
		_label(status, 15)
		_place(status, 71, 27, 161, 23)
	var portrait := frame.get_node("PortraitFrame") as Panel
	_place(portrait, 44, 78, 308, 530)
	portrait.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	portrait.get_node("D413PortraitBorder").hide()
	var art := portrait.get_node("Portrait") as TextureRect
	_place(art,0,0,308,530)
	var edge := ShaderMaterial.new()
	edge.shader = preload("res://shaders/folio_edges.gdshader")
	art.material = edge
	var hero := frame.get_node("HeroName") as Label
	_label(hero, 44, Color("f9dfac"))
	hero.add_theme_font_override("font",TYPE.face(true))
	_place(hero, 352, 91, 280, 54)
	var job := frame.get_node("Specialization") as Label
	job.add_theme_stylebox_override("normal",_plate(Color("591a17"),LINE,1,2))
	_label(job, 17, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	job.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	job.mouse_filter = Control.MOUSE_FILTER_PASS
	_place(job, 355, 155, 267, 32)
	var description := frame.get_node("RoleDescription") as Label
	_label(description, 18, INK)
	description.add_theme_font_override("font", TYPE.face(false,true))
	_place(description, 355, 198, 274, 67)
	var stats_title := frame.get_node("StatsTitle") as Label
	_label(stats_title, 19, GOLD)
	_place(stats_title, 355, 278, 273, 24)
	var base := frame.get_node("StatBaseHint") as Label
	_label(base, 14, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	_place(base, 355, 302, 266, 19)
	_rule(frame,"CodexStatsRule",355,303,267)
	var stats := frame.get_node("Stats") as RichTextLabel
	_place(stats, 354, 326, 283, 222)
	stats.scroll_active = true
	for section in ["Build","Relics"]:
		var panel := frame.get_node(section + "Panel") as Panel
		var y := 89 if section == "Build" else 358
		_place(panel,708,y,480,46)
		var heading := panel.get_node(section + "Title") as Label
		_label(heading, 36, UMBER)
		heading.text = "Развитие" if section == "Build" else "Реликвии"
		heading.add_theme_font_override("font",TYPE.face(true))
		_place(heading,0,0,251,46)
		_rule(frame, "Codex"+section+"Rule",708,y+45,460,0.82)
		var count := frame.get_node("UpgradeCount" if section == "Build" else "RelicCount") as Label
		_label(count,23,OX)
		_place(count,920,y+10,104,32)
	for i in 3:
		var cx := 762.0 + 156.0*i
		var num := str(i+1)
		frame.get_node("UpgradeGem"+num).hide()
		if i < 2:
			frame.get_node("UpgradeConnector"+num).hide()
		var marker := frame.get_node("UpgradeMarker"+num) as Label
		_label(marker,22,UMBER,HORIZONTAL_ALIGNMENT_CENTER)
		marker.z_index = 2
		marker.add_theme_font_override("font",TYPE.face(true))
		_place(marker,cx-32,149,64,40)
		var number := frame.get_node("UpgradeNumber"+num) as Label
		_label(number,16,UMBER,HORIZONTAL_ALIGNMENT_CENTER)
		_place(number,cx-70,197,140,23)
		var slot := frame.get_node("RelicSlot"+num) as Panel
		_place(slot,cx-54,415,108,67)
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		slot.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
		for child in slot.get_children():
			if "Filigree" in str(child.name):
				child.hide()
		_place(slot.get_node("Medallion"),22,0,64,64)
		_place(slot.get_node("D414ArtifactImage"),26,4,56,56)
		var symbol := slot.get_node("Symbol") as Label
		_label(symbol,24,UMBER,HORIZONTAL_ALIGNMENT_CENTER)
		_place(symbol,22,0,64,64)
		var state := _new_label(frame,"CodexRelicState"+num,"",cx-75,481,150,23,15)
		_label(state,15,UMBER,HORIZONTAL_ALIGNMENT_CENTER)
		state.clip_text = true
		state.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_place(frame.get_node("BuildList"),708,225,472,99)
	_place(frame.get_node("RelicsList"),708,509,393,98)
	for path in ["BuildList","RelicsList"]:
		var list := frame.get_node(path) as RichTextLabel
		list.add_theme_font_override("normal_font", _serif)
		list.add_theme_font_override("bold_font", TYPE.face(true))
		list.add_theme_font_size_override("normal_font_size",18)
		list.add_theme_font_size_override("bold_font_size",18)
		list.add_theme_color_override("default_color",UMBER)
		list.add_theme_constant_override("line_separation",3)
		list.scroll_active = true
		var bar := list.get_v_scroll_bar()
		var rail := _plate(Color("ab6c3442"),Color.TRANSPARENT,0,2)
		rail.set_content_margin_all(5)
		bar.add_theme_stylebox_override("scroll",rail)
		bar.custom_minimum_size.x = 11.0
		for state in ["grabber","grabber_highlight","grabber_pressed"]:
			var grip := _plate(Color("733521") if state == "grabber" else OX, UMBER,1,4)
			grip.set_content_margin_all(5)
			bar.add_theme_stylebox_override(state,grip)
	var footer := frame.get_node("CommonPanel") as Panel
	_place(footer, 80, 636, 1120, 65)
	footer.add_theme_stylebox_override("panel", _tab_style(false))
	for i in 4:
		var label := footer.get_node("Summary%d" % i) as Label
		_label(label,18,GOLD)
		_place(label, 99+i*270,5,182,26)
		_place(footer.get_node("D414FooterIcon%d" % i),73+i*270,8,20,20)
		footer.get_node("ColumnRule%d" % [149,294,440,589][i]).hide()
	var strength := footer.get_node("Strength") as Label
	_label(strength,16,INK,HORIZONTAL_ALIGNMENT_CENTER)
	_place(strength, 14, 30, 1092, 27)
	strength.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	frame.add_child(DETAIL.new())
	frame.add_child(PAGE.new())
	return true

static func refresh(scene: Control, role: String, available: bool) -> void:
	var frame := scene.get_node("Frame") as Panel
	if not frame.has_node("CodexBook"):
		return
	for candidate in ["knight", "ranger", "mage"]:
		var tab := frame.get_node(candidate.capitalize() + "Button") as Button
		var selected: bool = candidate == role
		tab.add_theme_stylebox_override("normal", _plate(Color("ef994b1c") if selected else Color("09070a32"), Color.TRANSPARENT,0))
		tab.get_node("CodexSelectedInk").visible = selected
		tab.get_node("D414SelectedBar").hide()
		var active: bool = RunState.is_role_in_party(candidate)
		var lost: bool = RunState.get_companion_fate(candidate) == RunState.FATE_LOST
		var title := tab.get_node("RoleTitle") as Label
		title.add_theme_color_override("font_color", GOLD if selected else INK)
		var status := tab.get_node("RoleStatus") as Label
		status.text = "В отряде · %d / 3" % RunState.get_role_upgrade_count(candidate) if active else ("Потерян" if lost else "Судьба не разыграна")
		status.add_theme_color_override("font_color", Color("ffa988") if lost else Color("ecd7b8"))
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
	stats.add_theme_font_size_override("normal_font_size", 18)
	stats.add_theme_constant_override("table_h_separation", 8)
	stats.add_theme_constant_override("table_v_separation", 5)
	stats.add_theme_constant_override("line_separation", 2)
	if available:
		stats.text = _stats(RunState.get_effective_hero_stats(role), RunState.get_hero_current_hp(role))
	else:
		stats.text = stats.text.replace("#8f8583","#d4bd9c")
		description.text = str(BASE_DOSSIER.ROLE_NOTES.get(role, ""))
		stats.tooltip_text = ""
		specialization.tooltip_text = ""
	var count: int = RunState.get_role_upgrade_count(role) if available else 0
	var artifacts: Array = RunState.get_artifacts_for_role(role) if available else []
	var detail := frame.get_node("FolioDetail") as DETAIL
	detail.levels = count
	detail.ratio = clampf(RunState.get_hero_current_hp(role)/maxf(1.0,float(RunState.get_effective_hero_stats(role).hp)),0.0,1.0) if available else -1.0
	stats.scroll_to_line(0)
	for counter in ["UpgradeCount","RelicCount"]:
		_label(frame.get_node(counter),23,OX)
	for i in 3:
		var completed := i < count
		var marker := frame.get_node("UpgradeMarker%d" % (i + 1)) as Label
		marker.text = ["I", "II", "III"][i]
		marker.add_theme_color_override("font_color", Color("ffe0a1") if completed else UMBER)
		(frame.get_node("UpgradeNumber%d" % (i + 1)) as Label).text = ("Получено" if completed else "Пусто") if available else "Недоступно"
		var slot := frame.get_node("RelicSlot%d" % (i + 1)) as Panel
		var medal := slot.get_node("Medallion") as Panel
		medal.add_theme_stylebox_override("panel", _plate(Color("342119") if i < artifacts.size() else Color("ba884625"), UMBER, 1, 32))
		var picture := slot.get_node("D414ArtifactImage") as TextureRect
		if i < artifacts.size() and picture.texture == null:
			picture.texture = REFERENCE.ARTIFACTS.get_reliquary_texture(artifacts[i].artifact_id)
		picture.visible = picture.texture != null
		var symbol := slot.get_node("Symbol") as Label
		symbol.visible = not picture.visible
		symbol.add_theme_color_override("font_color",GOLD if i < artifacts.size() else UMBER)
		symbol.text = "◆" if i < artifacts.size() else "—"
		var state := frame.get_node("CodexRelicState%d" % (i + 1)) as Label
		var occupied := i < artifacts.size()
		state.text = str(artifacts[i].title) if occupied else ("Пусто" if available else "Недоступно")
		state.add_theme_color_override("font_color", OX if occupied else UMBER)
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
		# Retain all titles, entries, synergy and scar descriptions. The old
		# light-on-dark palette becomes dark ink on vellum.
		var painted := list.text
		for color in ["#9ecbff","#94e080","#d18fff","#d3a16c","#e2bd78","#d97762","#ff8a61"]:
			painted = painted.replace(color,"#741e14")
		for color in ["#bcae9e","#756b68","#b99a90","#9b8070"]:
			painted = painted.replace(color,"#342012")
		list.text = painted.replace("#9cbf97","#214424")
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
	lines.append(_row("Здоровье", "heart", "%d/%d" % [ceili(health), ceili(hp)], _number(float(data.get("base_hp", hp)), 0), "#ec897c" if health < hp else "#f1dfbe"))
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
