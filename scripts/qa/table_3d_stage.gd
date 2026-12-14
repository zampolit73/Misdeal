extends "res://scripts/qa/table_3d_hall.gd"
## The real Table owns every card, modal, button, sound and state change.
## Only the scenery is supplied here. No input or secondary offer loop.
func _build_cards() -> void:
	pass

func _build_overlay() -> void:
	pass

func _unhandled_input(_event: InputEvent) -> void:
	pass

func _pick_card(_screen: Vector2) -> int:
	return -1

func _ready() -> void:
	preview_body = true
	preview_head = true
	preview_fabric = true
	super._ready()
	set_process_unhandled_input(false)
	var table := get_parent()
	var index := 0
	for button: Button in table.offer_buttons:
		button.mouse_entered.connect(_look.bind(index))
		button.focus_entered.connect(_look.bind(index))
		button.mouse_exited.connect(_look.bind(-1))
		button.focus_exited.connect(_look.bind(-1))
		button.pressed.connect(_react.bind(button,index))
		index += 1

func _look(index: int) -> void:
	if selected == -1:
		inspected = index

func _react(button: Button, index: int) -> void:
	# Table's signal was connected first. A rejected or unsaved choice
	# must not trigger a dismissal.
	if RunState.active_card_id == button.get_meta("card_id","") and get_parent().selection_locked:
		selected = index
		gesture_age = 0.0


# Only the fixed camera has the two navigation illustrations.
func _floor_candelabrum(p: Vector3) -> void:
	# A raised plinth behind the desk keeps the flames clear of its rim.
	var base := Vector3(signf(p.x)*6.52,0,-2.04)
	_cylinder(self,0.45,0.51,1.34,base+Vector3.UP*0.67,stone,8)
	_cylinder(self,0.49,0.49,0.08,base+Vector3.UP*1.30,bronze,8)
	super._floor_candelabrum(base+Vector3.UP*1.34)

func _build_room() -> void:
	super._build_room()
	if bronze == null:
		return
	var oak := _surface(Color("512619"), 0.04, 0.62, 2)
	var recess := _mat(Color("1d1010"))
	for side: float in [-1.0, 1.0]:
		var stand := Node3D.new()
		stand.name = "SquadLectern" if side < 0 else "ArchiveLectern"
		add_child(stand)
		stand.position = Vector3(side*4.62, 0, -1.03)
		stand.rotation.y = -side*0.22
		_cylinder(stand,0.55,0.69,0.18,Vector3.UP*0.09,oak,8)
		_cylinder(stand,0.43,0.56,0.31,Vector3.UP*0.33,bronze,8)
		_cylinder(stand,0.30,0.38,1.52,Vector3.UP*1.21,oak,8)
		for y: float in [0.49,0.62,1.76,1.9]:
			_cylinder(stand,0.41,0.41,0.065,Vector3.UP*y,bronze,8)
		_cylinder(stand,0.73,0.33,0.49,Vector3.UP*2.105,oak,8)
		for edge: float in [-1.0,1.0]:
			_beam(stand,Vector3(0,1.43,0.18),Vector3(edge*0.83,2.21,0.49),0.105,oak)
		var desk := Node3D.new()
		stand.add_child(desk)
		desk.position.y = 2.49
		desk.rotation.x = 0.23
		_box(desk,Vector3(2.04,0.19,1.62),Vector3(0,-0.095,0),oak)
		_box(desk,Vector3(2.08,0.045,1.66),Vector3(0,-0.15,0),bronze)
		_box(desk,Vector3(1.91,0.012,1.51),Vector3.ZERO,recess)
		_box(desk,Vector3(2.06,0.104,0.085),Vector3(0,0.029,0.79),oak)
		_box(desk,Vector3(2.07,0.019,0.093),Vector3(0,0.083,0.79),gold)
		for x: float in [-0.93,-0.77,0.77,0.93]:
			_sphere(desk,Vector3(x,-0.067,0.815),Vector3.ONE*0.052,gold)

func _bay(side: float) -> void:
	super._bay(side)
	# Narrow lancets leave the distant city visible past the balustrade.
	var origin := Vector3(side*4.0,0,-6.84)
	for i: int in [-1,0,1]:
		var foot := origin + Vector3(i*0.79,1.1,0)
		_cylinder(self,0.048,0.067,2.66,foot+Vector3.UP*1.33,stone,8)
		_cylinder(self,0.096,0.064,0.13,foot+Vector3.UP*2.62,bronze,8)
		for direction: float in [-1.0,1.0]:
			var last := foot+Vector3.UP*2.66
			for j: int in range(1,7):
				var t := j/6.0
				var point := foot+Vector3(direction*0.395*t*t,2.66+0.96*t,0)
				_beam(self,last,point,0.078,stone)
				last = point
