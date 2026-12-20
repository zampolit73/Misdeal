extends Node
## Map the *existing* Table controls onto the two books and stained glass.
## The original captions, keyboard bindings, profile pulse and dialogs stay live.
const NOTICE_BLOCKER := &"achievement_notice_blocker"
var _blockers: Array[Label] = []
var buttons: Array[Button] = []
var _bounds: Array[PackedVector3Array] = []
var _rects: Dictionary[Control,Rect2] = {}
var _alpha: Dictionary[TextureRect,float] = {}
var _hidden: Array[Control] = []
var _light: TextureRect
var emphasis := Vector3.ZERO

func mount(table: Control,regions: Array[PackedVector3Array]) -> void:
	name = "MemoryReliquary"
	_bounds = regions
	buttons.assign([table.squad_button,table.archive_button,table.get_node("MemoryTable/MemoryWindow")])
	_light = buttons[2].get_node("GlassLight")
	for strip in buttons[2].get_parent().get_children():
		if strip is Control and strip.clip_contents and strip.visible:
			strip.hide()
			_hidden.append(strip)
	for button in buttons:
		_rects[button] = button.get_rect()
		for layer in button.get_children():
			if layer is TextureRect:
				_alpha[layer as TextureRect] = layer.self_modulate.a
				layer.self_modulate.a = 0.0
		var label := button.get_node("Caption") as Label
		_rects[label] = label.get_rect()
		var box := StyleBoxFlat.new()
		box.bg_color = Color("160d09f5")
		box.border_color = Color("956336")
		box.set_border_width_all(1)
		label.add_theme_stylebox_override("normal",box)
		label.size = Vector2(132 if button==buttons[2] else 106,23)
		label.hide()
		# The first seal notification overlaps the shelf. Pause its existing
		# timer only while a caption is visible. Preserve pre-existing groups.
		if not label.is_in_group(NOTICE_BLOCKER):
			label.add_to_group(NOTICE_BLOCKER)
			_blockers.append(label)

func glass_color() -> Color:
	return _light.modulate

func follow(cam: Camera3D,delta: float) -> void:
	# Pointer preview takes priority over a previously focused binding.
	# Restore the keyboard highlight immediately on pointer exit.
	var pointed := -1
	for i: int in range(2):
		if buttons[i].is_hovered() and not buttons[i].disabled:
			pointed = i
	var scale_factor := Vector2(1280,720)/cam.get_viewport().get_visible_rect().size
	for i: int in range(3):
		var button := buttons[i]
		var hull := Rect2(cam.unproject_position(_bounds[i][0])*scale_factor,Vector2.ZERO)
		for corner in _bounds[i]:
			hull = hull.expand(cam.unproject_position(corner)*scale_factor)
		button.position = hull.position.floor()
		button.size = hull.size.ceil()+Vector2.ONE
		var active := not button.disabled and (button.has_focus() or button.is_hovered())
		if i<2 and pointed>=0:
			active = i==pointed
		var label := button.get_node("Caption") as Label
		var x := clampf(hull.get_center().x-label.size.x*0.5,5,1275-label.size.x)
		# Keep the raised fittings readable throughout the swing. The west
		# captions flank the pair, leaving the gap between the books free.
		var y := button.size.y-7.0
		if i==0:
			y = -label.size.y-6.0
		elif i==1:
			y = button.size.y+7.0
		label.position = Vector2(x-button.position.x,y).round()
		label.visible = active
		emphasis[i] = move_toward(emphasis[i],1.0 if active else 0.0,delta*(3.2 if i<2 else 7.5))

func _exit_tree() -> void:
	for label: Label in _blockers:
		if is_instance_valid(label):
			label.remove_from_group(NOTICE_BLOCKER)
	for item: Control in _rects:
		if not is_instance_valid(item):
			continue
		if item is Label:
			item.remove_theme_stylebox_override("normal")
			item.show()
		item.position = _rects[item].position
		item.size = _rects[item].size
	for layer: TextureRect in _alpha:
		if is_instance_valid(layer):
			layer.self_modulate.a = _alpha[layer]
	for strip in _hidden:
		if is_instance_valid(strip):
			strip.show()
