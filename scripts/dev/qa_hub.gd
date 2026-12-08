extends Control
signal initialized
## Unified F6 navigator. The shipped game's main scene and menus stay unchanged.
const DS3 := preload("res://scripts/ui/misdeal_ds3.gd")
const CATALOG := preload("res://scripts/dev/qa_hub_catalog.gd")
const SESSION := preload("res://scripts/dev/qa_hub_session.gd")
const CATEGORIES := CATALOG.GROUPS
const PARTIES := [["knight"],["ranger"],["mage"],["knight","ranger"],["knight","mage"],["ranger","mage"],["knight","ranger","mage"]]
var _entries: Array[Dictionary] = []
var _active_group := "ВСЁ"
var _active_act := "ВСЕ АКТЫ"
var _variant: OptionButton
var _variant_label: Label
var _facts: CheckBox
var _seed: SpinBox
var _category_buttons: Dictionary = {}
var _act_buttons: Dictionary = {}
var _selected := -1
var _list: VBoxContainer
var _detail_title: Label
var _detail_description: Label
var _detail_path: Label
var _status: Label
var _launch: Button
var _search: LineEdit
var _count: Label
var _party: OptionButton
var _gold: SpinBox
var _recruitment: CheckBox
var _upgrades: CheckBox
var _visible_indices: Array[int] = []
var session: Node

func _ready() -> void:
	# F6 loads this as the initial scene while SceneTree.root is still busy.
	_initialize_hub.call_deferred()

func _initialize_hub() -> void:
	name="QAHub"
	process_mode=Node.PROCESS_MODE_ALWAYS
	session=SESSION.ensure(self)
	_entries=CATALOG.entries()
	_build()
	_active_group=session.hub_group
	_active_act=session.hub_act
	var options: Dictionary = session.hub_ordinary_options if not session.hub_ordinary_options.is_empty() else session.last_options
	if not options.is_empty():
		_apply_control_values(options)
	_search.text=session.hub_query
	_show_group(_active_group)
	get_viewport().size_changed.connect(_fit)
	_fit()
	initialized.emit()
	if OS.get_cmdline_user_args().has("--qa-hub-startup-check"):
		assert(session.is_inside_tree() and session.available)
		assert(not _launch.disabled)
		for entry in _entries:
			assert(ResourceLoader.exists(entry.scene,"PackedScene"))
		print("QA_HUB_DIRECT_START_PASS: session ready; launch enabled; ",_entries.size()," routes")
		get_tree().quit()

func _fit() -> void:
	var screen:=get_viewport_rect().size
	var fit:=minf(screen.x/1280.0,screen.y/720.0)
	scale=Vector2.ONE*fit
	position=(screen-Vector2(1280,720)*fit)*0.5

func get_entries() -> Array:
	return _entries.duplicate(true)

func get_visible_entries() -> Array:
	var rows: Array=[]
	for index in _visible_indices: rows.append(_entries[index].duplicate(true))
	return rows

