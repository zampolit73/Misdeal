extends "res://scripts/dev/act2_wind_v18.gd"
## Project the actual animated texture in the same coordinates as the V17 draw pass.
var ground_enabled := true
var ground_pass: Node2D
var steps: Array[Dictionary] = []
var tracks := {}
const CONTACT := Vector2(0, BattleUnit.FLOOR_CONTACT_Y)

func _ready() -> void:
	super._ready()
	if not ground_enabled: return
	ground_pass = Node2D.new()
	ground_pass.name = "RoadContact"
	units_layer.add_child(ground_pass)
	units_layer.move_child(ground_pass,0)
	ground_pass.draw.connect(_paint_ground)

func _process(delta: float) -> void:
	var prior := seconds
	super._process(delta)
	if not ground_enabled or seconds == prior: return
	ground_pass.queue_redraw()
	while not steps.is_empty() and seconds-steps.front().time > 0.84:
		steps.pop_front()
	_collect_steps()

func _collect_steps() -> void:
	for actor: BattleUnit in units:
		if not is_instance_valid(actor) or not actor.alive: continue
		var foot: Vector2 = _ritual_stage.display_point(actor)+CONTACT
		if not tracks.has(actor):
			tracks[actor] = {"pos":foot,"travel":0.0,"side":1.0}
		var track: Dictionary = tracks[actor]
		var motion: Vector2 = foot-track.pos
		track.pos = foot
		if actor.frame_state != "walk" or motion.length() > 30.0:
			track.travel = 0.0
			continue
		track.travel += motion.length()
		if track.travel < 38.0: continue
		track.travel -= 38.0
		track.side *= -1.0
		var trail := -motion.normalized()
		var print_at: Vector2 = foot+trail*12.0+Vector2(0,4*track.side)
		steps.append({"pos":print_at.round(),"time":seconds,"dir":trail,"side":track.side})

func _paint_ground() -> void:
	if seconds <= 0.0: return
	var forest: bool = road_card.id == PINES
	# Opposite light directions match the distant clearing and quarry opening.
	var ray := Vector2(0.44,-0.14) if forest else Vector2(-0.64,-0.16)
	var opacity := 0.26 if forest else 0.34
	for actor: BattleUnit in units:
		if not is_instance_valid(actor) or not actor.is_visible_in_tree(): continue
		var sprite := actor.art_sprite
		if sprite.texture == null or not sprite.is_visible_in_tree(): continue
		var base: Vector2 = _ritual_stage.display_point(actor)+CONTACT
		var alpha := opacity*actor.modulate.a*sprite.modulate.a
		if not actor.alive: alpha *= 0.25
		var body := sprite.transform
		body.origin -= CONTACT
		if sprite.flip_h: body.x *= -1.0
		var shade := Transform2D(Vector2.RIGHT,ray,base)
		# Two displaced edge samples soften the tip, both pinned to the sole.
		for shift in [-0.035,0.035,0.0]:
			shade.y = ray + Vector2(shift,absf(shift)*0.55)
			ground_pass.draw_set_transform_matrix(shade*body)
			var dye := Color(0.07,0.045,0.04,alpha*(0.67 if shift==0.0 else 0.24))
			ground_pass.draw_texture_rect(sprite.texture,sprite.get_rect(),false,dye)
	ground_pass.draw_set_transform_matrix(Transform2D.IDENTITY)
	for mark in steps:
		_paint_mark(mark,forest)

func _paint_mark(mark: Dictionary, forest: bool) -> void:
	var age: float = (seconds-mark.time)/0.84
	var fade := 1.0-smoothstep(0.2,1.0,age)
	var at: Vector2 = mark.pos
	var dir: Vector2 = mark.dir
	var soil := Color(0.12,0.07,0.04,fade*0.39)
	ground_pass.draw_line(at,at+dir*9.0,soil,3)
	ground_pass.draw_line(at+dir*12,at+dir*15,soil,3)
	if age > 0.64: return
	var t := age/0.64
	var tint := Color("cc8644") if forest else Color("fff1d6")
	tint.a = (1.0-t)*0.64
	for i in 5:
		var hop := (6.0+i*2.7)*sin(PI*t)
		var drift := dir*(8.0+t*(9+i*5))+Vector2(0,(i%3-1)*3*mark.side-hop)
		var point := (at+drift).round()
		ground_pass.draw_rect(Rect2(point,Vector2(4+i%3,2+i%2)),tint)
