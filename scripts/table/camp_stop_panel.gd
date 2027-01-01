extends Control

signal finished(message: String)

const STOPS := preload("res://scripts/core/run_camp_stops.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const BUILD := preload("res://scripts/ui/run_build_feedback.gd")

const REST_VIEW := preload("res://scripts/table/camp_rest_view.gd")
const MERCHANT_VIEW := preload("res://scripts/table/merchant_view.gd")

var _display: Node
var _shop: bool
var _merchant: MERCHANT_VIEW
var _message: Label
var _action_buttons: Array[Button] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 100
	_shop = RunState.camp_stop.slot == STOPS.SHOP_SLOT
	if _shop:
		_merchant = MERCHANT_VIEW.new()
		add_child(_merchant)
		_merchant.action_requested.connect(_choose)
		_merchant.build(_title(), _intro())
		_message = _merchant.message
		_action_buttons = _merchant.refresh()
		return
	var rest := REST_VIEW.new()
	add_child(rest)
	rest.action_requested.connect(_choose)
	rest.build(_title(), _intro())
	_message = rest.message
	_action_buttons = rest.action_buttons


# Keep the standard printed view when the player uses 2D, the hall is absent
# or the optional scene art cannot be loaded. The merchant has its own view.
func mount_relief(hall: Node3D) -> void:
	if _shop or _display != null or RunState.camp_stop.get("slot", 0) not in STOPS.REST_SLOTS:
		return
	var presentation := load("res://scripts/table/camp_display.gd") as GDScript
	if presentation == null or not presentation.can_instantiate():
		return
	_display = presentation.new()
	add_child(_display)
	var printed := get_node("CampRest")
	remove_child(printed)
	printed.queue_free()
	var view: Control = _display.install(self, hall, _title())
	_message = view.message
	_action_buttons = view.action_buttons
	view.action_requested.connect(_choose)
	_display.closed.connect(_return_to_table)


func _return_to_table(summary: String) -> void:
	finished.emit(summary)
	queue_free()


func _title() -> String:
	if _shop: return "ТОРГОВЕЦ У ВОРОТ"
	return "ПЕРВЫЙ ПРИВАЛ" if RunState.camp_stop.slot == 4 else "ПОСЛЕДНЯЯ ПОДГОТОВКА"


func _intro() -> String:
	if _shop: return "После VIII · Запасы торговца ограничены. Покупки можно пропустить."
	return "После %s · Одна возможность перед возвращением к столу." % ("IV" if RunState.camp_stop.slot == 4 else "XII")


func _choose(action: String) -> void:
	if RunState.camp_stop.is_empty():
		return
	if _display != null:
		_message.text = ""
	var save := SAVE.instance()
	var previous: Dictionary = save.snapshot(RunState).state
	var before := BUILD.capture(RunState)
	var next_relic := ""
	if action.begins_with("relic/"):
		next_relic = action.get_slice("/", 1)
	elif action == "rite" and not RunState.camp_stop.stock.is_empty():
		next_relic = String(RunState.camp_stop.stock[0]).get_slice("/", 1)
	if not STOPS.apply(RunState, action):
		return
	if not save.write_slot(RunState):
		save.restore_values(RunState, previous)
		_message.text = save.error_message
		_message.tooltip_text = ""
		return
	var after := BUILD.capture(RunState)
	var delta := BUILD.healing_summary(before, after) if action == "heal" or (action == "rest" and _display != null) else BUILD.changes(before, after, 1)
	if not next_relic.is_empty():
		var artifact := RunState.get_artifact(next_relic)
		if action == "rite":
			var role := RunState.protagonist_role
			delta = "%s · %s %s → %s HP" % [artifact.title, after[role].unit_name,
				BUILD.format_value(before[role].current_hp), BUILD.format_value(after[role].current_hp)]
		elif delta.is_empty():
			delta = artifact.title + " · " + artifact.description
	if RunState.camp_stop.is_empty():
		var message := "Торговец закрыл свою лавку." if _shop else "Привал закончился. Волшебник раздаёт карты."
		var summary := delta if not delta.is_empty() else message
		if _display != null:
			_display.confirm(summary)
		else:
			_return_to_table(summary)
	else:
		_message.text = "Осталось %d золота." % RunState.gold
		if not delta.is_empty(): _message.text += " " + delta
		_message.tooltip_text = BUILD.changes(before, after)
		_action_buttons = _merchant.refresh(true)