func _build() -> void:
	var background:=ColorRect.new()
	background.color=DS3.OBSIDIAN
	background.size=Vector2(1280,720)
	background.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(background)
	_add_text("MISDEAL / QA HUB",Vector2(28,14),Vector2(650,44),30,DS3.PARCHMENT)
	_add_text("РУЧНАЯ ПРОВЕРКА  ·  КАМПАНИЯ I → II",Vector2(700,24),Vector2(550,28),15,DS3.MUTED)
	var acts := HBoxContainer.new()
	acts.name = "Acts"
	acts.position = Vector2(28,67)
	acts.add_theme_constant_override("separation",8)
	add_child(acts)
	for act in CATALOG.ACTS:
		var button := _action(act,Vector2(156,38),false,14)
		acts.add_child(button)
		_act_buttons[act] = button
		button.pressed.connect(_open_act.bind(act))
	_search=LineEdit.new()
	_search.name="Search"
	_search.placeholder_text="Поиск по названию, ID, сцене, исходу…   [Ctrl+F]"
	_search.position=Vector2(700,69)
	_search.size=Vector2(552,36)
	_search.text_changed.connect(func(_value: String): _reset_scroll(); _show_group(_active_group))
	_search.text_submitted.connect(func(_value: String): if not _launch.disabled: _launch_selected())
	add_child(_search)
	_count=_text_node("",Vector2(236,119),Vector2(1010,28),14,DS3.MUTED)
	add_child(_count)
	# Three columns: category rail, scrollable search results, launch details.
	var categories:=VBoxContainer.new()
	categories.name="Categories"
	categories.position=Vector2(28,156)
	categories.add_theme_constant_override("separation",6)
	add_child(categories)
	for group in CATEGORIES:
		var button:=_action(group,Vector2(192,43),false,14)
		if group==CATALOG.LIVING_ARENAS_GROUP: button.name="LivingArenas"
		button.alignment=HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_open_group.bind(group))
		categories.add_child(button)
		_category_buttons[group]=button

	var left:=Panel.new()
	left.name="ScenePanel"
	left.position=Vector2(234,156)
	left.size=Vector2(514,503)
	DS3.apply_surface(left,"dossier")
	add_child(left)
	var scroll:=ScrollContainer.new()
	scroll.name="SceneScroll"
	scroll.position=Vector2(12,12)
	scroll.size=Vector2(490,479)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)
	_list=VBoxContainer.new()
	_list.name="SceneList"
	_list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation",5)
	scroll.add_child(_list)
	var right:=Panel.new()
	right.name="DetailPanel"
	right.position=Vector2(762,156)
	right.size=Vector2(490,503)
	DS3.apply_surface(right,"dossier")
	add_child(right)
	_detail_title=_text_node("Выберите сцену",Vector2(18,12),Vector2(454,62),21,DS3.PARCHMENT)
	_detail_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_detail_title)
	_detail_description=_text_node("",Vector2(18,82),Vector2(454,88),15,DS3.TEXT)
	_detail_description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_detail_description.max_lines_visible=5
	right.add_child(_detail_description)
	_detail_path=_text_node("",Vector2(18,172),Vector2(454,36),11,DS3.MUTED)
	_detail_path.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_detail_path.max_lines_visible=2
	right.add_child(_detail_path)
	_variant_label=_text_node("Исход Travel:",Vector2(18,211),Vector2(454,20),12,DS3.MUTED)
	right.add_child(_variant_label)
	_variant=OptionButton.new()
	_variant.name="Variant"
	_variant.position=Vector2(18,231)
	_variant.size=Vector2(454,33)
	_variant.fit_to_longest_item=false
	_variant.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	_variant.item_selected.connect(func(_i:int):session.hub_variant=_variant.get_selected_metadata())
	right.add_child(_variant)
	_party=OptionButton.new()
	_party.name="Party"
	for label in ["Рыцарь — solo","Следопыт — solo","Маг — solo","Рыцарь + Следопыт","Рыцарь + Маг","Следопыт + Маг","Все герои — trio"]:_party.add_item(label)
	_party.select(6)
	_party.position=Vector2(18,278)
	_party.size=Vector2(270,34)
	right.add_child(_party)
	_gold=SpinBox.new()
	_gold.name="Gold"
	_gold.prefix="Золото: "
	_gold.max_value=999
	_gold.value=200
	_gold.position=Vector2(300,278)
	_gold.size=Vector2(172,34)
	right.add_child(_gold)
	_recruitment=CheckBox.new()
	_recruitment.text="Доступен найм"
	_recruitment.button_pressed=true
	_recruitment.position=Vector2(18,319)
	_recruitment.add_theme_font_size_override("font_size",13)
	right.add_child(_recruitment)
	_upgrades=CheckBox.new()
	_upgrades.text="По 1 развитию"
	_upgrades.position=Vector2(235,319)
	_upgrades.add_theme_font_size_override("font_size",13)
	right.add_child(_upgrades)
	_facts=CheckBox.new()
	_facts.name="Facts"
	_facts.text="Условия II выполнены"
	_facts.tooltip_text="Только в прямой проверке II: тестовые сюжетные факты, не бесконечные ресурсы."
	_facts.position=Vector2(18,351)
	_facts.add_theme_font_size_override("font_size",13)
	right.add_child(_facts)
	_seed=SpinBox.new()
	_seed.name="Seed"
	_seed.prefix="Seed: "
	_seed.min_value=0
	_seed.max_value=2147483647
	_seed.value=713
	_seed.position=Vector2(300,350)
	_seed.size=Vector2(172,30)
	right.add_child(_seed)
	right.add_child(_text_node("Авторские архивные превью могут иметь свои параметры.",Vector2(18,390),Vector2(454,20),11,DS3.MUTED))
	_launch=_action("ЗАПУСТИТЬ ПРОВЕРКУ",Vector2(454,48),true,17)
	_launch.name="LaunchButton"
	_launch.position=Vector2(18,411)
	_launch.size=Vector2(454,48)
	_launch.pressed.connect(_launch_selected)
	right.add_child(_launch)
	_status=_text_node("",Vector2(18,467),Vector2(454,32),12,DS3.NEGATIVE)
	_status.name="Status"
	_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_status)
	_add_text("F7 / F8 — предыдущая / следующая · F9 — повтор · F10 — хаб · F11 — скрыть QA-панель",Vector2(28,670),Vector2(1224,23),14,DS3.PARCHMENT)
	_add_text("Изолированный QA-профиль: сохранение, Витраж и Архив волшебника. Обычная кампания не изменяется.",Vector2(28,695),Vector2(1224,21),12,DS3.MUTED)

func _action(copy: String, extent: Vector2, primary: bool, font_size: int) -> Button:
	var button := Button.new()
	button.text=copy
	button.custom_minimum_size=extent
	button.add_theme_font_size_override("font_size",font_size)
	DS3.apply_action(button,primary)
	return button

func _reset_scroll() -> void:
	$ScenePanel/SceneScroll.scroll_vertical=0

func _open_act(act: String) -> void:
	_active_act=act
	_reset_scroll()
	_show_group(_active_group)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.ctrl_pressed and event.keycode==KEY_F:
		_search.grab_focus()
		_search.select_all()
		get_viewport().set_input_as_handled()

func _open_group(group: String) -> void:
	if group == CATALOG.LIVING_ARENAS_GROUP:
		_search.clear()
	var scroll := $ScenePanel/SceneScroll as ScrollContainer
	scroll.scroll_vertical = 0
	_show_group(group)

func _show_group(group: String) -> void:
	_active_group=group
	session.hub_group=group
	session.hub_act=_active_act
	session.hub_query=_search.text
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_visible_indices.clear()
	var query:=_search.text.strip_edges().to_lower()
	# A complete stable route ID selects that route, not references to it in other descriptions.
	var exact_id: bool=not query.is_empty() and _entries.any(func(entry: Dictionary): return str(entry.id).to_lower()==query)
	for index in range(_entries.size()):
		var entry: Dictionary=_entries[index]
		if _active_act!="ВСЕ АКТЫ" and entry.act != {"АКТ I":"I","АКТ II":"II","ОБЩЕЕ":"common"}[_active_act]: continue
		if group=="ВСЁ" and entry.group=="АРХИВ": continue
		if group!="ВСЁ" and entry.group!=group: continue
		var haystack: String=(str(entry.id)+" "+str(entry.get("card_id",""))+" "+str(entry.title)+" "+str(entry.group)+" "+str(entry.scene)+" "+str(entry.get("search",""))+" "+str(entry.desc)).to_lower()
		if exact_id:
			if str(entry.id).to_lower()!=query: continue
		elif not query.is_empty() and not haystack.contains(query): continue
		_visible_indices.append(index)
		var button:=Button.new()
		button.name="Scene"+str(index)
		button.text=("[%s]  " % ("I" if entry.act=="I" else "II" if entry.act=="II" else "•"))+str(entry.title)
		button.tooltip_text=str(entry.id)+"\n"+str(entry.get("card_id",entry.scene))
		button.alignment=HORIZONTAL_ALIGNMENT_LEFT
		button.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		button.custom_minimum_size=Vector2(444,38)
		button.add_theme_font_size_override("font_size",15)
		DS3.apply_action(button,false)
		button.pressed.connect(_select.bind(index))
		button.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.double_click and event.button_index==MOUSE_BUTTON_LEFT:
				_select(index)
				_launch_selected()
		)
		_list.add_child(button)
	for key in _category_buttons: DS3.apply_action(_category_buttons[key],key==group)
	for key in _act_buttons: DS3.apply_action(_act_buttons[key],key==_active_act)
	_count.text="%s  /  %s   ·   %d проверок" % [_active_act,group,_visible_indices.size()]
	var chosen: int=_visible_indices[0] if not _visible_indices.is_empty() else -1
	for index in _visible_indices:
		if _entries[index].id==session.hub_selected: chosen=index
	_select(chosen)

func _control_options() -> Dictionary:
	return {"roles":PARTIES[_party.selected].duplicate(),"gold":int(_gold.value),"recruitment":_recruitment.button_pressed,"upgrades":_upgrades.button_pressed,"facts":_facts.button_pressed,"seed":int(_seed.value)}

func _apply_control_values(options: Dictionary) -> void:
	var party_index: int=PARTIES.find(options.get("roles",[]))
	if party_index>=0: _party.select(party_index)
	_gold.value=options.get("gold",200)
	_recruitment.button_pressed=options.get("recruitment",true)
	_upgrades.button_pressed=options.get("upgrades",false)
	_facts.button_pressed=options.get("facts",false)
	_seed.value=options.get("seed",713)

func _apply_fixed_controls(entry: Dictionary) -> void:
	var fixed: bool=entry.has("court133")
	if fixed:
		if session.hub_ordinary_options.is_empty():
			session.hub_ordinary_options=_control_options()
		# UI pair list is order-insensitive; route description identifies Mage protagonist.
		_apply_control_values({"roles":["knight","mage"],"gold":200,"seed":713,"upgrades":false,"facts":false,"recruitment":true})
	elif not session.hub_ordinary_options.is_empty():
		_apply_control_values(session.hub_ordinary_options)
		session.hub_ordinary_options.clear()
	_party.disabled=fixed
	_gold.editable=not fixed
	_recruitment.disabled=fixed
	_upgrades.disabled=fixed
	_facts.disabled=fixed or entry.get("act","")!="II"
	_seed.editable=not fixed and entry.get("act","")=="II" and entry.get("prep")=="road"

func _select(index: int) -> void:
	_selected=index
	_apply_fixed_controls(_entries[index] if index>=0 else {})
	if index<0:
		_detail_title.text="Ничего не найдено"
		_detail_description.text="Измените запрос или раздел. Поиск работает также по ID маршрута, карты и имени файла."
		_detail_path.text=""
		_variant.hide()
		_variant_label.hide()
		_status.text=""
		_launch.disabled=true
		return
	var entry: Dictionary=_entries[index]
	var old_variant: Variant=session.hub_variant if session.hub_selected==entry.id else null
	session.hub_selected=entry.id
	_variant.clear()
	var variants: Array=entry.get("variants",[])
	for variant in variants:
		_variant.add_item(str(variant.label))
		_variant.set_item_metadata(_variant.item_count-1,variant.value)
	if not variants.is_empty():
		_variant.select(0)
		for i in range(variants.size()):
			if variants[i].value==old_variant: _variant.select(i)
		session.hub_variant=_variant.get_selected_metadata()
	else: session.hub_variant=null
	_variant.visible=not variants.is_empty()
	_variant_label.text=str(entry.get("variant_label","Исход Travel:"))
	_variant_label.visible=_variant.visible
	_detail_title.text=entry.title
	_detail_description.text=entry.desc
	_detail_path.text=str(entry.id)+"\n"+str(entry.get("card_id",entry.get("road_id","")))+"  "+str(entry.scene)
	_status.text=session.error_message
	_launch.disabled=not ResourceLoader.exists(entry.scene,"PackedScene") or not session.available
	for button in _list.get_children():
		var selected: bool=button.name=="Scene"+str(index)
		DS3.apply_action(button,selected)
		if selected: _scroll_to_selected.call_deferred(index)

func _scroll_to_selected(index: int) -> void:
	if index != _selected or not is_instance_valid(_list): return
	var button := _list.get_node_or_null("Scene"+str(index))
	if is_instance_valid(button): $ScenePanel/SceneScroll.ensure_control_visible(button)

func _launch_selected() -> void:
	if _selected<0:return
	var options: Dictionary=_control_options()
	var entry: Dictionary=_entries[_selected].duplicate(true)
	if _variant.visible:
		entry["variant"]=_variant.get_selected_metadata()
		session.hub_variant=entry.variant
	session.navigation_rows=get_visible_entries()
	if not session.launch_entry(entry,options):
		_status.text=session.error_message if not session.error_message.is_empty() else "Не удалось открыть сцену."

func _add_text(value: String,pos: Vector2,dimensions: Vector2,font: int,color: Color) -> void:
	add_child(_text_node(value,pos,dimensions,font,color))

func _text_node(value: String,pos: Vector2,dimensions: Vector2,font: int,color: Color) -> Label:
	var label:=Label.new()
	label.text=value
	label.position=pos
	label.size=dimensions
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size",font)
	label.add_theme_color_override("font_color",color)
	return label
